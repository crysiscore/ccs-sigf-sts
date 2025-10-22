import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function VacationHistoryList({ requests }) {
  if (!requests.length) {
    return (
      <p className="text-sm text-slate-500">
        Nenhum registo de férias encontrado para este trabalhador.
      </p>
    );
  }

  return (
    <div className="space-y-3">
      {requests.map((request) => (
        <div
          key={request.id}
          className="border border-slate-200 bg-white rounded-xl shadow-sm px-4 py-3 flex flex-wrap items-center gap-4"
        >
          <div className="flex-1">
            <p className="text-sm font-semibold text-slate-700">
              {request.startDate} &rarr; {request.endDate}
            </p>
            <p className="text-xs text-slate-500 mt-1">{request.notes || "Sem observações."}</p>
          </div>
          <div className="text-sm text-slate-600">
            {request.totalDays ? `${request.totalDays} dias` : "Dias não calculados"}
          </div>
          <EntityStatusBadge status={request.status} />
        </div>
      ))}
    </div>
  );
}

export default VacationHistoryList;
