import {
  faTachometer,
  faUsers,
  faUmbrellaBeach,
  faSitemap,
  faUserShield,
  faFileImport,
  faBell,
  faChartPie,
  faGear,
  faHistory,
  faTableList,
  faFileCirclePlus,
  faClipboardList,
  faCloudArrowDown,
  faIdBadge,
  faListCheck,
  faLaptopFile,
  faCalendarDays,
  faCalendarCheck,
  faUserPlus,
  faHospital,
} from "@fortawesome/free-solid-svg-icons";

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
      {
        label: "Novo Trabalhador",
        path: "new",
        icon: faFileCirclePlus,
        roles: ["ADMIN", "RH"],
      },
      {
        label: "Importação Excel",
        path: "import",
        icon: faFileImport,
        roles: ["ADMIN", "RH"],
      },
      { label: "Saldo Elevado", path: "high-balance", icon: faClipboardList },
    ],
  },
  {
    label: "Gestão de Unidades Sanitárias",
    icon: faHospital,
    path: "/health",
    roles: ["ADMIN", "RH"],
    submenu: [
      { label: "Províncias", path: "provinces", icon: faTableList },
      { label: "Distritos", path: "districts", icon: faTableList },
      { label: "Unidades Sanitárias", path: "units", icon: faTableList },
    ],
  },
  {
    label: "Pedidos de Férias",
    icon: faUmbrellaBeach,
    path: "/vacations",
    submenu: [
      { label: "Listagem", path: "", icon: faTableList },
      { label: "Novo Pedido", path: "new", icon: faFileCirclePlus },
      { label: "Aprovações", path: "approvals", icon: faListCheck, roles: ["ADMIN", "RH"] },
      { label: "Exportações", path: "export", icon: faCloudArrowDown },
    ],
  },
  {
    label: "Sectores de Trabalho",
    icon: faSitemap,
    path: "/sectors",
    roles: ["ADMIN", "RH"],
    submenu: [
      { label: "Listagem", path: "", icon: faTableList },
      { label: "Novo Sector", path: "new", icon: faFileCirclePlus },
    ],
  },
  {
    label: "Utilizadores",
    icon: faUserShield,
    path: "/admin",
    roles: ["ADMIN", "RH"],
    submenu: [
      { label: "Listagem", path: "users", icon: faTableList },
      { label: "Novo Utilizador", path: "users/new", icon: faUserPlus },
    ],
  },
  {
    label: "Relatórios e Monitoria",
    icon: faChartPie,
    path: "/reports",
    submenu: [
      {
        label: "Calendário de Férias",
        path: "calendar",
        icon: faCalendarDays,
      },
      {
        label: "Relatório Mensal de Férias",
        path: "monthly",
        icon: faCalendarDays,
        roles: ["ADMIN", "RH"],
      },
      {
        label: "Construtor de Relatórios",
        path: "builder",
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
        roles: ["ADMIN", "RH"],
      },
    ],
  },
  {
    label: "Configuração",
    icon: faGear,
    path: "/settings",
    roles: ["ADMIN", "RH"],
    submenu: [
      { label: "Parâmetros Gerais", path: "", icon: faLaptopFile },
      { label: "Feriados Nacionais", path: "holidays", icon: faCalendarCheck },
    ],
  },
  {
    label: "Perfil",
    path: "/profile",
    icon: faIdBadge,
  },
];

export default initMenu
