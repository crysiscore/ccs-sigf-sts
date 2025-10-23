const tenantId = process.env.REACT_APP_AZURE_TENANT_ID || "common";
const authority =
  process.env.REACT_APP_AZURE_AUTHORITY ||
  `https://login.microsoftonline.com/${tenantId}`;

export const msalConfig = {
  auth: {
    clientId: process.env.REACT_APP_AZURE_CLIENT_ID || "",
    authority,
    redirectUri:
      process.env.REACT_APP_AZURE_REDIRECT_URI || window.location.origin,
    postLogoutRedirectUri:
      process.env.REACT_APP_AZURE_POST_LOGOUT_URI || window.location.origin,
  },
  cache: {
    cacheLocation: "localStorage",
    storeAuthStateInCookie: false,
  },
};

const defaultScopes = (process.env.REACT_APP_AZURE_SCOPES || "User.Read")
  .split(",")
  .map((scope) => scope.trim())
  .filter(Boolean);

export const loginRequest = {
  scopes: defaultScopes.length ? defaultScopes : ["User.Read"],
};
