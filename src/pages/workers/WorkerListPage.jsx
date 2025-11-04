import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import WorkerFilters from "../../components/workers/WorkerFilters";
import WorkerTable from "../../components/workers/WorkerTable";
import WorkerSummaryCard from "../../components/workers/WorkerSummaryCard";
import { workerService } from "../../services/workerService";
import { sectorService } from "../../services/sectorService";
import { locationService } from "../../services/locationService";
import { useAuth } from "../../context/AuthContext.jsx";
import { exportToExcel } from "../../utils/exportExcel";

function WorkerListPage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const currentRole = (user?.role || "").toUpperCase();
  const currentSupervisorId = user?.workerId || null;
  const [filters, setFilters] = useState({
    search: "",
    status: "all",
    sectorId: "all",
    healthUnitId: "all",
  });
  const [workers, setWorkers] = useState([]);
  const [sectors, setSectors] = useState([]);
  const [healthUnits, setHealthUnits] = useState([]);
  const [selectedWorker, setSelectedWorker] = useState(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const bootstrap = async () => {
      try {
        const [sectorRecords, unitRecords] = await Promise.all([
          sectorService.list(),
          locationService.listHealthUnits({ includeInactive: true }),
        ]);
        setSectors(sectorRecords);
        setHealthUnits(
          unitRecords.map((unit) => ({
            id: unit.id,
            name: unit.name,
            isActive: unit.isActive,
          }))
        );
      } catch (error) {
        console.warn("Falha ao carregar dados auxiliares de trabalhadores", error);
        setHealthUnits([]);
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
          healthUnitId:
            filters.healthUnitId === "all"
              ? undefined
              : Number(filters.healthUnitId),
        };
        if (currentRole === "SUPERVISOR" && currentSupervisorId) {
          requestFilters.supervisorId = currentSupervisorId;
        }
        const records = await workerService.list(requestFilters);
        const normalised = records.map((record) => {
          const sector = sectors.find((item) => item.id === record.sectorId);
          const unit = healthUnits.find(
            (item) => String(item.id) === String(record.healthUnitId)
          );
          return {
            ...record,
            sectorName: sector ? sector.name : record.sectorId,
            healthUnitName: record.healthUnitName || unit?.name || null,
            supervisorName:
              record.supervisorName ||
              (record.supervisorId ? `#${String(record.supervisorId).slice(0, 8)}` : null),
          };
        });
        setWorkers(normalised);
      } finally {
        setLoading(false);
      }
    };
    run();
  }, [filters, sectors, healthUnits, currentRole, currentSupervisorId]);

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

  const handleReactivate = async (worker) => {
    await workerService.reactivate(worker.id);
    setWorkers((current) =>
      current.map((item) =>
        item.id === worker.id ? { ...item, status: "active" } : item
      )
    );
  };

  const handleExportWorkers = () => {
    exportToExcel({
      fileName: "Trabalhadores",
      columns: [
        { header: "Nome", accessor: "fullName" },
        { header: "Sector", accessor: "sectorName" },
        { header: "Unidade Sanitária", accessor: "healthUnitName" },
        { header: "Supervisor", accessor: (row) => row.supervisorName || "—" },
        { header: "Função", accessor: "position" },
        { header: "Saldo de Férias (dias)", accessor: (row) => row.vacationBalance ?? 0 },
        { header: "Estado", accessor: "status" },
      ],
      rows: workers,
    });
  };

  const actions = (
    <>
      <button
        type="button"
        className="px-4 py-2 rounded-lg bg-blue-600 text-white text-sm hover:bg-blue-700"
        onClick={() => navigate("/workers/new")}
      >
        Registar Trabalhador
      </button>
      <button
        type="button"
        className="px-4 py-2 rounded-lg border border-blue-200 text-blue-700 text-sm hover:bg-blue-50 disabled:opacity-50 disabled:cursor-not-allowed"
        onClick={handleExportWorkers}
        disabled={!workers.length}
      >
        Exportar Excel
      </button>
      <button
        type="button"
        className="px-4 py-2 rounded-lg border border-blue-200 text-blue-700 text-sm hover:bg-blue-50"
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

      <WorkerFilters
        filters={filters}
        onChange={handleFilterChange}
        sectors={sectors}
        healthUnits={healthUnits}
      />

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
              onActivate={handleReactivate}
            />
          )}
        </div>
        <div className="space-y-4">
          <WorkerSummaryCard
            worker={selectedWorker}
            onEdit={(worker) => navigate(`/workers/${worker.id}/edit`)}
          />
        </div>
      </div>
    </div>
  );
}

export default WorkerListPage;
