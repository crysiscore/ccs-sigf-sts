import React from "react";
import FormSection from "../common/FormSection";

function SectorForm({ value, onChange }) {
  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  return (
    <form className="space-y-6">
      <FormSection title="Dados do Sector">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Nome
          </label>
          <input
            type="text"
            value={value.name || ""}
            onChange={(event) => handleChange("name", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="Nome do sector"
            required
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Unidade
          </label>
          <input
            type="text"
            value={value.unit || ""}
            onChange={(event) => handleChange("unit", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="Unidade sanitária"
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Estado
          </label>
          <select
            value={value.isActive ? "active" : "inactive"}
            onChange={(event) => handleChange("isActive", event.target.value === "active")}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="active">Ativo</option>
            <option value="inactive">Inativo</option>
          </select>
        </div>
      </FormSection>
    </form>
  );
}

export default SectorForm;
