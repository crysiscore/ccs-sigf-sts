// Serialize request changes with the one-off approval of legacy requests.
export const lockVacationWrites = (client) =>
  client.query("SELECT pg_advisory_xact_lock(7312, 1)");
