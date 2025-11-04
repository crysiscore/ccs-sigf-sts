import { apiClient } from "./apiClient";

const ENDPOINT = "/users";

export const userService = {
  async list(filters = {}) {
    return apiClient.get(ENDPOINT, { params: filters });
  },
  async findById(userId) {
    return apiClient.get(`${ENDPOINT}/${userId}`);
  },
  async create(payload) {
    return apiClient.post(ENDPOINT, payload);
  },
  async update(userId, payload) {
    return apiClient.put(`${ENDPOINT}/${userId}`, payload);
  },
};
