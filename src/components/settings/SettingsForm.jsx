import React from "react";
import FormSection from "../common/FormSection";

function SettingsForm({ value, onChange }) {
  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  return (
    <form className="space-y-6">
      <FormSection title="Parâmetros Gerais">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Limite para saldo elevado (dias)
          </label>
          <input
            type="number"
            min={0}
            value={value.highBalanceThreshold || 0}
            onChange={(event) => handleChange("highBalanceThreshold", Number(event.target.value))}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Ano de referência
          </label>
          <input
            type="date"
            value={value.leaveYearStart || ""}
            onChange={(event) => handleChange("leaveYearStart", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          />
        </div>
      </FormSection>
      <FormSection title="Notificações">
        <div className="md:col-span-2 flex items-center gap-3">
          <input
            id="notifyPending"
            type="checkbox"
            checked={value.notifyPending || false}
            onChange={(event) => handleChange("notifyPending", event.target.checked)}
            className="w-5 h-5 text-emerald-600 border-slate-300 rounded"
          />
          <label htmlFor="notifyPending" className="text-sm text-slate-600">
            Enviar notificações automáticas para pedidos pendentes
          </label>
        </div>
        <div className="md:col-span-2 flex items-center gap-3">
          <input
            id="notifyUpcoming"
            type="checkbox"
            checked={value.notifyUpcoming || false}
            onChange={(event) => handleChange("notifyUpcoming", event.target.checked)}
            className="w-5 h-5 text-emerald-600 border-slate-300 rounded"
          />
          <label htmlFor="notifyUpcoming" className="text-sm text-slate-600">
            Alertar supervisores sobre férias próximas dos subordinados
          </label>
        </div>
      </FormSection>
    </form>
  );
}

export default SettingsForm;
