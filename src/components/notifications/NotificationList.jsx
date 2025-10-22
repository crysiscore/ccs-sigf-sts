import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function NotificationList({ notifications, onMarkAsRead }) {
  if (!notifications.length) {
    return <p className="text-sm text-slate-500">Sem notificações no momento.</p>;
  }

  return (
    <ul className="space-y-3">
      {notifications.map((notification) => (
        <li
          key={notification.id}
          className={`border rounded-xl px-4 py-3 bg-white shadow-sm flex items-start gap-3 ${
            notification.read ? "border-slate-200" : "border-emerald-200"
          }`}
        >
          <EntityStatusBadge status={notification.type} />
          <div className="flex-1">
            <p className="text-sm text-slate-700">{notification.message}</p>
            <p className="text-xs text-slate-500 mt-1">{notification.createdAt}</p>
          </div>
          {!notification.read && (
            <button
              type="button"
              className="text-xs text-emerald-600 hover:text-emerald-700"
              onClick={() => onMarkAsRead(notification.id)}
            >
              Marcar como lida
            </button>
          )}
        </li>
      ))}
    </ul>
  );
}

export default NotificationList;
