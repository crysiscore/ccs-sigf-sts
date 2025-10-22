import React, { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import UserForm from "../../components/users/UserForm";
import { userService } from "../../services/userService";
import { workerService } from "../../services/workerService";

function UserFormPage({ mode = "create" }) {
  const navigate = useNavigate();
  const { userId } = useParams();
  const isEditMode = mode === "edit";
  const [workers, setWorkers] = useState([]);
  const [form, setForm] = useState({
    email: "",
    displayName: "",
    role: "",
    workerId: "",
    status: "active",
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
    if (!isEditMode || !userId) return;
    const load = async () => {
      setLoading(true);
      try {
        const user = await userService.findById(userId);
        setForm({
          email: user.email,
          displayName: user.displayName,
          role: user.role,
          workerId: user.workerId || "",
          status: user.status,
          notes: user.notes || "",
        });
      } finally {
        setLoading(false);
      }
    };
    load();
  }, [isEditMode, userId]);

  const handleSubmit = async (event) => {
    event.preventDefault();
    setLoading(true);
    try {
      if (isEditMode && userId) {
        await userService.update(userId, form);
      } else {
        await userService.create(form);
      }
      navigate("/admin/users");
    } finally {
      setLoading(false);
    }
  };

  const actions = (
    <button
      type="submit"
      form="user-form"
      className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
    >
      {isEditMode ? "Guardar Alterações" : "Criar Utilizador"}
    </button>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title={isEditMode ? "Editar Utilizador" : "Novo Utilizador"}
        description="Defina perfis e permissões de acesso."
        actions={actions}
      />

      {loading && isEditMode ? (
        <p className="text-sm text-slate-500">A carregar utilizador...</p>
      ) : (
        <form id="user-form" onSubmit={handleSubmit} className="space-y-6">
          <UserForm value={form} onChange={setForm} workers={workers} />
        </form>
      )}
    </div>
  );
}

export default UserFormPage;
