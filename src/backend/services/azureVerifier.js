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

export const verifyMicrosoftToken = (accessToken) =>
  new Promise((resolve, reject) => {
    jwt.verify(
      accessToken,
      getKey,
      {
        audience: env.azure.clientId,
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
