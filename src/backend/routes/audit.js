import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";

const router = express.Router();

const mapAudit = (row) => ({
  id: row.id,
  entityType: row.entity_type,
  entityId: row.entity_id,
  action: row.action,
  actorId: row.actor_id,
  description: row.description,
  createdAt: row.created_at,
});

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const { entityType } = req.query;
    const conditions = [];
    const values = [];
    let index = 1;

    if (entityType) {
      conditions.push(`entity_type = $${index}`);
      values.push(entityType);
      index += 1;
    }

    const whereClause = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";

    const { rows } = await query(
      `SELECT *
       FROM audit_logs
       ${whereClause}
       ORDER BY created_at DESC
       LIMIT 200`,
      values
    );

    res.json(rows.map(mapAudit));
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    const { entityType, entityId, action, actorId, description } = req.body;
    if (!entityType || !entityId || !action) {
      return res.status(400).json({ error: "Campos obrigatórios em falta" });
    }

    const { rows } = await query(
      `INSERT INTO audit_logs (entity_type, entity_id, action, actor_id, description)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [entityType, entityId, action, actorId || null, description || null]
    );

    res.status(201).json(mapAudit(rows[0]));
  })
);

export default router;
