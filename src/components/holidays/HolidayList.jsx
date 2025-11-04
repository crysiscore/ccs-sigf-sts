import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function HolidayList({ holidays, onEdit, onToggleActive, loading }) {
  if (loading) {
    return <p className="text-sm text-slate-500">A carregar feriados...</p>;
  }

  if (!holidays.length) {
    return <p className="text-sm text-slate-500">Ainda não existem feriados registados.</p>;
  }

  return (
    <div className="overflow-x-auto border border-slate-200 rounded-xl shadow-sm bg-white">
      <table className="min-w-full divide-y divide-slate-200 text-sm">
        <thead className="bg-slate-50 uppercase text-xs text-slate-500">
          <tr>
            <th className="px-4 py-3 text-left font-semibold tracking-wide">Data</th>
            <th className="px-4 py-3 text-left font-semibold tracking-wide">Descrição</th>
            <th className="px-4 py-3 text-left font-semibold tracking-wide">Estado</th>
            <th className="px-4 py-3 text-left font-semibold tracking-wide">Ações</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100 text-slate-600">
          {holidays.map((holiday) => (
            <tr key={holiday.id} className="hover:bg-slate-50">
              <td className="px-4 py-3 whitespace-nowrap font-medium text-slate-700">
                {holiday.date}
              </td>
              <td className="px-4 py-3">
                {holiday.description || <span className="text-slate-400">Sem descrição</span>}
              </td>
              <td className="px-4 py-3">
                <EntityStatusBadge status={holiday.isActive ? "ativo" : "inativo"} />
              </td>
              <td className="px-4 py-3 space-x-2">
                <button
                  type="button"
                  className="text-xs px-3 py-1 rounded-full border border-slate-200 hover:bg-slate-100"
                  onClick={() => onEdit(holiday)}
                >
                  Editar
                </button>
                <button
                  type="button"
                  className={`text-xs px-3 py-1 rounded-full border ${
                    holiday.isActive
                      ? "border-rose-200 text-rose-600 hover:bg-rose-50"
                      : "border-blue-200 text-blue-600 hover:bg-blue-50"
                  }`}
                  onClick={() => onToggleActive(holiday)}
                >
                  {holiday.isActive ? "Desativar" : "Reativar"}
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

export default HolidayList;
