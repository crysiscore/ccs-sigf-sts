import express from "express";
import asyncHandler from "../middleware/asyncHandler.js";
import { query } from "../config/database.js";

const router = express.Router();

const createNotificationIfAbsent = async ({ userId, type, message, relatedEntityId }) => {
  if (!userId || !type || !message) return null;
  const existing = await query(
    `SELECT id
       FROM notifications
      WHERE user_id = $1
        AND type = $2
        AND related_entity_id IS NOT DISTINCT FROM $3
      LIMIT 1`,
    [userId, type, relatedEntityId || null]
  );
  if (existing.rows.length) {
    return existing.rows[0];
  }
  const { rows } = await query(
    `INSERT INTO notifications (user_id, type, message, related_entity_id)
     VALUES ($1, $2, $3, $4)
     RETURNING id`,
    [userId, type, message, relatedEntityId || null]
  );
  return rows[0] || null;
};

const resolveUserWorkerId = async (userId) => {
  const { rows } = await query(
    `SELECT worker_id
       FROM users
      WHERE id = $1
      LIMIT 1`,
    [userId]
  );
  return rows[0]?.worker_id || null;
};

const fetchUpcomingRequestsForUser = async ({ user, workerId }) => {
  const role = (user?.role || "").toUpperCase();
  const conditions = [
    "vr.status = 'approved'",
    "vr.start_date::date >= CURRENT_DATE",
    "vr.start_date::date <= CURRENT_DATE + INTERVAL '7 days'",
  ];
  const values = [];
  let index = 1;

  if (role === "SUPERVISOR") {
    const supervisorWorkerId = workerId || (await resolveUserWorkerId(user.id));
    if (!supervisorWorkerId) {
      return [];
    }
    conditions.push(`w.supervisor_id = $${index}`);
    values.push(supervisorWorkerId);
    index += 1;
  } else if (role === "ADMIN" || role === "RH") {
    // sem filtros adicionais
  } else {
    const ownedWorkerId = workerId || (await resolveUserWorkerId(user.id));
    if (!ownedWorkerId) {
      return [];
    }
    conditions.push(`w.id = $${index}`);
    values.push(ownedWorkerId);
    index += 1;
  }

  const whereClause = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";
  const { rows } = await query(
    `SELECT vr.id, vr.start_date, vr.end_date, vr.worker_id, w.full_name
       FROM vacation_requests vr
       JOIN workers w ON w.id = vr.worker_id
      ${whereClause}`,
    values
  );
  return rows;
};

const ensureUpcomingNotificationsForUser = async (user) => {
  if (!user?.id) return;
  const workerId = user.workerId || null;
  const upcoming = await fetchUpcomingRequestsForUser({ user, workerId });
  await Promise.all(
    upcoming.map((request) =>
      createNotificationIfAbsent({
        userId: user.id,
        type: "vacation-upcoming",
        message: (() => {
          const now = new Date();
          const start = new Date(request.start_date);
          const diffMs = start.setHours(0,0,0,0) - now.setHours(0,0,0,0);
          const days = Math.max(0, Math.ceil(diffMs / (1000 * 60 * 60 * 24)));
          const workerName = request.full_name || `Trabalhador #${request.worker_id}`;
          return days === 0
            ? `Férias de ${workerName} começam hoje.`
            : `Férias de ${workerName} começam em ${days} dia(s).`;
        })(),
        relatedEntityId: request.id,
      })
    )
  );
};

const formatDate = (value) => {
  if (!value) return null;
  const parsed = value instanceof Date ? value : new Date(value);
  if (Number.isNaN(parsed.getTime())) {
    return String(value);
  }
  return parsed.toISOString().split('T')[0];
};

const toIso = (value) => {
  if (!value) return null;
  if (value instanceof Date) {
    return value.toISOString();
  }
  return String(value);
};

const mapNotification = (row) => ({
  id: row.id,
  userId: row.user_id,
  type: row.type,
  message: row.message,
  relatedEntityId: row.related_entity_id,
  createdAt: toIso(row.created_at),
  read: row.read,
});

router.get(
  "/",
  asyncHandler(async (req, res) => {
    const user = req.user;
    if (!user?.id) {
      return res.status(401).json({ error: "Não autenticado" });
    }

    await ensureUpcomingNotificationsForUser(user);

    const unreadOnly = req.query.unreadOnly === "true";
    const page = Math.max(Number(req.query.page) || 1, 1);
    const pageSize = Math.min(Math.max(Number(req.query.pageSize) || 10, 1), 100);
    const offset = (page - 1) * pageSize;

    const whereParts = ["user_id = $1"];
    const values = [user.id];
    if (unreadOnly) {
      whereParts.push("read = FALSE");
    }
    const whereClause = whereParts.length ? `WHERE ${whereParts.join(" AND ")}` : "";

    const totalResult = await query(
      `SELECT COUNT(*) AS total
         FROM notifications
        ${whereClause}`,
      values
    );
    const total = Number(totalResult.rows[0]?.total || 0);

    const limitIndex = values.length + 1;
    const offsetIndex = values.length + 2;
    const { rows } = await query(
      `SELECT *
         FROM notifications
        ${whereClause}
        ORDER BY created_at DESC
        LIMIT $${limitIndex}
        OFFSET $${offsetIndex}`,
      [...values, pageSize, offset]
    );

    const unreadCountResult = await query(
      `SELECT COUNT(*) AS unread
         FROM notifications
        WHERE user_id = $1
          AND read = FALSE`,
      [user.id]
    );
    const unreadCount = Number(unreadCountResult.rows[0]?.unread || 0);

    res.json({
      data: rows.map(mapNotification),
      meta: {
        page,
        pageSize,
        total,
        unreadCount,
        hasMore: offset + rows.length < total,
      },
    });
  })
);

router.post(
  "/",
  asyncHandler(async (req, res) => {
    const userId = req.body.userId || req.user?.id;
    const { type, message, relatedEntityId } = req.body;
    if (!userId || !type || !message) {
      return res.status(400).json({ error: "Utilizador, tipo e mensagem são obrigatórios" });
    }

    const { rows } = await query(
      `INSERT INTO notifications (user_id, type, message, related_entity_id)
       VALUES ($1, $2, $3, $4)
       RETURNING *`,
      [userId, type, message, relatedEntityId || null]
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

router.post(
  "/mark-all",
  asyncHandler(async (req, res) => {
    if (!req.user?.id) {
      return res.status(401).json({ error: "Não autenticado" });
    }
    await query(
      `UPDATE notifications
          SET read = TRUE, updated_at = NOW()
        WHERE user_id = $1
          AND read = FALSE`,
      [req.user.id]
    );
    res.json({ success: true });
  })
);

router.delete(
  "/purge-old",
  asyncHandler(async (req, res) => {
    if (!req.user?.id) {
      return res.status(401).json({ error: "Não autenticado" });
    }
    const days = Math.max(Number(req.query.days) || 30, 1);
    const { rowCount } = await query(
      `DELETE FROM notifications
        WHERE user_id = $1
          AND created_at < NOW() - ($2::int || ' days')::interval`,
      [req.user.id, days]
    );
    res.json({ success: true, removed: rowCount });
  })
);

export default router;
