import Login from "../pages/auth/Login";
import RegisterIndex from "../pages/auth/Register";
import LogoutPage from "../pages/auth/Logout";

export const guestRoutes = [
  { path: "login", element: <Login /> },
  { path: "register", element: <RegisterIndex /> },
  { path: "logout", element: <LogoutPage /> },
];
