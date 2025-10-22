import React, { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import VacationHistoryList from "../../components/vacations/VacationHistoryList";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";

function VacationHistoryPage() {
  const { workerId } = useParams();
  const [history, setHistory] = useState([]);
  const [workerName, setWorkerName] = useState("");

  useEffect(() => {
    const load = async () => {
      const [records, worker] = await Promise.all([
        vacationService.history(workerId),
        workerService.findById(workerId),
      ]);
      setWorkerName(worker.fullName);
      setHistory(records);
    };
    load();
  }, [workerId]);

  return (
    <div className="space-y-6">
      <PageHeader
        title={`Histórico de Férias — ${workerName}`}
        description="Pedidos submetidos, aprovados, rejeitados ou anulados para o trabalhador selecionado."
      />
      <VacationHistoryList requests={history} />
    </div>
  );
}

export default VacationHistoryPage;
