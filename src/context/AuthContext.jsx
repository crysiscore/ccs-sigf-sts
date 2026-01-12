import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";
import { InteractionRequiredAuthError } from "@azure/msal-browser";
import { useMsal } from "@azure/msal-react";
import authService from "../services/authService";
import { apiClient } from "../services/apiClient";
import { loginRequest } from "../auth/msalConfig";

const AuthContext = createContext({});

const STORAGE_KEY = "sigf_sts_api_token";
const azureConfigured = Boolean(process.env.REACT_APP_AZURE_CLIENT_ID);

export function AuthProvider({ children }) {
  const { instance, accounts } = useMsal();
  const [state, setState] = useState({
    loading: true,
    user: null,
    token: null,
    error: null,
  });

  const resetSession = useCallback(() => {
    apiClient.clearAuthToken();
    if (typeof window !== "undefined") {
      window.localStorage.removeItem(STORAGE_KEY);
    }
    setState((prev) => ({ ...prev, user: null, token: null, error: null }));
  }, []);

  const acquireBackendSession = useCallback(async () => {
    if (!azureConfigured) {
      resetSession();
      setState((prev) => ({ ...prev, loading: false, error: null }));
      return;
    }

    setState((prev) => ({ ...prev, loading: true, error: null }));
    const account =
      accounts[0] || instance.getActiveAccount() || instance.getAllAccounts()[0];

    if (!account) {
      resetSession();
      setState((prev) => ({ ...prev, loading: false }));
      return;
    }

    try {
      if (!instance.getActiveAccount()) {
        instance.setActiveAccount(account);
      }
      const response = await instance.acquireTokenSilent({
        ...loginRequest,
        account,
      });
      const backend = await authService.loginWithMicrosoft(response.accessToken, {
        email: account.username,
        displayName: account.name,
      });
      apiClient.setAuthToken(backend.token);
      if (typeof window !== "undefined") {
        window.localStorage.setItem(STORAGE_KEY, backend.token);
      }
      setState({
        loading: false,
        user: backend.user,
        token: backend.token,
        error: null,
      });
    } catch (error) {
      if (error instanceof InteractionRequiredAuthError) {
        resetSession();
        setState({ loading: false, user: null, token: null, error: null });
      } else {
        console.error("Falha ao obter sessão backend", error);
        resetSession();
        setState({
          loading: false,
          user: null,
          token: null,
          error: error.message,
        });
      }
    }
  }, [accounts, instance, resetSession]);

  useEffect(() => {
    apiClient.setRefreshHandler(acquireBackendSession);
    return () => {
      apiClient.clearRefreshHandler();
    };
  }, [acquireBackendSession]);

  useEffect(() => {
    const bootstrap = async () => {
      try {
        const storedToken =
          typeof window !== "undefined"
            ? window.localStorage.getItem(STORAGE_KEY)
            : null;
        if (storedToken) {
          apiClient.setAuthToken(storedToken);
        }
        await acquireBackendSession();
      } catch (error) {
        console.error("Erro ao iniciar sessão", error);
        resetSession();
        setState({ loading: false, user: null, token: null, error: error.message });
      }
    };
    bootstrap();
  }, [acquireBackendSession, resetSession]);

  const login = useCallback(async () => {
    if (!azureConfigured) {
      console.warn("Variáveis de autenticação Azure não configuradas.");
      return;
    }
    setState((prev) => ({ ...prev, error: null }));
    await instance.loginRedirect(loginRequest);
  }, [instance]);

  const logout = useCallback(async () => {
    try {
      await authService.logout();
    } catch (error) {
      console.warn("Falha ao terminar sessão no backend", error);
    }
    resetSession();
    setState((prev) => ({ ...prev, loading: false }));
    await instance.logoutRedirect();
  }, [instance, resetSession]);

  const value = useMemo(
    () => ({
      loading: state.loading,
      user: state.user,
      token: state.token,
      error: state.error,
      isAuthenticated: Boolean(state.user && state.token),
      login,
      logout,
      refresh: acquireBackendSession,
      azureConfigured,
    }),
    [state, login, logout, acquireBackendSession, azureConfigured]
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export const useAuth = () => useContext(AuthContext);
