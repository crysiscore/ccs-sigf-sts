import React from "react";
import FormSection from "../common/FormSection";

function HolidayForm({
  value,
  onChange,
  onSubmit,
  mode = "create",
  submitting = false,
  onCancel,
}) {
  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  return (
    <form
      className="space-y-4"
      onSubmit={onSubmit}
    >
      <FormSection title={mode === "edit" ? "Editar Feriado" : "Novo Feriado"}>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Data do Feriado
          </label>
          <input
            type="date"
            value={value.date || ""}
            onChange={(event) => handleChange("date", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            required
            disabled={submitting}
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Descrição
          </label>
          <input
            type="text"
            value={value.description || ""}
            onChange={(event) => handleChange("description", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-blue-400"
            placeholder="Ex.: Independência, Dia da Paz..."
            disabled={submitting}
          />
        </div>
        <div className="flex items-center space-x-2">
          <input
            id="holiday-is-active"
            type="checkbox"
            checked={value.isActive ?? true}
            onChange={(event) => handleChange("isActive", event.target.checked)}
            className="h-4 w-4 text-blue-500 border-slate-300 rounded"
            disabled={submitting}
          />
          <label htmlFor="holiday-is-active" className="text-sm text-slate-600">
            Feriado ativo
          </label>
        </div>
        <div className="flex items-center gap-2 pt-2">
          <button
            type="submit"
            className="px-4 py-2 bg-blue-600 text-white text-sm rounded-lg hover:bg-blue-700"
            disabled={submitting}
          >
            {mode === "edit" ? "Guardar Alterações" : "Adicionar Feriado"}
          </button>
          {mode === "edit" && (
            <button
              type="button"
              onClick={onCancel}
              className="px-4 py-2 border border-slate-200 text-sm rounded-lg hover:bg-slate-100"
              disabled={submitting}
            >
              Cancelar
            </button>
          )}
        </div>
      </FormSection>
    </form>
  );
}

export default HolidayForm;
