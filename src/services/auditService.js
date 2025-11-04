import { apiClient } from "./apiClient";

const ENDPOINT = "/audit";

export const auditService = {
  async list(params = {}) {
    return apiClient.get(ENDPOINT, { params });
  },
};
