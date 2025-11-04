import { apiClient } from "./apiClient";

const ENDPOINT = "/auth";

export const authService = {
  async loginWithMicrosoft(accessToken, profile = {}) {
    const payload = accessToken
      ? { accessToken }
      : { email: profile.email, displayName: profile.displayName || profile.name };
    return apiClient.post(`${ENDPOINT}/m365`, payload);
  },
  async logout() {
    return apiClient.post(`${ENDPOINT}/logout`);
  },
  async me() {
    return apiClient.get(`${ENDPOINT}/me`);
  },
};

export default authService;
