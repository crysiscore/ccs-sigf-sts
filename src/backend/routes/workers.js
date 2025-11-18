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
  supervisorName: row.supervisor_name,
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
      `SELECT w.*, s.name AS sector_name, us.nome AS health_unit_name, sup.full_name AS supervisor_name
       FROM workers w
       LEFT JOIN sectors s ON s.id = w.sector_id
       LEFT JOIN unidade_sanitaria us ON us.id = w.health_unit_id
       LEFT JOIN workers sup ON sup.id = w.supervisor_id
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
      `SELECT w.*, s.name AS sector_name, us.nome AS health_unit_name, sup.full_name AS supervisor_name
       FROM workers w
       LEFT JOIN sectors s ON s.id = w.sector_id
       LEFT JOIN unidade_sanitaria us ON us.id = w.health_unit_id
       LEFT JOIN workers sup ON sup.id = w.supervisor_id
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
          "Nenhuma unidade sanitária disponível. Configure unidades sanitárias antes de registar colaboradores.",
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

router.post(
  "/import",
  asyncHandler(async (req, res) => {
    const rawRows = req.body?.rows;
    console.log("[IMPORT] Payload recebido", Array.isArray(rawRows) ? rawRows.length : 0);
    if (!Array.isArray(rawRows) || !rawRows.length) {
      return res.status(400).json({ error: "Nenhum registo fornecido para importação." });
    }

    const requiredLabels = {
      name: "Nome",
      unit: "Unidade",
      sector: "Sector",
      supervisor: "Supervisor",
      balance: "Saldo",
    };

    const missingFields = new Set();
    const normalizedRows = rawRows.map((row) => ({
      name: typeof row.name === "string" ? row.name.trim() : String(row.name ?? "").trim(),
      unit: typeof row.unit === "string" ? row.unit.trim() : String(row.unit ?? "").trim(),
      sector:
        typeof row.sector === "string" ? row.sector.trim() : String(row.sector ?? "").trim(),
      supervisor:
        typeof row.supervisor === "string"
          ? row.supervisor.trim()
          : String(row.supervisor ?? "").trim(),
      position:
        typeof row.position === "string"
          ? row.position.trim()
          : String(row.position ?? "").trim(),
      balance: row.balance,
    }));

    normalizedRows.forEach((row, index) => {
      console.log("[IMPORT] Linha normalizada", index, row);
      Object.entries(requiredLabels).forEach(([key, label]) => {
        const value = row[key];
        if (key === "balance") {
          if (value === "" || value === null || value === undefined || Number.isNaN(Number(value))) {
            missingFields.add(label);
          }
        } else if (!value) {
          missingFields.add(label);
        }
      });
    });

    if (missingFields.size) {
      console.warn("[IMPORT] Campos obrigatórios em falta", Array.from(missingFields));
      return res.status(400).json({
        error: `Erro na importação: Campos ${Array.from(missingFields).join(", ")} obrigatórios em branco`,
      });
    }

    const unitNames = Array.from(
      new Set(
        normalizedRows
          .map((row) => row.unit.toLowerCase())
          .filter((value) => value && value.trim().length > 0)
      )
    );
    const sectorNames = Array.from(
      new Set(
        normalizedRows
          .map((row) => row.sector.toLowerCase())
          .filter((value) => value && value.trim().length > 0)
      )
    );
    const supervisorNames = Array.from(
      new Set(
      normalizedRows
        .map((row) => row.supervisor.toLowerCase())
        .filter((value) => value && value.trim().length > 0)
      )
    );

    const [{ rows: unitRows }, { rows: sectorRows }, { rows: supervisorRows }] = await Promise.all([
      query(
        `SELECT id, LOWER(TRIM(nome)) AS name
         FROM unidade_sanitaria
         WHERE LOWER(TRIM(nome)) = ANY($1)`,
        [unitNames]
      ),
      query(
        `SELECT id, LOWER(TRIM(name)) AS name
         FROM sectors
         WHERE LOWER(TRIM(name)) = ANY($1)`,
        [sectorNames]
      ),
      query(
        `SELECT id, LOWER(TRIM(full_name)) AS name
         FROM workers
         WHERE LOWER(TRIM(full_name)) = ANY($1)`,
        [supervisorNames]
      ),
    ]);

    const unitMap = new Map(unitRows.map((row) => [row.name, row.id]));
    const sectorMap = new Map(sectorRows.map((row) => [row.name, row.id]));
    const supervisorMap = new Map(supervisorRows.map((row) => [row.name, row.id]));

    const missingValues = new Set();
    const missingDetails = [];
    const missingUnits = unitNames.filter((name) => !unitMap.has(name));
    if (missingUnits.length) {
      missingValues.add("Unidade");
      missingDetails.push(`Unidade [${missingUnits.join(", ")}]`);
    }
    const missingSectors = sectorNames.filter((name) => !sectorMap.has(name));
    if (missingSectors.length) {
      missingValues.add("Sector");
      missingDetails.push(`Sector [${missingSectors.join(", ")}]`);
    }
    const missingSupervisors = supervisorNames.filter((name) => !supervisorMap.has(name));
    if (missingSupervisors.length) {
      missingValues.add("Supervisor");
      missingDetails.push(`Supervisor [${missingSupervisors.join(", ")}]`);
    }

    if (missingValues.size) {
      console.warn("[IMPORT] Valores inexistentes", {
        unidades: missingUnits,
        sectores: missingSectors,
        supervisores: missingSupervisors,
      });
      return res.status(400).json({
        error: `Erro na importação: Valores não existem na base de dados (${missingDetails.join("; ")})`,
        details: missingDetails,
      });
    }

    const client = await getClient();
    try {
      await client.query("BEGIN");
      // eslint-disable-next-line no-restricted-syntax
      for (const row of normalizedRows) {
        console.log("[IMPORT] Inserindo", row);
        await client.query(
          `INSERT INTO workers (full_name, sector_id, health_unit_id, supervisor_id, position, vacation_balance, status)
           VALUES ($1, $2, $3, $4, $5, $6, 'active')`,
          [
            row.name,
            sectorMap.get(row.sector.toLowerCase()),
            unitMap.get(row.unit.toLowerCase()),
            supervisorMap.get(row.supervisor.toLowerCase()),
            row.position || null,
            Number(row.balance),
          ]
        );
      }
      await client.query("COMMIT");
    } catch (error) {
      await client.query("ROLLBACK");
      console.error("[IMPORT] Erro durante importação", error);
      throw error;
    } finally {
      client.release();
    }

    res.status(201).json({
      message: `Importação concluída com sucesso, importados ${normalizedRows.length} colaboradores.`,
      imported: normalizedRows.length,
    });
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
      return res.status(400).json({ error: "Lista de colaboradores inválida" });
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
