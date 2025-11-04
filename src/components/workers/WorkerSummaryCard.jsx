import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function WorkerSummaryCard({ worker, onEdit }) {
  if (!worker) {
    return null;
  }

  return (
    <div className="bg-white border border-slate-200 rounded-xl shadow-sm p-5">
      <div className="flex items-start justify-between">
        <div>
          <h3 className="text-xl font-semibold text-slate-800">{worker.fullName}</h3>
          <p className="text-sm text-slate-500 mt-1">{worker.position}</p>
        </div>
        <EntityStatusBadge status={worker.status} />
      </div>
      <dl className="grid grid-cols-1 md:grid-cols-3 gap-4 text-sm mt-4">
        <div>
          <dt className="text-slate-500 uppercase text-xs">Sector</dt>
          <dd className="text-slate-800">{worker.sectorName || worker.sectorId}</dd>
        </div>
        <div>
          <dt className="text-slate-500 uppercase text-xs">Unidade Sanitária</dt>
          <dd className="text-slate-800">
            {worker.healthUnitName || "—"}
          </dd>
        </div>
        <div>
          <dt className="text-slate-500 uppercase text-xs">Saldo</dt>
          <dd className="text-slate-800 font-semibold">{worker.vacationBalance} dias</dd>
        </div>
        <div>
          <dt className="text-slate-500 uppercase text-xs">Supervisor</dt>
          <dd className="text-slate-800">{worker.supervisorName || (worker.supervisorId ? `#${String(worker.supervisorId).slice(0, 8)}` : '—')}</dd>
        </div>
      </dl>
      {onEdit && (
        <button
          type="button"
          className="mt-4 inline-flex items-center px-3 py-2 bg-blue-600 text-white text-sm rounded-lg hover:bg-blue-700 transition"
          onClick={() => onEdit(worker)}
        >
          Editar Dados
        </button>
      )}
    </div>
  );
}

export default WorkerSummaryCard;
