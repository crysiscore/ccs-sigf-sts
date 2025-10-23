import { apiClient } from "./apiClient";
import { mockDb } from "./mockDb";

const ENDPOINT = "/auth";

export const authService = {
  async loginWithMicrosoft(accessToken, profile = {}) {
    if (apiClient.hasRemoteApi()) {
      const payload = accessToken
        ? { accessToken }
        : { email: profile.email, displayName: profile.displayName || profile.name };
      return apiClient.post(`${ENDPOINT}/m365`, payload);
    }

    const email = profile.email || "";
    const normalized = email.trim().toLowerCase();
    const user = mockDb
      .get("users")
      .find((item) => item.email.toLowerCase() === normalized);
    if (!user) {
      throw new Error("Credenciais inválidas ou utilizador não encontrado.");
    }
    return {
      token: `mock-token-${user.id}`,
      user,
    };
  },
  async logout() {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(`${ENDPOINT}/logout`);
    }
    return Promise.resolve(true);
  },
  async me() {
    if (!apiClient.hasRemoteApi()) {
      throw new Error("Base URL da API não configurada.");
    }
    return apiClient.get(`${ENDPOINT}/me`);
  },
};

export default authService;
