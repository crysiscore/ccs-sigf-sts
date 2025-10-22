import React from "react";
import { Navigate, Outlet, Route, Routes } from "react-router-dom";

import AuthLayout from "./components/Layout/AuthLayout";
import GuestLayout from "./components/Layout/GuestLayout";
import { protectedRoutes } from "./routes/protectedRoutes";
import { guestRoutes } from "./routes/guestRoutes";

const renderRoute = (route, ancestry = "root") => {
  if (route.children) {
    const element = route.element ?? <Outlet />;
    return (
      <Route
        key={`${ancestry}-${route.path || "index"}`}
        path={route.path}
        element={element}
      >
        {route.children.map((child, index) =>
          renderRoute(child, `${ancestry}-${route.path || "index"}-${index}`)
        )}
      </Route>
    );
  }
  if (route.index) {
    return (
      <Route
        key={`${ancestry}-index`}
        index
        element={route.element}
      />
    );
  }
  return (
    <Route
      key={`${ancestry}-${route.path}`}
      path={route.path}
      element={route.element}
    />
  );
};

function App() {
  return (
    <Routes>
      <Route path="/" element={<AuthLayout />}>
        {protectedRoutes.map((route) => renderRoute(route))}
      </Route>
      <Route path="/auth" element={<GuestLayout />}>
        {guestRoutes.map((route) => (
          <Route key={route.path} path={route.path} element={route.element} />
        ))}
        <Route index element={<Navigate to="login" replace />} />
      </Route>
    </Routes>
  );
}

export default App;
