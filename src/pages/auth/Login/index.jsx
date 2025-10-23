import React, { useState } from "react";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { faMicrosoft } from "@fortawesome/free-brands-svg-icons";
import { useAuth } from "../../../context/AuthContext.jsx";

function LoginIndex() {
  const { login, loading, error, azureConfigured } = useAuth();
  const [processing, setProcessing] = useState(false);

  const handleLogin = async () => {
    setProcessing(true);
    try {
      await login();
    } catch (loginError) {
      console.error("Falha ao iniciar o processo de login", loginError);
    } finally {
      setProcessing(false);
    }
  };

  const disabled = loading || processing || !azureConfigured;

  return (
    <div className="min-h-screen bg-gradient-to-br from-emerald-50 via-white to-emerald-100 flex items-center justify-center px-4 py-10">
      <div className="w-full max-w-md bg-white shadow-lg rounded-2xl p-8 border border-emerald-100">
        <div className="text-center mb-8">
          <h1 className="text-2xl font-semibold text-slate-800">
            Sistema de Gestão de Férias — SIGF-STS
          </h1>
          <p className="text-sm text-slate-500 mt-2">
            Autentique-se com as credenciais Microsoft 365 fornecidas pela organização.
          </p>
        </div>

        {error && (
          <div className="mb-4 rounded-lg border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-600">
            {error}
          </div>
        )}

        {!azureConfigured && (
          <div className="mb-4 rounded-lg border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-700">
            Configure as variáveis de ambiente Azure (client ID, tenant e redirect) antes de
            prosseguir com o login.
          </div>
        )}

        <button
          type="button"
          onClick={handleLogin}
          disabled={disabled}
          className="w-full inline-flex items-center justify-center gap-3 rounded-lg bg-emerald-600 hover:bg-emerald-700 text-white font-medium py-3 transition disabled:opacity-60 disabled:cursor-not-allowed"
        >
          <FontAwesomeIcon icon={faMicrosoft} className="text-lg" />
          {disabled ? "A aguardar redirecionamento..." : "Entrar com Microsoft 365"}
        </button>

        <p className="mt-6 text-xs text-slate-400 text-center leading-relaxed">
          Ao continuar, consente a recolha das informações básicas de perfil para
          criação automática do seu utilizador SIGF-STS. Apenas colaboradores
          autorizados podem aceder ao sistema.
        </p>
      </div>
    </div>
  );
}

export default LoginIndex;
