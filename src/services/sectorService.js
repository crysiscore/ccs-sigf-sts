import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const COLLECTION = "sectors";
const ENDPOINT = "/sectors";

const normalize = (value) => value.trim().toLowerCase();

export const sectorService = {
  async list() {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(ENDPOINT);
    }
    const records = mockDb.get(COLLECTION);
    return Promise.resolve(records);
  },
  async create(payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(ENDPOINT, payload);
    }
    const sectors = mockDb.get(COLLECTION);
    if (sectors.some((item) => normalize(item.name) === normalize(payload.name))) {
      throw new Error("Sector já existente.");
    }
    const record = {
      id: generateId("sec"),
      isActive: true,
      updatedAt: new Date().toISOString(),
      ...payload,
    };
    mockDb.push(COLLECTION, record);
    return Promise.resolve(record);
  },
  async update(sectorId, payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.put(`${ENDPOINT}/${sectorId}`, payload);
    }
    const record = mockDb.update(COLLECTION, sectorId, (entry) => ({
      ...entry,
      ...payload,
      updatedAt: new Date().toISOString(),
    }));
    return Promise.resolve(record);
  },
  async deactivate(sectorId) {
    return this.update(sectorId, { isActive: false });
  },
  async reactivate(sectorId) {
    return this.update(sectorId, { isActive: true });
  },
};
