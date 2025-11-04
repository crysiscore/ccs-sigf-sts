import React, { useCallback, useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import NotificationList from "../../components/notifications/NotificationList";
import { notificationService } from "../../services/notificationService";
import { useAuth } from "../../context/AuthContext.jsx";

function NotificationCenterPage() {
  const { user } = useAuth();
  const [notifications, setNotifications] = useState([]);
  const [meta, setMeta] = useState({ page: 1, pageSize: 10, total: 0, unreadCount: 0, hasMore: false });
  const [filters, setFilters] = useState({ unreadOnly: false });
  const [loading, setLoading] = useState(false);

  const loadNotifications = useCallback(
    async (page = 1, append = false) => {
      if (!user?.id) {
        setNotifications([]);
        setMeta({ page: 1, pageSize: 10, total: 0, unreadCount: 0, hasMore: false });
        return;
      }
      setLoading(true);
      try {
        const response = await notificationService.list({
          unreadOnly: filters.unreadOnly,
          page,
          pageSize: 10,
        });
        const data = Array.isArray(response?.data) ? response.data : [];
        const metaPayload = response?.meta || {};
        setMeta({
          page,
          pageSize: metaPayload.pageSize || 10,
          total: metaPayload.total || data.length,
          unreadCount: metaPayload.unreadCount || 0,
          hasMore: Boolean(metaPayload.hasMore),
        });
        setNotifications((current) => (append ? [...current, ...data] : data));
      } finally {
        setLoading(false);
      }
    },
    [filters.unreadOnly, user?.id]
  );

  useEffect(() => {
    loadNotifications(1, false);
  }, [loadNotifications]);

  const handleMarkAsRead = async (notificationId) => {
    await notificationService.markAsRead(notificationId);
    setNotifications((current) => current.filter((item) => item.id !== notificationId));
    await loadNotifications(1, false);
  };

  const handleToggleUnread = () => {
    setFilters((prev) => ({ ...prev, unreadOnly: !prev.unreadOnly }));
  };

  const handleMarkAll = async () => {
    await notificationService.markAllAsRead();
    await loadNotifications(1, false);
  };

  const handleClearOld = async () => {
    await notificationService.clearOld();
    await loadNotifications(1, false);
  };

  const handleLoadMore = () => {
    if (meta.hasMore && !loading) {
      loadNotifications(meta.page + 1, true);
    }
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Centro de Notificações"
        description="Alertas de aprovação pendente, férias próximas e alterações de estado."
        actions={
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              className={`px-3 py-2 rounded-lg border text-sm ${filters.unreadOnly ? 'bg-blue-600 text-white border-blue-600' : 'border-slate-200 text-slate-600 hover:border-blue-300'}`}
              onClick={handleToggleUnread}
            >
              {filters.unreadOnly ? 'Exibir todas' : `Apenas não lidas (${meta.unreadCount || 0})`}
            </button>
            <button
              type="button"
              className="px-3 py-2 rounded-lg border border-slate-200 text-sm text-slate-600 hover:border-blue-300"
              onClick={handleMarkAll}
            >
              Marcar todas como lidas
            </button>
            <button
              type="button"
              className="px-3 py-2 rounded-lg border border-slate-200 text-sm text-slate-600 hover:border-blue-300"
              onClick={handleClearOld}
            >
              Limpar antigas
            </button>
          </div>
        }
      />
      <NotificationList
        notifications={notifications}
        onMarkAsRead={handleMarkAsRead}
        loading={loading}
        onLoadMore={handleLoadMore}
        hasMore={meta.hasMore}
      />
    </div>
  );
}

export default NotificationCenterPage;
