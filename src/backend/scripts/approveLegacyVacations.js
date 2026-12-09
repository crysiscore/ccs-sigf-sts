import { createHash } from "node:crypto";
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { lockVacationWrites } from "../services/vacationWriteLock.js";

const pendingSql = `
  WITH totals AS (
    SELECT worker_id, sum(business_days) AS total_days FROM vacation_requests
    WHERE status = 'pending' GROUP BY worker_id
  )
  SELECT p.id, p.worker_id, w.full_name, w.status AS worker_status,
         p.start_date::text, p.end_date::text, p.business_days, w.vacation_balance,
         t.total_days AS total_pending_days, p.approver_id, p.approved_at,
         p.updated_at, w.updated_at AS worker_updated_at,
         EXISTS (
           SELECT 1 FROM vacation_requests v
           WHERE v.id <> p.id AND v.worker_id = p.worker_id
             AND v.status IN ('pending', 'approved')
             AND v.start_date <= p.end_date AND v.end_date >= p.start_date
         ) AS overlap
  FROM vacation_requests p
  JOIN workers w ON w.id = p.worker_id
  JOIN totals t ON t.worker_id = p.worker_id
  WHERE p.status = 'pending'
  ORDER BY p.id`;

const reasonsFor = (row) => [
  row.worker_status !== "active" && "Colaborador inactivo",
  Number(row.total_pending_days) > Number(row.vacation_balance) && "Saldo insuficiente para o total pendente",
  row.overlap && "Sobreposição com outro pedido",
  Number(row.business_days) <= 0 && "Pedido sem dias úteis válidos",
  (row.approved_at || row.approver_id) && "Pedido com dados de aprovação prévios",
].filter(Boolean);

export async function processPendingVacations(pool, { apply = false, expectedDigest } = {}) {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    await lockVacationWrites(client);
    if (apply) {
      await client.query(`SELECT w.id FROM workers w
        WHERE EXISTS (SELECT 1 FROM vacation_requests v WHERE v.worker_id = w.id AND v.status = 'pending')
        ORDER BY w.id FOR UPDATE`);
      await client.query("SELECT id FROM vacation_requests WHERE status = 'pending' ORDER BY id FOR UPDATE");
    }
    const { rows } = await client.query(pendingSql);
    const report = rows.map(row => ({ ...row, reasons: reasonsFor(row) }));
    const eligible = report.filter(row => row.reasons.length === 0);
    const exceptions = report.filter(row => row.reasons.length > 0);
    const debit = eligible.reduce((sum, row) => sum + Number(row.business_days), 0);
    const digest = createHash("sha256").update(JSON.stringify(report)).digest("hex");

    if (apply) {
      if (digest !== expectedDigest) throw Error("O estado dos pendentes mudou. Gere uma nova pré-verificação.");
      const { rows: [result] } = await client.query(`
        WITH converted AS (
          UPDATE vacation_requests
          SET status = 'approved', approver_id = NULL, approved_at = NOW(), updated_at = NOW()
          WHERE status = 'pending' AND id = ANY($1::uuid[])
          RETURNING id, worker_id, business_days
        ), worker_debits AS (
          SELECT worker_id, sum(business_days) AS days FROM converted GROUP BY worker_id
        ), balances AS (
          UPDATE workers w SET vacation_balance = w.vacation_balance - d.days
          FROM worker_debits d WHERE w.id = d.worker_id
          RETURNING w.id
        ), histories AS (
          INSERT INTO vacation_request_history (vacation_request_id, action, details, performed_by)
          SELECT id, 'approved', format('Aprovação automática de pedido pendente. Dias úteis descontados: %s.', business_days), NULL
          FROM converted RETURNING id
        ), audits AS (
          INSERT INTO audit_logs (entity_type, entity_id, action, actor_id, description)
          SELECT 'vacation_request', id, 'approve', NULL,
                 format('Conversão automática de pedido pendente. Dias úteis descontados: %s.', business_days)
          FROM converted RETURNING id
        )
        SELECT (SELECT count(*) FROM converted)::int AS approved,
               (SELECT count(*) FROM balances)::int AS workers,
               (SELECT count(*) FROM histories)::int AS histories,
               (SELECT count(*) FROM audits)::int AS audits,
               (SELECT coalesce(sum(business_days), 0) FROM converted)::int AS debited
      `, [eligible.map(row => row.id)]);
      const { rows: [remaining] } = await client.query(
        "SELECT count(*)::int AS pending FROM vacation_requests WHERE status = 'pending'"
      );
      if (result.approved !== eligible.length || result.debited !== debit
          || result.workers !== new Set(eligible.map(row => row.worker_id)).size
          || result.histories !== result.approved || result.audits !== result.approved
          || remaining.pending !== exceptions.length) {
        throw Error("A reconciliação da conversão falhou. Nenhuma alteração foi aplicada.");
      }
    }
    await client.query(apply ? "COMMIT" : "ROLLBACK");
    return { digest, pending: rows.length, eligible: eligible.length,
      exceptions: exceptions.length, debit, applied: apply, report };
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

async function main() {
  const [mode, expectedDigest] = process.argv.slice(2);
  if (mode !== "--report" && mode !== "--snapshot" && mode !== "--apply") {
    throw Error("Use --report, --snapshot ou --apply <SHA-256 da pré-verificação>.");
  }
  const { default: pool } = await import("../config/database.js");
  try {
    const { report, ...summary } = await processPendingVacations(pool, { apply: mode === "--apply", expectedDigest });
    if (mode === "--snapshot") {
      console.log(JSON.stringify({ ...summary, report }));
    } else if (mode === "--report") {
      const exceptions = report.filter(row => row.reasons.length > 0).map(row => ({
        id: row.id, worker: row.full_name, workerStatus: row.worker_status,
        startDate: row.start_date, endDate: row.end_date, days: row.business_days,
        balance: row.vacation_balance, pendingDays: row.total_pending_days, reasons: row.reasons.join("; "),
      }));
      console.log(JSON.stringify({ ...summary, entries: exceptions }));
    } else {
      console.log(JSON.stringify(summary));
    }
  } finally {
    await pool.end();
  }
}

if (process.argv[1] && pathToFileURL(resolve(process.argv[1])).href === import.meta.url) {
  main().catch(error => {
    console.error(error.message);
    process.exitCode = 1;
  });
}
