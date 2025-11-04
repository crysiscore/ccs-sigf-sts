const API_BASE_URL = process.env.REACT_APP_API_BASE_URL || "";

const defaultHeaders = {
  Accept: "application/json",
  "Content-Type": "application/json",
};

let authToken = null;

const hasRemoteApi = () => Boolean(API_BASE_URL);

const toQueryString = (params = {}) => {
  const entries = Object.entries(params).filter(
    ([, value]) => value !== undefined && value !== null && value !== ""
  );
  if (!entries.length) {
    return "";
  }
  const searchParams = new URLSearchParams();
  entries.forEach(([key, value]) => searchParams.append(key, value));
  return `?${searchParams.toString()}`;
};

const buildUrl = (path, params) => {
  if (!path.startsWith("/")) {
    return `${API_BASE_URL}/${path}${toQueryString(params)}`;
  }
  return `${API_BASE_URL}${path}${toQueryString(params)}`;
};

const buildHeaders = (headers = {}) => {
  const merged = { ...defaultHeaders, ...headers };
  if (authToken) {
    merged.Authorization = `Bearer ${authToken}`;
  }
  return merged;
};

const handleResponse = async (response) => {
  if (!response.ok) {
    const raw = await response.text();
    let message = raw;
    try {
      const parsed = JSON.parse(raw);
      message = parsed.error || parsed.message || raw;
    } catch (parseError) {
      // resposta não era JSON, mantém texto original
    }
    throw new Error(message || "Erro ao comunicar com a API.");
  }
  if (response.status === 204) {
    return null;
  }
  return response.json();
};

export const apiClient = {
  hasRemoteApi,
  setAuthToken(token) {
    authToken = token;
  },
  clearAuthToken() {
    authToken = null;
  },
  getAuthToken() {
    return authToken;
  },
  async get(path, options = {}) {
    if (!hasRemoteApi()) {
      throw new Error("Base URL da API não configurada.");
    }
    const response = await fetch(buildUrl(path, options.params), {
      method: "GET",
      headers: buildHeaders(options.headers),
    });
    return handleResponse(response);
  },
  async post(path, body, options = {}) {
    if (!hasRemoteApi()) {
      throw new Error("Base URL da API não configurada.");
    }
    const response = await fetch(buildUrl(path), {
      method: "POST",
      body: JSON.stringify(body),
      headers: buildHeaders(options.headers),
    });
    return handleResponse(response);
  },
  async put(path, body, options = {}) {
    if (!hasRemoteApi()) {
      throw new Error("Base URL da API não configurada.");
    }
    const response = await fetch(buildUrl(path), {
      method: "PUT",
      body: JSON.stringify(body),
      headers: buildHeaders(options.headers),
    });
    return handleResponse(response);
  },
  async patch(path, body, options = {}) {
    if (!hasRemoteApi()) {
      throw new Error("Base URL da API não configurada.");
    }
    const response = await fetch(buildUrl(path), {
      method: "PATCH",
      body: JSON.stringify(body),
      headers: buildHeaders(options.headers),
    });
    return handleResponse(response);
  },
  async delete(path, options = {}) {
    if (!hasRemoteApi()) {
      throw new Error("Base URL da API não configurada.");
    }
    const response = await fetch(buildUrl(path, options.params), {
      method: "DELETE",
      headers: buildHeaders(options.headers),
    });
    return handleResponse(response);
  },
};
