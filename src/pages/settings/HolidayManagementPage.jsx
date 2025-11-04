import React, { useCallback, useEffect, useMemo, useState } from "react";
import PageHeader from "../../components/common/PageHeader";
import HolidayForm from "../../components/holidays/HolidayForm";
import HolidayList from "../../components/holidays/HolidayList";
import { holidayService } from "../../services/holidayService";
import { useAuth } from "../../context/AuthContext.jsx";

const initialForm = {
  date: "",
  description: "",
  isActive: true,
};

const normalizeRole = (role) => (role ? role.toUpperCase() : "");

function HolidayManagementPage() {
  const { user } = useAuth();
  const role = useMemo(() => normalizeRole(user?.role), [user?.role]);
  const [holidays, setHolidays] = useState([]);
  const [loading, setLoading] = useState(false);
  const [form, setForm] = useState(initialForm);
  const [mode, setMode] = useState("create");
  const [feedback, setFeedback] = useState(null);
  const [submitting, setSubmitting] = useState(false);

  const loadHolidays = useCallback(async () => {
    setLoading(true);
    try {
      const records = await holidayService.list({ includeInactive: true });
      setHolidays(records);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadHolidays();
  }, [loadHolidays]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setSubmitting(true);
    setFeedback(null);
    try {
      if (mode === "edit" && form.id) {
        await holidayService.update(form.id, form);
        setFeedback({ type: "success", message: "Feriado atualizado com sucesso." });
      } else {
        await holidayService.create(form);
        setFeedback({ type: "success", message: "Feriado registado com sucesso." });
      }
      setForm(initialForm);
      setMode("create");
      await loadHolidays();
    } catch (error) {
      let message = error.message || "Não foi possível guardar o feriado.";
      try {
        const parsed = JSON.parse(message);
        message = parsed.error || parsed.message || message;
      } catch (parseError) {
        // mensagem em texto simples
      }
      setFeedback({ type: "error", message });
    } finally {
      setSubmitting(false);
    }
  };

  const handleEdit = (holiday) => {
    setMode("edit");
    setForm({
      id: holiday.id,
      date: holiday.date,
      description: holiday.description || "",
      isActive: holiday.isActive,
    });
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  const handleToggleActive = async (holiday) => {
    setSubmitting(true);
    setFeedback(null);
    try {
      if (holiday.isActive) {
        await holidayService.update(holiday.id, { isActive: false });
      } else {
        await holidayService.update(holiday.id, { isActive: true });
      }
      await loadHolidays();
    } catch (error) {
      let message = error.message || "Falha ao atualizar estado do feriado.";
      try {
        const parsed = JSON.parse(message);
        message = parsed.error || parsed.message || message;
      } catch (parseError) {
        // ignore
      }
      setFeedback({ type: "error", message });
    } finally {
      setSubmitting(false);
    }
  };

  if (role !== "ADMIN" && role !== "RH") {
    return (
      <div className="space-y-6">
        <PageHeader
          title="Feriados Nacionais"
          description="Apenas administradores ou Recursos Humanos podem gerir feriados."
        />
        <div className="bg-white border border-rose-200 text-rose-600 text-sm px-4 py-3 rounded-lg">
          Não tem permissões para aceder a esta funcionalidade.
        </div>
      </div>
    );
  }

  return (
    <div className="space-y-6">
      <PageHeader
        title="Feriados Nacionais"
        description="Configure os feriados oficiais para exclusão automática no cálculo de dias úteis."
      />

      {feedback && (
        <div
          className={`px-4 py-3 rounded-lg text-sm ${
            feedback.type === "error"
              ? "bg-rose-50 border border-rose-200 text-rose-700"
              : "bg-blue-50 border border-blue-200 text-blue-700"
          }`}
        >
          {feedback.message}
        </div>
      )}

      <HolidayForm
        value={form}
        onChange={setForm}
        onSubmit={handleSubmit}
        mode={mode}
        submitting={submitting}
        onCancel={() => {
          setMode("create");
          setForm(initialForm);
        }}
      />

      <HolidayList
        holidays={holidays}
        loading={loading}
        onEdit={handleEdit}
        onToggleActive={handleToggleActive}
      />
    </div>
  );
}

export default HolidayManagementPage;
