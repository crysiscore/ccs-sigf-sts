import { apiClient } from "./apiClient";

const workerEndpoint = "/workers";

const toNumeric = (value) =>
  value === "" || value === null || value === undefined ? undefined : Number(value);

export const workerService = {
  async list(filters = {}) {
    return apiClient.get(workerEndpoint, { params: filters });
  },
  async findById(workerId) {
    return apiClient.get(`${workerEndpoint}/${workerId}`);
  },
  async create(payload) {
    const body = {
      ...payload,
      healthUnitId: toNumeric(payload.healthUnitId),
    };
    return apiClient.post(workerEndpoint, body);
  },
  async update(workerId, payload) {
    const body = {
      ...payload,
      healthUnitId: toNumeric(payload.healthUnitId),
    };
    return apiClient.put(`${workerEndpoint}/${workerId}`, body);
  },
  async deactivate(workerId) {
    return this.update(workerId, { status: "inactive" });
  },
  async reactivate(workerId) {
    return this.update(workerId, { status: "active" });
  },
  async importFromSpreadsheet(rows) {
    if (!Array.isArray(rows) || !rows.length) {
      throw new Error("Nenhum registo fornecido para importação.");
    }
    return apiClient.post(`${workerEndpoint}/import`, { rows });
  },
  async listWithHighBalance(threshold, supervisorId) {
    let value = Number(threshold);
    if (!Number.isFinite(value)) {
      value = 15;
    }
    const workers = await this.list({ supervisorId });
    return workers.filter((worker) => Number(worker.vacationBalance || 0) >= value);
  },
};
