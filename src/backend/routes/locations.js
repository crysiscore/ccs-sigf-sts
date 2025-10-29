import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const mapProvince = (row) => ({
  id: row.id,
  name: row.nome,
  isActive: row.is_active,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const mapDistrict = (row) => ({
  id: row.id,
  name: row.nome,
  isActive: row.is_active,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const mapHealthUnit = (row) => ({
  id: row.id,
  name: row.nome,
  provinceId: row.provincia_id,
  provinceName: row.provincia_nome,
  districtId: row.distrito_id,
  districtName: row.distrito_nome,
  isActive: row.is_active,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const ensureAdminOrRh = (role) => {
  const normalized = (role || "").toUpperCase();
  return normalized === "ADMIN" || normalized === "RH";
};

const assertAdminOrRh = (req, res) => {
  if (!req.user) {
    res.status(401).json({ error: "Não autenticado" });
    return false;
  }
  if (!ensureAdminOrRh(req.user.role)) {
    res
      .status(403)
      .json({ error: "Perfil sem permissão para gerir unidades sanitárias." });
    return false;
  }
  return true;
};

const assertAuthenticated = (req, res) => {
  if (!req.user) {
    res.status(401).json({ error: "Não autenticado" });
    return false;
  }
  return true;
};

const UNIQUE_VIOLATION = "23505";

const fetchProvinceByName = async (name) => {
  const { rows } = await query(
    `SELECT * FROM provincia WHERE LOWER(nome) = LOWER($1) LIMIT 1`,
    [name.trim()]
  );
  return rows[0] || null;
};

const fetchDistrictByName = async (name) => {
  const { rows } = await query(
    `SELECT * FROM distrito WHERE LOWER(nome) = LOWER($1) LIMIT 1`,
    [name.trim()]
  );
  return rows[0] || null;
};

const tryRecordAudit = async (payload) => {
  if (!payload?.entityId || typeof payload.entityId !== "string" || !payload.entityId.includes("-")) {
    return;
  }
  try {
    await recordAudit(payload);
  } catch (error) {
    console.warn("Falha ao registar auditoria de localização", {
      error: error.message,
      payload,
    });
  }
};

router.get(
  "/provinces",
  asyncHandler(async (req, res) => {
    if (!assertAuthenticated(req, res)) return;
    const { rows } = await query(
      `SELECT * FROM provincia ORDER BY nome ASC`
    );
    res.json(rows.map(mapProvince));
  })
);

router.post(
  "/provinces",
  asyncHandler(async (req, res) => {
    if (!assertAdminOrRh(req, res)) return;
    const { name, isActive = true } = req.body;
    if (!name?.trim()) {
      return res.status(400).json({ error: "Nome da província é obrigatório." });
    }
    const trimmed = name.trim();
    try {
      const { rows } = await query(
        `INSERT INTO provincia (nome, is_active)
         VALUES ($1, $2)
         RETURNING *`,
        [trimmed, Boolean(isActive)]
      );
      const province = mapProvince(rows[0]);
      await tryRecordAudit({
        entityType: "provincia",
        entityId: province.id,
        action: "create",
        actorId: req.user?.id || null,
        description: `Província ${province.name} criada.`,
      });
      res.status(201).json(province);
    } catch (error) {
      if (error.code === UNIQUE_VIOLATION) {
        const existing = await fetchProvinceByName(trimmed);
        if (existing) {
          return res.status(200).json({
            duplicate: true,
            province: mapProvince(existing),
            message: "Província já existente reutilizada.",
          });
        }
      }
      throw error;
    }
  })
);

router.put(
  "/provinces/:id",
  asyncHandler(async (req, res) => {
    if (!assertAdminOrRh(req, res)) return;
    const { id } = req.params;
    const { name, isActive } = req.body;
    if (!name?.trim() && isActive === undefined) {
      return res.status(400).json({
        error: "Informe o novo nome ou o estado da província para atualizar.",
      });
    }
    const { rows } = await query(
      `UPDATE provincia
       SET nome = COALESCE($1, nome),
           is_active = COALESCE($2, is_active),
           updated_at = NOW()
       WHERE id = $3
       RETURNING *`,
      [name?.trim() || null, isActive, id]
    );
    const province = rows[0];
    if (!province) {
      return res.status(404).json({ error: "Província não encontrada." });
    }
    await tryRecordAudit({
      entityType: "provincia",
      entityId: province.id,
      action: "update",
      actorId: req.user?.id || null,
      description: `Província ${province.nome} atualizada.`,
    });
    res.json(mapProvince(province));
  })
);

router.get(
  "/districts",
  asyncHandler(async (req, res) => {
    if (!assertAuthenticated(req, res)) return;
    const { provinceId } = req.query;
    const conditions = [];
    const values = [];
    if (provinceId) {
      conditions.push("EXISTS (SELECT 1 FROM unidade_sanitaria us WHERE us.distrito_id = distrito.id AND us.provincia_id = $1)");
      values.push(provinceId);
    }
    const whereClause = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";
    const { rows } = await query(
      `SELECT * FROM distrito ${whereClause} ORDER BY nome ASC`,
      values
    );
    res.json(rows.map(mapDistrict));
  })
);

router.post(
  "/districts",
  asyncHandler(async (req, res) => {
    if (!assertAdminOrRh(req, res)) return;
    const { name, isActive = true } = req.body;
    if (!name?.trim()) {
      return res.status(400).json({ error: "Nome do distrito é obrigatório." });
    }
    const trimmed = name.trim();
    try {
      const { rows } = await query(
        `INSERT INTO distrito (nome, is_active)
         VALUES ($1, $2)
         RETURNING *`,
        [trimmed, Boolean(isActive)]
      );
      const district = mapDistrict(rows[0]);
      await tryRecordAudit({
        entityType: "distrito",
        entityId: district.id,
        action: "create",
        actorId: req.user?.id || null,
        description: `Distrito ${district.name} criado.`,
      });
      res.status(201).json(district);
    } catch (error) {
      if (error.code === UNIQUE_VIOLATION) {
        const existing = await fetchDistrictByName(trimmed);
        if (existing) {
          return res.status(200).json({
            duplicate: true,
            district: mapDistrict(existing),
            message: "Distrito já existente reutilizado.",
          });
        }
      }
      throw error;
    }
  })
);

router.put(
  "/districts/:id",
  asyncHandler(async (req, res) => {
    if (!assertAdminOrRh(req, res)) return;
    const { id } = req.params;
    const { name, isActive } = req.body;
    if (!name?.trim() && isActive === undefined) {
      return res.status(400).json({
        error: "Informe o novo nome ou o estado do distrito para atualizar.",
      });
    }
    const { rows } = await query(
      `UPDATE distrito
       SET nome = COALESCE($1, nome),
           is_active = COALESCE($2, is_active),
           updated_at = NOW()
       WHERE id = $3
       RETURNING *`,
      [name?.trim() || null, isActive, id]
    );
    const district = rows[0];
    if (!district) {
      return res.status(404).json({ error: "Distrito não encontrado." });
    }
    await tryRecordAudit({
      entityType: "distrito",
      entityId: district.id,
      action: "update",
      actorId: req.user?.id || null,
      description: `Distrito ${district.nome} atualizado.`,
    });
    res.json(mapDistrict(district));
  })
);

router.get(
  "/health-units",
  asyncHandler(async (req, res) => {
    if (!assertAuthenticated(req, res)) return;
    const isAdmin = ensureAdminOrRh(req.user.role);
    const { provinceId, districtId, includeInactive } = req.query;
    const conditions = [];
    const values = [];
    let index = 1;
    if (provinceId) {
      conditions.push(`us.provincia_id = $${index}`);
      values.push(provinceId);
      index += 1;
    }
    if (districtId) {
      conditions.push(`us.distrito_id = $${index}`);
      values.push(districtId);
      index += 1;
    }
    if (!includeInactive || !isAdmin) {
      conditions.push("us.is_active = TRUE");
    }
    const whereClause = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";
    const { rows } = await query(
      `SELECT us.*, p.nome AS provincia_nome, d.nome AS distrito_nome
       FROM unidade_sanitaria us
       LEFT JOIN provincia p ON p.id = us.provincia_id
       LEFT JOIN distrito d ON d.id = us.distrito_id
       ${whereClause}
       ORDER BY us.nome ASC`,
      values
    );
    res.json(rows.map(mapHealthUnit));
  })
);

router.post(
  "/health-units",
  asyncHandler(async (req, res) => {
    if (!assertAdminOrRh(req, res)) return;
    const { name, provinceId, districtId, isActive = true } = req.body;
    if (!name?.trim()) {
      return res.status(400).json({ error: "Nome da unidade sanitária é obrigatório." });
    }
    if (!provinceId) {
      return res.status(400).json({ error: "Selecione a província da unidade sanitária." });
    }
    if (!districtId) {
      return res.status(400).json({ error: "Selecione o distrito da unidade sanitária." });
    }
    const { rows } = await query(
      `INSERT INTO unidade_sanitaria (nome, provincia_id, distrito_id, is_active)
       VALUES ($1, $2, $3, $4)
       RETURNING *`,
      [name.trim(), provinceId, districtId, Boolean(isActive)]
    );
    const record = rows[0];
    const decorated = mapHealthUnit({
      ...record,
      provincia_nome: (
        await query("SELECT nome FROM provincia WHERE id = $1", [record.provincia_id])
      ).rows[0]?.nome,
      distrito_nome: (
        await query("SELECT nome FROM distrito WHERE id = $1", [record.distrito_id])
      ).rows[0]?.nome,
    });
      await tryRecordAudit({
        entityType: "unidade_sanitaria",
        entityId: decorated.id,
        action: "create",
        actorId: req.user?.id || null,
        description: `Unidade sanitária ${decorated.name} criada.`,
      });
    res.status(201).json(decorated);
  })
);

router.put(
  "/health-units/:id",
  asyncHandler(async (req, res) => {
    if (!assertAdminOrRh(req, res)) return;
    const { id } = req.params;
    const { name, provinceId, districtId, isActive } = req.body;
    if (
      !name?.trim() &&
      provinceId === undefined &&
      districtId === undefined &&
      isActive === undefined
    ) {
      return res.status(400).json({
        error: "Informe campos válidos para atualizar a unidade sanitária.",
      });
    }
    const { rows } = await query(
      `UPDATE unidade_sanitaria
       SET nome = COALESCE($1, nome),
           provincia_id = COALESCE($2, provincia_id),
           distrito_id = COALESCE($3, distrito_id),
           is_active = COALESCE($4, is_active),
           updated_at = NOW()
       WHERE id = $5
       RETURNING *`,
      [name?.trim() || null, provinceId, districtId, isActive, id]
    );
    const record = rows[0];
    if (!record) {
      return res.status(404).json({ error: "Unidade sanitária não encontrada." });
    }
    const decorated = mapHealthUnit({
      ...record,
      provincia_nome: (
        await query("SELECT nome FROM provincia WHERE id = $1", [record.provincia_id])
      ).rows[0]?.nome,
      distrito_nome: (
        await query("SELECT nome FROM distrito WHERE id = $1", [record.distrito_id])
      ).rows[0]?.nome,
    });
    await tryRecordAudit({
      entityType: "unidade_sanitaria",
      entityId: decorated.id,
      action: "update",
      actorId: req.user?.id || null,
      description: `Unidade sanitária ${decorated.name} atualizada.`,
    });
    res.json(decorated);
  })
);

export default router;
