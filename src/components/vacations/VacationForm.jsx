import React from "react";
import FormSection from "../common/FormSection";

function VacationForm({ value, onChange, workers, disabled = false }) {
  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  return (
    <form className="space-y-6">
      <FormSection title="Pedido de Férias">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Trabalhador
          </label>
          <select
            value={value.workerId || ""}
            onChange={(event) => handleChange("workerId", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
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
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Data de Início
          </label>
          <input
            type="date"
            value={value.startDate || ""}
            onChange={(event) => handleChange("startDate", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            disabled={disabled}
            required
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Data de Fim
          </label>
          <input
            type="date"
            value={value.endDate || ""}
            onChange={(event) => handleChange("endDate", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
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
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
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
    </form>
  );
}

export default VacationForm;
