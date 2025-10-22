import React, { useEffect, useState } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faUsers, faUmbrellaBeach, faCheckCircle, faScaleBalanced } from "@fortawesome/free-solid-svg-icons";
import PageHeader from "../../components/common/PageHeader";
import StatCard from "../../components/common/StatCard";
import { reportService } from "../../services/reportService";

function ReportsDashboardPage() {
  const [stats, setStats] = useState(null);
  const [tree, setTree] = useState({ workers: [], vacations: [] });

  useEffect(() => {
    const load = async () => {
      const [indicators, collections] = await Promise.all([
        reportService.dashboard(),
        reportService.list(),
      ]);
      setStats(indicators);
      setTree(collections);
    };
    load();
  }, []);

  const pendingTop = tree.vacations
    .filter((item) => item.status === "pending")
    .slice(0, 5);

  return (
    <div className="space-y-6">
      <PageHeader
        title="Relatórios e Indicadores"
        description="Monitorização executiva dos indicadores chave para a gestão de férias."
      />

      {stats ? (
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-4">
          <StatCard
            label="Trabalhadores"
            value={stats.totalWorkers}
            icon={<FontAwesomeIcon icon={faUsers} />}
            helper="Registados no sistema"
          />
          <StatCard
            label="Pedidos Pendentes"
            value={stats.pendingRequests}
            icon={<FontAwesomeIcon icon={faUmbrellaBeach} />}
            helper="Aguardam aprovação"
          />
          <StatCard
            label="Pedidos Aprovados"
            value={stats.approvedRequests}
            icon={<FontAwesomeIcon icon={faCheckCircle} />}
            helper="Ano corrente"
          />
          <StatCard
            label="Saldo Médio"
            value={`${stats.meanBalance} dias`}
            icon={<FontAwesomeIcon icon={faScaleBalanced} />}
            helper="Entre todos os trabalhadores"
          />
        </div>
      ) : (
        <p className="text-sm text-slate-500">A carregar indicadores...</p>
      )}

      <section className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-5">
          <h3 className="text-lg font-semibold text-slate-800 mb-3">Pedidos Pendentes</h3>
          {!pendingTop.length ? (
            <p className="text-sm text-slate-500">Todos os pedidos encontram-se tratados.</p>
          ) : (
            <ul className="space-y-3">
              {pendingTop.map((request) => (
                <li key={request.id} className="flex items-center justify-between text-sm">
                  <span>
                    {request.workerId} — {request.startDate} &rarr; {request.endDate}
                  </span>
                  <span className="text-xs text-slate-500">{request.status}</span>
                </li>
              ))}
            </ul>
          )}
        </div>
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-5">
          <h3 className="text-lg font-semibold text-slate-800 mb-3">Sectores</h3>
          <ul className="space-y-3 text-sm">
            {tree.sectors.map((sector) => (
              <li key={sector.id} className="flex items-center justify-between">
                <span>{sector.name}</span>
                <span className="text-xs text-slate-500">{sector.unit}</span>
              </li>
            ))}
          </ul>
        </div>
      </section>
    </div>
  );
}

export default ReportsDashboardPage;
