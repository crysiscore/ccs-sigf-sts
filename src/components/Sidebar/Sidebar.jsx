import { faLeaf, faSignOut } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import React, { useEffect, useMemo, useRef, useState } from "react";
import initMenus from "../../data/menus.js";
import "./sidebar.css";
import SidebarLogo from "./SidebarLogo.jsx";
import SidebarSearch from "./SidebarSearch.jsx";
import MenuList from "./MenuList.jsx";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../../context/AuthContext.jsx";

const normalizeRole = (role) => (role ? role.toUpperCase() : "");

const isRoleAllowed = (menu, role) => {
  if (!menu?.roles || menu.roles.length === 0) {
    return true;
  }
  if (!role) {
    return false;
  }
  return menu.roles.some((allowedRole) => allowedRole.toUpperCase() === role);
};

const filterMenusByRole = (menus, role) =>
  menus.reduce((accumulator, menu) => {
    if (!isRoleAllowed(menu, role)) {
      return accumulator;
    }

    if (menu.submenu) {
      const filteredSubmenu = menu.submenu.filter((item) => isRoleAllowed(item, role));
      if (!filteredSubmenu.length) {
        return accumulator;
      }
      accumulator.push({ ...menu, submenu: filteredSubmenu });
      return accumulator;
    }

    accumulator.push({ ...menu });
    return accumulator;
  }, []);

const menuMatchesSearch = (menu, term) => {
  const lowerTerm = term.toLowerCase();
  if (menu.label?.toLowerCase().includes(lowerTerm)) {
    return true;
  }
  if (menu.submenu) {
    return menu.submenu.some((item) => item.label?.toLowerCase().includes(lowerTerm));
  }
  return false;
};

function Sidebar({ ...props }) {
  const navigate = useNavigate();
  const { user, logout } = useAuth();
  const normalizedRole = normalizeRole(user?.role);
  const permittedMenus = useMemo(
    () => filterMenusByRole(initMenus, normalizedRole),
    [normalizedRole]
  );
  const [menus, setMenus] = useState(permittedMenus);
  const [scButton, setScButton] = useState(false);
  const search = useRef("");

  useEffect(() => {
    setMenus(permittedMenus);
    setScButton(false);
    if (search.current) {
      search.current.value = "";
    }
  }, [permittedMenus]);

  const handleChange = (e) => {
    if (e.target.value) {
      setScButton(true);
      const filtered = permittedMenus.filter((menu) =>
        menuMatchesSearch(menu, e.target.value)
      );
      setMenus(filtered);
    } else {
      setScButton(false);
      setMenus(permittedMenus);
    }
  };

  const clearSearch = () => {
    search.current.value = "";
    setMenus(permittedMenus);
    setScButton(false);
  };

  const handleLogout = () => {
    logout().catch(() => {
      navigate("/auth/logout");
    });
  };

  return (
    <>
      <aside
        id="sidebar"
        className={`sidebarWrapper md:translate-x-0 -translate-x-full md:z-0 z-50 no-scrollbar ${props.className}`}
      >
        {/* Sidebar wrapper */}
        <div className="md:w-64 border-r-2 border-gray-100 h-full flex-col flex flex-shrink-0">
          {/* Logo */}
          <SidebarLogo toggle={props.toggle} icon={faLeaf} text="SIGF-STS" />

          {/* Search Menu */}
          <SidebarSearch
            clearSearch={clearSearch}
            handleChange={handleChange}
            scButton={scButton}
            search={search}
          />

          {/* Menu */}
          <MenuList menus={menus} toggle={props.toggle} />

          {/* Profile */}
          <div className="pt-2 border-t border-gray-300">
            <div className="py-2 px-4">
              {user && (
                <div className="mb-3 text-left">
                  <p className="text-xs uppercase text-slate-400">Sessão iniciada</p>
                  <p className="text-sm font-semibold text-slate-700">
                    {user.displayName || user.email}
                  </p>
                  <p className="text-xs text-slate-500 capitalize">{user.role?.toLowerCase()}</p>
                </div>
              )}
              {/* Logout Button */}
              <button
                className="py-2 px-4 border border-emerald-500 bg-emerald-600 w-full rounded-full text-gray-200 hover:bg-emerald-600 hover:border-emerald-600 justify-end text-sm"
                onClick={handleLogout}
              >
                <FontAwesomeIcon icon={faSignOut}></FontAwesomeIcon> Logout
              </button>
            </div>
          </div>
        </div>
      </aside>

      {props.className === "mobile" && (
        <div
          id="overlaySidebar"
          onClick={props.toggle}
          className="hidden absolute w-full h-screen bg-black z-10 inset-0 opacity-60"
        >
          <div></div>
        </div>
      )}
    </>
  );
}

export default Sidebar;
