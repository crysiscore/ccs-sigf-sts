const STORAGE_KEY = "sigf_sts_mock_db";

const seedData = {
  provinces: [
    {
      id: 1,
      name: "Genérica",
      isActive: true,
      updatedAt: new Date().toISOString(),
    },
  ],
  districts: [
    {
      id: 1,
      name: "Genérico",
      isActive: true,
      updatedAt: new Date().toISOString(),
    },
  ],
  healthUnits: [
    {
      id: 1,
      provinceId: 1,
      districtId: 1,
      name: "Unidade Sanitária Genérica",
      isActive: true,
      updatedAt: new Date().toISOString(),
    },
  ],
  holidays: [
    {
      id: "hol-20240101",
      date: "2024-01-01",
      description: "Ano Novo",
      isActive: true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    },
    {
      id: "hol-20240425",
      date: "2024-04-25",
      description: "Dia da Liberdade",
      isActive: true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    },
  ],
  sectors: [
    {
      id: "sec-001",
      name: "Recursos Humanos",
      unit: "Sede Central",
      isActive: true,
      updatedAt: new Date().toISOString(),
    },
    {
      id: "sec-002",
      name: "Operações",
      unit: "Unidade Provincial",
      isActive: true,
      updatedAt: new Date().toISOString(),
    },
  ],
  workers: [
    {
      id: "wrk-001",
      fullName: "Ana Pereira",
      sectorId: "sec-001",
      healthUnitId: 1,
      healthUnitName: "Unidade Sanitária Genérica",
      position: "Especialista de RH",
      vacationBalance: 18,
      supervisorId: "wrk-agnaldo",
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "wrk-002",
      fullName: "Carlos Silva",
      sectorId: "sec-002",
      healthUnitId: 1,
      healthUnitName: "Unidade Sanitária Genérica",
      position: "Coordenador Operacional",
      vacationBalance: 23,
      supervisorId: "wrk-salua",
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "wrk-agnaldo",
      fullName: "Agnaldo Samuel",
      sectorId: "sec-001",
      healthUnitId: 1,
      healthUnitName: "Unidade Sanitária Genérica",
      position: "Administrador de Sistemas",
      vacationBalance: 22,
      supervisorId: null,
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "wrk-salua",
      fullName: "Salua Mamade",
      sectorId: "sec-001",
      healthUnitId: 1,
      healthUnitName: "Unidade Sanitária Genérica",
      position: "Especialista de RH",
      vacationBalance: 20,
      supervisorId: null,
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "wrk-arlinda",
      fullName: "Arlinda Chitlango",
      sectorId: "sec-001",
      healthUnitId: 1,
      healthUnitName: "Unidade Sanitária Genérica",
      position: "Gestora de Recursos Humanos",
      vacationBalance: 18,
      supervisorId: null,
      status: "active",
      updatedAt: new Date().toISOString(),
    },
  ],
  users: [
    {
      id: "usr-001",
      workerId: null,
      email: "supervisor@sts.org",
      displayName: "Supervisor Geral",
      role: "SUPERVISOR",
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "usr-002",
      workerId: "wrk-arlinda",
      email: "rh@sts.org",
      displayName: "Recursos Humanos",
      role: "RH",
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "usr-agnaldo",
      workerId: "wrk-agnaldo",
      email: "agnaldosamuel@ccsaude.org.mz",
      displayName: "Agnaldo Samuel",
      role: "ADMIN",
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "usr-salua",
      workerId: "wrk-salua",
      email: "saluamamade@ccsaude.org.mz",
      displayName: "Salua Mamade",
      role: "RH",
      status: "active",
      updatedAt: new Date().toISOString(),
    },
    {
      id: "usr-arlinda",
      workerId: "wrk-arlinda",
      email: "arlindachitlango@ccsaude.org.mz",
      displayName: "Arlinda Chitlango",
      role: "RH",
      status: "active",
      updatedAt: new Date().toISOString(),
    },
  ],
  vacationRequests: [
    {
      id: "vac-001",
      workerId: "wrk-001",
      startDate: "2024-06-01",
      endDate: "2024-06-10",
      businessDays: 6,
      totalDays: 10,
      holidayDays: 0,
      weekendDays: 4,
      status: "approved",
      approverId: "usr-002",
      requestedBy: "usr-agnaldo",
      notes: "Férias planeadas para acompanhar família.",
      rejectionReason: null,
      cancelReason: null,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      approvedAt: new Date().toISOString(),
    },
    {
      id: "vac-002",
      workerId: "wrk-002",
      startDate: "2024-07-15",
      endDate: "2024-07-25",
      businessDays: 9,
      totalDays: 11,
      holidayDays: 0,
      weekendDays: 2,
      status: "pending",
      approverId: null,
      requestedBy: "usr-salua",
      notes: "Viagem programada com família.",
      rejectionReason: null,
      cancelReason: null,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    },
  ],
  notifications: [
    {
      id: "not-001",
      userId: "usr-agnaldo",
      type: "approval",
      message: "Pedido de férias vac-002 aguarda aprovação.",
      relatedEntityId: "vac-002",
      createdAt: new Date().toISOString(),
      read: false,
    },
  ],
  auditLogs: [],
  settings: {
    highBalanceThreshold: 15,
    leaveYearStart: "2024-01-01",
  },
};

const memoryFallback = { ...seedData };

const hasLocalStorage = () => typeof window !== "undefined" && "localStorage" in window;

const loadFromStorage = () => {
  if (!hasLocalStorage()) {
    return memoryFallback;
  }
  const raw = window.localStorage.getItem(STORAGE_KEY);
  if (!raw) {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(seedData));
    return { ...seedData };
  }
  try {
    return JSON.parse(raw);
  } catch (error) {
    console.warn("Não foi possível carregar dados do storage. Restaurando dados padrão.", error);
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(seedData));
    return { ...seedData };
  }
};

const persistToStorage = (payload) => {
  if (!hasLocalStorage()) {
    Object.assign(memoryFallback, payload);
    return;
  }
  window.localStorage.setItem(STORAGE_KEY, JSON.stringify(payload));
};

export const mockDb = {
  snapshot() {
    const state = loadFromStorage();
    return { ...state };
  },
  get(collection) {
    const state = loadFromStorage();
    return state[collection] ? [...state[collection]] : [];
  },
  set(collection, records) {
    const state = loadFromStorage();
    state[collection] = records;
    persistToStorage(state);
    if (Array.isArray(records)) {
      return [...records];
    }
    return { ...records };
  },
  push(collection, record) {
    const state = loadFromStorage();
    state[collection] = state[collection] ? [...state[collection], record] : [record];
    persistToStorage(state);
    return record;
  },
  update(collection, recordId, updater) {
    const state = loadFromStorage();
    const items = state[collection] || [];
    const index = items.findIndex((item) => item.id === recordId);
    if (index === -1) {
      throw new Error(`Registo ${recordId} não encontrado em ${collection}.`);
    }
    const updated = { ...items[index], ...updater(items[index]) };
    items[index] = updated;
    state[collection] = items;
    persistToStorage(state);
    return updated;
  },
  remove(collection, recordId) {
    const state = loadFromStorage();
    const remaining = (state[collection] || []).filter((item) => item.id !== recordId);
    state[collection] = remaining;
    persistToStorage(state);
    return true;
  },
};

export const generateId = (prefix) => `${prefix}-${Math.random().toString(16).slice(2, 8)}`;
