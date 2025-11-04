import { faGear, faBell } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import React, { useEffect, useState } from "react";

import { Link } from "react-router-dom";
import { notificationService } from "../services/notificationService";
import { useAuth } from "../context/AuthContext.jsx";

function Navbar(props) {
  const { user } = useAuth();
  const [unreadCount, setUnreadCount] = useState(0);

  useEffect(() => {
    let ignore = false;
    const load = async () => {
      if (!user?.id) {
        setUnreadCount(0);
        return;
      }
      try {
        const response = await notificationService.list({ unreadOnly: true, pageSize: 1 });
        if (!ignore) {
          const count = response?.meta?.unreadCount ?? (Array.isArray(response?.data) ? response.data.length : 0);
          setUnreadCount(count);
        }
      } catch (error) {
        if (!ignore) {
          setUnreadCount(0);
        }
      }
    };
    load();
    return () => {
      ignore = true;
    };
  }, [user?.id]);
  return (
    <header className="flex items-center pt-8 pb-6 px-6">
      {/* Header Nav */}
      <div className="flex-1 flex">
        <FontAwesomeIcon
          icon={props.icon}
          className="w-8 h-8 pt-1 text-blue-700"
        ></FontAwesomeIcon>
        <div className="pl-4">
          <h1 className="font-semibold text-3xl">{props.title}</h1>
          <h3 className="text-sm text-gray-500">{props.subtitle}</h3>
        </div>
      </div>

      {/* Right Navigation */}
      <div className="text-sm">
        <ul className="space-x-4 flex items-center">
          <li>
            <Link to="/notifications" className="relative flex items-center justify-center w-10 h-10 rounded-full border border-blue-500 text-blue-600 hover:bg-blue-50">
              <FontAwesomeIcon icon={faBell} />
              {unreadCount > 0 && (
                <span className="absolute -top-1.5 -right-1.5 bg-red-500 text-white text-[10px] rounded-full px-1.5 py-0.5">
                  {Math.min(unreadCount, 99)}
                </span>
              )}
            </Link>
          </li>
          <li>
            <button className="cursor-pointer font-semibold text-white bg-blue-800 hover:bg-blue-700 hover:border-blue-400 rounded border py-2 px-4">
              <FontAwesomeIcon icon={faGear}></FontAwesomeIcon> Setting
            </button>
          </li>
        </ul>
      </div>
    </header>
  );
}

export default Navbar;
