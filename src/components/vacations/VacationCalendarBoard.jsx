import React, { useMemo } from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

const monthNames = [
  "Janeiro",
  "Fevereiro",
  "Março",
  "Abril",
  "Maio",
  "Junho",
  "Julho",
  "Agosto",
  "Setembro",
  "Outubro",
  "Novembro",
  "Dezembro",
];

const formatStatusLabel = (status) => {
  switch ((status || "").toUpperCase()) {
    case "APPROVED":
      return "Aprovado";
    case "PENDING":
      return "Pendente";
    case "CANCELLED":
      return "Cancelado";
    case "REJECTED":
      return "Rejeitado";
    default:
      return status || "-";
  }
};

function VacationCalendarBoard({ events }) {
  const grouped = useMemo(() => {
    return events.reduce((accumulator, event) => {
      const monthIndex = new Date(event.start).getMonth();
      const key = `${monthIndex}-${new Date(event.start).getFullYear()}`;
      if (!accumulator[key]) {
        accumulator[key] = {
          label: `${monthNames[monthIndex]} ${new Date(event.start).getFullYear()}`,
          items: [],
        };
      }
      accumulator[key].items.push(event);
      return accumulator;
    }, {});
  }, [events]);

  const monthKeys = Object.keys(grouped);

  if (!monthKeys.length) {
    return <p className="text-sm text-slate-500">Não existem eventos de férias no período selecionado.</p>;
  }

  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
      {monthKeys.map((key) => (
        <div key={key} className="border border-slate-200 bg-white rounded-xl shadow-sm p-4">
          <h3 className="text-sm font-semibold text-slate-600 uppercase">
            {grouped[key].label}
          </h3>
          <ul className="mt-3 space-y-3">
            {grouped[key].items.map((event) => (
              <li
                key={event.id}
                className="flex items-center justify-between bg-slate-50 rounded-lg px-3 py-2"
              >
                <div>
                  <p className="text-sm font-medium text-slate-700">
                    {`${formatStatusLabel(event.status)} — ${event.start} → ${event.end}`}
                  </p>
                  <p className="text-xs text-slate-500">
                    Trabalhador: {event.workerName || event.workerId}
                  </p>
                </div>
                <EntityStatusBadge status={event.status} />
              </li>
            ))}
          </ul>
        </div>
      ))}
    </div>
  );
}

export default VacationCalendarBoard;
