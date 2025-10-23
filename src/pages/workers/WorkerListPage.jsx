import React, { useEffect, useMemo, useState } from "react";
import { useNavigate } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import WorkerFilters from "../../components/workers/WorkerFilters";
import WorkerTable from "../../components/workers/WorkerTable";
import WorkerSummaryCard from "../../components/workers/WorkerSummaryCard";
import WorkerBalanceHighlight from "../../components/workers/WorkerBalanceHighlight";
import { workerService } from "../../services/workerService";
import { sectorService } from "../../services/sectorService";
import { settingsService } from "../../services/settingsService";
import { useAuth } from "../../context/AuthContext.jsx";

function WorkerListPage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const currentRole = (user?.role || "").toUpperCase();
  const currentSupervisorId = user?.workerId || null;
  const [filters, setFilters] = useState({ search: "", status: "all", sectorId: "all" });
  const [workers, setWorkers] = useState([]);
  const [sectors, setSectors] = useState([]);
  const [selectedWorker, setSelectedWorker] = useState(null);
  const [threshold, setThreshold] = useState(25);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const bootstrap = async () => {
      const [sectorRecords, settings] = await Promise.all([
        sectorService.list(),
        settingsService.getSettings(),
      ]);
      setSectors(sectorRecords);
      if (settings?.highBalanceThreshold) {
        setThreshold(settings.highBalanceThreshold);
      }
    };
    bootstrap();
  }, []);

  useEffect(() => {
    const run = async () => {
      setLoading(true);
      try {
        const requestFilters = {
          ...filters,
          sectorId: filters.sectorId === "all" ? undefined : filters.sectorId,
          status: filters.status === "all" ? undefined : filters.status,
        };
        if (currentRole === "SUPERVISOR" && currentSupervisorId) {
          requestFilters.supervisorId = currentSupervisorId;
        }
        const records = await workerService.list(requestFilters);
        const withSectorNames = records.map((worker) => {
          const sector = sectors.find((item) => item.id === worker.sectorId);
          return {
            ...worker,
            sectorName: sector ? sector.name : worker.sectorId,
          };
        });
        setWorkers(withSectorNames);
      } finally {
        setLoading(false);
      }
    };
    run();
  }, [filters, sectors, currentRole, currentSupervisorId]);

  const handleFilterChange = (patch) => {
    setFilters((previous) => ({ ...previous, ...patch }));
  };

  const handleDeactivate = async (worker) => {
    await workerService.deactivate(worker.id);
    setWorkers((current) =>
      current.map((item) =>
        item.id === worker.id ? { ...item, status: "inactive" } : item
      )
    );
  };

  const highBalanceWorkers = useMemo(
    () => workers.filter((worker) => worker.vacationBalance >= threshold),
    [workers, threshold]
  );

  const actions = (
    <>
      <button
        type="button"
        className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
        onClick={() => navigate("/workers/new")}
      >
        Registar Trabalhador
      </button>
      <button
        type="button"
        className="px-4 py-2 rounded-lg border border-emerald-200 text-emerald-700 text-sm hover:bg-emerald-50"
        onClick={() => navigate("/workers/import")}
      >
        Importar Excel
      </button>
    </>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title="Gestão de Trabalhadores"
        description="Registo, edição e monitoria dos trabalhadores da organização."
        actions={actions}
      />

      <WorkerFilters filters={filters} onChange={handleFilterChange} sectors={sectors} />

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-4">
          {loading ? (
            <p className="text-sm text-slate-500">A carregar trabalhadores...</p>
          ) : (
            <WorkerTable
              workers={workers}
              onSelect={setSelectedWorker}
              onEdit={(worker) => navigate(`/workers/${worker.id}/edit`)}
              onDeactivate={handleDeactivate}
            />
          )}
        </div>
        <div className="space-y-4">
          <WorkerSummaryCard
            worker={selectedWorker}
            onEdit={(worker) => navigate(`/workers/${worker.id}/edit`)}
          />
          <WorkerBalanceHighlight workers={highBalanceWorkers} threshold={threshold} />
        </div>
      </div>
    </div>
  );
}

export default WorkerListPage;
