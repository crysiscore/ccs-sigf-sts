import React from "react";

function ReportFilters({ filters, onChange, sectors }) {
  return (
    <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-4 mb-6">
      <div className="grid grid-cols-1 md:grid-cols-5 gap-4">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Sector
          </label>
          <select
            value={filters.sectorId || "all"}
            onChange={(event) => onChange({ sectorId: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="all">Todos</option>
            {sectors.map((sector) => (
              <option key={sector.id} value={sector.id}>
                {sector.name}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Ano
          </label>
          <input
            type="number"
            value={filters.year || new Date().getFullYear()}
            onChange={(event) => onChange({ year: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Tipo de Relatório
          </label>
          <select
            value={filters.type || "operacional"}
            onChange={(event) => onChange({ type: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="operacional">Operacional</option>
            <option value="analitico">Analítico</option>
            <option value="conformidade">Conformidade</option>
          </select>
        </div>
      </div>
    </div>
  );
}

export default ReportFilters;
