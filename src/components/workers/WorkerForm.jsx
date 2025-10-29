import React from "react";
import FormSection from "../common/FormSection";

function WorkerForm({
  value,
  onChange,
  sectors,
  healthUnits = [],
  supervisors = [],
  currentRole,
  supervisorDisplayName,
}) {
  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  const isSupervisorRole = currentRole === "SUPERVISOR";
  const hasSupervisorOptions =
    Array.isArray(supervisors) && supervisors.length > 0 && !isSupervisorRole;
  const availableHealthUnits = Array.isArray(healthUnits) ? healthUnits : [];

  return (
    <form className="space-y-6">
      <FormSection title="Dados Pessoais">
        <div className="col-span-2">
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Nome Completo
          </label>
          <input
            type="text"
            value={value.fullName || ""}
            onChange={(event) => handleChange("fullName", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="Nome Completo"
            required
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Unidade Sanitária
          </label>
          <select
            value={value.healthUnitId || ""}
            onChange={(event) =>
              handleChange(
                "healthUnitId",
                event.target.value ? Number(event.target.value) : ""
              )
            }
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            required
            disabled={!availableHealthUnits.length}
          >
            <option value="">Selecione uma unidade</option>
            {availableHealthUnits.map((unit) => (
              <option key={unit.id} value={unit.id}>
                {unit.name}
              </option>
            ))}
          </select>
          {!availableHealthUnits.length && (
            <p className="text-xs text-rose-500 mt-1">
              Nenhuma unidade sanitária disponível. Contacte o administrador.
            </p>
          )}
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Posição
          </label>
          <input
            type="text"
            value={value.position || ""}
            onChange={(event) => handleChange("position", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="Posição"
          />
        </div>
      </FormSection>

      <FormSection title="Vinculação">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Sector de Trabalho
          </label>
          <select
            value={value.sectorId || ""}
            onChange={(event) => handleChange("sectorId", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            required
          >
            <option value="">Selecione um sector</option>
            {sectors.map((sector) => (
              <option key={sector.id} value={sector.id}>
                {sector.name}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Saldo de Férias
          </label>
          <input
            type="number"
            min={0}
            value={value.vacationBalance || 0}
            onChange={(event) =>
              handleChange("vacationBalance", Number(event.target.value))
            }
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Supervisor
          </label>
          {isSupervisorRole ? (
            <input
              type="text"
              value={
                supervisorDisplayName ||
                value.supervisorId ||
                "Supervisor não associado"
              }
              readOnly
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm bg-slate-100 text-slate-600"
            />
          ) : hasSupervisorOptions ? (
            <select
              value={value.supervisorId || ""}
              onChange={(event) => handleChange("supervisorId", event.target.value)}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            >
              <option value="">Selecione um supervisor</option>
              {supervisors.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          ) : (
            <input
              type="text"
              value={value.supervisorId || ""}
              onChange={(event) => handleChange("supervisorId", event.target.value)}
              className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
              placeholder="ID ou nome do supervisor"
            />
          )}
        </div>
      </FormSection>
    </form>
  );
}

export default WorkerForm;
