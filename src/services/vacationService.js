import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const COLLECTION = "vacationRequests";
const ENDPOINT = "/vacations";

const statusOrder = ["pending", "approved", "rejected", "cancelled"];

const sortByStatus = (left, right) =>
  statusOrder.indexOf(left.status) - statusOrder.indexOf(right.status);

const filterFns = ({ workerId, sectorId, status, startDate, endDate, supervisorId }) => {
  const fns = [];
  if (workerId) {
    fns.push((request) => request.workerId === workerId);
  }
  if (supervisorId) {
    fns.push((request) => {
      const worker = mockDb.get("workers").find((item) => item.id === request.workerId);
      return worker ? worker.supervisorId === supervisorId : false;
    });
  }
  if (status && status !== "all") {
    fns.push((request) => request.status === status);
  }
  if (startDate) {
    fns.push((request) => new Date(request.startDate) >= new Date(startDate));
  }
  if (endDate) {
    fns.push((request) => new Date(request.endDate) <= new Date(endDate));
  }
  if (sectorId) {
    fns.push((request) => {
      const worker = mockDb.get("workers").find((item) => item.id === request.workerId);
      return worker ? worker.sectorId === sectorId : false;
    });
  }
  return fns;
};

export const vacationService = {
  async list(filters = {}) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(ENDPOINT, { params: filters });
    }
    const predicates = filterFns(filters);
    const records = mockDb
      .get(COLLECTION)
      .filter((record) => predicates.every((fn) => fn(record)))
      .sort(sortByStatus);
    return Promise.resolve(records);
  },
  async calendarView(filters = {}) {
    const requests = await this.list(filters);
    return requests.map((request) => ({
      id: request.id,
      title: request.status.toUpperCase(),
      start: request.startDate,
      end: request.endDate,
      workerId: request.workerId,
      status: request.status,
    }));
  },
  async history(workerId) {
    return this.list({ workerId });
  },
  async findById(requestId) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(`${ENDPOINT}/${requestId}`);
    }
    const record = mockDb.get(COLLECTION).find((entry) => entry.id === requestId);
    if (!record) {
      throw new Error("Pedido de férias não encontrado.");
    }
    return Promise.resolve(record);
  },
  async create(payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(ENDPOINT, payload);
    }
    const record = {
      id: generateId("vac"),
      status: "pending",
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      ...payload,
    };
    mockDb.push(COLLECTION, record);
    return Promise.resolve(record);
  },
  async update(requestId, payload) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.put(`${ENDPOINT}/${requestId}`, payload);
    }
    const record = mockDb.update(COLLECTION, requestId, (entry) => ({
      ...entry,
      ...payload,
      updatedAt: new Date().toISOString(),
    }));
    return Promise.resolve(record);
  },
  async approve(requestId, approverId) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(`${ENDPOINT}/${requestId}/approve`);
    }
    return this.update(requestId, { status: "approved", approverId });
  },
  async reject(requestId, approverId, reason) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(`${ENDPOINT}/${requestId}/reject`, { reason });
    }
    return this.update(requestId, {
      status: "rejected",
      approverId,
      rejectionReason: reason,
    });
  },
  async cancel(requestId, reason) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(`${ENDPOINT}/${requestId}/cancel`, {
        cancelReason: reason,
      });
    }
    return this.update(requestId, { status: "cancelled", cancelReason: reason });
  },
  async export(format = "excel", filters = {}) {
    // Placeholder to integrate with backend export; returns filtered data for now.
    const data = await this.list(filters);
    return { format, data };
  },
};
