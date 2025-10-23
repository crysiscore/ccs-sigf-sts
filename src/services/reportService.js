import { apiClient } from "./apiClient";
import { mockDb } from "./mockDb";

const ENDPOINT = "/reports";

const buildIndicators = (filters = {}) => {
  const workers = mockDb.get("workers").filter((worker) =>
    filters.supervisorId ? worker.supervisorId === filters.supervisorId : true
  );
  const vacations = mockDb
    .get("vacationRequests")
    .filter((request) =>
      filters.supervisorId
        ? workers.some((worker) => worker.id === request.workerId)
        : true
    );
  const pending = vacations.filter((item) => item.status === "pending").length;
  const approved = vacations.filter((item) => item.status === "approved").length;
  const meanBalance =
    workers.reduce((sum, worker) => sum + worker.vacationBalance, 0) /
    Math.max(workers.length, 1);
  return {
    totalWorkers: workers.length,
    pendingRequests: pending,
    approvedRequests: approved,
    meanBalance: Number(meanBalance.toFixed(1)),
  };
};

export const reportService = {
  async dashboard(filters = {}) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(`${ENDPOINT}/dashboard`, { params: filters });
    }
    return Promise.resolve(buildIndicators(filters));
  },
  async list(filters = {}) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.get(ENDPOINT, { params: filters });
    }
    const workers = mockDb.get("workers");
    const vacations = mockDb.get("vacationRequests");
    const sectors = mockDb.get("sectors");
    return Promise.resolve({
      workers,
      vacations,
      sectors,
    });
  },
};
