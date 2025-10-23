import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const mapSector = (row) => ({
  id: row.id,
  name: row.name,
  unit: row.unit,
  isActive: row.is_active,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const { rows } = await query(
      `SELECT * FROM sectors ORDER BY name ASC`
    );
    res.json(rows.map(mapSector));
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    const { name, unit, isActive = true } = req.body;
    if (!name) {
      return res.status(400).json({ error: "Nome do sector é obrigatório" });
    }

    const { rows } = await query(
      `INSERT INTO sectors (name, unit, is_active)
       VALUES ($1, $2, $3)
       RETURNING *`,
      [name, unit || null, isActive]
    );

    const sector = mapSector(rows[0]);
    await recordAudit({
      entityType: "sector",
      entityId: sector.id,
      action: "create",
      description: `Sector ${sector.name} criado`,
    });
    res.status(201).json(sector);
  })
);

router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { name, unit, isActive } = req.body;

    const { rows } = await query(
      `UPDATE sectors
       SET name = COALESCE($1, name),
           unit = COALESCE($2, unit),
           is_active = COALESCE($3, is_active),
           updated_at = NOW()
       WHERE id = $4
       RETURNING *`,
      [name, unit, isActive, id]
    );

    const sector = rows[0];
    if (!sector) {
      return res.status(404).json({ error: "Sector não encontrado" });
    }

    await recordAudit({
      entityType: "sector",
      entityId: sector.id,
      action: "update",
      description: `Sector ${sector.name} atualizado`,
    });

    res.json(mapSector(sector));
  })
);

export default router;
