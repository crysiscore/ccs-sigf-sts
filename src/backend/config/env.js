import dotenv from "dotenv";
import { dirname, resolve } from "path";
import { fileURLToPath } from "url";

const __dirname = dirname(fileURLToPath(import.meta.url));

dotenv.config({
  path: resolve(__dirname, "../.env"),
  override: true,
});

const tenantId = process.env.AZURE_TENANT_ID || "common";
const authority =
  process.env.AZURE_AUTHORITY ||
  `https://login.microsoftonline.com/${tenantId}`;

const env = {
  port: process.env.PORT || 4000,
  db: {
    host: process.env.DB_HOST || "localhost",
    port: Number(process.env.DB_PORT || 5454),
    user: process.env.DB_USER || "postgres",
    password: process.env.DB_PASSWORD || "postgres",
    database: process.env.DB_NAME || "idmed",
    ssl: process.env.DB_SSL === "true",
  },
  jwt: {
    secret: process.env.JWT_SECRET || "change-me",
    expiresIn: process.env.JWT_EXPIRES_IN || "1h",
  },
  azure: {
    clientId: process.env.AZURE_CLIENT_ID || "",
    tenantId,
    authority,
    bypassValidation: process.env.AZURE_BYPASS_VALIDATION === "true",
    allowedDomains: (process.env.AZURE_ALLOWED_DOMAINS || "")
      .split(",")
      .map((domain) => domain.trim().toLowerCase())
      .filter(Boolean),
  },
};

if (!env.azure.clientId && !env.azure.bypassValidation) {
  console.warn(
    "AZURE_CLIENT_ID não definido. Configure as variáveis de ambiente para autenticação Microsoft 365."
  );
}

export default env;
