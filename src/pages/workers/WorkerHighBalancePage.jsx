import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import WorkerBalanceHighlight from "../../components/workers/WorkerBalanceHighlight";
import { workerService } from "../../services/workerService";
import { settingsService } from "../../services/settingsService";
import { exportToExcel } from "../../utils/exportExcel";

function WorkerHighBalancePage() {
  const [workers, setWorkers] = useState([]);
  const [threshold, setThreshold] = useState(15);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const load = async () => {
      setLoading(true);
      try {
        const settings = await settingsService.getSettings();
        const resolvedThreshold = Number(settings?.highBalanceThreshold) || 15;
        setThreshold(resolvedThreshold);
        const highBalanceWorkers = await workerService.listWithHighBalance(resolvedThreshold);
        setWorkers(highBalanceWorkers);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, []);

  const handleExport = () => {
    exportToExcel({
      fileName: "Trabalhadores_Saldo_Elevado",
      columns: [
        { header: "Nome", accessor: "fullName" },
        { header: "Função", accessor: "position" },
        { header: "Saldo de Férias (dias)", accessor: (row) => row.vacationBalance ?? 0 },
        { header: "Estado", accessor: "status" },
      ],
      rows: workers,
    });
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Saldo de Férias Elevado"
        description="Monitoriza trabalhadores com acumulado de férias acima do limite definido em configuração."
        actions={
          <button
            type="button"
            className="px-4 py-2 rounded-lg border border-emerald-200 text-emerald-700 text-sm hover:bg-emerald-50 disabled:opacity-50 disabled:cursor-not-allowed"
            onClick={handleExport}
            disabled={!workers.length}
          >
            Exportar Excel
          </button>
        }
      />

      {loading ? (
        <p className="text-sm text-slate-500">A carregar dados...</p>
      ) : (
        <WorkerBalanceHighlight workers={workers} threshold={threshold} />
      )}
    </div>
  );
}

export default WorkerHighBalancePage;
