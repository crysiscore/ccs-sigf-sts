import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";

const router = express.Router();

const formatDate = (value) => {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString().split("T")[0];
  }
  return String(value);
};

const mapSettings = (row) => ({
  highBalanceThreshold: row.high_balance_threshold,
  leaveYearStart: formatDate(row.leave_year_start),
  notifyPending: row.notify_pending,
  notifyUpcoming: row.notify_upcoming,
  updatedAt: row.updated_at,
});

const ensureSettingsRow = async () => {
  await query(
    `INSERT INTO settings (id)
     VALUES (1)
     ON CONFLICT (id) DO NOTHING`
  );
};

router.get(
  "/",
  asyncHandler(async (req, res) => {
    await ensureSettingsRow();
    const { rows } = await query(`SELECT * FROM settings WHERE id = 1 LIMIT 1`);
    res.json(mapSettings(rows[0]));
  })
);

router.put(
  "/",
  asyncHandler(async (req, res) => {
    await ensureSettingsRow();
    const { highBalanceThreshold, leaveYearStart, notifyPending, notifyUpcoming } = req.body;

    const { rows } = await query(
      `UPDATE settings
       SET high_balance_threshold = COALESCE($1, high_balance_threshold),
           leave_year_start = COALESCE($2, leave_year_start),
           notify_pending = COALESCE($3, notify_pending),
           notify_upcoming = COALESCE($4, notify_upcoming),
           updated_at = NOW()
       WHERE id = 1
       RETURNING *`,
      [
        highBalanceThreshold,
        leaveYearStart || null,
        typeof notifyPending === "boolean" ? notifyPending : null,
        typeof notifyUpcoming === "boolean" ? notifyUpcoming : null,
      ]
    );

    res.json(mapSettings(rows[0]));
  })
);

export default router;
