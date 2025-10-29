import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function WorkerTable({ workers, onSelect, onEdit, onDeactivate, onActivate }) {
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
            <th className="px-4 py-3 text-left">Unidade Sanitária</th>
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
              <td className="px-4 py-3">
                {worker.healthUnitName || "—"}
              </td>
              <td className="px-4 py-3">{worker.position}</td>
              <td className="px-4 py-3">
                <span className="font-semibold">{worker.vacationBalance}</span> dias
              </td>
              <td className="px-4 py-3">
                <EntityStatusBadge status={worker.status} />
              </td>
              <td className="px-4 py-3 text-right">
                <div className="inline-flex gap-2 justify-end">
                  <button
                    type="button"
                    className="inline-flex items-center gap-1 rounded-full border border-emerald-200 bg-emerald-50 px-3 py-1.5 text-xs font-semibold text-emerald-700 transition hover:bg-emerald-100 hover:border-emerald-300"
                    onClick={() => onEdit?.(worker)}
                    title="Editar trabalhador"
                  >
                    <span className="inline-block h-2 w-2 rounded-full bg-emerald-500" />
                    Editar
                  </button>
                  {((worker.status || "").toLowerCase() === "active" && onDeactivate) ? (
                    <button
                      type="button"
                      className="inline-flex items-center gap-1 rounded-full border border-rose-200 bg-rose-50 px-3 py-1.5 text-xs font-semibold text-rose-600 transition hover:bg-rose-100 hover:border-rose-300"
                      onClick={() => onDeactivate(worker)}
                      title="Desativar trabalhador"
                    >
                      <span className="inline-block h-2 w-2 rounded-full bg-rose-500" />
                      Desativar
                    </button>
                  ) : null}
                  {((worker.status || "").toLowerCase() !== "active" && onActivate) ? (
                    <button
                      type="button"
                      className="inline-flex items-center gap-1 rounded-full border border-sky-200 bg-sky-50 px-3 py-1.5 text-xs font-semibold text-sky-600 transition hover:bg-sky-100 hover:border-sky-300"
                      onClick={() => onActivate(worker)}
                      title="Ativar trabalhador"
                    >
                      <span className="inline-block h-2 w-2 rounded-full bg-sky-500" />
                      Ativar
                    </button>
                  ) : null}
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
