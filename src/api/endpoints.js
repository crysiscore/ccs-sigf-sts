export const API_ENDPOINTS = {
  workers: "/workers",
  workerImport: "/workers/import",
  sectors: "/sectors",
  vacations: "/vacations",
  vacationCalendar: "/vacations/calendar",
  vacationExport: "/vacations/export",
  users: "/users",
  authMicrosoft: "/auth/m365",
  reports: "/reports",
  dashboard: "/reports/dashboard",
  notifications: "/notifications",
  audit: "/audit",
  settings: "/settings",
};

export const ROUTE_PATHS = {
  dashboard: "/",
  workers: {
    list: "/workers",
    new: "/workers/new",
    edit: "/workers/:workerId/edit",
    detail: "/workers/:workerId",
    import: "/workers/import",
    highBalance: "/workers/high-balance",
  },
  vacations: {
    list: "/vacations",
    new: "/vacations/new",
    calendar: "/vacations/calendar",
    history: "/vacations/history/:workerId",
    approvals: "/vacations/approvals",
    exports: "/vacations/export",
  },
  sectors: {
    list: "/sectors",
    new: "/sectors/new",
  },
  users: {
    list: "/admin/users",
    new: "/admin/users/new",
    edit: "/admin/users/:userId/edit",
  },
  reports: {
    dashboard: "/reports",
    builder: "/reports/builder",
  },
  notifications: "/notifications",
  audit: "/audit",
  profile: "/profile",
  login: "/auth/login",
  register: "/auth/register",
};
