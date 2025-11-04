import React, { useCallback, useEffect, useMemo, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import { reportService } from "../../services/reportService";
import EntityStatusBadge from "../../components/common/EntityStatusBadge";

const buildMonthOptions = () => [
  { value: 1, label: "Janeiro" },
  { value: 2, label: "Fevereiro" },
  { value: 3, label: "Março" },
  { value: 4, label: "Abril" },
  { value: 5, label: "Maio" },
  { value: 6, label: "Junho" },
  { value: 7, label: "Julho" },
  { value: 8, label: "Agosto" },
  { value: 9, label: "Setembro" },
  { value: 10, label: "Outubro" },
  { value: 11, label: "Novembro" },
  { value: 12, label: "Dezembro" },
];

const currentDate = new Date();

const normalizeRequest = (request) => ({
  id: request.id,
  workerName: request.workerName || request.worker_name || "",
  startDate: request.startDate || request.start_date,
  endDate: request.endDate || request.end_date,
  status: request.status,
  businessDays: request.businessDays ?? request.business_days ?? null,
  approverName: request.approverName || request.approver_name || "",
  totalDays: request.totalDays ?? request.total_days ?? null,
});

function VacationMonthlyReportPage() {
  const [filters, setFilters] = useState({
    month: currentDate.getMonth() + 1,
    year: currentDate.getFullYear(),
  });
  const [report, setReport] = useState({
    requests: [],
    startDate: null,
    endDate: null,
  });
  const [loading, setLoading] = useState(false);
  const [feedback, setFeedback] = useState(null);

  const monthOptions = useMemo(buildMonthOptions, []);
  const yearOptions = useMemo(() => {
    const currentYear = currentDate.getFullYear();
    return Array.from({ length: 5 }, (_, index) => currentYear - index);
  }, []);

  const loadReport = useCallback(async () => {
    setLoading(true);
    setFeedback(null);
    try {
      const data = await reportService.vacationsMonthly(filters);
      setReport({
        requests: (data.requests || []).map(normalizeRequest),
        startDate: data.startDate,
        endDate: data.endDate,
        year: data.year,
        month: data.month,
      });
    } catch (error) {
      let message = error.message || "Não foi possível carregar o relatório mensal.";
      try {
        const parsed = JSON.parse(message);
        message = parsed.error || parsed.message || message;
      } catch (parseError) {
        // ignorar
      }
      setFeedback({ type: "error", message });
      setReport({ requests: [], startDate: null, endDate: null });
    } finally {
      setLoading(false);
    }
  }, [filters]);

  useEffect(() => {
    loadReport();
  }, [loadReport]);

  const pendingCount = report.requests.filter((item) => item.status === "pending").length;
  const approvedCount = report.requests.filter((item) => item.status === "approved").length;
  const rejectedCount = report.requests.filter((item) => item.status === "rejected").length;

  return (
    <div className="space-y-6">
      <PageHeader
        title="Relatório Mensal de Pedidos de Férias"
        description="Visualize todos os pedidos submetidos no período selecionado, com respetivos estados."
      />

      {feedback && (
        <div
          className={`px-4 py-3 rounded-lg text-sm ${
            feedback.type === "error"
              ? "bg-rose-50 border border-rose-200 text-rose-700"
              : "bg-blue-50 border border-blue-200 text-blue-700"
          }`}
        >
          {feedback.message}
        </div>
      )}

      <section className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Mês
            </label>
            <select
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
              value={filters.month}
              onChange={(event) =>
                setFilters((previous) => ({
                  ...previous,
                  month: Number(event.target.value),
                }))
              }
            >
              {monthOptions.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
              Ano
            </label>
            <select
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
              value={filters.year}
              onChange={(event) =>
                setFilters((previous) => ({
                  ...previous,
                  year: Number(event.target.value),
                }))
              }
            >
              {yearOptions.map((year) => (
                <option key={year} value={year}>
                  {year}
                </option>
              ))}
            </select>
          </div>
          <div className="flex items-end">
            <button
              type="button"
              className="px-4 py-2 rounded-lg bg-blue-600 text-white text-sm hover:bg-blue-700"
              onClick={loadReport}
              disabled={loading}
            >
              Atualizar
            </button>
          </div>
        </div>
        <div className="mt-4 text-xs text-slate-500">
          Período considerado: {report.startDate || "-"} até {report.endDate || "-"}
        </div>
      </section>

      <section className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-4">
          <p className="text-xs uppercase text-slate-500">Pendentes</p>
          <p className="text-2xl font-semibold text-slate-700">{pendingCount}</p>
        </div>
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-4">
          <p className="text-xs uppercase text-slate-500">Aprovados</p>
          <p className="text-2xl font-semibold text-slate-700">{approvedCount}</p>
        </div>
        <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-4">
          <p className="text-xs uppercase text-slate-500">Rejeitados</p>
          <p className="text-2xl font-semibold text-slate-700">{rejectedCount}</p>
        </div>
      </section>

      <section className="bg-white border border-slate-200 rounded-xl shadow-sm">
        {loading ? (
          <p className="px-6 py-4 text-sm text-slate-500">A carregar pedidos...</p>
        ) : report.requests.length === 0 ? (
          <p className="px-6 py-4 text-sm text-slate-500">
            Não existem pedidos de férias para o período selecionado.
          </p>
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-200 text-sm">
              <thead className="bg-slate-50 uppercase text-xs text-slate-500">
                <tr>
                  <th className="px-4 py-3 text-left font-semibold tracking-wide">Trabalhador</th>
                  <th className="px-4 py-3 text-left font-semibold tracking-wide">Período</th>
                  <th className="px-4 py-3 text-left font-semibold tracking-wide">Dias úteis</th>
                  <th className="px-4 py-3 text-left font-semibold tracking-wide">Estado</th>
                  <th className="px-4 py-3 text-left font-semibold tracking-wide">Aprovado por</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100 text-slate-600">
                {report.requests.map((request) => (
                  <tr key={request.id} className="hover:bg-slate-50">
                    <td className="px-4 py-3 font-medium text-slate-700">{request.workerName}</td>
                    <td className="px-4 py-3">
                      <div className="flex flex-col">
                        <span>{request.startDate}</span>
                        <span>{request.endDate}</span>
                      </div>
                    </td>
                    <td className="px-4 py-3">
                      {request.businessDays != null ? `${request.businessDays} dia(s)` : "-"}
                      {request.totalDays != null && (
                        <span className="block text-xs text-slate-400">
                          {request.totalDays} dia(s) corridos
                        </span>
                      )}
                    </td>
                    <td className="px-4 py-3">
                      <EntityStatusBadge status={request.status} />
                    </td>
                    <td className="px-4 py-3">{request.approverName || "—"}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </div>
  );
}

export default VacationMonthlyReportPage;
