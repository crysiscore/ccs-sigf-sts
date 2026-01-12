const API_BASE_URL = process.env.REACT_APP_API_BASE_URL || "";

const defaultHeaders = {
  Accept: "application/json",
  "Content-Type": "application/json",
};

let authToken = null;
let refreshHandler = null;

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

const buildRequestInit = (method, body, headers) => {
  const init = { method, headers };
  if (body !== undefined) {
    init.body = JSON.stringify(body);
  }
  return init;
};

const request = async (method, path, body, options = {}, allowRetry = true) => {
  if (!hasRemoteApi()) {
    throw new Error("Base URL da API não configurada.");
  }
  const url = buildUrl(path, options.params);
  const headers = buildHeaders(options.headers);
  const response = await fetch(url, buildRequestInit(method, body, headers));
  if (response.status === 401 && refreshHandler && allowRetry) {
    try {
      await refreshHandler();
    } catch (error) {
      // mantém erro original se o refresh falhar
    }
    const retryHeaders = buildHeaders(options.headers);
    const retryResponse = await fetch(
      url,
      buildRequestInit(method, body, retryHeaders)
    );
    return handleResponse(retryResponse);
  }
  return handleResponse(response);
};

export const apiClient = {
  hasRemoteApi,
  setAuthToken(token) {
    authToken = token;
  },
  clearAuthToken() {
    authToken = null;
  },
  setRefreshHandler(handler) {
    refreshHandler = handler;
  },
  clearRefreshHandler() {
    refreshHandler = null;
  },
  getAuthToken() {
    return authToken;
  },
  async get(path, options = {}) {
    return request("GET", path, undefined, options);
  },
  async post(path, body, options = {}) {
    return request("POST", path, body, options);
  },
  async put(path, body, options = {}) {
    return request("PUT", path, body, options);
  },
  async patch(path, body, options = {}) {
    return request("PATCH", path, body, options);
  },
  async delete(path, options = {}) {
    return request("DELETE", path, undefined, options);
  },
};
