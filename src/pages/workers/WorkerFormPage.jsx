import React, { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import WorkerForm from "../../components/workers/WorkerForm";
import { workerService } from "../../services/workerService";
import { sectorService } from "../../services/sectorService";

function WorkerFormPage({ mode = "create" }) {
  const navigate = useNavigate();
  const { workerId } = useParams();
  const isEditMode = mode === "edit";
  const [sectors, setSectors] = useState([]);
  const [form, setForm] = useState({
    fullName: "",
    unit: "",
    position: "",
    sectorId: "",
    vacationBalance: 0,
    supervisorId: "",
  });
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    const load = async () => {
      const sectorRecords = await sectorService.list();
      setSectors(sectorRecords);
    };
    load();
  }, []);

  useEffect(() => {
    if (!isEditMode || !workerId) return;
    const load = async () => {
      setLoading(true);
      try {
        const worker = await workerService.findById(workerId);
        setForm({
          fullName: worker.fullName,
          unit: worker.unit,
          position: worker.position,
          sectorId: worker.sectorId,
          vacationBalance: worker.vacationBalance,
          supervisorId: worker.supervisorId,
        });
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [isEditMode, workerId]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);
    try {
      if (isEditMode && workerId) {
        await workerService.update(workerId, form);
      } else {
        await workerService.create(form);
      }
      navigate("/workers");
    } finally {
      setLoading(false);
    }
  };

  const actions = (
    <button
      type="submit"
      form="worker-form"
      className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
    >
      {isEditMode ? "Guardar Alterações" : "Registar Trabalhador"}
    </button>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title={isEditMode ? "Editar Trabalhador" : "Novo Trabalhador"}
        description="Preencha os dados necessários para gerir o trabalhador."
        actions={actions}
      />

      {loading && isEditMode ? (
        <p className="text-sm text-slate-500">A carregar dados do trabalhador...</p>
      ) : (
        <form id="worker-form" onSubmit={handleSubmit} className="space-y-6">
          <WorkerForm value={form} onChange={setForm} sectors={sectors} />
        </form>
      )}
    </div>
  );
}

export default WorkerFormPage;
