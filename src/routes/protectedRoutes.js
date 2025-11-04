import Dashboard from "../pages/Dashboard";
import WorkerListPage from "../pages/workers/WorkerListPage";
import WorkerFormPage from "../pages/workers/WorkerFormPage";
import WorkerDetailPage from "../pages/workers/WorkerDetailPage";
import WorkerImportPage from "../pages/workers/WorkerImportPage";
import WorkerHighBalancePage from "../pages/workers/WorkerHighBalancePage";
import VacationListPage from "../pages/vacations/VacationListPage";
import VacationFormPage from "../pages/vacations/VacationFormPage";
import VacationCalendarPage from "../pages/vacations/VacationCalendarPage";
import VacationApprovalsPage from "../pages/vacations/VacationApprovalsPage";
import VacationHistoryPage from "../pages/vacations/VacationHistoryPage";
import VacationExportPage from "../pages/vacations/VacationExportPage";
import SectorListPage from "../pages/sectors/SectorListPage";
import SectorFormPage from "../pages/sectors/SectorFormPage";
import UserListPage from "../pages/users/UserListPage";
import UserFormPage from "../pages/users/UserFormPage";
import ReportsDashboardPage from "../pages/reports/ReportsDashboardPage";
import ReportsBuilderPage from "../pages/reports/ReportsBuilderPage";
import VacationMonthlyReportPage from "../pages/reports/VacationMonthlyReportPage";
import NotificationCenterPage from "../pages/notifications/NotificationCenterPage";
import SettingsParametersPage from "../pages/settings/SettingsParametersPage";
import HolidayManagementPage from "../pages/settings/HolidayManagementPage";
import AuditLogPage from "../pages/audit/AuditLogPage";
import Profile from "../pages/Profile";
import NotFound from "../pages/NotFound";
import HealthUnitManagementPage from "../pages/health/HealthUnitManagementPage";

export const protectedRoutes = [
  {
    path: "/",
    element: <Dashboard />,
  },
  {
    path: "workers",
    children: [
      { index: true, element: <WorkerListPage /> },
      { path: "new", element: <WorkerFormPage mode="create" /> },
      { path: "high-balance", element: <WorkerHighBalancePage /> },
      { path: "import", element: <WorkerImportPage /> },
      { path: ":workerId", element: <WorkerDetailPage /> },
      { path: ":workerId/edit", element: <WorkerFormPage mode="edit" /> },
    ],
  },
  {
    path: "vacations",
    children: [
      { index: true, element: <VacationListPage /> },
      { path: "new", element: <VacationFormPage mode="create" /> },
      { path: "approvals", element: <VacationApprovalsPage /> },
      { path: "export", element: <VacationExportPage /> },
      { path: "history/:workerId", element: <VacationHistoryPage /> },
      { path: ":requestId/edit", element: <VacationFormPage mode="edit" /> },
    ],
  },
  {
    path: "sectors",
    children: [
      { index: true, element: <SectorListPage /> },
      { path: "new", element: <SectorFormPage mode="create" /> },
      { path: ":sectorId/edit", element: <SectorFormPage mode="edit" /> },
    ],
  },
  {
    path: "admin",
    children: [
      { path: "users", element: <UserListPage /> },
      { path: "users/new", element: <UserFormPage mode="create" /> },
      { path: "users/:userId/edit", element: <UserFormPage mode="edit" /> },
    ],
  },
  {
    path: "health",
    children: [
      { index: true, element: <HealthUnitManagementPage /> },
      { path: ":section", element: <HealthUnitManagementPage /> },
    ],
  },
  {
    path: "reports",
    children: [
      { index: true, element: <ReportsDashboardPage /> },
      { path: "calendar", element: <VacationCalendarPage /> },
      { path: "monthly", element: <VacationMonthlyReportPage /> },
      { path: "builder", element: <ReportsBuilderPage /> },
    ],
  },
  {
    path: "settings",
    children: [
      { index: true, element: <SettingsParametersPage /> },
      { path: "holidays", element: <HolidayManagementPage /> },
    ],
  },
  {
    path: "notifications",
    element: <NotificationCenterPage />,
  },
  {
    path: "audit",
    element: <AuditLogPage />,
  },
  {
    path: "profile",
    element: <Profile />,
  },
  {
    path: "*",
    element: <NotFound />,
  },
];
