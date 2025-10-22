import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function SectorTable({ sectors, onEdit, onDeactivate }) {
  if (!sectors.length) {
    return <p className="text-sm text-slate-500">Nenhum sector registado.</p>;
  }

  return (
    <div className="overflow-x-auto bg-white border border-slate-200 rounded-xl shadow-sm">
      <table className="min-w-full divide-y divide-slate-200">
        <thead className="bg-slate-50 text-xs font-semibold text-slate-500 uppercase tracking-wide">
          <tr>
            <th className="px-4 py-3 text-left">Nome</th>
            <th className="px-4 py-3 text-left">Unidade</th>
            <th className="px-4 py-3 text-left">Estado</th>
            <th className="px-4 py-3 text-right">Ações</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-slate-100 text-sm">
          {sectors.map((sector) => (
            <tr key={sector.id} className="hover:bg-slate-50">
              <td className="px-4 py-3 font-medium text-slate-800">{sector.name}</td>
              <td className="px-4 py-3">{sector.unit}</td>
              <td className="px-4 py-3">
                <EntityStatusBadge status={sector.isActive ? "ativo" : "inativo"} />
              </td>
              <td className="px-4 py-3 text-right">
                <div className="inline-flex gap-2">
                  <button
                    type="button"
                    className="text-emerald-600 hover:text-emerald-700"
                    onClick={() => onEdit?.(sector)}
                  >
                    Editar
                  </button>
                  <button
                    type="button"
                    className="text-rose-500 hover:text-rose-600"
                    onClick={() => onDeactivate?.(sector)}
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

export default SectorTable;
