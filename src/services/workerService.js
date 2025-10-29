import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const COLLECTION = "workers";

const workerEndpoint = "/workers";

const sortByName = (left, right) =>
  left.fullName.localeCompare(right.fullName, "pt");

const mapWorkerFilters = ({
  sectorId,
  status,
  search,
  supervisorId,
  healthUnitId,
}) => {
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
  if (healthUnitId && healthUnitId !== "all") {
    filters.push(
      (worker) =>
        String(worker.healthUnitId) === String(healthUnitId)
    );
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
      const normalizedHealthUnitId =
        payload.healthUnitId === "" || payload.healthUnitId === null || payload.healthUnitId === undefined
          ? undefined
          : Number(payload.healthUnitId);
      const body = {
        ...payload,
        healthUnitId: normalizedHealthUnitId,
      };
      return apiClient.post(workerEndpoint, body);
    }
    const healthUnits = mockDb.get("healthUnits");
    const fallbackHealthUnitId = 1;
    const resolvedHealthUnitId =
      payload.healthUnitId ??
      payload.healthUnit?.id ??
      payload.healthUnit ??
      fallbackHealthUnitId;
    const healthUnitRecord = healthUnits.find(
      (item) => String(item.id) === String(resolvedHealthUnitId)
    );
    const record = {
      id: generateId("wrk"),
      status: "active",
      updatedAt: new Date().toISOString(),
      ...payload,
      healthUnitId: healthUnitRecord
        ? healthUnitRecord.id
        : resolvedHealthUnitId,
      healthUnitName:
        healthUnitRecord?.name ||
        healthUnitRecord?.nome ||
        payload.healthUnitName ||
        "Unidade Sanitária Genérica",
    };
    mockDb.push(COLLECTION, record);
    return Promise.resolve(record);
  },
  async update(workerId, payload) {
    if (apiClient.hasRemoteApi()) {
      const normalizedHealthUnitId =
        payload.healthUnitId === "" || payload.healthUnitId === null || payload.healthUnitId === undefined
          ? undefined
          : Number(payload.healthUnitId);
      const body = {
        ...payload,
        healthUnitId: normalizedHealthUnitId,
      };
      return apiClient.put(`${workerEndpoint}/${workerId}`, body);
    }
    const record = mockDb.update(COLLECTION, workerId, (current) => {
      const next = { ...current, ...payload };
      const healthUnitProvided =
        payload.healthUnitId !== undefined ||
        payload.healthUnit !== undefined;
      if (healthUnitProvided) {
        const healthUnits = mockDb.get("healthUnits");
        const resolvedHealthUnitId =
          payload.healthUnitId ??
          payload.healthUnit?.id ??
          payload.healthUnit ??
          next.healthUnitId ??
          1;
        const healthUnitRecord = healthUnits.find(
          (item) => String(item.id) === String(resolvedHealthUnitId)
        );
        next.healthUnitId = healthUnitRecord
          ? healthUnitRecord.id
          : resolvedHealthUnitId;
        next.healthUnitName =
          healthUnitRecord?.name ||
          healthUnitRecord?.nome ||
          payload.healthUnitName ||
          next.healthUnitName ||
          "Unidade Sanitária Genérica";
      }
      next.updatedAt = new Date().toISOString();
      return next;
    });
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
    let value = Number(threshold);
    if (!Number.isFinite(value)) {
      if (apiClient.hasRemoteApi()) {
        value = 15; // Default threshold for remote API
      } else {
        const snapshot = mockDb.snapshot();
        value = Number(snapshot.settings?.highBalanceThreshold) || 15;
      }
    }
    const workers = await this.list({ supervisorId });
    return workers.filter(
      (worker) => Number(worker.vacationBalance || 0) >= value
    );
  },
};
