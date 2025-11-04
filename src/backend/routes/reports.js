import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";

const router = express.Router();

const normalizeRole = (role) => (role ? role.toUpperCase() : "");

const formatDate = (value) => {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString().split("T")[0];
  }
  const asDate = new Date(value);
  return Number.isNaN(asDate.getTime()) ? String(value) : asDate.toISOString().split("T")[0];
};

router.get(
  "/dashboard",
  asyncHandler(async (req, res) => {
    const role = normalizeRole(req.user?.role);
    const requesterId = req.user?.id;
    const requesterWorkerId = req.user?.workerId;

    let supervisorWorkerId = requesterWorkerId;
    if (role === "SUPERVISOR" && !supervisorWorkerId) {
      const { rows } = await query(
        `SELECT worker_id FROM users WHERE id = $1 LIMIT 1`,
        [requesterId]
      );
      supervisorWorkerId = rows[0]?.worker_id || null;
    }

    const filters = {
      isSupervisor: role === "SUPERVISOR" && supervisorWorkerId,
      supervisorWorkerId,
    };

    const workerParams = filters.isSupervisor ? [filters.supervisorWorkerId] : [];
    const workerActiveCondition = filters.isSupervisor
      ? "WHERE w.status = 'active' AND w.supervisor_id = $1"
      : "WHERE w.status = 'active'";

    const pendingQueryText = filters.isSupervisor
      ? `SELECT COUNT(*)::int AS total
         FROM vacation_requests vr
         JOIN workers w ON w.id = vr.worker_id
         WHERE vr.status = 'pending' AND w.supervisor_id = $1`
      : `SELECT COUNT(*)::int AS total
         FROM vacation_requests
         WHERE status = 'pending'`;

    const approvedQueryText = filters.isSupervisor
      ? `SELECT COUNT(*)::int AS total
         FROM vacation_requests vr
         JOIN workers w ON w.id = vr.worker_id
         WHERE vr.status = 'approved' AND w.supervisor_id = $1`
      : `SELECT COUNT(*)::int AS total
         FROM vacation_requests
         WHERE status = 'approved'`;

    const [workersCount, pendingCount, approvedCount, avgBalance] = await Promise.all([
      query(`SELECT COUNT(*)::int AS total FROM workers w ${workerActiveCondition}`, workerParams),
      query(pendingQueryText, workerParams),
      query(approvedQueryText, workerParams),
      query(
        `SELECT COALESCE(AVG(vacation_balance), 0) AS average
         FROM workers w
         ${workerActiveCondition}`,
        workerParams
      ),
    ]);

    res.json({
      totalWorkers: workersCount.rows[0].total,
      pendingRequests: pendingCount.rows[0].total,
      approvedRequests: approvedCount.rows[0].total,
      meanBalance: Number(Number(avgBalance.rows[0].average).toFixed(1)),
    });
  })
);

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const role = normalizeRole(req.user?.role);
    const requesterId = req.user?.id;
    const requesterWorkerId = req.user?.workerId;

    let supervisorWorkerId = requesterWorkerId;
    if (role === "SUPERVISOR" && !supervisorWorkerId) {
      const { rows } = await query(
        `SELECT worker_id FROM users WHERE id = $1 LIMIT 1`,
        [requesterId]
      );
      supervisorWorkerId = rows[0]?.worker_id || null;
    }

    const workerFilter = role === "SUPERVISOR" && supervisorWorkerId ? "WHERE supervisor_id = $1" : "";
    const workerParams = role === "SUPERVISOR" && supervisorWorkerId ? [supervisorWorkerId] : [];

    const vacationFilter =
      role === "SUPERVISOR" && supervisorWorkerId ? "WHERE worker_id = $1" : "";
    const vacationParams =
      role === "SUPERVISOR" && supervisorWorkerId ? [supervisorWorkerId] : [];

    const [workers, vacations, sectors] = await Promise.all([
      query(
        `SELECT id, full_name AS "fullName", sector_id AS "sectorId", vacation_balance AS "vacationBalance", status
         FROM workers
         ${workerFilter}`,
        workerParams
      ),
      query(
        `SELECT id, worker_id AS "workerId", start_date AS "startDate", end_date AS "endDate", status
         FROM vacation_requests
         ${vacationFilter}`,
        vacationParams
      ),
      query(`SELECT id, name, unit, is_active AS "isActive" FROM sectors`),
    ]);

    res.json({
      workers: workers.rows,
      vacations: vacations.rows.map((row) => ({
        ...row,
        startDate: formatDate(row.startDate),
        endDate: formatDate(row.endDate),
      })),
      sectors: sectors.rows,
    });
  })
);

router.get(
  "/vacations/monthly",
  asyncHandler(async (req, res) => {
    const role = normalizeRole(req.user?.role);
    if (role !== "ADMIN" && role !== "RH") {
      return res
        .status(403)
        .json({ error: "Apenas RH ou Administradores podem gerar este relatório." });
    }

    const now = new Date();
    const year = Number(req.query.year) || now.getFullYear();
    const month = Number(req.query.month) || now.getMonth() + 1;
    const startDate = new Date(Date.UTC(year, month - 1, 1));
    const endDate = new Date(Date.UTC(year, month, 0));

    const { rows } = await query(
      `SELECT vr.*, w.full_name AS worker_name, u.display_name AS approver_name,
              (DATE_PART('day', vr.end_date::timestamp - vr.start_date::timestamp) + 1) AS total_days
       FROM vacation_requests vr
       JOIN workers w ON w.id = vr.worker_id
       LEFT JOIN users u ON u.id = vr.approver_id
       WHERE vr.start_date <= $2
         AND vr.end_date >= $1
       ORDER BY vr.start_date ASC`,
      [formatDate(startDate), formatDate(endDate)]
    );

    res.json({
      year,
      month,
      startDate: formatDate(startDate),
      endDate: formatDate(endDate),
      requests: rows,
    });
  })
);

export default router;
