import { apiClient } from "./apiClient";
import { mockDb } from "./mockDb";

const ENDPOINT = "/auth";

const findUserByEmail = (email) => {
  const normalized = email.trim().toLowerCase();
  return mockDb.get("users").find((user) => user.email.toLowerCase() === normalized);
};

export const authService = {
  async loginWithMicrosoft(email) {
    if (apiClient.hasRemoteApi()) {
      return apiClient.post(`${ENDPOINT}/m365`, { email });
    }
    const user = findUserByEmail(email);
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
};
