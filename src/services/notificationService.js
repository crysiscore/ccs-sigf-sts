import { apiClient } from "./apiClient";

const ENDPOINT = "/notifications";

export const notificationService = {
  async list({ unreadOnly = false, page = 1, pageSize = 10 } = {}) {
    return apiClient.get(ENDPOINT, { params: { unreadOnly, page, pageSize } });
  },
  async markAsRead(notificationId) {
    return apiClient.patch(`${ENDPOINT}/${notificationId}`, { read: true });
  },
  async markAllAsRead() {
    return apiClient.post(`${ENDPOINT}/mark-all`);
  },
  async clearOld(days = 30) {
    return apiClient.delete(`${ENDPOINT}/purge-old`, { params: { days } });
  },
  async create(payload) {
    return apiClient.post(ENDPOINT, payload);
  },
};
