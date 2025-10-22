import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import WorkerBalanceHighlight from "../../components/workers/WorkerBalanceHighlight";
import { workerService } from "../../services/workerService";
import { settingsService } from "../../services/settingsService";

function WorkerHighBalancePage() {
  const [workers, setWorkers] = useState([]);
  const [threshold, setThreshold] = useState(25);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const load = async () => {
      setLoading(true);
      try {
        const [settings, highBalanceWorkers] = await Promise.all([
          settingsService.getSettings(),
          workerService.listWithHighBalance(),
        ]);
        if (settings?.highBalanceThreshold) {
          setThreshold(settings.highBalanceThreshold);
        }
        setWorkers(highBalanceWorkers);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, []);

  return (
    <div className="space-y-6">
      <PageHeader
        title="Saldo de Férias Elevado"
        description="Monitoriza trabalhadores com acumulado de férias acima do limite definido em configuração."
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
