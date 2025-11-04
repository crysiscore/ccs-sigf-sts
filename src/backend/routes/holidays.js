import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";

const router = express.Router();

const formatDateOnly = (value) => {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString().split("T")[0];
  }
  return String(value).split("T")[0];
};

const mapHoliday = (row) => ({
  id: row.id,
  date: formatDateOnly(row.holiday_date),
  description: row.description,
  isActive: row.is_active,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const isAdminOrRh = (role) => {
  const normalized = (role || "").toUpperCase();
  return normalized === "ADMIN" || normalized === "RH";
};

const UNIQUE_VIOLATION = "23505";

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const { includeInactive } = req.query;
    const condition = includeInactive === "true" ? "" : "WHERE is_active = TRUE";
    const { rows } = await query(
      `SELECT * FROM holidays ${condition} ORDER BY holiday_date ASC`
    );
    res.json(rows.map(mapHoliday));
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    if (!isAdminOrRh(req.user?.role)) {
      return res.status(403).json({ error: "Apenas RH ou Administradores podem gerir feriados." });
    }
    const { date, description, isActive = true } = req.body;
    if (!date) {
      return res.status(400).json({ error: "A data do feriado é obrigatória." });
    }
    try {
      const { rows } = await query(
        `INSERT INTO holidays (holiday_date, description, is_active)
         VALUES ($1, $2, $3)
         RETURNING *`,
        [date, description || null, Boolean(isActive)]
      );
      res.status(201).json(mapHoliday(rows[0]));
    } catch (error) {
      if (error.code === UNIQUE_VIOLATION) {
        return res.status(409).json({ error: "Já existe um feriado registado para esta data." });
      }
      throw error;
    }
  })
);

router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    if (!isAdminOrRh(req.user?.role)) {
      return res.status(403).json({ error: "Apenas RH ou Administradores podem gerir feriados." });
    }
    const { id } = req.params;
    const { date, description, isActive } = req.body;
    if (!date && description === undefined && isActive === undefined) {
      return res.status(400).json({ error: "Forneça pelo menos um campo para atualização." });
    }
    try {
      const { rows } = await query(
        `UPDATE holidays
         SET holiday_date = COALESCE($1, holiday_date),
             description = COALESCE($2, description),
             is_active = COALESCE($3, is_active),
             updated_at = NOW()
         WHERE id = $4
         RETURNING *`,
        [date || null, description ?? null, isActive, id]
      );
      const holiday = rows[0];
      if (!holiday) {
        return res.status(404).json({ error: "Feriado não encontrado." });
      }
      res.json(mapHoliday(holiday));
    } catch (error) {
      if (error.code === UNIQUE_VIOLATION) {
        return res.status(409).json({ error: "Já existe um feriado registado para esta data." });
      }
      throw error;
    }
  })
);

router.delete(
  "/:id",
  asyncHandler(async (req, res) => {
    if (!isAdminOrRh(req.user?.role)) {
      return res.status(403).json({ error: "Apenas RH ou Administradores podem gerir feriados." });
    }
    const { id } = req.params;
    const { rows } = await query(
      `UPDATE holidays
       SET is_active = FALSE, updated_at = NOW()
       WHERE id = $1
       RETURNING *`,
      [id]
    );
    const holiday = rows[0];
    if (!holiday) {
      return res.status(404).json({ error: "Feriado não encontrado." });
    }
    res.json(mapHoliday(holiday));
  })
);

export default router;
