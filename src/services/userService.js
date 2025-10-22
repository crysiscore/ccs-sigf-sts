import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const COLLECTION = "users";
const ENDPOINT = "/users";

const sortByRole = (left, right) => left.role.localeCompare(right.role, "pt");

export const userService = {
  async list(filters = {}) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(ENDPOINT, { params: filters });
    }
    const records = mockDb
      .get(COLLECTION)
      .filter((user) =>
        filters.role ? user.role === filters.role : true
      )
      .sort(sortByRole);
    return Promise.resolve(records);
  },
  async findById(userId) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(`${ENDPOINT}/${userId}`);
    }
    const user = mockDb.get(COLLECTION).find((item) => item.id === userId);
    if (!user) {
      throw new Error("Utilizador não encontrado.");
    }
    return Promise.resolve(user);
  },
  async create(payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(ENDPOINT, payload);
    }
    const record = {
      id: generateId("usr"),
      status: "active",
      updatedAt: new Date().toISOString(),
      ...payload,
    };
    mockDb.push(COLLECTION, record);
    return Promise.resolve(record);
  },
  async update(userId, payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.put(`${ENDPOINT}/${userId}`, payload);
    }
    const record = mockDb.update(COLLECTION, userId, (entry) => ({
      ...entry,
      ...payload,
      updatedAt: new Date().toISOString(),
    }));
    return Promise.resolve(record);
  },
  async deactivate(userId) {
    return this.update(userId, { status: "inactive" });
  },
  async reactivate(userId) {
    return this.update(userId, { status: "active" });
  },
};
