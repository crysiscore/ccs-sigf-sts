import { query } from "../config/database.js";

export const recordAudit = async ({
  entityType,
  entityId,
  action,
  actorId,
  description,
  client,
}) => {
  const runQuery = client ? client.query.bind(client) : query;
  await runQuery(
    `INSERT INTO audit_logs (entity_type, entity_id, action, actor_id, description)
     VALUES ($1, $2, $3, $4, $5)`,
    [entityType, entityId, action, actorId || null, description || null]
  );
};

export default recordAudit;
