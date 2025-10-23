import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const mapUser = (row) => ({
  id: row.id,
  workerId: row.worker_id,
  email: row.email,
  displayName: row.display_name,
  role: row.role,
  status: row.status,
  notes: row.notes,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const { role } = req.query;
    const conditions = [];
    const values = [];
    let idx = 1;

    if (role) {
      conditions.push(`role = $${idx}`);
      values.push(role);
      idx += 1;
    }

    const where = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";

    const { rows } = await query(
      `SELECT * FROM users ${where} ORDER BY display_name ASC, email ASC`,
      values
    );
    res.json(rows.map(mapUser));
  })
);

router.get(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { rows } = await query(
      `SELECT * FROM users WHERE id = $1 LIMIT 1`,
      [id]
    );
    const user = rows[0];
    if (!user) {
      return res.status(404).json({ error: "Utilizador não encontrado" });
    }
    return res.json(mapUser(user));
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    const { email, displayName, role, workerId, status = "active", notes } = req.body;
    if (!email || !role) {
      return res.status(400).json({ error: "Email e perfil são obrigatórios" });
    }

    const { rows } = await query(
      `INSERT INTO users (email, display_name, role, worker_id, status, notes)
       VALUES ($1, $2, $3, $4, $5, $6)
       RETURNING *`,
      [email, displayName || null, role, workerId || null, status, notes || null]
    );

    const user = mapUser(rows[0]);
    await recordAudit({
      entityType: "user",
      entityId: user.id,
      action: "create",
      description: `Utilizador ${user.email} criado`,
    });

    res.status(201).json(user);
  })
);

router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { email, displayName, role, workerId, status, notes } = req.body;

    const { rows } = await query(
      `UPDATE users
       SET email = COALESCE($1, email),
           display_name = COALESCE($2, display_name),
           role = COALESCE($3, role),
           worker_id = COALESCE($4, worker_id),
           status = COALESCE($5, status),
           notes = COALESCE($6, notes),
           updated_at = NOW()
       WHERE id = $7
       RETURNING *`,
      [email, displayName, role, workerId, status, notes, id]
    );

    const user = rows[0];
    if (!user) {
      return res.status(404).json({ error: "Utilizador não encontrado" });
    }

    await recordAudit({
      entityType: "user",
      entityId: user.id,
      action: "update",
      description: `Utilizador ${user.email} atualizado`,
    });

    res.json(mapUser(user));
  })
);

export default router;
