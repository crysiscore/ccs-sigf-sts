import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import VacationFilters from "../../components/vacations/VacationFilters";
import VacationExportPreview from "../../components/vacations/VacationExportPreview";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";
import { sectorService } from "../../services/sectorService";

function VacationExportPage() {
  const [filters, setFilters] = useState({ status: "all" });
  const [workers, setWorkers] = useState([]);
  const [sectors, setSectors] = useState([]);
  const [data, setData] = useState([]);
  const [feedback, setFeedback] = useState(null);

  useEffect(() => {
    const load = async () => {
      const [workerRecords, sectorRecords] = await Promise.all([
        workerService.list(),
        sectorService.list(),
      ]);
      setWorkers(workerRecords);
      setSectors(sectorRecords);
    };
    load();
  }, []);

  const loadData = async () => {
    const records = await vacationService.list({
      ...filters,
      workerId: filters.workerId === "all" ? undefined : filters.workerId,
      sectorId: filters.sectorId === "all" ? undefined : filters.sectorId,
      status: filters.status === "all" ? undefined : filters.status,
    });
    const decorated = records.map((record) => {
      const worker = workers.find((item) => item.id === record.workerId);
      return {
        ...record,
        workerName: worker ? worker.fullName : record.workerId,
      };
    });
    setData(decorated);
  };

  const handleExport = async (format) => {
    const result = await vacationService.export(format, filters);
    setFeedback(`Exportação simulada para ${format.toUpperCase()} (${result.data.length} registos).`);
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Exportar Pedidos de Férias"
        description="Selecione filtros, visualize os registos e exporte para Excel ou PDF."
        actions={
          <button
            type="button"
            className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
            onClick={loadData}
          >
            Carregar Dados
          </button>
        }
      />

      <VacationFilters
        filters={filters}
        onChange={(patch) => setFilters((previous) => ({ ...previous, ...patch }))}
        sectors={sectors}
        workers={workers}
      />

      {feedback && (
        <div className="bg-emerald-50 border border-emerald-200 text-emerald-700 text-sm px-4 py-3 rounded-lg">
          {feedback}
        </div>
      )}

      <VacationExportPreview data={data} onExport={handleExport} />
    </div>
  );
}

export default VacationExportPage;
