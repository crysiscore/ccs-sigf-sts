import React, { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import WorkerSummaryCard from "../../components/workers/WorkerSummaryCard";
import VacationHistoryList from "../../components/vacations/VacationHistoryList";
import { workerService } from "../../services/workerService";
import { vacationService } from "../../services/vacationService";
import { sectorService } from "../../services/sectorService";

function WorkerDetailPage() {
  const navigate = useNavigate();
  const { workerId } = useParams();
  const [worker, setWorker] = useState(null);
  const [history, setHistory] = useState([]);
  const [loading, setLoading] = useState(false);
  const [sectorName, setSectorName] = useState(null);

  useEffect(() => {
    const load = async () => {
      if (!workerId) return;
      setLoading(true);
      try {
        const [record, vacations, sectors] = await Promise.all([
          workerService.findById(workerId),
          vacationService.history(workerId),
          sectorService.list(),
        ]);
        const sector = sectors.find((item) => item.id === record.sectorId);
        setSectorName(sector?.name);
        setWorker({ ...record, sectorName: sector?.name });
        setHistory(vacations);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [workerId]);

  const actions = (
    <button
      type="button"
      className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
      onClick={() => navigate(`/workers/${workerId}/edit`)}
    >
      Editar Dados
    </button>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title="Detalhes do Trabalhador"
        description="Consulte os dados principais e o histórico de férias."
        actions={actions}
      />

      {loading ? (
        <p className="text-sm text-slate-500">A carregar dados...</p>
      ) : (
        <>
          <WorkerSummaryCard worker={worker} />
          <section>
            <h2 className="text-lg font-semibold text-slate-800 mb-3">Histórico de Férias</h2>
            <VacationHistoryList requests={history} />
          </section>
        </>
      )}
    </div>
  );
}

export default WorkerDetailPage;
