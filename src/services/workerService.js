import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const COLLECTION = "workers";

const workerEndpoint = "/workers";

const sortByName = (left, right) =>
  left.fullName.localeCompare(right.fullName, "pt");

const mapWorkerFilters = ({ sectorId, status, search, supervisorId }) => {
  const filters = [];
  if (sectorId && sectorId !== "all") {
    filters.push((worker) => worker.sectorId === sectorId);
  }
  if (status && status !== "all") {
    filters.push((worker) => worker.status === status);
  }
  if (supervisorId) {
    filters.push((worker) => worker.supervisorId === supervisorId);
  }
  if (search) {
    const normalized = search.toLowerCase();
    filters.push(
      (worker) =>
        worker.fullName.toLowerCase().includes(normalized) ||
        worker.position.toLowerCase().includes(normalized)
    );
  }
  return filters;
};

export const workerService = {
  async list(filters = {}) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(workerEndpoint, { params: filters });
    }
    const conditions = mapWorkerFilters(filters);
    const records = mockDb
      .get(COLLECTION)
      .filter((worker) => conditions.every((fn) => fn(worker)))
      .sort(sortByName);
    return Promise.resolve(records);
  },
  async findById(workerId) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(`${workerEndpoint}/${workerId}`);
    }
    const worker = mockDb.get(COLLECTION).find((item) => item.id === workerId);
    if (!worker) {
      throw new Error("Trabalhador não encontrado.");
    }
    return Promise.resolve(worker);
  },
  async create(payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(workerEndpoint, payload);
    }
    const record = {
      id: generateId("wrk"),
      status: "active",
      updatedAt: new Date().toISOString(),
      ...payload,
    };
    mockDb.push(COLLECTION, record);
    return Promise.resolve(record);
  },
  async update(workerId, payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.put(`${workerEndpoint}/${workerId}`, payload);
    }
    const record = mockDb.update(COLLECTION, workerId, (current) => ({
      ...current,
      ...payload,
      updatedAt: new Date().toISOString(),
    }));
    return Promise.resolve(record);
  },
  async deactivate(workerId) {
    return this.update(workerId, { status: "inactive" });
  },
  async reactivate(workerId) {
    return this.update(workerId, { status: "active" });
  },
  async importFromSpreadsheet(rows) {
    if (!Array.isArray(rows)) {
      throw new Error("Formato inválido para importação.");
    }
    const created = [];
    // eslint-disable-next-line no-restricted-syntax
    for (const row of rows) {
      const worker = await this.create(row);
      created.push(worker);
    }
    return created;
  },
  async listWithHighBalance(threshold, supervisorId) {
    const value =
      typeof threshold === "number"
        ? threshold
        : mockDb.snapshot().settings.highBalanceThreshold;
    const workers = await this.list({ supervisorId });
    return workers.filter((worker) => worker.vacationBalance >= value);
  },
};
