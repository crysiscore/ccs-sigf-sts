import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";

const router = express.Router();

const toIso = (value) => {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString();
  }
  return String(value);
};

const mapNotification = (row) => ({
  id: row.id,
  type: row.type,
  message: row.message,
  relatedEntityId: row.related_entity_id,
  createdAt: toIso(row.created_at),
  read: row.read,
});

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const { unreadOnly } = req.query;
    const { rows } = await query(
      `SELECT * FROM notifications
       ${unreadOnly === "true" ? "WHERE read = FALSE" : ""}
       ORDER BY created_at DESC`
    );
    res.json(rows.map(mapNotification));
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    const { type, message, relatedEntityId } = req.body;
    if (!type || !message) {
      return res.status(400).json({ error: "Tipo e mensagem são obrigatórios" });
    }

    const { rows } = await query(
      `INSERT INTO notifications (type, message, related_entity_id)
       VALUES ($1, $2, $3)
       RETURNING *`,
      [type, message, relatedEntityId || null]
    );

    res.status(201).json(mapNotification(rows[0]));
  })
);

router.patch(
  "/:id",
  asyncHandler(async (req, res) => {
    const { id } = req.params;
    const { read = true } = req.body;

    const { rows } = await query(
      `UPDATE notifications
       SET read = $1,
           updated_at = NOW()
       WHERE id = $2
       RETURNING *`,
      [read, id]
    );

    const notification = rows[0];
    if (!notification) {
      return res.status(404).json({ error: "Notificação não encontrada" });
    }

    res.json(mapNotification(notification));
  })
);

export default router;
