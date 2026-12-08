import React, { useEffect, useMemo, useState } from "react";
import FormSection from "../common/FormSection";

function VacationForm({
  value,
  onChange,
  workers,
  disabled = false,
  dayInfo,
  calculating = false,
  calcError,
  selectedWorker,
  originalStartDate,
}) {
  const [workerQuery, setWorkerQuery] = useState("");
  const [showWorkerList, setShowWorkerList] = useState(false);
  const currentYear = new Date().getUTCFullYear();
  const minDate = `${currentYear}-01-01`;
  const maxDate = `${currentYear}-12-31`;

  const filteredWorkers = useMemo(() => {
    const term = workerQuery.trim().toLowerCase();
    if (!term) return workers;
    return workers.filter((worker) => worker.fullName.toLowerCase().includes(term));
  }, [workerQuery, workers]);

  useEffect(() => {
    if (!value.workerId) {
      setWorkerQuery("");
      return;
    }
    const selected = workers.find((worker) => String(worker.id) === String(value.workerId));
    if (selected) {
      setWorkerQuery(selected.fullName);
    }
  }, [value.workerId, workers]);

  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  return (
    <div className="space-y-6">
      <FormSection title="Pedido de Férias">
        <div className="relative">
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Trabalhador
          </label>
          <input
            type="text"
            value={workerQuery}
            onChange={(event) => {
              setWorkerQuery(event.target.value);
              setShowWorkerList(true);
            }}
            onFocus={() => setShowWorkerList(true)}
            onBlur={() => setTimeout(() => setShowWorkerList(false), 150)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            placeholder="Pesquisar por nome"
            disabled={disabled}
            autoComplete="off"
          />
          {showWorkerList && !disabled && (
            <div className="absolute z-20 mt-1 w-full max-h-48 overflow-y-auto bg-white border border-slate-200 rounded-lg shadow-lg">
              {filteredWorkers.length ? (
                filteredWorkers.map((worker) => (
                  <button
                    type="button"
                    key={worker.id}
                    className="w-full text-left px-3 py-2 text-sm hover:bg-blue-50"
                    onMouseDown={(event) => {
                      event.preventDefault();
                      handleChange("workerId", worker.id);
                      setWorkerQuery(worker.fullName);
                      setShowWorkerList(false);
                    }}
                  >
                    {worker.fullName}
                  </button>
                ))
              ) : (
                <p className="px-3 py-2 text-sm text-slate-500">Nenhum trabalhador encontrado.</p>
              )}
            </div>
          )}
          <input type="hidden" value={value.workerId || ""} required />
          {selectedWorker && (
            <p className="text-xs text-slate-500 mt-1">
              Saldo disponível:{" "}
              <span className="font-semibold text-slate-700">
                {Number(selectedWorker.vacationBalance || 0)} dia(s)
              </span>
            </p>
          )}
        </div>
        <div>
          <label htmlFor="vacation-start-date" className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Data de Início
          </label>
          <input
            id="vacation-start-date"
            type="date"
            value={value.startDate || ""}
            onChange={(event) => handleChange("startDate", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            disabled={disabled}
            min={originalStartDate && originalStartDate < minDate ? originalStartDate : minDate}
            max={originalStartDate && originalStartDate > maxDate ? originalStartDate : maxDate}
            required
          />
          {calculating ? (
            <p className="text-xs text-slate-500 mt-1">A calcular dias úteis…</p>
          ) : calcError ? (
            <p className="text-xs text-rose-600 mt-1">{calcError}</p>
          ) : dayInfo?.businessDays != null ? (
            <p className="text-xs text-slate-500 mt-1">
              Dias úteis:{" "}
              <span className="font-semibold text-slate-700">{dayInfo.businessDays}</span>
              {" "}— Feriados:{" "}
              <span className="font-semibold text-slate-700">{dayInfo.holidayDays ?? 0}</span>
              {" "}— Fins de semana:{" "}
              <span className="font-semibold text-slate-700">{dayInfo.weekendDays ?? 0}</span>
              {" "}— Período total:{" "}
              <span className="font-semibold text-slate-700">
                {dayInfo.totalDays ?? "-"}
              </span>{" "}
              dia(s)
            </p>
          ) : null}
        </div>
        <div>
          <label htmlFor="vacation-end-date" className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Data de Fim
          </label>
          <input
            id="vacation-end-date"
            type="date"
            value={value.endDate || ""}
            onChange={(event) => handleChange("endDate", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            disabled={disabled}
            min={value.startDate || minDate}
            required
          />
        </div>
        <div className="md:col-span-2">
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Observações
          </label>
          <textarea
            rows={3}
            value={value.notes || ""}
            onChange={(event) => handleChange("notes", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            placeholder="Regra de sobreposição, motivos adicionais ou contactos."
            disabled={disabled}
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Estado
          </label>
          <input
            type="text"
            value={value.status || "pending"}
            readOnly
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm bg-slate-100 text-slate-600"
          />
        </div>
      </FormSection>
    </div>
  );
}

export default VacationForm;
