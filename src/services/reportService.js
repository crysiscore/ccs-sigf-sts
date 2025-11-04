import { apiClient } from "./apiClient";

const ENDPOINT = "/reports";

export const reportService = {
  async dashboard(filters = {}) {
    return apiClient.get(`${ENDPOINT}/dashboard`, { params: filters });
  },
  async list(filters = {}) {
    return apiClient.get(ENDPOINT, { params: filters });
  },
  async vacationsMonthly({ year, month } = {}) {
    return apiClient.get(`${ENDPOINT}/vacations/monthly`, {
      params: { year, month },
    });
  },
};
