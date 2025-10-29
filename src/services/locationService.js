import { apiClient } from "./apiClient";
import { mockDb, generateId } from "./mockDb";

const ENDPOINT_BASE = "/locations";

const normalizeRecord = (record) => ({
  id: record.id,
  name: record.name || record.nome,
  isActive:
    record.isActive !== undefined
      ? record.isActive
      : record.is_active !== undefined
      ? record.is_active
      : true,
});

const normalizeHealthUnit = (record) => ({
  id: record.id,
  name: record.name || record.nome,
  provinceId: record.provinceId ?? record.provincia_id,
  provinceName: record.provinceName || record.provincia_nome,
  districtId: record.districtId ?? record.distrito_id,
  districtName: record.districtName || record.distrito_nome,
  isActive:
    record.isActive !== undefined
      ? record.isActive
      : record.is_active !== undefined
      ? record.is_active
      : true,
});

const buildOfflineRecord = ({ name, isActive = true }) => ({
  id: generateId("loc"),
  name,
  isActive,
  createdAt: new Date().toISOString(),
  updatedAt: new Date().toISOString(),
});

export const locationService = {
  async listProvinces() {
    if (apiClient.hasRemoteApi()) {
      const data = await apiClient.get(`${ENDPOINT_BASE}/provinces`);
      return data.map((item) => ({
        id: item.id,
        name: item.name,
        isActive: item.isActive,
      }));
    }
    const provinces = mockDb.get("provinces");
    return provinces.map((item) => ({
      id: item.id,
      name: item.name,
      isActive: item.isActive ?? true,
    }));
  },
  async createProvince(payload) {
    if (apiClient.hasRemoteApi()) {
      const data = await apiClient.post(`${ENDPOINT_BASE}/provinces`, payload);
      return normalizeRecord(data);
    }
    const record = buildOfflineRecord(payload);
    mockDb.push("provinces", record);
    return record;
  },
  async updateProvince(id, payload) {
    if (apiClient.hasRemoteApi()) {
      const data = await apiClient.put(`${ENDPOINT_BASE}/provinces/${id}`, payload);
      return normalizeRecord(data);
    }
    const updated = mockDb.update("provinces", id, (current) => ({
      ...current,
      ...payload,
      updatedAt: new Date().toISOString(),
    }));
    return {
      id: updated.id,
      name: updated.name,
      isActive: updated.isActive ?? true,
    };
  },
  async listDistricts() {
    if (apiClient.hasRemoteApi()) {
      const data = await apiClient.get(`${ENDPOINT_BASE}/districts`);
      return data.map((item) => ({
        id: item.id,
        name: item.name,
        isActive: item.isActive,
      }));
    }
    const districts = mockDb.get("districts");
    return districts.map((item) => ({
      id: item.id,
      name: item.name,
      isActive: item.isActive ?? true,
    }));
  },
  async createDistrict(payload) {
    if (apiClient.hasRemoteApi()) {
      const data = await apiClient.post(`${ENDPOINT_BASE}/districts`, payload);
      return normalizeRecord(data);
    }
    const record = buildOfflineRecord(payload);
    mockDb.push("districts", record);
    return record;
  },
  async updateDistrict(id, payload) {
    if (apiClient.hasRemoteApi()) {
      const data = await apiClient.put(`${ENDPOINT_BASE}/districts/${id}`, payload);
      return normalizeRecord(data);
    }
    const updated = mockDb.update("districts", id, (current) => ({
      ...current,
      ...payload,
      updatedAt: new Date().toISOString(),
    }));
    return {
      id: updated.id,
      name: updated.name,
      isActive: updated.isActive ?? true,
    };
  },
  async listHealthUnits(params = {}) {
    if (apiClient.hasRemoteApi()) {
      const data = await apiClient.get(`${ENDPOINT_BASE}/health-units`, { params });
      return data.map(normalizeHealthUnit);
    }
    const provinces = mockDb.get("provinces");
    const districts = mockDb.get("districts");
    const units = mockDb.get("healthUnits");
    const filtered = units.filter((unit) => {
      if (params.provinceId && String(unit.provinceId) !== String(params.provinceId)) {
        return false;
      }
      if (params.districtId && String(unit.districtId) !== String(params.districtId)) {
        return false;
      }
      if (!params.includeInactive && unit.isActive === false) {
        return false;
      }
      return true;
    });
    return filtered.map((unit) => ({
      id: unit.id,
      name: unit.name,
      provinceId: unit.provinceId,
      provinceName:
        provinces.find((item) => String(item.id) === String(unit.provinceId))?.name || "",
      districtId: unit.districtId,
      districtName:
        districts.find((item) => String(item.id) === String(unit.districtId))?.name || "",
      isActive: unit.isActive ?? true,
    }));
  },
  async createHealthUnit(payload) {
    if (apiClient.hasRemoteApi()) {
      const body = {
        ...payload,
        provinceId:
          payload.provinceId === "" || payload.provinceId === null || payload.provinceId === undefined
            ? undefined
            : Number(payload.provinceId),
        districtId:
          payload.districtId === "" || payload.districtId === null || payload.districtId === undefined
            ? undefined
            : Number(payload.districtId),
      };
      const data = await apiClient.post(`${ENDPOINT_BASE}/health-units`, body);
      return normalizeHealthUnit(data);
    }
    const record = {
      id: generateId("hu"),
      name: payload.name,
      provinceId: payload.provinceId,
      districtId: payload.districtId,
      isActive: payload.isActive ?? true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };
    mockDb.push("healthUnits", record);
    return normalizeHealthUnit({
      ...record,
      provincia_nome:
        mockDb
          .get("provinces")
          .find((item) => String(item.id) === String(payload.provinceId))?.name || "",
      distrito_nome:
        mockDb
          .get("districts")
          .find((item) => String(item.id) === String(payload.districtId))?.name || "",
    });
  },
  async updateHealthUnit(id, payload) {
    if (apiClient.hasRemoteApi()) {
      const body = {
        ...payload,
        provinceId:
          payload.provinceId === "" || payload.provinceId === null || payload.provinceId === undefined
            ? undefined
            : Number(payload.provinceId),
        districtId:
          payload.districtId === "" || payload.districtId === null || payload.districtId === undefined
            ? undefined
            : Number(payload.districtId),
      };
      const data = await apiClient.put(`${ENDPOINT_BASE}/health-units/${id}`, body);
      return normalizeHealthUnit(data);
    }
    const updated = mockDb.update("healthUnits", id, (current) => ({
      ...current,
      ...payload,
      updatedAt: new Date().toISOString(),
    }));
    return normalizeHealthUnit({
      ...updated,
      provincia_nome:
        mockDb
          .get("provinces")
          .find((item) => String(item.id) === String(updated.provinceId))?.name || "",
      distrito_nome:
        mockDb
          .get("districts")
          .find((item) => String(item.id) === String(updated.districtId))?.name || "",
    });
  },
};

export default locationService;
