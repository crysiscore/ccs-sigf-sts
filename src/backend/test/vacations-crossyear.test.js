import assert from "node:assert/strict";
import { once } from "node:events";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import express from "express";
import env from "../config/env.js";
import { processPendingVacations } from "../scripts/approveLegacyVacations.js";

const port = Number(process.env.SGF_VACATION_TEST_DB_PORT);
const workerId = "33333333-3333-3333-3333-333333333333";
const userId = "66666666-6666-6666-6666-666666666666";

test("vacation requests across years with disposable PostgreSQL", async (t) => {
  assert.ok(Number.isInteger(port) && port > 1024 && port <= 65535,
    "Set SGF_VACATION_TEST_DB_PORT to a disposable local PostgreSQL container");
  Object.assign(env.db, {
    host: "127.0.0.1", port, user: "sgf_qa", password: "sgf_qa_disposable",
    database: "sgf_crossyear_qa", ssl: false,
  });

  const { default: pool } = await import("../config/database.js");
  t.after(() => pool.end());
  const { default: router } = await import("../routes/vacations.js");
  const { errorHandler } = await import("../middleware/errorHandler.js");
  const schema = await readFile(new URL("../database/schema.sql", import.meta.url), "utf8");
  await pool.query(schema);

  const app = express();
  app.use(express.json());
  app.use((req, res, next) => {
    req.user = { id: userId, role: req.get("x-test-role") || "RH" };
    next();
  });
  app.use("/api/vacations", router);
  app.use(errorHandler);
  const server = app.listen(0, "127.0.0.1");
  await once(server, "listening");
  t.after(() => new Promise(resolve => server.close(resolve)));

  const request = async (path, method, body, status, errorPattern, role = "RH") => {
    const response = await fetch(`http://127.0.0.1:${server.address().port}/api/vacations${path}`, {
      method,
      headers: { "content-type": "application/json", "x-test-role": role },
      body: body && JSON.stringify(body),
    });
    const result = await response.json();
    assert.equal(response.status, status, JSON.stringify(result));
    if (errorPattern) assert.match(result.error, errorPattern);
    return result;
  };

  const december = new Date("2026-12-08T12:00:00Z");
  t.mock.timers.enable({ apis: ["Date"], now: december });
  const interval = { workerId, startDate: "2026-12-12", endDate: "2027-01-24" };
  const preview = () => request(`/business-days?${new URLSearchParams({
    startDate: interval.startDate, endDate: interval.endDate,
  })}`, "GET", undefined, 200);
  const balance = async () => Number((await pool.query(
    "SELECT vacation_balance FROM workers WHERE id = $1", [workerId]
  )).rows[0].vacation_balance);

  await pool.query("DELETE FROM holidays WHERE holiday_date BETWEEN '2026-01-01' AND '2030-01-01'");
  await pool.query("DELETE FROM vacation_requests");
  await pool.query("UPDATE workers SET vacation_balance = 18 WHERE id = $1", [workerId]);
  assert.deepEqual(await preview(), { businessDays: 30, totalDays: 44, holidayDays: 0, weekendDays: 14 });
  await pool.query("INSERT INTO holidays (holiday_date) VALUES ('2027-01-01')");
  assert.deepEqual(await preview(), { businessDays: 29, totalDays: 44, holidayDays: 1, weekendDays: 14 });

  await request("/", "POST", interval, 400, /Saldo/);
  await request("/", "POST", { ...interval, startDate: "2025-12-31" }, 400, /ano anterior/);
  await request("/", "POST", { ...interval, endDate: "2027-02-30" }, 400, /inválidas/);
  await request("/", "POST", { ...interval, endDate: "2026-12-11" }, 400, /posterior/);

  await pool.query("UPDATE workers SET vacation_balance = 900 WHERE id = $1", [workerId]);
  await request("/", "POST", interval, 403, /Recursos Humanos/, "SUPERVISOR");
  const created = await request("/", "POST", interval, 201);
  assert.equal(created.status, "approved");
  assert.ok(created.approvedAt);
  assert.equal(created.requestedBy, userId);
  const { rows: [audit] } = await pool.query(
    "SELECT actor_id, description FROM audit_logs WHERE entity_id = $1 AND action = 'approve'",
    [created.id]
  );
  assert.equal(audit.actor_id, userId);
  assert.match(audit.description, /automaticamente/);
  assert.equal((await pool.query(
    "SELECT count(*)::int AS n FROM notifications WHERE related_entity_id = $1 AND type = 'vacation-pending'",
    [created.id]
  )).rows[0].n, 0);
  assert.equal(created.endDate, interval.endDate);
  assert.equal(created.businessDays, 29);
  assert.equal(await balance(), 871);
  await request("/", "POST", { ...interval, startDate: "2026-12-31" }, 400, /intersecta/);

  const sameYear = await request("/", "POST", {
    workerId, startDate: "2026-12-07", endDate: "2026-12-08",
  }, 201);
  assert.equal(sameYear.businessDays, 2);
  const futureWorkerId = "44444444-4444-4444-4444-444444444444";
  await pool.query("DELETE FROM vacation_requests WHERE worker_id = $1", [futureWorkerId]);
  await pool.query("UPDATE workers SET vacation_balance = 900 WHERE id = $1", [futureWorkerId]);
  const january = { workerId: futureWorkerId, startDate: "2027-01-11", endDate: "2027-01-22" };
  const futureRequest = await request("/", "POST", january, 201);
  assert.equal(futureRequest.startDate, january.startDate);
  assert.equal(futureRequest.businessDays, 10);
  const rescheduled = await request(`/${futureRequest.id}`, "PUT", {
    startDate: "2028-02-01", endDate: "2028-02-10",
  }, 200);
  assert.equal(rescheduled.startDate, "2028-02-01");
  assert.equal(rescheduled.endDate, "2028-02-10");
  const longRequest = await request("/", "POST", {
    ...interval, workerId: futureWorkerId, endDate: "2028-01-24",
  }, 201);
  assert.equal(longRequest.endDate, "2028-01-24");

  const extended = await request(`/${created.id}`, "PUT", { endDate: "2028-01-24" }, 200);
  assert.equal(extended.endDate, "2028-01-24");

  t.mock.timers.setTime(Date.parse("2027-01-05T12:00:00Z"));
  await request(`/${created.id}`, "PUT", { startDate: "2026-12-11" }, 400, /ano anterior/);
  await request(`/${created.id}`, "PUT", { endDate: "2026-12-11" }, 400, /posterior/);
  const updated = await request(`/${created.id}`, "PUT", interval, 200);
  assert.equal(updated.startDate, interval.startDate);
  assert.equal(updated.endDate, interval.endDate);
  assert.equal(updated.businessDays, 29);
  await request(`/${created.id}/approve`, "POST", {}, 410, /ao guardar/);
  await request(`/${created.id}/reject`, "POST", {}, 410, /ao guardar/);
  await request(`/${created.id}`, "PUT", { status: "pending" }, 400, /estado/);
  assert.equal(await balance(), 869);

  await request(`/${created.id}`, "PUT", { endDate: "2027-01-25" }, 403, /Recursos Humanos/, "SUPERVISOR");
  const rescheduledApproved = await request(`/${created.id}`, "PUT", { endDate: "2027-01-25" }, 200);
  assert.equal(rescheduledApproved.businessDays, 30);
  assert.equal(await balance(), 868);

  const concurrentWorker = "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa";
  await pool.query("UPDATE workers SET vacation_balance = 5 WHERE id = $1", [concurrentWorker]);
  const concurrentRequests = [
    [ "2027-03-01", "2027-03-05" ],
    [ "2027-03-08", "2027-03-12" ],
  ];
  const concurrent = await Promise.all(concurrentRequests.map(async ([startDate, endDate]) => {
    const result = await fetch(`http://127.0.0.1:${server.address().port}/api/vacations/`, {
      method: "POST", headers: { "content-type": "application/json" },
      body: JSON.stringify({ workerId: concurrentWorker, startDate, endDate }),
    });
    return { status: result.status, data: await result.json() };
  }));
  assert.deepEqual(concurrent.map(row => row.status).sort(), [201, 400]);
  const concurrentId = concurrent.find(row => row.status === 201).data.id;
  const cancellations = await Promise.all([1, 2].map(() =>
    fetch(`http://127.0.0.1:${server.address().port}/api/vacations/${concurrentId}/cancel`, {
      method: "POST", headers: { "content-type": "application/json" }, body: "{}",
    })));
  assert.deepEqual(cancellations.map(response => response.status).sort(), [200, 400]);
  assert.equal((await pool.query("SELECT vacation_balance FROM workers WHERE id = $1",
    [concurrentWorker])).rows[0].vacation_balance, "5.00");

  await pool.query(`INSERT INTO vacation_requests (worker_id, start_date, end_date, business_days)
    VALUES ($1, '2026-07-06', '2026-07-10', 5),
           ($2, '2026-07-13', '2026-07-20', 6),
           ($3, '2027-01-12', '2027-01-12', 1),
           ($4, '2026-08-03', '2026-08-07', 5)`,
    [workerId, concurrentWorker, workerId, "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb"]);
  await pool.query("UPDATE workers SET status = 'inactive' WHERE id = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb'");
  const previewMigration = await processPendingVacations(pool);
  assert.equal(previewMigration.pending, 4);
  assert.equal(previewMigration.eligible, 1);
  assert.equal(previewMigration.exceptions, 3);
  assert.equal(previewMigration.debit, 5);
  await assert.rejects(processPendingVacations(pool, { apply: true, expectedDigest: "stale" }), /mudou/);
  assert.equal(await balance(), 868);
  const migrated = await processPendingVacations(pool, { apply: true, expectedDigest: previewMigration.digest });
  assert.equal(migrated.eligible, 1);
  assert.equal(await balance(), 863);
  const retry = await processPendingVacations(pool);
  assert.equal(retry.eligible, 0);
  assert.equal(retry.exceptions, 3);
  await processPendingVacations(pool, { apply: true, expectedDigest: retry.digest });
  assert.equal(await balance(), 863);
});
