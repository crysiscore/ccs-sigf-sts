import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import VacationTable from "../../components/vacations/VacationTable";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";
import { useAuth } from "../../context/AuthContext.jsx";
import { exportToExcel } from "../../utils/exportExcel";

function VacationApprovalsPage() {
  const { user } = useAuth();
  const currentUserId = user?.id || null;
  const [requests, setRequests] = useState([]);

  useEffect(() => {
    const load = async () => {
      const [pending, workerRecords] = await Promise.all([
        vacationService.list({ status: "pending" }),
        workerService.list(),
      ]);
      const decorated = pending.map((request) => {
        const worker = workerRecords.find((item) => item.id === request.workerId);
        return {
          ...request,
          workerName: worker ? worker.fullName : request.workerId,
          totalDays:
            request.totalDays ??
            (request.startDate && request.endDate
              ? Math.ceil(
                  (new Date(request.endDate) - new Date(request.startDate)) /
                    (1000 * 60 * 60 * 24)
                ) + 1
              : null),
          businessDays: request.businessDays ?? null,
          holidayDays: request.holidayDays ?? null,
          weekendDays: request.weekendDays ?? null,
        };
      });
      setRequests(decorated);
    };
    load();
  }, []);

  const handleApprove = async (request) => {
    await vacationService.approve(request.id, currentUserId);
    setRequests((current) => current.filter((item) => item.id !== request.id));
  };

  const handleReject = async (request) => {
    await vacationService.reject(request.id, "Rejeitado no ecrã de aprovações");
    setRequests((current) => current.filter((item) => item.id !== request.id));
  };

  const handleExport = () => {
    exportToExcel({
      fileName: "Aprovacoes_Pedidos_de_Ferias",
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

  return (
    <div className="space-y-6">
      <PageHeader
        title="Aprovação de Pedidos"
        description="Filtra pedidos pendentes por perfil autorizado para aprovação."
        actions={
          <button
            type="button"
            className="px-4 py-2 rounded-lg border border-blue-200 text-blue-700 text-sm hover:bg-blue-50 disabled:opacity-50 disabled:cursor-not-allowed"
            onClick={handleExport}
            disabled={!requests.length}
          >
            Exportar Excel
          </button>
        }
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
