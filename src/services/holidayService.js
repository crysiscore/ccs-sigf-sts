import { apiClient } from "./apiClient";

const ENDPOINT = "/holidays";

const normalizeRecord = (record) => ({
  ...record,
  date: String(record.date).split("T")[0],
  isActive: record.isActive !== false,
});

export const holidayService = {
  async list({ includeInactive = false } = {}) {
    const records = await apiClient.get(ENDPOINT, { params: { includeInactive } });
    return records.map(normalizeRecord);
  },
  async create(payload) {
    const record = await apiClient.post(ENDPOINT, payload);
    return normalizeRecord(record);
  },
  async update(holidayId, payload) {
    const record = await apiClient.put(`${ENDPOINT}/${holidayId}`, payload);
    return normalizeRecord(record);
  },
  async deactivate(holidayId) {
    const record = await apiClient.delete(`${ENDPOINT}/${holidayId}`);
    return normalizeRecord(record);
  },
};
