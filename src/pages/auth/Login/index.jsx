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
    <div className="min-h-screen flex flex-col lg:flex-row">
      <div className="lg:w-7/12 relative overflow-hidden flex items-center justify-center bg-[#2a7be4]">
        <div className="absolute inset-0 bg-[#2a7be4]" />
        <div className="relative z-10 flex flex-col items-center text-white px-6 sm:px-12 py-16 text-center gap-6">
          <img
            src="https://i.ibb.co/v3fQ3PX/ccs-logo-white.png"
            alt="CCS"
            className="w-40 sm:w-48"
          />
          <h1 className="text-2xl sm:text-3xl font-semibold tracking-wide">
            SIGF-STS — Gestão de Férias de STS
          </h1>
          <p className="text-sm opacity-80">Faça login na sua conta</p>
          <p className="mt-10 text-xs text-white/70">
            © {new Date().getFullYear()} CCS · Todos os direitos reservados.
          </p>
        </div>
      </div>

      <div className="md:w-1/2 flex items-center justify-center px-6 py-12 sm:px-12">
        <div className="w-full max-w-md bg-white shadow-xl rounded-2xl border border-blue-100 px-8 py-10">
          <div className="mb-8 text-center">
            <div className="inline-flex items-center gap-2 px-4 py-1 rounded-full bg-blue-50 text-blue-600 text-xs font-medium uppercase tracking-wide">
              Acesso Seguro
            </div>
            <h2 className="mt-5 text-2xl font-semibold text-slate-800">
              Entre no SIGF-STS
            </h2>
            <p className="mt-2 text-sm text-slate-500">
              Use a sua conta corporativa Microsoft 365 para aceder ao ambiente operacional.
            </p>
          </div>

          {error && (
            <div className="mb-5 rounded-lg border border-rose-200 bg-rose-50 px-4 py-3 text-sm text-rose-600">
              {error}
            </div>
          )}

          {!azureConfigured && (
            <div className="mb-5 rounded-lg border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-700">
              Configure as variáveis de ambiente Azure (client ID, tenant e redirect) antes de
              prosseguir com o login.
            </div>
          )}

          <button
            type="button"
            onClick={handleLogin}
            disabled={disabled}
            className="w-full inline-flex items-center justify-center gap-3 rounded-lg bg-blue-600 hover:bg-blue-700 text-white font-medium py-3 transition disabled:opacity-60 disabled:cursor-not-allowed shadow-md shadow-blue-600/20"
          >
            <FontAwesomeIcon icon={faMicrosoft} className="text-lg" />
            {disabled ? "A aguardar redirecionamento..." : "Entrar com Microsoft 365"}
          </button>

          <div className="mt-8 space-y-3 text-xs text-slate-400 leading-relaxed">
            <p>
              Ao continuar, autoriza a plataforma a recolher o seu nome, e-mail e dados de perfil
              necessários para registo automático no SIGF-STS.
            </p>
            <p>
              Caso tenha dificuldades no acesso, contacte a equipa de Recursos Humanos ou TI da
              organização.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}

export default LoginIndex;
