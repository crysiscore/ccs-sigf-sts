import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query, getClient } from "../config/database.js";
import { lockVacationWrites } from "../services/vacationWriteLock.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const canRegisterVacation = (user) => ["ADMIN", "RH"].includes(user?.role?.toUpperCase());

const runQuery = (client, text, params = []) =>
  client ? client.query(text, params) : query(text, params);

const parseDateOnly = (input) => {
  if (input instanceof Date) {
    // PostgreSQL DATE values from pg are represented as local midnight.
    const date = new Date(0);
    date.setUTCFullYear(input.getFullYear(), input.getMonth(), input.getDate());
    return Number.isFinite(date.getTime()) ? date : null;
  }

  const datePart = typeof input === "string" && input.split("T")[0];
  const match = datePart && /^(\+?\d{4,6})-(\d{2})-(\d{2})$/.exec(datePart);
  if (!match) return null;

  const [, year, month, day] = match.map(Number);
  const date = new Date(0);
  date.setUTCFullYear(year, month - 1, day);

  return year > 0 && date.getUTCFullYear() === year
    && date.getUTCMonth() === month - 1 && date.getUTCDate() === day ? date : null;
};

const isDateInPastYear = (date) => date.getUTCFullYear() < new Date().getUTCFullYear();

const toDateKey = (value) => {
  const parsed = parseDateOnly(value);
  if (!parsed) return null;
  return parsed.toISOString().split("T")[0].replace(/^\+0*/, "");
};

const fetchActiveHolidays = async (startDate, endDate, client) => {
  if (!startDate || !endDate) {
    return { set: new Set(), list: [] };
  }
  const { rows } = await runQuery(
    client,
    `SELECT holiday_date FROM holidays
     WHERE is_active = TRUE
       AND holiday_date BETWEEN $1 AND $2`,
    [toDateKey(startDate), toDateKey(endDate)]
  );
  const dates = rows.map((row) => toDateKey(row.holiday_date)).filter(Boolean);
  return { set: new Set(dates), list: dates };
};

const calculateBusinessDayInfo = async (startDate, endDate, client) => {
  const start = parseDateOnly(startDate);
  const end = parseDateOnly(endDate);
  if (!start || !end || start > end) {
    return { businessDays: null, totalDays: null };
  }

  const { set: holidaySet } = await fetchActiveHolidays(startDate, endDate, client);
  const totalDays = Math.floor((end.getTime() - start.getTime()) / (1000 * 60 * 60 * 24)) + 1;
  const wholeWeeks = Math.floor(totalDays / 7);
  let weekendDays = wholeWeeks * 2;

  for (let offset = 0; offset < totalDays % 7; offset += 1) {
    const dayOfWeek = (start.getUTCDay() + offset) % 7;
    if (dayOfWeek === 0 || dayOfWeek === 6) weekendDays += 1;
  }

  const holidayDays = holidaySet.size;
  const businessDays = Math.max(totalDays - weekendDays - holidayDays, 0);
  return { businessDays, totalDays, holidayDays, weekendDays };
};

const logHistory = async ({ vacationRequestId, action, details, userId, client }) => {
  await runQuery(
    client,
    `INSERT INTO vacation_request_history (vacation_request_id, action, details, performed_by)
     VALUES ($1, $2, $3, $4)`,
    [vacationRequestId, action, details || null, userId || null]
  );
};

const createNotification = async ({ userId, type, message, relatedEntityId, client }) => {
  if (!userId || !type || !message) return null;
  const runner = client ? client.query.bind(client) : query;
  const existing = await runner(
    `SELECT id
       FROM notifications
       WHERE user_id = $1
         AND type = $2
         AND related_entity_id IS NOT DISTINCT FROM $3
       LIMIT 1`,
    [userId, type, relatedEntityId || null]
  );
  if (existing.rows.length) {
    const notificationId = existing.rows[0].id;
    const { rows } = await runner(
      `UPDATE notifications
         SET message = $1,
             updated_at = NOW()
       WHERE id = $2
       RETURNING *`,
      [message, notificationId]
    );
    return rows[0] || null;
  }
  const { rows } = await runner(
    `INSERT INTO notifications (user_id, type, message, related_entity_id)
     VALUES ($1, $2, $3, $4)
     RETURNING *`,
    [userId, type, message, relatedEntityId || null]
  );
  return rows[0] || null;
};

const resolveSupervisorWorkerId = async (userId) => {
  const { rows } = await query(
    `SELECT worker_id
       FROM users
       WHERE id = $1
       LIMIT 1`,
    [userId]
  );
  return rows[0]?.worker_id || null;
};

const fetchSupervisorUserIdsForWorker = async (workerId) => {
  const { rows } = await query(
    `SELECT u.id
       FROM workers w
       JOIN workers sup ON sup.id = w.supervisor_id
       JOIN users u ON u.worker_id = sup.id
      WHERE w.id = $1
        AND u.status = 'active'`,
    [workerId]
  );
  return rows.map((row) => row.id);
};

const fetchAdminRhUserIds = async () => {
  const { rows } = await query(
    `SELECT id
       FROM users
      WHERE UPPER(role) IN ('ADMIN', 'RH')
        AND status = 'active'`
  );
  return rows.map((row) => row.id);
};

const notifyStatusChange = async ({ requestId, workerId, workerName, startDate, endDate, status }) => {
  const supervisorUserIds = await fetchSupervisorUserIdsForWorker(workerId);
  const adminUsers = await fetchAdminRhUserIds();
  const typeMap = {
    approved: "vacation-approved",
    rejected: "vacation-rejected",
    cancelled: "vacation-cancelled",
  };
  const statusLabels = {
    approved: "aprovado",
    rejected: "rejeitado",
    cancelled: "cancelado",
  };
  const statusType = typeMap[status] || `vacation-${status}`;
  const statusLabel = statusLabels[status] || status;
  const message = `Pedido de férias ${workerName} (${toDateKey(startDate)} a ${toDateKey(endDate)}) foi ${statusLabel}.`;
  await Promise.all(
    [...supervisorUserIds, ...adminUsers].map((userId) =>
      createNotification({
        userId,
        type: statusType,
        message,
        relatedEntityId: requestId,
      })
    )
  );
};

const formatDateTime = (value) => {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString();
  }
  const asDate = new Date(value);
  return Number.isNaN(asDate.getTime()) ? String(value) : asDate.toISOString();
};

const mapVacation = (row) => ({
  id: row.id,
  workerId: row.worker_id,
  workerName: row.worker_name,
  startDate: toDateKey(row.start_date),
  endDate: toDateKey(row.end_date),
  status: row.status,
  approverId: row.approver_id,
  approverName: row.approver_name,
  notes: row.notes,
  rejectionReason: row.rejection_reason,
  cancelReason: row.cancel_reason,
  totalDays: row.total_days != null ? Number(row.total_days) : null,
  businessDays: row.business_days != null ? Number(row.business_days) : null,
  holidayDays: row.holiday_days != null ? Number(row.holiday_days) : null,
  weekendDays: row.weekend_days != null ? Number(row.weekend_days) : null,
  requestedBy: row.requested_by,
  approvedAt: formatDateTime(row.approved_at),
  rejectedAt: formatDateTime(row.rejected_at),
  cancelledAt: formatDateTime(row.cancelled_at),
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const calculateRequestedDays = (start, end) => {
  const startDate = parseDateOnly(start);
  const endDate = parseDateOnly(end);
  if (!startDate || !endDate) {
    return null;
  }
  const diff = endDate.getTime() - startDate.getTime();
  return Math.floor(diff / (1000 * 60 * 60 * 24)) + 1;
};

const checkOverlap = async ({ workerId, startDate, endDate, ignoreRequestId, client }) => {
  const params = [workerId, toDateKey(startDate), toDateKey(endDate)];
  let condition = "";
  if (ignoreRequestId) {
    condition = "AND vr.id <> $4";
    params.push(ignoreRequestId);
  }
  const { rows } = await runQuery(client,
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
  if (filters.healthUnitId) {
    conditions.push(`w.health_unit_id = $${index}`);
    values.push(filters.healthUnitId);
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
  if (filters.year) {
    const year = Number(filters.year);
    if (Number.isFinite(year)) {
      conditions.push(`DATE_PART('year', vr.start_date) = $${index}`);
      values.push(year);
      index += 1;
    }
  }
  if (filters.month) {
    const month = Number(filters.month);
    if (Number.isFinite(month) && month >= 1 && month <= 12) {
      conditions.push(`DATE_PART('month', vr.start_date) = $${index}`);
      values.push(month);
      index += 1;
    }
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

    const requesterRole = (req.user?.role || "").toUpperCase();
    if (requesterRole === "SUPERVISOR") {
      let supervisorWorkerId = req.user?.workerId || null;
      if (!supervisorWorkerId && req.user?.id) {
        supervisorWorkerId = await resolveSupervisorWorkerId(req.user.id);
      }
      if (!supervisorWorkerId) {
        return res
          .status(403)
          .json({ error: "Supervisor sem vínculo configurado. Contacte o administrador." });
      }
      filters.supervisorId = supervisorWorkerId;
    } else if (req.query.supervisorId) {
      filters.supervisorId = req.query.supervisorId;
    }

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
      start: toDateKey(row.start_date),
      end: toDateKey(row.end_date),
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

router.get(
  "/business-days",
  asyncHandler(async (req, res) => {
    const { startDate, endDate } = req.query;
    if (!startDate || !endDate) {
      return res.status(400).json({ error: "Parâmetros startDate e endDate são obrigatórios." });
    }
    const info = await calculateBusinessDayInfo(startDate, endDate);
    if (info.businessDays === null) {
      return res.status(400).json({ error: "Datas inválidas." });
    }
    res.json(info);
  })
);

router.get(
  "/:id/history",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { rows } = await query(
      `SELECT h.*, u.display_name AS performer_name
       FROM vacation_request_history h
       LEFT JOIN users u ON u.id = h.performed_by
       WHERE h.vacation_request_id = $1
       ORDER BY h.created_at ASC`,
      [id]
    );
    res.json(
      rows.map((row) => ({
        id: row.id,
        action: row.action,
        details: row.details,
        performedBy: row.performed_by,
        performedByName: row.performer_name,
        createdAt: row.created_at,
      }))
    );
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    if (!canRegisterVacation(req.user)) {
      return res.status(403).json({ error: "Apenas Recursos Humanos e Administradores podem registar férias." });
    }

    const { workerId, startDate, endDate, notes } = req.body;
    if (!workerId || !startDate || !endDate) {
      return res.status(400).json({ error: "Trabalhador, data de início e fim são obrigatórios" });
    }

    const parsedStartDate = parseDateOnly(startDate);
    const parsedEndDate = parseDateOnly(endDate);
    if (!parsedStartDate || !parsedEndDate) {
      return res.status(400).json({ error: "Datas inválidas para o pedido de férias." });
    }
    if (parsedStartDate > parsedEndDate) {
      return res.status(400).json({ error: "Data de início não pode ser posterior à data de fim" });
    }
    if (isDateInPastYear(parsedStartDate)) {
      return res.status(400).json({ error: "A data de início não pode pertencer a um ano anterior ao ano corrente." });
    }

    const client = await getClient();
    try {
      await client.query("BEGIN");
      await lockVacationWrites(client);
      const { rows: [worker] } = await client.query(
        "SELECT id, full_name, vacation_balance FROM workers WHERE id = $1 FOR UPDATE",
        [workerId]
      );
      if (!worker) {
        await client.query("ROLLBACK");
        return res.status(404).json({ error: "Trabalhador não encontrado para o pedido de férias." });
      }

      const { businessDays, totalDays, holidayDays, weekendDays } =
        await calculateBusinessDayInfo(startDate, endDate, client);
      if (!businessDays) {
        await client.query("ROLLBACK");
        return res.status(400).json({ error: "O período não contém dias úteis para férias." });
      }
      if (businessDays > Number(worker.vacation_balance)) {
        await client.query("ROLLBACK");
        return res.status(400).json({
          error: "Saldo de férias insuficiente.",
          details: `Saldo disponível: ${worker.vacation_balance} dias. Pedido: ${businessDays} dias úteis.`,
        });
      }
      if (await checkOverlap({ workerId, startDate, endDate, client })) {
        await client.query("ROLLBACK");
        return res.status(400).json({ error: "Já existe um pedido pendente ou aprovado que intersecta este período." });
      }

      const actorId = req.user.id;
      const { rows: [request] } = await client.query(
        `INSERT INTO vacation_requests (
           worker_id, start_date, end_date, notes, business_days, holiday_days, weekend_days,
           requested_by, status, approver_id, approved_at
         ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, 'approved', $8, NOW())
         RETURNING *`,
        [workerId, toDateKey(startDate), toDateKey(endDate), notes || null,
          businessDays, holidayDays, weekendDays, actorId]
      );
      await client.query(
        "UPDATE workers SET vacation_balance = vacation_balance - $1 WHERE id = $2",
        [businessDays, workerId]
      );
      const description = `Pedido registado e aprovado automaticamente. Desconto de ${businessDays} dia(s) útil/eis.`;
      await recordAudit({ entityType: "vacation_request", entityId: request.id, action: "approve",
        actorId, description, client });
      await logHistory({ vacationRequestId: request.id, action: "approved",
        details: description, userId: actorId, client });
      await client.query("COMMIT");

      return res.status(201).json(mapVacation({
        ...request, worker_name: worker.full_name, approver_name: req.user.displayName, total_days: totalDays,
      }));
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally {
      client.release();
    }
  })
);

router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    if (!canRegisterVacation(req.user)) {
      return res.status(403).json({ error: "Apenas Recursos Humanos e Administradores podem editar pedidos." });
    }
    const {
      workerId,
      startDate,
      endDate,
      notes,
    } = req.body;
    const hasNotesUpdate = Object.prototype.hasOwnProperty.call(req.body || {}, "notes");

    const client = await getClient();
    let request;
    let existing;
    let businessDays;
    let holidayDays;
    let weekendDays;
    let totalDays;
    let updatedWorkerBalance = null;
    let isDateChanged;

    try {
      await client.query("BEGIN");
      await lockVacationWrites(client);

      const { rows: existingRows } = await client.query(
        `SELECT id, worker_id, start_date, end_date, status, business_days, holiday_days, weekend_days
         FROM vacation_requests
         WHERE id = $1
         LIMIT 1`,
        [id]
      );

      existing = existingRows[0];
      if (!existing) {
        await client.query("ROLLBACK");
        return res.status(404).json({ error: "Pedido de férias não encontrado" });
      }

      if (req.body.status !== undefined && req.body.status !== existing.status) {
        await client.query("ROLLBACK");
        return res.status(400).json({ error: "O estado não pode ser alterado pela edição do pedido." });
      }

      if (existing.status === "cancelled") {
        await client.query("ROLLBACK");
        return res.status(400).json({ error: "Pedido cancelado não pode ser editado." });
      }

      const effectiveStartDate = startDate === undefined ? existing.start_date : startDate;
      const effectiveEndDate = endDate === undefined ? existing.end_date : endDate;
      const parsedStartDate = parseDateOnly(effectiveStartDate);
      const parsedEndDate = parseDateOnly(effectiveEndDate);
      if (!parsedStartDate || !parsedEndDate) {
        await client.query("ROLLBACK");
        return res.status(400).json({ error: "Datas inválidas para o pedido de férias." });
      }
      if (parsedStartDate > parsedEndDate) {
        await client.query("ROLLBACK");
        return res.status(400).json({ error: "Data de início não pode ser posterior à data de fim" });
      }

      const isStartDateChanged = toDateKey(effectiveStartDate) !== toDateKey(existing.start_date);
      isDateChanged = isStartDateChanged || toDateKey(effectiveEndDate) !== toDateKey(existing.end_date);
      if (isStartDateChanged && isDateInPastYear(parsedStartDate)) {
        await client.query("ROLLBACK");
        return res.status(400).json({ error: "A data de início não pode pertencer a um ano anterior ao ano corrente." });
      }

      const existingWorkerId = String(existing.worker_id);
      const requestedWorkerId = workerId ? String(workerId) : null;
      const isWorkerChanged = Boolean(requestedWorkerId && requestedWorkerId !== existingWorkerId);

      if (existing.status === "approved") {
        if (isWorkerChanged) {
          await client.query("ROLLBACK");
          return res.status(400).json({
            error: "Pedidos aprovados não permitem alteração de trabalhador.",
          });
        }
      }

      if (existing.status === "rejected") {
        if (isDateChanged) {
          await client.query("ROLLBACK");
          return res.status(400).json({
            error: "Pedidos rejeitados não podem ter as datas alteradas.",
          });
        }
        if (isWorkerChanged) {
          await client.query("ROLLBACK");
          return res.status(400).json({
            error: "Pedidos rejeitados não podem ter o trabalhador alterado.",
          });
        }
      }

      const effectiveWorkerId = existing.status === "pending" && workerId ? workerId : existing.worker_id;
      businessDays = Number(existing.business_days) || 0;
      holidayDays = Number(existing.holiday_days) || 0;
      weekendDays = Number(existing.weekend_days) || 0;
      totalDays = calculateRequestedDays(effectiveStartDate, effectiveEndDate);

      if (isDateChanged) {
        const info = await calculateBusinessDayInfo(effectiveStartDate, effectiveEndDate, client);
        if (info.businessDays === null) {
          await client.query("ROLLBACK");
          return res.status(400).json({ error: "Datas inválidas para o pedido de férias." });
        }
        if (info.businessDays <= 0) {
          await client.query("ROLLBACK");
          return res
            .status(400)
            .json({ error: "Os dias selecionados não resultam em dias úteis para férias." });
        }
        businessDays = info.businessDays;
        holidayDays = info.holidayDays;
        weekendDays = info.weekendDays;
        totalDays = info.totalDays;

        const hasOverlap = await checkOverlap({
          workerId: effectiveWorkerId,
          startDate: effectiveStartDate,
          endDate: effectiveEndDate,
          ignoreRequestId: id,
          client,
        });
        if (hasOverlap) {
          await client.query("ROLLBACK");
          return res.status(400).json({
            error: "Já existe um pedido pendente ou aprovado que intersecta este período.",
          });
        }
      }

      let worker = null;
      const needsWorkerValidation =
        (existing.status === "pending" && (isDateChanged || Boolean(workerId))) ||
        (existing.status === "approved" && isDateChanged);
      if (needsWorkerValidation) {
        const { rows: workerRows } = await client.query(
          `SELECT id, vacation_balance
           FROM workers
           WHERE id = $1
           FOR UPDATE`,
          [effectiveWorkerId]
        );
        worker = workerRows[0];
        if (!worker) {
          await client.query("ROLLBACK");
          return res.status(404).json({ error: "Trabalhador não encontrado para o pedido de férias." });
        }
      }

      if (existing.status === "pending" && needsWorkerValidation) {
        if (businessDays > Number(worker.vacation_balance)) {
          await client.query("ROLLBACK");
          return res.status(400).json({
            error: "Saldo de férias insuficiente.",
            details: `Saldo disponível: ${worker.vacation_balance} dias. Pedido: ${businessDays} dias úteis.`,
          });
        }
      }

      if (existing.status === "approved" && isDateChanged) {
        const previousBusinessDays = Number(existing.business_days) || 0;
        const availableBalance = Number(worker.vacation_balance) + previousBusinessDays;
        if (businessDays > availableBalance) {
          await client.query("ROLLBACK");
          return res.status(400).json({
            error: "Saldo de férias insuficiente.",
            details: `Saldo disponível para remarcação: ${availableBalance} dias. Pedido: ${businessDays} dias úteis.`,
          });
        }
        updatedWorkerBalance = availableBalance - businessDays;
        await client.query(
          `UPDATE workers
           SET vacation_balance = $1,
               updated_at = NOW()
           WHERE id = $2`,
          [updatedWorkerBalance, effectiveWorkerId]
        );
      }

      const updates = ["updated_at = NOW()"];
      const values = [];
      if (existing.status === "pending" && workerId) {
        values.push(effectiveWorkerId);
        updates.push(`worker_id = $${values.length}`);
      }
      if (isDateChanged) {
        values.push(toDateKey(effectiveStartDate));
        updates.push(`start_date = $${values.length}`);
        values.push(toDateKey(effectiveEndDate));
        updates.push(`end_date = $${values.length}`);
        values.push(businessDays);
        updates.push(`business_days = $${values.length}`);
        values.push(holidayDays);
        updates.push(`holiday_days = $${values.length}`);
        values.push(weekendDays);
        updates.push(`weekend_days = $${values.length}`);
      }
      if (hasNotesUpdate) {
        values.push(notes || null);
        updates.push(`notes = $${values.length}`);
      }

      values.push(id);
      const { rows: updatedRows } = await client.query(
        `UPDATE vacation_requests
         SET ${updates.join(", ")}
         WHERE id = $${values.length}
         RETURNING *`,
        values
      );

      request = updatedRows[0];
      await client.query("COMMIT");
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally {
      client.release();
    }

    if (!request) {
      return res.status(404).json({ error: "Pedido de férias não encontrado" });
    }

    await recordAudit({
      entityType: "vacation_request",
      entityId: request.id,
      action: "update",
      description: `Pedido ${request.id} atualizado para estado ${request.status}`,
    });

    const previousBusinessDays = Number(existing.business_days) || 0;
    const balanceDetails =
      existing.status === "approved" && isDateChanged && updatedWorkerBalance !== null
        ? ` Dias úteis ajustados de ${previousBusinessDays} para ${businessDays}; saldo recalculado para ${updatedWorkerBalance} dia(s).`
        : "";

    await logHistory({
      vacationRequestId: request.id,
      action: "updated",
      details: `Pedido atualizado. Período atual: ${toDateKey(request.start_date)} a ${toDateKey(request.end_date)} (${businessDays} dia(s) útil/eis, ${holidayDays} feriado(s), ${weekendDays} fim de semana em ${totalDays} dia(s) no total).${balanceDetails}`,
      userId: req.user?.id,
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

    const allowed = ["ADMIN", "RH"];
    if (!allowed.includes(role)) {
      return res.status(403).json({ error: "Perfil sem permissão para anular pedidos" });
    }

    const client = await getClient();
    let request;
    let businessDays;
    let shouldRestoreBalance;
    try {
      await client.query("BEGIN");
      await lockVacationWrites(client);
      const { rows: [existing] } = await client.query(
        `SELECT vr.*, w.full_name AS worker_name
         FROM vacation_requests vr JOIN workers w ON w.id = vr.worker_id
         WHERE vr.id = $1`,
        [id]
      );
      request = existing;
      if (!request || request.status === "cancelled") {
        await client.query("ROLLBACK");
        if (!request) return res.status(404).json({ error: "Pedido de férias não encontrado" });
        return res.status(400).json({ error: "Pedido já se encontra anulado" });
      }
      businessDays = Number(request.business_days) || calculateRequestedDays(request.start_date, request.end_date);
      shouldRestoreBalance = request.status === "approved";

      await client.query(
        `UPDATE vacation_requests
         SET status = 'cancelled', cancel_reason = $1, cancelled_at = NOW(), updated_at = NOW()
         WHERE id = $2`,
        [req.body?.cancelReason || null, id]
      );

      if (shouldRestoreBalance) {
        await client.query(
          `UPDATE workers
           SET vacation_balance = vacation_balance + $1,
               updated_at = NOW()
           WHERE id = $2`,
          [businessDays, request.worker_id]
        );
      }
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
      action: "cancel",
      actorId: user.id,
      description: `Pedido ${id} cancelado por ${user.email}`,
    });

    await logHistory({
      vacationRequestId: id,
      action: "cancelled",
      details: shouldRestoreBalance
        ? `Pedido cancelado. Saldo reposto em ${businessDays} dia(s) útil/eis.`
        : "Pedido cancelado sem ajuste de saldo (pedido ainda não estava aprovado).",
      userId: user.id,
    });

    if (request.requested_by) {
      await createNotification({
        userId: request.requested_by,
        type: "vacation-cancelled",
        message: `O pedido de férias (${toDateKey(request.start_date)} a ${toDateKey(request.end_date)}) foi cancelado.`,
        relatedEntityId: id,
      });
    }

    await notifyStatusChange({
      requestId: id,
      workerId: request.worker_id,
      workerName: request.worker_name || `Trabalhador #${request.worker_id}`,
      startDate: request.start_date,
      endDate: request.end_date,
      status: "cancelled",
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

router.post([ "/:id/approve", "/:id/reject" ], (req, res) => {
  res.status(410).json({ error: "Os novos pedidos de férias são aprovados ao guardar." });
});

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
