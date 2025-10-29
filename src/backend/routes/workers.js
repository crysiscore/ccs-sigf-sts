import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query, getClient } from "../config/database.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const mapWorker = (row) => ({
  id: row.id,
  fullName: row.full_name,
  sectorId: row.sector_id,
  sectorName: row.sector_name,
  healthUnitId: row.health_unit_id,
  healthUnitName: row.health_unit_name,
  position: row.position,
  vacationBalance: Number(row.vacation_balance),
  supervisorId: row.supervisor_id,
  status: row.status,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const fetchDefaultHealthUnitId = async () => {
  const { rows } = await query(
    `SELECT id FROM unidade_sanitaria WHERE is_active = TRUE ORDER BY id ASC LIMIT 1`
  );
  return rows[0]?.id || null;
};

const resolveHealthUnitId = async (rawValue) => {
  const parsed =
    rawValue === null || rawValue === undefined || rawValue === ""
      ? null
      : Number(rawValue);
  if (Number.isFinite(parsed) && parsed > 0) {
    return parsed;
  }
  return fetchDefaultHealthUnitId();
};

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const { sectorId, status, search, supervisorId, healthUnitId } = req.query;
    const requesterRole = (req.user?.role || "").toUpperCase();
    const requesterWorkerId = req.user?.workerId;
    const conditions = [];
    const values = [];
    let index = 1;

    if (requesterRole === "SUPERVISOR") {
      let supervisorWorkerId = requesterWorkerId;
      if (!supervisorWorkerId) {
        const { rows } = await query(
          `SELECT worker_id FROM users WHERE id = $1 LIMIT 1`,
          [req.user.id]
        );
        supervisorWorkerId = rows[0]?.worker_id || null;
      }
      if (!supervisorWorkerId) {
        return res
          .status(403)
          .json({ error: "Supervisor sem vínculo configurado. Contacte o administrador." });
      }
      // eslint-disable-next-line no-console
      console.log("Filtro supervisor", {
        userId: req.user.id,
        supervisorWorkerId,
      });
      conditions.push(`w.supervisor_id = $${index}`);
      values.push(supervisorWorkerId);
      index += 1;
    } else if (supervisorId) {
      conditions.push(`w.supervisor_id = $${index}`);
      values.push(supervisorId);
      index += 1;
    }

    if (sectorId) {
      conditions.push(`w.sector_id = $${index}`);
      values.push(sectorId);
      index += 1;
    }

    if (status) {
      conditions.push(`w.status = $${index}`);
      values.push(status);
      index += 1;
    }

    if (healthUnitId) {
      conditions.push(`w.health_unit_id = $${index}`);
      values.push(healthUnitId);
      index += 1;
    }

    if (search) {
      conditions.push(`(w.full_name ILIKE $${index} OR w.position ILIKE $${index})`);
      values.push(`%${search}%`);
      index += 1;
    }

    const whereClause = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";

    const { rows } = await query(
      `SELECT w.*, s.name AS sector_name, us.nome AS health_unit_name
       FROM workers w
       LEFT JOIN sectors s ON s.id = w.sector_id
       LEFT JOIN unidade_sanitaria us ON us.id = w.health_unit_id
       ${whereClause}
       ORDER BY w.full_name ASC`,
      values
    );
    // eslint-disable-next-line no-console
    console.log("Workers query", { conditions, values, total: rows.length });
    res.json(rows.map(mapWorker));
  })
);

router.get(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { rows } = await query(
      `SELECT w.*, s.name AS sector_name, us.nome AS health_unit_name
       FROM workers w
       LEFT JOIN sectors s ON s.id = w.sector_id
       LEFT JOIN unidade_sanitaria us ON us.id = w.health_unit_id
       WHERE w.id = $1
       LIMIT 1`,
      [id]
    );
    const worker = rows[0];
    if (!worker) {
      return res.status(404).json({ error: "Trabalhador não encontrado" });
    }
    return res.json(mapWorker(worker));
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    const {
      fullName,
      sectorId,
      healthUnitId,
      position,
      vacationBalance = 0,
      supervisorId,
      status = "active",
    } = req.body;

    if (!fullName) {
      return res.status(400).json({ error: "Nome completo é obrigatório" });
    }

    let resolvedSectorId = sectorId;
    if (!resolvedSectorId) {
      const { rows } = await query(
        `SELECT id FROM sectors WHERE name = 'Default' LIMIT 1`
      );
      resolvedSectorId = rows[0]?.id;
      if (!resolvedSectorId) {
        return res.status(400).json({
          error: "O sector padrão ('Default') não foi encontrado. Contacte o administrador do sistema.",
        });
      }
    }

    const rawHealthUnitId =
      healthUnitId ??
      req.body?.healthUnit?.id ??
      req.body?.healthUnitId ??
      req.body?.healthUnit?.value;
    const resolvedHealthUnitId = await resolveHealthUnitId(rawHealthUnitId);
    if (!resolvedHealthUnitId) {
      return res.status(400).json({
        error:
          "Nenhuma unidade sanitária disponível. Configure unidades sanitárias antes de registar trabalhadores.",
      });
    }

    let resolvedSupervisorId = supervisorId;
    if (!resolvedSupervisorId) {
      const { rows } = await query(
        `SELECT id FROM workers WHERE position = 'Gestora de Recursos Humanos' ORDER BY created_at ASC LIMIT 1`
      );
      resolvedSupervisorId = rows[0]?.id || null;
    }

    // eslint-disable-next-line no-console
    console.log("Criar trabalhador", {
      supervisorId: resolvedSupervisorId,
      body: req.body,
    });

    const { rows } = await query(
      `INSERT INTO workers (full_name, sector_id, health_unit_id, position, vacation_balance, supervisor_id, status)
       VALUES ($1, $2, $3, $4, $5, $6, $7)
       RETURNING *`,
      [
        fullName,
        resolvedSectorId,
        resolvedHealthUnitId,
        position || null,
        vacationBalance,
        resolvedSupervisorId,
        status,
      ]
    );

    const worker = mapWorker(rows[0]);
    await recordAudit({
      entityType: "worker",
      entityId: worker.id,
      action: "create",
      description: `Trabalhador ${worker.fullName} criado`,
    });
    res.status(201).json(worker);
  })
);

router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const {
      fullName,
      sectorId,
      healthUnitId,
      position,
      vacationBalance,
      supervisorId,
      status,
    } = req.body;

    const rawHealthUnitId =
      healthUnitId ??
      req.body?.healthUnit?.id ??
      req.body?.healthUnitId ??
      req.body?.healthUnit?.value;
    const resolvedHealthUnitId =
      rawHealthUnitId === undefined
        ? undefined
        : await resolveHealthUnitId(rawHealthUnitId);

    const { rows } = await query(
      `UPDATE workers
       SET full_name = COALESCE($1, full_name),
           sector_id = COALESCE($2, sector_id),
           health_unit_id = COALESCE($3, health_unit_id),
           position = COALESCE($4, position),
           vacation_balance = COALESCE($5, vacation_balance),
           supervisor_id = COALESCE($6, supervisor_id),
           status = COALESCE($7, status),
           updated_at = NOW()
       WHERE id = $8
       RETURNING *`,
      [
        fullName,
        sectorId,
        resolvedHealthUnitId,
        position,
        vacationBalance,
        supervisorId,
        status,
        id,
      ]
    );

    const worker = rows[0];
    if (!worker) {
      return res.status(404).json({ error: "Trabalhador não encontrado" });
    }

    await recordAudit({
      entityType: "worker",
      entityId: worker.id,
      action: "update",
      description: `Trabalhador ${worker.full_name} atualizado`,
    });

    res.json(mapWorker(worker));
  })
);

router.post(
  "/import",
  asyncHandler(async (req, res) => {
    const payload = Array.isArray(req.body) ? req.body : req.body.workers;
    if (!Array.isArray(payload) || !payload.length) {
      return res.status(400).json({ error: "Lista de trabalhadores inválida" });
    }

    const client = await getClient();
    try {
      await client.query("BEGIN");
      const created = [];
      // eslint-disable-next-line no-restricted-syntax
      for (const row of payload) {
        const {
          fullName,
          sectorId,
          healthUnitId,
          position,
          vacationBalance = 0,
          supervisorId,
          status = "active",
        } = row;
        const resolvedHealthUnitId = await resolveHealthUnitId(
          healthUnitId ??
            row?.healthUnit?.id ??
            row?.healthUnitId ??
            row?.healthUnit?.value
        );
        if (!resolvedHealthUnitId) {
          throw new Error(
            "Falha ao resolver unidade sanitária durante importação. Verifique os dados fornecidos."
          );
        }
        const result = await client.query(
          `INSERT INTO workers (full_name, sector_id, health_unit_id, position, vacation_balance, supervisor_id, status)
           VALUES ($1, $2, $3, $4, $5, $6, $7)
           RETURNING *`,
          [
            fullName,
            sectorId,
            resolvedHealthUnitId,
            position || null,
            vacationBalance,
            supervisorId || null,
            status,
          ]
        );
        created.push(mapWorker(result.rows[0]));
      }
      await client.query("COMMIT");
      res.status(201).json({ count: created.length, workers: created });
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally {
      client.release();
    }
  })
);

export default router;
