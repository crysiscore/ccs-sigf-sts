import { apiClient } from "./apiClient";

const BASE = "/locations";

const normalizeRecord = (record) => ({
  id: record.id,
  name: record.name,
  isActive: record.isActive !== false,
});

const normalizeHealthUnit = (record) => ({
  id: record.id,
  name: record.name,
  provinceId: record.provinceId,
  provinceName: record.provinceName,
  districtId: record.districtId,
  districtName: record.districtName,
  isActive: record.isActive !== false,
});

const toNumeric = (value) => (value === "" || value === null || value === undefined ? undefined : Number(value));

export const locationService = {
  async listProvinces() {
    const data = await apiClient.get(`${BASE}/provinces`);
    return data.map(normalizeRecord);
  },
  async createProvince(payload) {
    const data = await apiClient.post(`${BASE}/provinces`, payload);
    return normalizeRecord(data);
  },
  async updateProvince(id, payload) {
    const data = await apiClient.put(`${BASE}/provinces/${id}`, payload);
    return normalizeRecord(data);
  },
  async listDistricts() {
    const data = await apiClient.get(`${BASE}/districts`);
    return data.map(normalizeRecord);
  },
  async createDistrict(payload) {
    const data = await apiClient.post(`${BASE}/districts`, payload);
    return normalizeRecord(data);
  },
  async updateDistrict(id, payload) {
    const data = await apiClient.put(`${BASE}/districts/${id}`, payload);
    return normalizeRecord(data);
  },
  async listHealthUnits(params = {}) {
    const data = await apiClient.get(`${BASE}/health-units`, { params });
    return data.map(normalizeHealthUnit);
  },
  async createHealthUnit(payload) {
    const body = {
      ...payload,
      provinceId: toNumeric(payload.provinceId),
      districtId: toNumeric(payload.districtId),
    };
    const data = await apiClient.post(`${BASE}/health-units`, body);
    return normalizeHealthUnit(data);
  },
  async updateHealthUnit(id, payload) {
    const body = {
      ...payload,
      provinceId: toNumeric(payload.provinceId),
      districtId: toNumeric(payload.districtId),
    };
    const data = await apiClient.put(`${BASE}/health-units/${id}`, body);
    return normalizeHealthUnit(data);
  },
};
