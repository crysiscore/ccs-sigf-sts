import { apiClient } from "./apiClient";
import { mockDb } from "./mockDb";

const COLLECTION = "settings";
const ENDPOINT = "/settings";

export const settingsService = {
  async getSettings() {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(ENDPOINT);
    }
    const settings = mockDb.snapshot()[COLLECTION];
    return Promise.resolve(settings);
  },
  async updateSettings(payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.put(ENDPOINT, payload);
    }
    const snapshot = mockDb.snapshot();
    const next = { ...snapshot, [COLLECTION]: { ...snapshot[COLLECTION], ...payload } };
    // Persist using internal helper
    mockDb.set(COLLECTION, next[COLLECTION]);
    return Promise.resolve(next[COLLECTION]);
  },
};
