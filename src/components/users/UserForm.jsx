import React from "react";
import FormSection from "../common/FormSection";

const roleOptions = [
  { value: "SUPERVISOR", label: "Supervisor" },
  { value: "RH", label: "Recursos Humanos" },
  { value: "ADMIN", label: "Administrador" },
];

function UserForm({ value, onChange, workers }) {
  const handleChange = (field, fieldValue) => {
    onChange({
      ...value,
      [field]: fieldValue,
    });
  };

  return (
    <form className="space-y-6">
      <FormSection title="Dados de Acesso">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Email Organizacional
          </label>
          <input
            type="email"
            value={value.email || ""}
            onChange={(event) => handleChange("email", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="nome@organização.org"
            required
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Nome a Exibir
          </label>
          <input
            type="text"
            value={value.displayName || ""}
            onChange={(event) => handleChange("displayName", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            placeholder="Nome completo ou funcional"
          />
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Perfil
          </label>
          <select
            value={value.role || ""}
            onChange={(event) => handleChange("role", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
            required
          >
            <option value="">Selecione um perfil</option>
            {roleOptions.map((role) => (
              <option key={role.value} value={role.value}>
                {role.label}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Associar Trabalhador
          </label>
          <select
            value={value.workerId || ""}
            onChange={(event) => handleChange("workerId", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="">Sem associação</option>
            {workers.map((worker) => (
              <option key={worker.id} value={worker.id}>
                {worker.fullName}
              </option>
            ))}
          </select>
        </div>
      </FormSection>
      <FormSection title="Estado e Segurança">
        <div>
          <label className="block text-xs font-semibold text-slate-500 uppercase mb-1">
            Estado
          </label>
          <select
            value={value.status || "active"}
            onChange={(event) => handleChange("status", event.target.value)}
            className="w-full border border-slate-200 rounded-lg px-3 py-2 text-sm focus:outline-none focus:border-emerald-400"
          >
            <option value="active">Ativo</option>
            <option value="inactive">Inativo</option>
          </select>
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
            placeholder="Notas sobre permissões específicas ou restrições."
          />
        </div>
      </FormSection>
    </form>
  );
}

export default UserForm;
