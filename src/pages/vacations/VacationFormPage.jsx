import React, { useEffect, useMemo, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import VacationForm from "../../components/vacations/VacationForm";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";
import { useAuth } from "../../context/AuthContext.jsx";

function VacationFormPage({ mode = "create" }) {
  const navigate = useNavigate();
  const { requestId } = useParams();
  const isEditMode = mode === "edit";
  const { user } = useAuth();
  const currentRole = useMemo(() => (user?.role || "").toUpperCase(), [user?.role]);
  const [workers, setWorkers] = useState([]);
  const [form, setForm] = useState({
    workerId: "",
    startDate: "",
    endDate: "",
    notes: "",
    status: "pending",
  });
  const [loading, setLoading] = useState(false);
  const [originalStatus, setOriginalStatus] = useState("pending");
  const [feedback, setFeedback] = useState(null);

  useEffect(() => {
    const loadWorkers = async () => {
      const records = await workerService.list();
      setWorkers(records);
    };
    loadWorkers();
  }, []);

  useEffect(() => {
    if (!isEditMode || !requestId) return;
    const load = async () => {
      setLoading(true);
      try {
        const record = await vacationService.findById(requestId);
        setForm({
          workerId: record.workerId,
          startDate: record.startDate,
          endDate: record.endDate,
          notes: record.notes || "",
          status: record.status,
        });
        setOriginalStatus(record.status);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [isEditMode, requestId]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setFeedback(null);

    if (!form.workerId) {
      setFeedback({ type: "error", message: "Selecione o trabalhador para o pedido." });
      return;
    }
    if (!form.startDate) {
      setFeedback({ type: "error", message: "Indique a data de início das férias." });
      return;
    }
    if (!form.endDate) {
      setFeedback({ type: "error", message: "Indique a data de fim das férias." });
      return;
    }
    if (new Date(form.endDate) < new Date(form.startDate)) {
      setFeedback({ type: "error", message: "A data de fim não pode ser anterior à data de início." });
      return;
    }

    setLoading(true);
    try {
      if (isEditMode && requestId) {
        await vacationService.update(requestId, form);
      } else {
        await vacationService.create(form);
      }
      navigate("/vacations");
    } catch (error) {
      let message = error.message || "Falha ao registar pedido de férias.";
      try {
        const parsed = JSON.parse(message);
        if (parsed && typeof parsed === "object") {
          message = parsed.error || parsed.message || message;
          if (parsed.details) {
            message = `${message} ${parsed.details}`;
          }
        }
      } catch (parseError) {
        // texto simples
      }
      setFeedback({ type: "error", message });
    } finally {
      setLoading(false);
    }
  };

  const allowEditing =
    !isEditMode ||
    originalStatus !== "approved" ||
    currentRole === "ADMIN" ||
    currentRole === "RH";

  const actions = (
    allowEditing ? (
      <button
        type="submit"
        form="vacation-form"
        className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
      >
        {isEditMode ? "Guardar Alterações" : "Submeter Pedido"}
      </button>
    ) : null
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title={isEditMode ? "Editar Pedido de Férias" : "Novo Pedido de Férias"}
        description="Valide saldo e sobreposições antes de submeter o pedido."
        actions={actions}
      />

      {feedback && (
        <div
          className={`px-4 py-3 rounded-lg text-sm ${
            feedback.type === "error"
              ? "bg-rose-50 border border-rose-200 text-rose-700"
              : "bg-emerald-50 border border-emerald-200 text-emerald-700"
          }`}
        >
          {feedback.message}
        </div>
      )}

      {loading && isEditMode ? (
        <p className="text-sm text-slate-500">A carregar pedido...</p>
      ) : (
        <form id="vacation-form" onSubmit={handleSubmit} className="space-y-6">
          <VacationForm
            value={form}
            onChange={setForm}
            workers={workers}
            disabled={!allowEditing}
          />
        </form>
      )}
    </div>
  );
}

export default VacationFormPage;
