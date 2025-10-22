import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import VacationTable from "../../components/vacations/VacationTable";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";

function VacationApprovalsPage() {
  const [requests, setRequests] = useState([]);
  const [workers, setWorkers] = useState([]);

  useEffect(() => {
    const load = async () => {
      const [pending, workerRecords] = await Promise.all([
        vacationService.list({ status: "pending" }),
        workerService.list(),
      ]);
      setWorkers(workerRecords);
      const decorated = pending.map((request) => {
        const worker = workerRecords.find((item) => item.id === request.workerId);
        return {
          ...request,
          workerName: worker ? worker.fullName : request.workerId,
        };
      });
      setRequests(decorated);
    };
    load();
  }, []);

  const handleApprove = async (request) => {
    await vacationService.approve(request.id, "usr-002");
    setRequests((current) => current.filter((item) => item.id !== request.id));
  };

  const handleReject = async (request) => {
    await vacationService.reject(request.id, "usr-002", "Rejeitado no ecrã de aprovações");
    setRequests((current) => current.filter((item) => item.id !== request.id));
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Aprovação de Pedidos"
        description="Filtra pedidos pendentes por perfil autorizado para aprovação."
      />
      <VacationTable
        requests={requests}
        onApprove={handleApprove}
        onReject={handleReject}
        onSelect={() => {}}
      />
    </div>
  );
}

export default VacationApprovalsPage;
