import React from "react";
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
}) {
  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  return (
    <div className="space-y-6">
      <FormSection title="Pedido de Férias">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Trabalhador
          </label>
          <select
            value={value.workerId || ""}
            onChange={(event) => handleChange("workerId", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            disabled={disabled}
            required
          >
            <option value="">Selecione um trabalhador</option>
            {workers.map((worker) => (
              <option key={worker.id} value={worker.id}>
                {worker.fullName}
              </option>
            ))}
          </select>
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
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Data de Início
          </label>
          <input
            type="date"
            value={value.startDate || ""}
            onChange={(event) => handleChange("startDate", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            disabled={disabled}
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
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Data de Fim
          </label>
          <input
            type="date"
            value={value.endDate || ""}
            onChange={(event) => handleChange("endDate", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            disabled={disabled}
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
