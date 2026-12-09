import React, { useEffect, useState } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import {
  faUmbrellaBeach,
  faUsers,
  faBell,
  faClipboardCheck,
  faChartLine,
} from "@fortawesome/free-solid-svg-icons";
import { useOutletContext } from "react-router-dom";
import DashboardHeader from "../components/Other/DashboardHeader.jsx";
import StatCard from "../components/common/StatCard.jsx";
import WorkerBalanceHighlight from "../components/workers/WorkerBalanceHighlight.jsx";
import NotificationList from "../components/notifications/NotificationList.jsx";
import { reportService } from "../services/reportService";
import { vacationService } from "../services/vacationService";
import { notificationService } from "../services/notificationService";
import { workerService } from "../services/workerService";
import { settingsService } from "../services/settingsService";
import { useAuth } from "../context/AuthContext.jsx";

function Dashboard() {
  const avatar =
    "https://images.unsplash.com/photo-1491528323818-fdd1faba62cc?ixlib=rb-1.2.1&ixid=eyJhcHBfaWQiOjEyMDd9&auto=format&fit=facearea&facepad=2&w=256&h=256&q=80";
  const [sidebarToggle] = useOutletContext();
  const { user } = useAuth();
  const displayName =
    user?.displayName?.trim() ||
    user?.email?.split("@")[0] ||
    "Utilizador";
  const currentRole = (user?.role || "").toUpperCase();
  const currentSupervisorId = user?.workerId || null;
  const [stats, setStats] = useState(null);
  const [pendingRequests, setPendingRequests] = useState([]);
  const [notifications, setNotifications] = useState([]);
  const [highBalanceWorkers, setHighBalanceWorkers] = useState([]);
  const [threshold, setThreshold] = useState(15);
  const [unreadCount, setUnreadCount] = useState(0);

  const enrichNotificationMessage = (notification, requestsCache) => {
    if (notification.type !== "vacation-approved" || !notification.relatedEntityId) {
      return notification;
    }
    const request = requestsCache.find((item) => item.id === notification.relatedEntityId);
    if (!request) {
      return notification;
    }
    const workerName = request.workerName || request.workerId;
    const message = `O pedido de férias ${workerName} (${request.startDate} a ${request.endDate}) foi aprovado.`;
    return {
      ...notification,
      formattedMessage: message,
      approvedAtLabel: request.approvedAt ? `Data Aprovação: ${request.approvedAt.split("T")[0]}` : null,
    };
  };

  useEffect(() => {
    const load = async () => {
      const supervisorFilter = currentRole === "SUPERVISOR" ? currentSupervisorId : undefined;
      const [indicators, pending, notificationResponse, settings, approvedRequests] = await Promise.all([
        reportService.dashboard({ supervisorId: supervisorFilter }),
        vacationService.list({ status: "pending", supervisorId: supervisorFilter }),
        notificationService.list({ unreadOnly: true, pageSize: 5 }),
        settingsService.getSettings(),
        vacationService.list({ status: "approved", supervisorId: supervisorFilter }),
      ]);
      const resolvedThreshold = Number(settings?.highBalanceThreshold) || 15;
      const highBalance = await workerService.listWithHighBalance(
        resolvedThreshold,
        supervisorFilter
      );
      setStats(indicators);
      setPendingRequests(pending.slice(0, 5));
      const notificationData = Array.isArray(notificationResponse?.data)
        ? notificationResponse.data
        : Array.isArray(notificationResponse)
        ? notificationResponse
        : [];
      const enriched = notificationData
        .slice(0, 5)
        .map((item) => enrichNotificationMessage(item, approvedRequests));
      setNotifications(enriched);
      setUnreadCount(notificationResponse?.meta?.unreadCount ?? notificationData.length);
      setThreshold(resolvedThreshold);
      setHighBalanceWorkers(highBalance);
    };
    load();
  }, [currentRole, currentSupervisorId, user?.id]);

  const handleMarkNotification = async (notificationId) => {
    try {
      await notificationService.markAsRead(notificationId);
      setNotifications((current) => current.filter((item) => item.id !== notificationId));
      setUnreadCount((count) => Math.max(count - 1, 0));
    } catch (error) {
      // opcional: expor feedback
    }
  };

  return (
    <main className="h-full">
      <DashboardHeader
        toggle={sidebarToggle}
        avatar={avatar}
        user={{ name: displayName }}
        unreadCount={unreadCount}
      />

      <div className="px-3 sm:px-8 pb-8 space-y-6">
        {stats ? (
          <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-4">
            <StatCard
              label="Colaboradores"
              value={stats.totalWorkers}
              icon={<FontAwesomeIcon icon={faUsers} />}
              helper="Registados"
            />
            <StatCard
              label="Pedidos para Revisão"
              value={stats.pendingRequests}
              icon={<FontAwesomeIcon icon={faUmbrellaBeach} />}
              helper="Pedidos anteriores por regularizar"
            />
            <StatCard
              label="Pedidos Aprovados"
              value={stats.approvedRequests}
              icon={<FontAwesomeIcon icon={faClipboardCheck} />}
              helper="Ano corrente"
            />
            <StatCard
              label="Saldo Médio"
              value={`${stats.meanBalance} dias`}
              icon={<FontAwesomeIcon icon={faChartLine} />}
              helper="Por trabalhador"
            />
          </div>
        ) : (
          <p className="text-sm text-slate-500">A carregar indicadores do painel...</p>
        )}

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
          <section className="bg-white border border-slate-200 rounded-xl shadow-sm p-5">
            <h2 className="text-lg font-semibold text-slate-800 mb-3">
              Pedidos para Revisão
            </h2>
            {!pendingRequests.length ? (
              <p className="text-sm text-slate-500">Sem pendências no momento.</p>
            ) : (
              <ul className="space-y-3">
                {pendingRequests.map((request) => (
                  <li
                    key={request.id}
                    className="flex items-center justify-between text-sm"
                  >
                    <div>
                      <p className="font-medium text-slate-700">
                        {request.workerName || request.workerId}
                      </p>
                      <p className="text-xs text-slate-500">
                        {request.startDate} &rarr; {request.endDate}
                      </p>
                    </div>
                    <span className="text-xs text-blue-600">{request.status}</span>
                  </li>
                ))}
              </ul>
            )}
          </section>
          <section className="bg-white border border-slate-200 rounded-xl shadow-sm p-5">
            <h2 className="text-lg font-semibold text-slate-800 mb-3 flex items-center gap-2">
              <FontAwesomeIcon icon={faBell} className="text-blue-600" />
              Notificações Recentes
            </h2>
            <NotificationList
              notifications={notifications}
              onMarkAsRead={handleMarkNotification}
            />
          </section>
        </div>

        <WorkerBalanceHighlight
          workers={highBalanceWorkers}
          threshold={threshold}
        />
      </div>
    </main>
  );
}

export default Dashboard;
