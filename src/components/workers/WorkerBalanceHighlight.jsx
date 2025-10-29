import React from "react";
import EntityStatusBadge from "../common/EntityStatusBadge";

function WorkerBalanceHighlight({ workers, threshold }) {
  return (
    <div className="bg-white border border-emerald-100 rounded-xl shadow-sm p-6">
      <h3 className="text-lg font-semibold text-emerald-700">
        Trabalhadores com saldo de férias acima de {threshold} dias
      </h3>
      {!workers.length ? (
        <p className="text-sm text-slate-500 mt-3">Nenhum trabalhador dentro deste critério.</p>
      ) : (
        <ul className="mt-4 space-y-3">
          {workers.map((worker) => (
            <li
              key={worker.id}
              className="flex items-center justify-between bg-emerald-50 rounded-lg px-3 py-2"
            >
              <div>
                <p className="text-sm font-medium text-emerald-800">{worker.fullName}</p>
                <p className="text-xs text-emerald-600">{worker.position}</p>
                {worker.healthUnitName && (
                  <p className="text-xs text-emerald-500 mt-0.5">
                    {worker.healthUnitName}
                  </p>
                )}
              </div>
              <div className="flex items-center gap-3">
                <span className="text-sm font-semibold text-emerald-700">
                  {worker.vacationBalance} dias
                </span>
                <EntityStatusBadge status={worker.status} />
              </div>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

export default WorkerBalanceHighlight;
