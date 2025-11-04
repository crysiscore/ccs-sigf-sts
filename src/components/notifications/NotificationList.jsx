import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

const typeStatusMap = {
  'vacation-pending': 'pending',
  'vacation-approved': 'approved',
  'vacation-rejected': 'rejected',
  'vacation-cancelled': 'cancelled',
  'vacation-upcoming': 'pending',
};

const formatDateTime = (value) => {
  if (!value) return '';
  const parsed = value instanceof Date ? value : new Date(value);
  if (Number.isNaN(parsed.getTime())) {
    return String(value);
  }
  return new Intl.DateTimeFormat('pt-PT', {
    dateStyle: 'short',
    timeStyle: 'short',
  }).format(parsed);
};

function NotificationList({ notifications, onMarkAsRead, loading = false, onLoadMore, hasMore }) {
  if (loading && !notifications.length) {
    return <p className="text-sm text-slate-500">A carregar notificações...</p>;
  }

  if (!notifications.length) {
    return <p className="text-sm text-slate-500">Sem notificações no momento.</p>;
  }

  return (
    <div className="space-y-4">
      <ul className="space-y-3">
        {notifications.map((notification) => (
          <li
            key={notification.id}
            className={`border rounded-xl px-4 py-3 bg-white shadow-sm flex items-start gap-3 ${
              notification.read ? "border-slate-200 bg-slate-50" : "border-blue-200 bg-blue-50/40"
            }`}
          >
            <EntityStatusBadge status={typeStatusMap[notification.type] || 'active'} />
            <div className="flex-1">
              <p className="text-sm text-slate-700">
                {notification.formattedMessage || notification.message}
              </p>
              {notification.approvedAtLabel && (
                <p className="text-xs text-slate-500 mt-1">{notification.approvedAtLabel}</p>
              )}
              <p className="text-xs text-slate-500 mt-1">{formatDateTime(notification.createdAt)}</p>
            </div>
            {!notification.read && onMarkAsRead && (
              <button
                type="button"
                className="text-xs text-blue-600 hover:text-blue-700"
                onClick={() => onMarkAsRead(notification.id)}
              >
                Marcar como lida
              </button>
            )}
          </li>
        ))}
      </ul>
      {hasMore && onLoadMore && (
        <div className="text-center">
          <button
            type="button"
            className="text-sm text-blue-600 hover:text-blue-700"
            onClick={onLoadMore}
          >
            Carregar mais
          </button>
        </div>
      )}
    </div>
  );
}

export default NotificationList;
