import { useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { useAuth } from "../../../context/AuthContext.jsx";

function LogoutPage() {
  const navigate = useNavigate();
  const { logout } = useAuth();

  useEffect(() => {
    const performLogout = async () => {
      try {
        await logout();
      } finally {
        navigate("/auth/login", { replace: true });
      }
    };
    performLogout();
  }, [logout, navigate]);

  return (
    <div className="flex items-center justify-center min-h-screen bg-slate-50">
      <div className="bg-white shadow-md rounded-lg px-6 py-4">
        <p className="text-sm text-slate-600">Terminando sessão...</p>
      </div>
    </div>
  );
}

export default LogoutPage;
