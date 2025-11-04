import { apiClient } from "./apiClient";

const ENDPOINT = "/vacations";

export const vacationService = {
  async list(filters = {}) {
    return apiClient.get(ENDPOINT, { params: filters });
  },
  async calendarView(filters = {}) {
    return apiClient.get(`${ENDPOINT}/calendar`, { params: filters });
  },
  async history(workerId) {
    return apiClient.get(`${ENDPOINT}/history/${workerId}`);
  },
  async findById(requestId) {
    return apiClient.get(`${ENDPOINT}/${requestId}`);
  },
  async create(payload) {
    return apiClient.post(ENDPOINT, payload);
  },
  async update(requestId, payload) {
    return apiClient.put(`${ENDPOINT}/${requestId}`, payload);
  },
  async approve(requestId) {
    return apiClient.post(`${ENDPOINT}/${requestId}/approve`);
  },
  async reject(requestId, reason) {
    return apiClient.post(`${ENDPOINT}/${requestId}/reject`, { reason });
  },
  async cancel(requestId, reason) {
    return apiClient.post(`${ENDPOINT}/${requestId}/cancel`, { cancelReason: reason });
  },
  async export(format = "excel", filters = {}) {
    return apiClient.get(`${ENDPOINT}/export`, {
      params: { ...filters, format },
    });
  },
  async calculateBusinessDays({ startDate, endDate }) {
    return apiClient.get(`${ENDPOINT}/business-days`, {
      params: { startDate, endDate },
    });
  },
};
