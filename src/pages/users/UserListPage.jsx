import React, { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import PageHeader from "../../components/common/PageHeader";
import UserTable from "../../components/users/UserTable";
import { userService } from "../../services/userService";

function UserListPage() {
  const navigate = useNavigate();
  const [users, setUsers] = useState([]);

  const loadUsers = async () => {
    const records = await userService.list();
    setUsers(records);
  };

  useEffect(() => {
    loadUsers();
  }, []);

  const handleDeactivate = async (user) => {
    await userService.deactivate(user.id);
    loadUsers();
  };

  const actions = (
    <button
      type="button"
      className="px-4 py-2 rounded-lg bg-emerald-600 text-white text-sm hover:bg-emerald-700"
      onClick={() => navigate("/admin/users/new")}
    >
      Novo Utilizador
    </button>
  );

  return (
    <div className="space-y-6">
      <PageHeader
        title="Gestão de Utilizadores"
        description="Controle acessos e perfis conforme a política da organização."
        actions={actions}
      />
      <UserTable
        users={users}
        onEdit={(user) => navigate(`/admin/users/${user.id}/edit`)}
        onDeactivate={handleDeactivate}
      />
    </div>
  );
}

export default UserListPage;
