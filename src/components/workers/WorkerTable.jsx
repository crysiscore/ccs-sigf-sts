import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function WorkerTable({ workers, onSelect, onEdit, onDeactivate }) {
  if (!workers.length) {
    return (
      <p className="text-sm text-slate-500">
        Nenhum trabalhador encontrado com os filtros aplicados.
      </p>
    );
  }

  return (
    <div className="overflow-x-auto bg-white border border-slate-200 rounded-xl shadow-sm">
      <table className="min-w-full divide-y divide-slate-200">
        <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase tracking-wide">
          <tr>
            <th className="px-4 py-3 text-left">Nome</th>
            <th className="px-4 py-3 text-left">Sector</th>
            <th className="px-4 py-3 text-left">Unidade</th>
            <th className="px-4 py-3 text-left">Posição</th>
            <th className="px-4 py-3 text-left">Saldo</th>
            <th className="px-4 py-3 text-left">Estado</th>
            <th className="px-4 py-3 text-right">Ações</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100 text-sm">
          {workers.map((worker) => (
            <tr key={worker.id} className="hover:bg-slate-50">
              <td className="px-4 py-3 font-medium text-slate-800">
                <button
                  type="button"
                  className="hover:text-emerald-600"
                  onClick={() => onSelect?.(worker)}
                >
                  {worker.fullName}
                </button>
              </td>
              <td className="px-4 py-3">{worker.sectorName || worker.sectorId}</td>
              <td className="px-4 py-3">{worker.unit}</td>
              <td className="px-4 py-3">{worker.position}</td>
              <td className="px-4 py-3">
                <span className="font-semibold">{worker.vacationBalance}</span> dias
              </td>
              <td className="px-4 py-3">
                <EntityStatusBadge status={worker.status} />
              </td>
              <td className="px-4 py-3 text-right">
                <div className="inline-flex gap-2">
                  <button
                    type="button"
                    className="text-emerald-600 hover:text-emerald-700"
                    onClick={() => onEdit?.(worker)}
                  >
                    Editar
                  </button>
                  <button
                    type="button"
                    className="text-rose-500 hover:text-rose-600"
                    onClick={() => onDeactivate?.(worker)}
                  >
                    Desativar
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

export default WorkerTable;
