import React from "react";
import EmptyState from "../common/EmptyState";

function VacationExportPreview({ data, onExport }) {
  if (!data.length) {
    return (
      <EmptyState
        title="Sem dados para exportar"
        description="Aplique filtros e carregue os dados antes de proceder à exportação."
      />
    );
  }

  return (
    <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-6">
      <div className="flex items-center justify-between mb-4">
        <div>
          <h3 className="text-lg font-semibold text-slate-700">Pré-visualização</h3>
          <p className="text-xs text-slate-500">
            Serão exportados {data.length} registos para o formato selecionado.
          </p>
        </div>
        <div className="flex gap-2">
          <button
            type="button"
            onClick={() => onExport("excel")}
            className="px-3 py-2 bg-emerald-600 text-white text-sm rounded-lg hover:bg-emerald-700 transition"
          >
            Exportar para Excel
          </button>
          <button
            type="button"
            onClick={() => onExport("pdf")}
            className="px-3 py-2 bg-slate-700 text-white text-sm rounded-lg hover:bg-slate-800 transition"
          >
            Exportar para PDF
          </button>
        </div>
      </div>
      <div className="max-h-64 overflow-y-auto border border-slate-100 rounded-lg">
        <table className="min-w-full text-sm">
          <thead className="bg-slate-50 text-xs uppercase text-slate-500">
            <tr>
              <th className="px-3 py-2 text-left">Trabalhador</th>
              <th className="px-3 py-2 text-left">Início</th>
              <th className="px-3 py-2 text-left">Fim</th>
              <th className="px-3 py-2 text-left">Estado</th>
              <th className="px-3 py-2 text-left">Aprovador</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {data.map((item) => (
              <tr key={item.id}>
                <td className="px-3 py-2">{item.workerName || item.workerId}</td>
                <td className="px-3 py-2">{item.startDate}</td>
                <td className="px-3 py-2">{item.endDate}</td>
                <td className="px-3 py-2">{item.status}</td>
                <td className="px-3 py-2">{item.approverName || item.approverId || "-"}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

export default VacationExportPreview;
