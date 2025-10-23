import jwt from "jsonwebtoken";
import env from "../config/env.js";

const authenticate = (req, res, next) => {
  const header = req.headers.authorization || "";
  if (!header.startsWith("Bearer ")) {
    return res.status(401).json({ error: "Não autenticado" });
  }

  const token = header.slice(7);
  try {
    const payload = jwt.verify(token, env.jwt.secret);
    req.user = {
      id: payload.sub,
      email: payload.email,
      role: payload.role,
      workerId: payload.workerId,
    };
    return next();
  } catch (error) {
    return res.status(401).json({ error: "Token inválido" });
  }
};

export default authenticate;
