import jwt from "jsonwebtoken";
import jwksClient from "jwks-rsa";
import env from "../config/env.js";

const client = jwksClient({
  cache: true,
  cacheMaxEntries: 5,
  cacheMaxAge: 10 * 60 * 1000,
  jwksUri: `${env.azure.authority}/discovery/v2.0/keys`,
  timeout: 30000,
});

const getKey = (header, callback) => {
  client.getSigningKey(header.kid, (err, key) => {
    if (err) {
      callback(err);
    } else {
      const signingKey = key.getPublicKey();
      callback(null, signingKey);
    }
  });
};

// Vários tokens Entra podem trazer aud como GUID ou como "api://<guid>".
const expectedAudiences = [env.azure.clientId];
if (env.azure.clientId && !env.azure.clientId.startsWith("api://")) {
  expectedAudiences.push(`api://${env.azure.clientId}`);
}

export const verifyMicrosoftToken = (accessToken) =>
  new Promise((resolve, reject) => {
    jwt.verify(
      accessToken,
      getKey,
      {
        audience: expectedAudiences,
        algorithms: ["RS256"],
      },
      (err, decoded) => {
        if (err) {
          reject(err);
          return;
        }
        if (!decoded) {
          reject(new Error("Token inválido"));
          return;
        }
        resolve(decoded);
      }
    );
  });

export default verifyMicrosoftToken;
