import React from "react";

function WorkerFilters({ filters, onChange, sectors, healthUnits = [] }) {
  const availableUnits = Array.isArray(healthUnits) ? healthUnits : [];
  return (
    <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-4 mb-6">
      <div className="grid grid-cols-1 md:grid-cols-5 gap-4">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Pesquisa
          </label>
          <input
            type="text"
            value={filters.search || ""}
            onChange={(event) => onChange({ search: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="Nome ou posição"
          />
        </div>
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
            Estado
          </label>
          <select
            value={filters.status || "all"}
            onChange={(event) => onChange({ status: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="all">Todos</option>
            <option value="active">Ativo</option>
            <option value="inactive">Inativo</option>
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Unidade Sanitária
          </label>
          <select
            value={filters.healthUnitId || "all"}
            onChange={(event) => onChange({ healthUnitId: event.target.value })}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="all">Todas</option>
            {availableUnits.map((unit) => (
              <option key={unit.id} value={unit.id}>
                {unit.name}
              </option>
            ))}
          </select>
        </div>
      </div>
    </div>
  );
}

export default WorkerFilters;
