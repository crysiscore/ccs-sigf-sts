import React, { useEffect, useMemo, useState } from "react";
import { Navigate, useNavigate, useParams } from "react-router-dom";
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
  const canManage = ["ADMIN", "RH"].includes(user?.role?.toUpperCase());
  const [workers, setWorkers] = useState([]);
  const [form, setForm] = useState({
    workerId: "",
    startDate: "",
    endDate: "",
    notes: "",
    status: "approved",
  });
  const [loading, setLoading] = useState(false);
  const [originalStatus, setOriginalStatus] = useState("pending");
  const [originalStartDate, setOriginalStartDate] = useState("");
  const [feedback, setFeedback] = useState(null);
  const [dayInfo, setDayInfo] = useState({
    businessDays: null,
    totalDays: null,
    holidayDays: null,
    weekendDays: null,
  });
  const [calculatingDays, setCalculatingDays] = useState(false);
  const [calcError, setCalcError] = useState(null);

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
        setOriginalStartDate(record.startDate);
        setDayInfo({
          businessDays: record.businessDays ?? null,
          totalDays: record.totalDays ?? null,
          holidayDays: record.holidayDays ?? 0,
          weekendDays: record.weekendDays ?? 0,
        });
        setCalcError(null);
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [isEditMode, requestId]);

  useEffect(() => {
    if (!form.startDate || !form.endDate) {
      setDayInfo({
        businessDays: null,
        totalDays: null,
        holidayDays: null,
        weekendDays: null,
      });
      setCalcError(null);
      return;
    }
    const start = new Date(form.startDate);
    const end = new Date(form.endDate);
    if (end < start) {
      setDayInfo({
        businessDays: null,
        totalDays: null,
        holidayDays: null,
        weekendDays: null,
      });
      setCalcError("A data de fim não pode ser anterior à data de início.");
      return;
    }

    let cancelled = false;
    setCalculatingDays(true);
    setCalcError(null);
    vacationService
      .calculateBusinessDays({ startDate: form.startDate, endDate: form.endDate })
      .then((info) => {
        if (cancelled) return;
        setDayInfo({
          businessDays: info.businessDays,
          totalDays: info.totalDays,
          holidayDays: info.holidayDays ?? 0,
          weekendDays: info.weekendDays ?? 0,
        });
        setCalcError(null);
      })
      .catch((error) => {
        if (cancelled) return;
        let message = error.message || "Falha ao calcular dias úteis.";
        try {
          const parsed = JSON.parse(message);
          message = parsed.error || parsed.message || message;
        } catch (parseError) {
          // ignore, manter mensagem original
        }
        setDayInfo({
          businessDays: null,
          totalDays: null,
          holidayDays: null,
          weekendDays: null,
        });
        setCalcError(message);
      })
      .finally(() => {
        if (!cancelled) {
          setCalculatingDays(false);
        }
      });

    return () => {
      cancelled = true;
    };
  }, [form.startDate, form.endDate]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    if (!canManage || loading) return;
    setFeedback(null);
    const currentYear = new Date().getUTCFullYear();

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
    if (form.startDate !== originalStartDate && new Date(form.startDate).getUTCFullYear() < currentYear) {
      setFeedback({
        type: "error",
        message: `A data de início não pode ser anterior a 1 de Janeiro de ${currentYear}.`,
      });
      return;
    }
    if (calcError) {
      setFeedback({ type: "error", message: calcError });
      return;
    }
    if (dayInfo.businessDays !== null && dayInfo.businessDays <= 0) {
      setFeedback({
        type: "error",
        message: "O período selecionado não gera dias úteis suficientes para férias.",
      });
      return;
    }

    setLoading(true);
    try {
      const { workerId, startDate, endDate, notes } = form;
      const payload = { workerId, startDate, endDate, notes };
      if (isEditMode && requestId) {
        await vacationService.update(requestId, payload);
      } else {
        await vacationService.create(payload);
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

  const allowEditing = canManage && (!isEditMode || originalStatus !== "cancelled");
  const canCancelRequest = canManage && isEditMode && originalStatus !== "cancelled";
  const lockWorkerField = isEditMode && originalStatus === "approved";

  const selectedWorker = useMemo(
    () => workers.find((worker) => worker.id === form.workerId),
    [workers, form.workerId]
  );

  if (!isEditMode && !canManage) return <Navigate to="/vacations" replace />;

  const actions = (
    <div className="flex items-center gap-2">
      {allowEditing && (
        <button
          type="submit"
          form="vacation-form"
          disabled={loading}
          className="px-4 py-2 rounded-lg bg-blue-600 text-white text-sm hover:bg-blue-700"
          onClick={() => setFeedback(null)}
        >
          {isEditMode ? "Guardar Alterações" : "Guardar Pedido"}
        </button>
      )}
      {canCancelRequest && (
        <button
          type="button"
          className="px-4 py-2 rounded-lg border border-rose-200 text-rose-600 text-sm hover:bg-rose-50"
          onClick={async () => {
            setFeedback(null);
            setLoading(true);
            try {
              await vacationService.cancel(requestId, "Cancelado pelo utilizador");
              navigate("/vacations");
            } catch (error) {
              let message = error.message || "Falha ao cancelar pedido.";
              try {
                const parsed = JSON.parse(message);
                message = parsed.error || parsed.message || message;
              } catch (parseError) {
                // ignore
              }
              setFeedback({ type: "error", message });
            } finally {
              setLoading(false);
            }
          }}
        >
          Cancelar Pedido
        </button>
      )}
      {isEditMode && originalStatus === "cancelled" && (
        <span className="text-xs text-rose-500">Pedido cancelado. Edição indisponível.</span>
      )}
    </div>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title={isEditMode ? "Editar Pedido de Férias" : "Novo Pedido de Férias"}
        description={isEditMode ? "Consulte ou actualize os dados do pedido." : "O pedido fica aprovado e os dias úteis são descontados do saldo ao guardar."}
        actions={actions}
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

      {loading && isEditMode ? (
        <p className="text-sm text-slate-500">A carregar pedido...</p>
      ) : (
        <form id="vacation-form" onSubmit={handleSubmit} className="space-y-6">
          <VacationForm
            value={form}
            onChange={setForm}
            workers={workers}
            disabled={!allowEditing}
            lockWorker={lockWorkerField}
            dayInfo={dayInfo}
            calculating={calculatingDays}
            calcError={calcError}
            selectedWorker={selectedWorker}
            originalStartDate={originalStartDate}
          />
        </form>
      )}
    </div>
  );
}

export default VacationFormPage;
