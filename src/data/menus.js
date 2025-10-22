import {
  faTachometer,
  faUsers,
  faUmbrellaBeach,
  faSitemap,
  faUserShield,
  faFileImport,
  faBell,
  faChartPie,
  faRightFromBracket,
  faGear,
  faHistory,
  faTableList,
  faFileCirclePlus,
  faClipboardList,
  faChartLine,
  faCloudArrowDown,
  faIdBadge,
  faListCheck,
  faLaptopFile,
  faCalendarDays,
  faUserPlus,
} from "@fortawesome/free-solid-svg-icons";
import { faMicrosoft } from "@fortawesome/free-brands-svg-icons";

const initMenu = [
  {
    label: "Dashboard",
    path: "/",
    icon: faTachometer,
  },
  {
    label: "Gestão",
  },
  {
    label: "Trabalhadores",
    icon: faUsers,
    path: "/workers",
    submenu: [
      { label: "Listagem", path: "", icon: faTableList },
      { label: "Novo Trabalhador", path: "new", icon: faFileCirclePlus },
      { label: "Importação Excel", path: "import", icon: faFileImport },
      { label: "Saldo Elevado", path: "high-balance", icon: faClipboardList },
    ],
  },
  {
    label: "Pedidos de Férias",
    icon: faUmbrellaBeach,
    path: "/vacations",
    submenu: [
      { label: "Listagem", path: "", icon: faTableList },
      { label: "Novo Pedido", path: "new", icon: faFileCirclePlus },
      { label: "Aprovações", path: "approvals", icon: faListCheck },
      { label: "Calendário", path: "calendar", icon: faCalendarDays },
      { label: "Exportações", path: "export", icon: faCloudArrowDown },
    ],
  },
  {
    label: "Sectores de Trabalho",
    icon: faSitemap,
    path: "/sectors",
    submenu: [
      { label: "Listagem", path: "", icon: faTableList },
      { label: "Novo Sector", path: "new", icon: faFileCirclePlus },
    ],
  },
  {
    label: "Utilizadores",
    icon: faUserShield,
    path: "/admin",
    submenu: [
      { label: "Listagem", path: "users", icon: faTableList },
      { label: "Novo Utilizador", path: "users/new", icon: faUserPlus },
    ],
  },
  {
    label: "Relatórios e Monitoria",
  },
  {
    label: "Dashboard Analítico",
    path: "/reports",
    icon: faChartLine,
  },
  {
    label: "Construtor de Relatórios",
    path: "/reports/builder",
    icon: faChartPie,
  },
  {
    label: "Notificações",
    path: "/notifications",
    icon: faBell,
  },
  {
    label: "Histórico de Alterações",
    path: "/audit",
    icon: faHistory,
  },
  {
    label: "Configuração",
    icon: faGear,
    path: "/settings",
    submenu: [
      { label: "Parâmetros Gerais", path: "", icon: faLaptopFile },
    ],
  },
  {
    label: "Perfil",
    path: "/profile",
    icon: faIdBadge,
  },
  {
    label: "Autenticação",
  },
  {
    label: "Entrar com Microsoft 365",
    path: "/auth/login",
    icon: faMicrosoft,
  },
  {
    label: "Criar Conta",
    path: "/auth/register",
    icon: faUserPlus,
  },
  {
    label: "Sair",
    path: "/auth/logout",
    icon: faRightFromBracket,
  },
];

export default initMenu
