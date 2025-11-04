import { apiClient } from "./apiClient";

const ENDPOINT = "/settings";

export const settingsService = {
  async getSettings() {
    return apiClient.get(ENDPOINT);
  },
  async updateSettings(payload) {
    return apiClient.put(ENDPOINT, payload);
  },
};
