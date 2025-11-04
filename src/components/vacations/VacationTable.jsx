import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

const canManageApproval = (role) => {
  const normalized = (role || "").toUpperCase();
  return normalized === "ADMIN" || normalized === "RH";
};

function VacationTable({ requests, onSelect, onApprove, onReject, currentRole }) {
  const allowApproval = canManageApproval(currentRole);

  if (!requests.length) {
    return (
      <p className="text-sm text-slate-500">
        Nenhum pedido de férias encontrado com os filtros aplicados.
      </p>
    );
  }

  return (
    <div className="overflow-x-auto bg-white border border-slate-200 rounded-xl shadow-sm">
      <table className="min-w-full divide-y divide-slate-200">
        <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase tracking-wide">
          <tr>
            <th className="px-4 py-3 text-left">Trabalhador</th>
            <th className="px-4 py-3 text-left">Período</th>
            <th className="px-4 py-3 text-left">Dias</th>
            <th className="px-4 py-3 text-left">Estado</th>
            <th className="px-4 py-3 text-left">Aprovador</th>
            <th className="px-4 py-3 text-right">Ações</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100 text-sm">
          {requests.map((request) => (
            <tr key={request.id} className="hover:bg-slate-50">
              <td className="px-4 py-3 font-medium text-slate-800">
                <button
                  type="button"
                  className="hover:text-blue-600"
                  onClick={() => onSelect?.(request)}
                >
                  {request.workerName || request.workerId}
                </button>
              </td>
              <td className="px-4 py-3">
                {request.startDate} &rarr; {request.endDate}
              </td>
              <td className="px-4 py-3">
                {request.businessDays != null ? `${request.businessDays} útil(eis)` : "-"}
                {request.holidayDays != null && (
                  <span className="block text-xs text-slate-400">
                    {request.holidayDays} feriado(s)
                  </span>
                )}
                {request.weekendDays != null && (
                  <span className="block text-xs text-slate-400">
                    {request.weekendDays} fim de semana
                  </span>
                )}
                {request.totalDays != null && (
                  <span className="block text-xs text-slate-400">
                    {request.totalDays} no total
                  </span>
                )}
              </td>
              <td className="px-4 py-3">
                <EntityStatusBadge status={request.status} />
              </td>
              <td className="px-4 py-3">{request.approverName || request.approverId || "-"}</td>
              <td className="px-4 py-3 text-right">
                <div className="inline-flex items-center gap-2">
                  {request.status === "pending" && allowApproval ? (
                    <>
                      <button
                        type="button"
                        className="text-blue-600 hover:text-blue-700"
                        onClick={() => onApprove?.(request)}
                      >
                        Aprovar
                      </button>
                      <button
                        type="button"
                        className="text-rose-500 hover:text-rose-600"
                        onClick={() => onReject?.(request)}
                      >
                        Rejeitar
                      </button>
                    </>
                  ) : null}
                  <button
                    type="button"
                    className="text-slate-500 hover:text-slate-700"
                    onClick={() => onSelect?.(request)}
                  >
                    Detalhes
                  </button>
                </div>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default VacationTable;
