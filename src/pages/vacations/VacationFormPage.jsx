import React, { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import VacationForm from "../../components/vacations/VacationForm";
import { vacationService } from "../../services/vacationService";
import { workerService } from "../../services/workerService";

function VacationFormPage({ mode = "create" }) {
  const navigate = useNavigate();
  const { requestId } = useParams();
  const isEditMode = mode === "edit";
  const [workers, setWorkers] = useState([]);
  const [form, setForm] = useState({
    workerId: "",
    startDate: "",
    endDate: "",
    notes: "",
  });
  const [loading, setLoading] = useState(false);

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
        });
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [isEditMode, requestId]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);
    try {
      if (isEditMode && requestId) {
        await vacationService.update(requestId, form);
      } else {
        await vacationService.create(form);
      }
      navigate("/vacations");
    } finally {
      setLoading(false);
    }
  };

  const actions = (
    <button
      type="submit"
      form="vacation-form"
      className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
    >
      {isEditMode ? "Guardar Alterações" : "Submeter Pedido"}
    </button>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title={isEditMode ? "Editar Pedido de Férias" : "Novo Pedido de Férias"}
        description="Valide saldo e sobreposições antes de submeter o pedido."
        actions={actions}
      />

      {loading && isEditMode ? (
        <p className="text-sm text-slate-500">A carregar pedido...</p>
      ) : (
        <form id="vacation-form" onSubmit={handleSubmit} className="space-y-6">
          <VacationForm value={form} onChange={setForm} workers={workers} />
        </form>
      )}
    </div>
  );
}

export default VacationFormPage;
