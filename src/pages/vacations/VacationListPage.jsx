import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import VacationFilters from "../../components/vacations/VacationFilters";
import VacationTable from "../../components/vacations/VacationTable";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";
import { sectorService } from "../../services/sectorService";
import { useAuth } from "../../context/AuthContext.jsx";
import { exportToExcel } from "../../utils/exportExcel";

function VacationListPage() {
  const navigate = useNavigate();
  const { user } = useAuth();
  const currentRole = (user?.role || "").toUpperCase();
  const currentUserId = user?.id || null;
  const [filters, setFilters] = useState({ workerId: "all", sectorId: "all", status: "all" });
  const [requests, setRequests] = useState([]);
  const [workers, setWorkers] = useState([]);
  const [sectors, setSectors] = useState([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const bootstrap = async () => {
      const [workerRecords, sectorRecords] = await Promise.all([
        workerService.list(),
        sectorService.list(),
      ]);
      setWorkers(workerRecords);
      setSectors(sectorRecords);
    };
    bootstrap();
  }, []);

  const loadRequests = async (currentFilters) => {
    setLoading(true);
    try {
      const records = await vacationService.list({
        ...currentFilters,
        workerId: currentFilters.workerId === "all" ? undefined : currentFilters.workerId,
        sectorId: currentFilters.sectorId === "all" ? undefined : currentFilters.sectorId,
        status: currentFilters.status === "all" ? undefined : currentFilters.status,
      });
      const decorated = records.map((record) => {
        const worker = workers.find((item) => item.id === record.workerId);
        return {
          ...record,
          workerName: worker ? worker.fullName : record.workerId,
          totalDays:
            record.totalDays ??
            (record.startDate && record.endDate
              ? Math.ceil(
                  (new Date(record.endDate) - new Date(record.startDate)) /
                    (1000 * 60 * 60 * 24)
                ) + 1
              : null),
          businessDays: record.businessDays ?? null,
          holidayDays: record.holidayDays ?? null,
          weekendDays: record.weekendDays ?? null,
        };
      });
      setRequests(decorated);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (!workers.length) return;
    loadRequests(filters);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [filters, workers.length]);

  const handleFilterChange = (patch) => {
    setFilters((previous) => ({ ...previous, ...patch }));
  };

  const handleApprove = async (request) => {
    await vacationService.approve(request.id, currentUserId);
    loadRequests(filters);
  };

  const handleReject = async (request) => {
    await vacationService.reject(request.id, "Rejeitado automaticamente");
    loadRequests(filters);
  };

  const handleExport = () => {
    exportToExcel({
      fileName: "Pedidos_de_Ferias",
      columns: [
        { header: "ID do Pedido", accessor: "id" },
        { header: "Trabalhador", accessor: "workerName" },
        { header: "Data de Início", accessor: "startDate" },
        { header: "Data de Fim", accessor: "endDate" },
        { header: "Dias Úteis", accessor: (row) => row.businessDays ?? "" },
        { header: "Feriados", accessor: (row) => row.holidayDays ?? "" },
        { header: "Total de Dias", accessor: (row) => row.totalDays ?? "" },
        { header: "Estado", accessor: "status" },
      ],
      rows: requests,
    });
  };

  const actions = (
    <>
      <button
        type="button"
        className="px-4 py-2 rounded-lg bg-blue-600 text-white text-sm hover:bg-blue-700"
        onClick={() => navigate("/vacations/new")}
      >
        Novo Pedido
      </button>
      <button
        type="button"
        className="px-4 py-2 rounded-lg border border-blue-200 text-blue-700 text-sm hover:bg-blue-50 disabled:opacity-50 disabled:cursor-not-allowed"
        onClick={handleExport}
        disabled={!requests.length}
      >
        Exportar Excel
      </button>
    </>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title="Pedidos de Férias"
        description="Acompanhe todos os pedidos com filtros por trabalhador, sector, estado e período."
        actions={actions}
      />

      <VacationFilters
        filters={filters}
        onChange={handleFilterChange}
        sectors={sectors}
        workers={workers}
      />

      {loading ? (
        <p className="text-sm text-slate-500">A carregar pedidos...</p>
      ) : (
        <VacationTable
          requests={requests}
          onSelect={(request) => navigate(`/vacations/${request.id}/edit`)}
          onApprove={handleApprove}
          onReject={handleReject}
          currentRole={currentRole}
        />
      )}
    </div>
  );
}

export default VacationListPage;
