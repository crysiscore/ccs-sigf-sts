import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query, getClient } from "../config/database.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const formatDate = (value) => {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString().split("T")[0];
  }
  return String(value);
};

const mapVacation = (row) => ({
  id: row.id,
  workerId: row.worker_id,
  workerName: row.worker_name,
  startDate: formatDate(row.start_date),
  endDate: formatDate(row.end_date),
  status: row.status,
  approverId: row.approver_id,
  approverName: row.approver_name,
  notes: row.notes,
  rejectionReason: row.rejection_reason,
  cancelReason: row.cancel_reason,
  totalDays: row.total_days != null ? Number(row.total_days) : null,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const calculateRequestedDays = (start, end) => {
  const startDate = new Date(start);
  const endDate = new Date(end);
  if (Number.isNaN(startDate.getTime()) || Number.isNaN(endDate.getTime())) {
    return null;
  }
  const diff = endDate.getTime() - startDate.getTime();
  return Math.floor(diff / (1000 * 60 * 60 * 24)) + 1;
};

const checkOverlap = async ({ workerId, startDate, endDate, ignoreRequestId }) => {
  const params = [workerId, startDate, endDate];
  let condition = "";
  if (ignoreRequestId) {
    condition = "AND vr.id <> $4";
    params.push(ignoreRequestId);
  }
  const { rows } = await query(
    `SELECT id
     FROM vacation_requests vr
     WHERE vr.worker_id = $1
       AND vr.status IN ('pending', 'approved')
       AND NOT (vr.end_date < $2 OR vr.start_date > $3)
       ${condition}
     LIMIT 1`,
    params
  );
  return rows.length > 0;
};

const buildVacationQuery = (filters = {}) => {
  const conditions = [];
  const values = [];
  let index = 1;

  if (filters.workerId) {
    conditions.push(`vr.worker_id = $${index}`);
    values.push(filters.workerId);
    index += 1;
  }
  if (filters.supervisorId) {
    conditions.push(`w.supervisor_id = $${index}`);
    values.push(filters.supervisorId);
    index += 1;
  }
  if (filters.sectorId) {
    conditions.push(`w.sector_id = $${index}`);
    values.push(filters.sectorId);
    index += 1;
  }
  if (filters.status) {
    conditions.push(`vr.status = $${index}`);
    values.push(filters.status);
    index += 1;
  }
  if (filters.startDate) {
    conditions.push(`vr.start_date >= $${index}`);
    values.push(filters.startDate);
    index += 1;
  }
  if (filters.endDate) {
    conditions.push(`vr.end_date <= $${index}`);
    values.push(filters.endDate);
    index += 1;
  }

  const whereClause = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";

  const sql = `SELECT vr.*, w.full_name AS worker_name, w.sector_id, s.name AS sector_name,
                      u.display_name AS approver_name,
                      (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
               FROM vacation_requests vr
               JOIN workers w ON w.id = vr.worker_id
               LEFT JOIN sectors s ON s.id = w.sector_id
               LEFT JOIN users u ON u.id = vr.approver_id
               ${whereClause}
               ORDER BY vr.start_date DESC`;

  return { sql, values };
};

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const filters = {
      workerId: req.query.workerId,
      sectorId: req.query.sectorId,
      status: req.query.status,
      startDate: req.query.startDate,
      endDate: req.query.endDate,
    };

    const { sql, values } = buildVacationQuery(filters);
    const { rows } = await query(sql, values);
    res.json(rows.map(mapVacation));
  })
);

router.get(
  "/calendar",
  asyncHandler(async (req, res) => {
    const { sql, values } = buildVacationQuery(req.query);
    const { rows } = await query(sql, values);
    const events = rows.map((row) => ({
      id: row.id,
      title: row.status.toUpperCase(),
      start: formatDate(row.start_date),
      end: formatDate(row.end_date),
      workerId: row.worker_id,
      workerName: row.worker_name,
      status: row.status,
    }));
    res.json(events);
  })
);

router.get(
  "/history/:workerId",
  asyncHandler(async (req, res) => {
    const { workerId } = req.params;
    const { sql, values } = buildVacationQuery({ workerId });
    const { rows } = await query(sql, values);
    res.json(rows.map(mapVacation));
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    const { workerId, startDate, endDate, notes } = req.body;
    if (!workerId || !startDate || !endDate) {
      return res.status(400).json({ error: "Trabalhador, data de início e fim são obrigatórios" });
    }

    if (new Date(startDate) > new Date(endDate)) {
      return res.status(400).json({ error: "Data de início não pode ser posterior à data de fim" });
    }

    const { rows: workerRows } = await query(
      `SELECT id, vacation_balance
       FROM workers
       WHERE id = $1 LIMIT 1`,
      [workerId]
    );
    const worker = workerRows[0];
    if (!worker) {
      return res.status(404).json({ error: "Trabalhador não encontrado para o pedido de férias." });
    }

    const requestedDays = calculateRequestedDays(startDate, endDate);
    if (requestedDays === null) {
      return res.status(400).json({ error: "Datas inválidas para o pedido de férias." });
    }
    if (requestedDays > Number(worker.vacation_balance)) {
      return res.status(400).json({
        error: "Saldo de férias insuficiente.",
        details: `Saldo disponível: ${worker.vacation_balance} dias. Pedido: ${requestedDays} dias.`,
      });
    }

    const hasOverlap = await checkOverlap({ workerId, startDate, endDate });
    if (hasOverlap) {
      return res
        .status(400)
        .json({ error: "Já existe um pedido pendente ou aprovado que intersecta este período." });
    }

    const { rows } = await query(
      `INSERT INTO vacation_requests (worker_id, start_date, end_date, notes)
       VALUES ($1, $2, $3, $4)
       RETURNING *`,
      [workerId, startDate, endDate, notes || null]
    );

    const created = rows[0];
    await recordAudit({
      entityType: "vacation_request",
      entityId: created.id,
      action: "create",
      description: `Pedido de férias criado para ${workerId}`,
    });

    const { rows: decorated } = await query(
      `SELECT vr.*, w.full_name AS worker_name, u.display_name AS approver_name,
              (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
       FROM vacation_requests vr
       LEFT JOIN workers w ON w.id = vr.worker_id
       LEFT JOIN users u ON u.id = vr.approver_id
       WHERE vr.id = $1`,
      [created.id]
    );

    res.status(201).json(mapVacation(decorated[0]));
  })
);

router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const {
      workerId,
      startDate,
      endDate,
      status,
      approverId,
      notes,
      rejectionReason,
      cancelReason,
    } = req.body;

    if (startDate && endDate && new Date(startDate) > new Date(endDate)) {
      return res.status(400).json({ error: "Data de início não pode ser posterior à data de fim" });
    }

    const { rows: existingRows } = await query(
      `SELECT id, worker_id, start_date, end_date
       FROM vacation_requests
       WHERE id = $1
       LIMIT 1`,
      [id]
    );

    const existing = existingRows[0];
    if (!existing) {
      return res.status(404).json({ error: "Pedido de férias não encontrado" });
    }

    const effectiveWorkerId = workerId || existing.worker_id;
    const effectiveStartDate = startDate || existing.start_date;
    const effectiveEndDate = endDate || existing.end_date;

    const { rows: workerRows } = await query(
      `SELECT id, vacation_balance
       FROM workers
       WHERE id = $1
       LIMIT 1`,
      [effectiveWorkerId]
    );

    const worker = workerRows[0];
    if (!worker) {
      return res.status(404).json({ error: "Trabalhador não encontrado para o pedido de férias." });
    }

    const requestedDays = calculateRequestedDays(effectiveStartDate, effectiveEndDate);
    if (requestedDays === null) {
      return res.status(400).json({ error: "Datas inválidas para o pedido de férias." });
    }
    if (requestedDays > Number(worker.vacation_balance)) {
      return res.status(400).json({
        error: "Saldo de férias insuficiente.",
        details: `Saldo disponível: ${worker.vacation_balance} dias. Pedido: ${requestedDays} dias.`,
      });
    }

    const hasOverlap = await checkOverlap({
      workerId: effectiveWorkerId,
      startDate: effectiveStartDate,
      endDate: effectiveEndDate,
      ignoreRequestId: id,
    });
    if (hasOverlap) {
      return res
        .status(400)
        .json({ error: "Já existe um pedido pendente ou aprovado que intersecta este período." });
    }

    const { rows } = await query(
      `UPDATE vacation_requests
       SET worker_id = COALESCE($1, worker_id),
           start_date = COALESCE($2, start_date),
           end_date = COALESCE($3, end_date),
           status = COALESCE($4, status),
           approver_id = COALESCE($5, approver_id),
           notes = COALESCE($6, notes),
           rejection_reason = COALESCE($7, rejection_reason),
           cancel_reason = COALESCE($8, cancel_reason),
           updated_at = NOW()
       WHERE id = $9
       RETURNING *`,
      [workerId, startDate, endDate, status, approverId, notes, rejectionReason, cancelReason, id]
    );

    const request = rows[0];
    if (!request) {
      return res.status(404).json({ error: "Pedido de férias não encontrado" });
    }

    await recordAudit({
      entityType: "vacation_request",
      entityId: request.id,
      action: "update",
      description: `Pedido ${request.id} atualizado para estado ${request.status}`,
    });

    const { rows: decorated } = await query(
      `SELECT vr.*, w.full_name AS worker_name, u.display_name AS approver_name,
              (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
       FROM vacation_requests vr
       LEFT JOIN workers w ON w.id = vr.worker_id
       LEFT JOIN users u ON u.id = vr.approver_id
       WHERE vr.id = $1`,
      [request.id]
    );

    res.json(mapVacation(decorated[0]));
  })
);

router.post(
  "/:id/cancel",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { user } = req;
    const role = (user?.role || "").toUpperCase();

    if (!user) {
      return res.status(401).json({ error: "Não autenticado" });
    }

    const allowed = ["ADMIN", "RH", "SUPERVISOR"];
    if (!allowed.includes(role)) {
      return res.status(403).json({ error: "Perfil sem permissão para anular pedidos" });
    }

    const { rows } = await query(
      `SELECT vr.*, w.vacation_balance
       FROM vacation_requests vr
       JOIN workers w ON w.id = vr.worker_id
       WHERE vr.id = $1
       LIMIT 1`,
      [id]
    );

    const request = rows[0];
    if (!request) {
      return res.status(404).json({ error: "Pedido de férias não encontrado" });
    }

    if (request.status === "approved") {
      const isAdminOrRh = role === "ADMIN" || role === "RH";
      if (!isAdminOrRh) {
        return res
          .status(403)
          .json({ error: "Apenas RH ou Administradores podem anular pedidos aprovados" });
      }
    }

    if (request.status === "cancelled") {
      return res.status(400).json({ error: "Pedido já se encontra anulado" });
    }

    const requestedDays = calculateRequestedDays(request.start_date, request.end_date);

    await query(
      `UPDATE vacation_requests
       SET status = 'cancelled', cancel_reason = $1, updated_at = NOW()
       WHERE id = $2`,
      [req.body?.cancelReason || null, id]
    );

    await query(
      `UPDATE workers
       SET vacation_balance = vacation_balance + $1,
           updated_at = NOW()
       WHERE id = $2`,
      [requestedDays, request.worker_id]
    );

    await recordAudit({
      entityType: "vacation_request",
      entityId: id,
      action: "cancel",
      actorId: user.id,
      description: `Pedido ${id} cancelado por ${user.email}`,
    });

    const { rows: decorated } = await query(
      `SELECT vr.*, w.full_name AS worker_name, u.display_name AS approver_name,
              (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
       FROM vacation_requests vr
       LEFT JOIN workers w ON w.id = vr.worker_id
       LEFT JOIN users u ON u.id = vr.approver_id
       WHERE vr.id = $1`,
      [id]
    );

    res.json(mapVacation(decorated[0]));
  })
);

router.post(
  "/:id/approve",
  asyncHandler(async (req, res) => {
    const role = (req.user?.role || "").toUpperCase();
    if (role !== "ADMIN" && role !== "RH") {
      return res
        .status(403)
        .json({ error: "Apenas Recursos Humanos ou Administradores podem aprovar pedidos." });
    }

    const { id } = req.params;
    const { rows } = await query(
      `SELECT vr.*, w.full_name AS worker_name, w.vacation_balance
       FROM vacation_requests vr
       JOIN workers w ON w.id = vr.worker_id
       WHERE vr.id = $1
       LIMIT 1`,
      [id]
    );
    const request = rows[0];
    if (!request) {
      return res.status(404).json({ error: "Pedido de férias não encontrado" });
    }
    if (request.status === "approved") {
      return res.status(400).json({ error: "Pedido já aprovado." });
    }
    if (request.status === "cancelled") {
      return res.status(400).json({ error: "Pedido cancelado não pode ser aprovado." });
    }

    const requestedDays = calculateRequestedDays(request.start_date, request.end_date);
    if (requestedDays === null) {
      return res.status(400).json({ error: "Datas inválidas para o pedido de férias." });
    }
    if (requestedDays > Number(request.vacation_balance)) {
      return res.status(400).json({
        error: "Saldo de férias insuficiente para aprovar o pedido.",
        details: `Saldo disponível: ${request.vacation_balance} dias. Pedido: ${requestedDays} dias.`,
      });
    }

    const client = await getClient();
    let updated;
    try {
      await client.query("BEGIN");
      const { rows: updatedRows } = await client.query(
        `UPDATE vacation_requests
         SET status = 'approved', approver_id = $1, rejection_reason = NULL, updated_at = NOW()
         WHERE id = $2
         RETURNING *`,
        [req.user.id, id]
      );
      updated = updatedRows[0];

      await client.query(
        `UPDATE workers
         SET vacation_balance = vacation_balance - $1,
             updated_at = NOW()
         WHERE id = $2`,
        [requestedDays, request.worker_id]
      );

      await client.query("COMMIT");
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally {
      client.release();
    }

    await recordAudit({
      entityType: "vacation_request",
      entityId: id,
      action: "approve",
      actorId: req.user.id,
      description: `Pedido ${id} aprovado por ${req.user.email}`,
    });

    const { rows: decorated } = await query(
      `SELECT vr.*, w.full_name AS worker_name, u.display_name AS approver_name,
              (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
       FROM vacation_requests vr
       LEFT JOIN workers w ON w.id = vr.worker_id
       LEFT JOIN users u ON u.id = vr.approver_id
       WHERE vr.id = $1`,
      [updated.id]
    );

    res.json(mapVacation(decorated[0]));
  })
);

router.post(
  "/:id/reject",
  asyncHandler(async (req, res) => {
    const role = (req.user?.role || "").toUpperCase();
    if (role !== "ADMIN" && role !== "RH") {
      return res
        .status(403)
        .json({ error: "Apenas Recursos Humanos ou Administradores podem rejeitar pedidos." });
    }

    const { id } = req.params;
    const reason = req.body?.reason || null;
    const { rows } = await query(
      `SELECT vr.*, w.full_name AS worker_name
       FROM vacation_requests vr
       JOIN workers w ON w.id = vr.worker_id
       WHERE vr.id = $1
       LIMIT 1`,
      [id]
    );
    const request = rows[0];
    if (!request) {
      return res.status(404).json({ error: "Pedido de férias não encontrado" });
    }
    if (request.status === "approved") {
      return res
        .status(400)
        .json({ error: "Pedidos aprovados devem ser anulados, não rejeitados." });
    }
    if (request.status === "cancelled") {
      return res.status(400).json({ error: "Pedido cancelado não pode ser rejeitado." });
    }

    const { rows: updatedRows } = await query(
      `UPDATE vacation_requests
       SET status = 'rejected', approver_id = $1, rejection_reason = $2, updated_at = NOW()
       WHERE id = $3
       RETURNING *`,
      [req.user.id, reason, id]
    );
    const updated = updatedRows[0];

    await recordAudit({
      entityType: "vacation_request",
      entityId: id,
      action: "reject",
      actorId: req.user.id,
      description: `Pedido ${id} rejeitado por ${req.user.email}`,
    });

    const { rows: decorated } = await query(
      `SELECT vr.*, w.full_name AS worker_name, u.display_name AS approver_name,
              (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
       FROM vacation_requests vr
       LEFT JOIN workers w ON w.id = vr.worker_id
       LEFT JOIN users u ON u.id = vr.approver_id
       WHERE vr.id = $1`,
      [updated.id]
    );

    res.json(mapVacation(decorated[0]));
  })
);

router.get(
  "/export",
  asyncHandler(async (req, res) => {
    const { format = "excel" } = req.query;
    const { sql, values } = buildVacationQuery(req.query);
    const { rows } = await query(sql, values);
    res.json({ format, data: rows.map(mapVacation) });
  })
);

router.get(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { rows } = await query(
      `SELECT vr.*, w.full_name AS worker_name, u.display_name AS approver_name,
              (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
       FROM vacation_requests vr
       JOIN workers w ON w.id = vr.worker_id
       LEFT JOIN users u ON u.id = vr.approver_id
       WHERE vr.id = $1
       LIMIT 1`,
      [id]
    );
    const request = rows[0];
    if (!request) {
      return res.status(404).json({ error: "Pedido de férias não encontrado" });
    }
    return res.json(mapVacation(request));
  })
);

export default router;
