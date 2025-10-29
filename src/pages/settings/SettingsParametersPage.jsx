import React, { useEffect, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import SettingsForm from "../../components/settings/SettingsForm";
import { settingsService } from "../../services/settingsService";

function SettingsParametersPage() {
  const [form, setForm] = useState({ highBalanceThreshold: 15, leaveYearStart: "" });
  const [feedback, setFeedback] = useState("");
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const load = async () => {
      const settings = await settingsService.getSettings();
      setForm({
        highBalanceThreshold: settings?.highBalanceThreshold || 15,
        leaveYearStart: settings?.leaveYearStart || "",
        notifyPending: settings?.notifyPending || false,
        notifyUpcoming: settings?.notifyUpcoming || false,
      });
    };
    load();
  }, []);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);
    try {
      await settingsService.updateSettings(form);
      setFeedback("Configurações guardadas com sucesso.");
      setTimeout(() => setFeedback(""), 1600);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="space-y-6">
      <PageHeader
        title="Configurações do Sistema"
        description="Parâmetros que influenciam cálculos de saldo e notificações."
        actions={
          <button
            type="submit"
            form="settings-form"
            className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
          >
            Guardar
          </button>
        }
      />

      {feedback && (
        <div className="bg-emerald-50 border border-emerald-200 text-emerald-700 text-sm px-4 py-3 rounded-lg">
          {feedback}
        </div>
      )}

      <form id="settings-form" onSubmit={handleSubmit} className="space-y-6">
        <SettingsForm value={form} onChange={setForm} />
      </form>

      {loading && <p className="text-sm text-slate-500">A guardar alterações...</p>}
    </div>
  );
}

export default SettingsParametersPage;
