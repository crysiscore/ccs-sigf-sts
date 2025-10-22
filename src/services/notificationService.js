import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const COLLECTION = "notifications";
const ENDPOINT = "/notifications";

export const notificationService = {
  async list({ unreadOnly = false } = {}) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(ENDPOINT, { params: { unreadOnly } });
    }
    let records = mockDb.get(COLLECTION);
    if (unreadOnly) {
      records = records.filter((notification) => !notification.read);
    }
    return Promise.resolve(records);
  },
  async markAsRead(notificationId) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.patch(`${ENDPOINT}/${notificationId}`, { read: true });
    }
    const record = mockDb.update(COLLECTION, notificationId, () => ({
      read: true,
    }));
    return Promise.resolve(record);
  },
  async create(payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(ENDPOINT, payload);
    }
    const record = {
      id: generateId("not"),
      read: false,
      createdAt: new Date().toISOString(),
      ...payload,
    };
    mockDb.push(COLLECTION, record);
    return Promise.resolve(record);
  },
};
