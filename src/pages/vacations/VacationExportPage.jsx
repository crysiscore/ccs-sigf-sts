import React, { useEffect, useMemo, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import VacationFilters from "../../components/vacations/VacationFilters";
import VacationExportPreview from "../../components/vacations/VacationExportPreview";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";
import { sectorService } from "../../services/sectorService";
import { exportToExcel } from "../../utils/exportExcel";
import { exportToPdf } from "../../utils/exportPdf";

function VacationExportPage() {
  const [filters, setFilters] = useState({ status: "all" });
  const [workers, setWorkers] = useState([]);
  const [sectors, setSectors] = useState([]);
  const [data, setData] = useState([]);
  const [feedback, setFeedback] = useState(null);

  const columns = useMemo(
    () => [
      { header: "Trabalhador", accessor: (row) => row.workerName || row.workerId },
      { header: "Data de Início", accessor: "startDate" },
      { header: "Data de Fim", accessor: "endDate" },
      { header: "Dias Úteis", accessor: (row) => row.businessDays ?? "" },
      { header: "Feriados", accessor: (row) => row.holidayDays ?? "" },
      { header: "Fins de Semana", accessor: (row) => row.weekendDays ?? "" },
      { header: "Total de Dias", accessor: (row) => row.totalDays ?? "" },
      { header: "Estado", accessor: "status" },
      { header: "Aprovador", accessor: (row) => row.approverName || row.approverId || "-" },
    ],
    []
  );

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
        totalDays:
          record.totalDays ??
          (record.startDate && record.endDate
            ? Math.ceil((new Date(record.endDate) - new Date(record.startDate)) / (1000 * 60 * 60 * 24)) + 1
            : null),
      };
    });
    setData(decorated);
  };

  const handleExport = async (format) => {
    if (!data.length) {
      setFeedback("Carregue dados antes de exportar.");
      return;
    }
    try {
      if (format === "excel") {
        exportToExcel({
          fileName: "Pedidos_de_Ferias",
          columns,
          rows: data,
          sheetName: "Pedidos",
        });
        setFeedback(`Exportação Excel concluída (${data.length} registos).`);
      } else if (format === "pdf") {
        exportToPdf({
          title: "Pedidos de Férias",
          fileName: "Pedidos_de_Ferias.pdf",
          columns,
          rows: data,
        });
        setFeedback(`Exportação PDF concluída (${data.length} registos).`);
      }
    } catch (error) {
      setFeedback(error.message || "Falha ao exportar os dados.");
    }
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Exportar Pedidos de Férias"
        description="Selecione filtros, visualize os registos e exporte para Excel ou PDF."
        actions={
          <button
            type="button"
            className="px-4 py-2 rounded-lg bg-blue-600 text-white text-sm hover:bg-blue-700"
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
        <div className="bg-blue-50 border border-blue-200 text-blue-700 text-sm px-4 py-3 rounded-lg">
          {feedback}
        </div>
      )}

      <VacationExportPreview data={data} columns={columns} onExport={handleExport} />
    </div>
  );
}

export default VacationExportPage;
