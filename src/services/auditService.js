import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const COLLECTION = "auditLogs";
const ENDPOINT = "/audit";

export const auditService = {
  async list(filters = {}) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(ENDPOINT, { params: filters });
    }
    const records = mockDb.get(COLLECTION);
    return Promise.resolve(records);
  },
  async record(payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(ENDPOINT, payload);
    }
    const record = {
      id: generateId("aud"),
      createdAt: new Date().toISOString(),
      ...payload,
    };
    mockDb.push(COLLECTION, record);
    return Promise.resolve(record);
  },
};
