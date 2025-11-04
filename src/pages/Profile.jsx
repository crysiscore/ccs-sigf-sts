import React, { useEffect, useMemo, useState } from "react";
import PageHeader from "../components/common/PageHeader";
import EntityStatusBadge from "../components/common/EntityStatusBadge";
import { workerService } from "../services/workerService";
import { useAuth } from "../context/AuthContext.jsx";

const ROLE_LABELS = {
  ADMIN: "Administrador",
  RH: "Recursos Humanos",
  SUPERVISOR: "Supervisor",
};

const formatDateTime = (value) => {
  if (!value) return "—";
  const parsed = new Date(value);
  if (Number.isNaN(parsed.getTime())) {
    return String(value);
  }
  return new Intl.DateTimeFormat("pt-PT", {
    dateStyle: "long",
    timeStyle: "short",
  }).format(parsed);
};

const formatBalance = (value) => {
  if (value === null || value === undefined) return "—";
  return new Intl.NumberFormat("pt-PT", {
    minimumFractionDigits: 0,
    maximumFractionDigits: 2,
  }).format(Number(value) || 0);
};

function Profile() {
  const { user, loading: authLoading, refresh } = useAuth();
  const [refreshing, setRefreshing] = useState(false);
  const [worker, setWorker] = useState(null);
  const [workerLoading, setWorkerLoading] = useState(false);
  const [workerError, setWorkerError] = useState(null);

  const friendlyRole = useMemo(() => {
    if (!user?.role) return "—";
    const normalized = user.role.toUpperCase();
    return ROLE_LABELS[normalized] || "Colaborador";
  }, [user?.role]);

  useEffect(() => {
    let cancelled = false;
    if (!user?.workerId) {
      setWorker(null);
      setWorkerError(null);
      setWorkerLoading(false);
      return undefined;
    }
    setWorkerLoading(true);
    setWorkerError(null);
    workerService
      .findById(user.workerId)
      .then((record) => {
        if (!cancelled) {
          setWorker(record);
        }
      })
      .catch((error) => {
        if (!cancelled) {
          setWorker(null);
          setWorkerError(error?.message || "Não foi possível carregar os dados do trabalhador.");
        }
      })
      .finally(() => {
        if (!cancelled) {
          setWorkerLoading(false);
        }
      });
    return () => {
      cancelled = true;
    };
  }, [user?.workerId]);

  const handleRefreshSession = async () => {
    setRefreshing(true);
    try {
      await refresh();
    } finally {
      setRefreshing(false);
    }
  };

  if (authLoading && !user) {
    return (
      <div className="space-y-6">
        <PageHeader title="Perfil do Utilizador" description="Dados da conta autenticada." />
        <p className="text-sm text-slate-500">A carregar dados do utilizador...</p>
      </div>
    );
  }

  if (!user) {
    return (
      <div className="space-y-6">
        <PageHeader title="Perfil do Utilizador" description="Dados da conta autenticada." />
        <p className="text-sm text-rose-600">
          Não foi possível identificar o utilizador autenticado. Inicie sessão novamente.
        </p>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Perfil do Utilizador"
        description="Consulte os dados da conta atualmente autenticada."
        actions={
          <button
            type="button"
            onClick={handleRefreshSession}
            className="px-4 py-2 rounded-lg bg-blue-600 text-white text-sm hover:bg-blue-700 disabled:opacity-60 disabled:cursor-not-allowed"
            disabled={refreshing}
          >
            {refreshing ? "A atualizar..." : "Atualizar sessão"}
          </button>
        }
      />

      <section className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
        <h2 className="text-sm font-semibold text-slate-500 uppercase mb-4">Informação da Conta</h2>
        <div className="grid gap-3 md:grid-cols-2">
          <div>
            <p className="text-xs text-slate-500 uppercase font-semibold">Nome</p>
            <p className="text-sm text-slate-800 mt-1">{user.displayName || "—"}</p>
          </div>
          <div>
            <p className="text-xs text-slate-500 uppercase font-semibold">E-mail</p>
            <p className="text-sm text-slate-800 mt-1 break-words">{user.email}</p>
          </div>
          <div>
            <p className="text-xs text-slate-500 uppercase font-semibold">Perfil</p>
            <p className="text-sm text-slate-800 mt-1">{friendlyRole}</p>
          </div>
          <div>
            <p className="text-xs text-slate-500 uppercase font-semibold">Estado</p>
            <div className="mt-1">
              <EntityStatusBadge status={user.status === "active" ? "active" : "inactive"} />
            </div>
          </div>
          <div>
            <p className="text-xs text-slate-500 uppercase font-semibold">Criado em</p>
            <p className="text-sm text-slate-800 mt-1">{formatDateTime(user.createdAt)}</p>
          </div>
          <div>
            <p className="text-xs text-slate-500 uppercase font-semibold">Atualizado em</p>
            <p className="text-sm text-slate-800 mt-1">{formatDateTime(user.updatedAt)}</p>
          </div>
        </div>
      </section>

      <section className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-sm font-semibold text-slate-500 uppercase">
            Informação do Trabalhador Associado
          </h2>
          {worker && (
            <EntityStatusBadge status={worker.status === "active" ? "active" : "inactive"} />
          )}
        </div>

        {workerLoading ? (
          <p className="text-sm text-slate-500">A carregar informação do trabalhador...</p>
        ) : workerError ? (
          <p className="text-sm text-rose-600">{workerError}</p>
        ) : worker ? (
          <div className="grid gap-3 md:grid-cols-2">
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Nome completo</p>
              <p className="text-sm text-slate-800 mt-1">{worker.fullName || "—"}</p>
            </div>
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Posição</p>
              <p className="text-sm text-slate-800 mt-1">{worker.position || "—"}</p>
            </div>
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Sector</p>
              <p className="text-sm text-slate-800 mt-1">{worker.sectorName || "—"}</p>
            </div>
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Unidade Sanitária</p>
              <p className="text-sm text-slate-800 mt-1">{worker.healthUnitName || "—"}</p>
            </div>
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Saldo de Férias</p>
              <p className="text-sm text-slate-800 mt-1">{formatBalance(worker.vacationBalance)} dia(s)</p>
            </div>
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Identificador</p>
              <p className="text-sm text-slate-800 mt-1">#{worker.id}</p>
            </div>
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Criado em</p>
              <p className="text-sm text-slate-800 mt-1">{formatDateTime(worker.createdAt)}</p>
            </div>
            <div>
              <p className="text-xs text-slate-500 uppercase font-semibold">Atualizado em</p>
              <p className="text-sm text-slate-800 mt-1">{formatDateTime(worker.updatedAt)}</p>
            </div>
          </div>
        ) : (
          <p className="text-sm text-slate-500">
            Nenhum trabalhador está associado à sua conta neste momento.
          </p>
        )}
      </section>
    </div>
  );
}

export default Profile;
