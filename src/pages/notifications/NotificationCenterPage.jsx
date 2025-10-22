import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import NotificationList from "../../components/notifications/NotificationList";
import { notificationService } from "../../services/notificationService";

function NotificationCenterPage() {
  const [notifications, setNotifications] = useState([]);

  const loadNotifications = async () => {
    const records = await notificationService.list();
    setNotifications(records);
  };

  useEffect(() => {
    loadNotifications();
  }, []);

  const handleMarkAsRead = async (notificationId) => {
    await notificationService.markAsRead(notificationId);
    loadNotifications();
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Centro de Notificações"
        description="Alertas de aprovação pendente, férias próximas e alterações de estado."
      />
      <NotificationList notifications={notifications} onMarkAsRead={handleMarkAsRead} />
    </div>
  );
}

export default NotificationCenterPage;
