import React, { useEffect, useMemo, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import WorkerForm from "../../components/workers/WorkerForm";
import { workerService } from "../../services/workerService";
import { sectorService } from "../../services/sectorService";
import { userService } from "../../services/userService";
import { locationService } from "../../services/locationService";
import { useAuth } from "../../context/AuthContext.jsx";

function WorkerFormPage({ mode = "create" }) {
  const navigate = useNavigate();
  const { workerId } = useParams();
  const isEditMode = mode === "edit";
  const { user } = useAuth();
  const currentRole = (user?.role || "").toUpperCase();
  const [sectors, setSectors] = useState([]);
  const [healthUnits, setHealthUnits] = useState([]);
  const [supervisors, setSupervisors] = useState([]);
  const [form, setForm] = useState({
    fullName: "",
    healthUnitId: "",
    position: "",
    sectorId: "",
    vacationBalance: 0,
    supervisorId: "",
  });
  const [loading, setLoading] = useState(false);
  const [feedback, setFeedback] = useState(null);

  useEffect(() => {
    const load = async () => {
      try {
        const [sectorRecords, unitRecords] = await Promise.all([
          sectorService.list(),
          locationService.listHealthUnits({ includeInactive: true }),
        ]);
        setSectors(sectorRecords);
        setHealthUnits(
          unitRecords.map((unit) => ({
            id: unit.id,
            name: unit.name,
            isActive: unit.isActive,
            provinceId: unit.provinceId,
            districtId: unit.districtId,
          }))
        );
      } catch (error) {
        console.warn("Não foi possível carregar sectores ou unidades sanitárias", error);
        setHealthUnits([]);
      }
    };
    load();
  }, []);

  useEffect(() => {
    if (currentRole !== "ADMIN" && currentRole !== "RH") {
      setSupervisors([]);
      return;
    }
    const loadSupervisors = async () => {
      try {
        const records = await userService.list({ role: "SUPERVISOR" });
        setSupervisors(records);
      } catch (error) {
        console.warn("Não foi possível carregar supervisores", error);
        setSupervisors([]);
      }
    };
    loadSupervisors();
  }, [currentRole]);

  useEffect(() => {
    if (!isEditMode || !workerId) return;
    const load = async () => {
      setLoading(true);
      try {
        const worker = await workerService.findById(workerId);
        setForm({
          fullName: worker.fullName,
          healthUnitId: worker.healthUnitId || "",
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

  useEffect(() => {
    if (isEditMode) {
      return;
    }
    if (currentRole === "SUPERVISOR" && user?.workerId) {
      setForm((previous) => ({
        ...previous,
        supervisorId: user.workerId,
      }));
    }
  }, [currentRole, isEditMode, user?.workerId]);

  useEffect(() => {
    if (isEditMode) {
      return;
    }
    if (!form.healthUnitId && healthUnits.length) {
      setForm((previous) => ({
        ...previous,
        healthUnitId: String(healthUnits[0].id),
      }));
    }
  }, [isEditMode, healthUnits, form.healthUnitId]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setFeedback(null);

    if (!form.fullName?.trim()) {
      setFeedback({ type: "error", message: "O nome completo é obrigatório." });
      return;
    }
    if (!form.sectorId) {
      setFeedback({ type: "error", message: "Selecione o sector de trabalho." });
      return;
    }
    if (!form.healthUnitId) {
      setFeedback({ type: "error", message: "Selecione a unidade sanitária." });
      return;
    }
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

  const supervisorOptions = useMemo(
    () =>
      supervisors
        .filter((item) => item.workerId)
        .map((item) => ({
          value: item.workerId,
          label: item.displayName || item.email,
        })),
    [supervisors]
  );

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
        <p className="text-sm text-slate-500">A carregar dados do trabalhador...</p>
      ) : (
        <form id="worker-form" onSubmit={handleSubmit} className="space-y-6">
          <WorkerForm
            value={form}
            onChange={setForm}
            sectors={sectors}
            healthUnits={healthUnits}
            supervisors={supervisorOptions}
            currentRole={currentRole}
            supervisorDisplayName={user?.displayName || user?.email}
          />
        </form>
      )}
    </div>
  );
}

export default WorkerFormPage;
