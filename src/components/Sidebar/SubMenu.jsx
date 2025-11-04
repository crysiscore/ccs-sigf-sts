import { faAngleRight } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import React, { useEffect, useState } from "react";
import { motion } from "framer-motion";
import { NavLink, useLocation } from "react-router-dom";

const resolveTargetPath = (basePath = "", itemPath = "") => {
  const normalizedBase = basePath ? basePath.replace(/\/$/, "") : "";
  if (!itemPath) {
    return normalizedBase || "/";
  }
  if (itemPath.startsWith("/")) {
    return itemPath;
  }
  return `${normalizedBase}/${itemPath}`.replace(/\/+/g, "/");
};

function SubMenu({ menu, ...props }) {
  const { pathname } = useLocation();
  const activeInSubmenu = menu.submenu.some((item) => {
    const targetPath = resolveTargetPath(menu.path, item.path);
    if (targetPath === "/") {
      return pathname === "/";
    }
    return pathname === targetPath || pathname.startsWith(`${targetPath}/`);
  });
  const [subMenuOpen, setSubMenuOpen] = useState(activeInSubmenu);

  useEffect(() => {
    if (activeInSubmenu) {
      setSubMenuOpen(true);
    }
  }, [activeInSubmenu]);

  return (
    <div className={``} key={menu.label}>
      <li
        key={menu.label}
        className={`link ${activeInSubmenu ? "active" : ""} `}
        onClick={() => setSubMenuOpen(!subMenuOpen)}
      >
        {menu.icon && <FontAwesomeIcon icon={menu.icon} />}
        <p className="flex-1">{menu.label}</p>
        <FontAwesomeIcon
          icon={faAngleRight}
          className={`${subMenuOpen && "rotate-90"} duration-200 w-4 h-4`}
        ></FontAwesomeIcon>
      </li>
      <motion.ul
        animate={
          subMenuOpen
            ? {
                height: "fit-content",
              }
            : {
                height: 0,
              }
        }
        className="flex flex-col pl-[39px] text-[0.7rem] h-0 overflow-hidden"
      >
        {menu.submenu.map((sm) => {
          const targetPath = resolveTargetPath(menu.path, sm.path);
          const shouldMatchExactly =
            sm.exact ??
            (!sm?.path ||
              sm.path === "" ||
              sm.path.startsWith("/") ||
              !sm.path.includes("/"));
          return (
            <li key={sm.label} onClick={props.props.toggle}>
              <NavLink
                to={targetPath}
                end={shouldMatchExactly}
                className={({ isActive }) =>
                  `link flex items-center gap-2 ${isActive ? "active" : ""}`
                }
              >
                {sm.icon && <FontAwesomeIcon icon={sm.icon} className="w-3 h-3" />}
                {sm.label}
              </NavLink>
            </li>
          );
        })}
      </motion.ul>
    </div>
  );
}

export default SubMenu;
