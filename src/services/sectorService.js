import { apiClient } from "./apiClient";

const ENDPOINT = "/sectors";

export const sectorService = {
  async list() {
    return apiClient.get(ENDPOINT);
  },
  async create(payload) {
    return apiClient.post(ENDPOINT, payload);
  },
  async update(sectorId, payload) {
    return apiClient.put(`${ENDPOINT}/${sectorId}`, payload);
  },
  async deactivate(sectorId) {
    return this.update(sectorId, { isActive: false });
  },
  async reactivate(sectorId) {
    return this.update(sectorId, { isActive: true });
  },
};
