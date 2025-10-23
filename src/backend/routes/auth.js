import express from "express";
import jwt from "jsonwebtoken";
import asyncHandler from "../middleware/asyncHandler.js";
import authenticate from "../middleware/authenticate.js";
import { query } from "../config/database.js";
import env from "../config/env.js";
import { verifyMicrosoftToken } from "../services/azureVerifier.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const ROLE_OVERRIDES = {
  "agnaldosamuel@ccsaude.org.mz": "ADMIN",
  "saluamamade@ccsaude.org.mz": "RH",
  "arlindachitlango@ccsaude.org.mz": "RH",
};

const mapUser = (row) => ({
  id: row.id,
  workerId: row.worker_id,
  email: row.email,
  displayName: row.display_name,
  role: row.role,
  status: row.status,
  notes: row.notes,
  createdAt: row.created_at,
  updatedAt: row.updated_at,
});

const findUserByEmail = async (email) => {
  const { rows } = await query(
    `SELECT * FROM users WHERE LOWER(email) = LOWER($1) LIMIT 1`,
    [email]
  );
  return rows[0] || null;
};

const UNIQUE_VIOLATION = "23505";

const getDefaultSectorId = async () => {
  const { rows } = await query(
    `SELECT id FROM sectors WHERE is_active = TRUE ORDER BY created_at ASC LIMIT 1`
  );
  return rows[0]?.id || null;
};

const ensureWorkerRecord = async (user, displayName) => {
  if (user.worker_id) {
    return user;
  }

  const sectorId = await getDefaultSectorId();
  if (!sectorId) {
    throw new Error("Nenhum sector ativo configurado. Defina um sector antes de criar utilizadores.");
  }

  const position = user.role ? user.role.toUpperCase() : "COLABORADOR";
  const friendlyPosition =
    position === "ADMIN"
      ? "Administrador"
      : position === "RH"
      ? "Recursos Humanos"
      : position === "SUPERVISOR"
      ? "Supervisor"
      : "Colaborador";

  const safeName = displayName?.trim() || user.email;

  const { rows } = await query(
    `INSERT INTO workers (full_name, sector_id, unit, position, vacation_balance, supervisor_id, status)
     VALUES ($1, $2, $3, $4, $5, $6, 'active')
     RETURNING id`,
    [safeName, sectorId, null, friendlyPosition, 0, null]
  );
  const workerId = rows[0].id;

  await query(
    `UPDATE users SET worker_id = $1, updated_at = NOW() WHERE id = $2`,
    [workerId, user.id]
  );

  return { ...user, worker_id: workerId };
};

const createUser = async ({ email, displayName, role }) => {
  const safeDisplayName = (displayName || email).trim();
  try {
    const { rows } = await query(
      `INSERT INTO users (email, display_name, role, status)
       VALUES ($1, $2, $3, 'active')
       RETURNING *`,
      [email, safeDisplayName, role]
    );
    return rows[0];
  } catch (error) {
    if (error.code === UNIQUE_VIOLATION) {
      const existing = await findUserByEmail(email);
      if (existing) {
        return existing;
      }
    }
    throw error;
  }
};

const issueBackendToken = (user) =>
  jwt.sign(
    {
      sub: user.id,
      email: user.email,
      role: user.role,
      workerId: user.worker_id,
    },
    env.jwt.secret,
    { expiresIn: env.jwt.expiresIn }
  );

const ensureAllowedDomain = (email) => {
  if (!env.azure.allowedDomains.length) {
    return true;
  }
  const domain = email.split("@").pop().toLowerCase();
  return env.azure.allowedDomains.includes(domain);
};

router.post(
  "/m365",
  asyncHandler(async (req, res) => {
    const {
      accessToken,
      email: emailFallback,
      displayName: displayNameFallback,
      name: nameFallback,
    } = req.body;

    if (!env.azure.clientId && !env.azure.bypassValidation) {
      return res
        .status(500)
        .json({ error: "Configuração Azure App Registration em falta no servidor." });
    }

    let claims;
    if (!accessToken && !env.azure.bypassValidation) {
      return res.status(400).json({ error: "Token de acesso é obrigatório" });
    }

    if (accessToken) {
      try {
        claims = await verifyMicrosoftToken(accessToken);
      } catch (error) {
        return res.status(401).json({ error: "Token Microsoft inválido", details: error.message });
      }
    }

    const email = (claims?.preferred_username || claims?.email || claims?.upn || emailFallback || "")
      .trim()
      .toLowerCase();
    const displayName = (claims?.name || displayNameFallback || nameFallback || email).trim();

    if (!email) {
      return res.status(400).json({ error: "Não foi possível determinar o e-mail do utilizador" });
    }

    if (!ensureAllowedDomain(email)) {
      return res.status(403).json({ error: "Domínio de e-mail não autorizado" });
    }

    let user = await findUserByEmail(email);

    if (!user) {
      const role = ROLE_OVERRIDES[email] || "SUPERVISOR";
      user = await createUser({ email, displayName, role });
      try {
        await recordAudit({
          entityType: "user",
          entityId: user.id,
          action: "create",
          description: `Utilizador ${email} criado automaticamente após login Microsoft`,
        });
      } catch (auditError) {
        console.warn("Não foi possível registar auditoria para novo utilizador", auditError);
      }
    }

    const overrideRole = ROLE_OVERRIDES[email];
    if (overrideRole && user.role !== overrideRole) {
      const { rows } = await query(
        `UPDATE users SET role = $1, updated_at = NOW() WHERE id = $2 RETURNING *`,
        [overrideRole, user.id]
      );
      user = rows[0];
    }

    if (!user.display_name && displayName) {
      const { rows } = await query(
        `UPDATE users SET display_name = $1, updated_at = NOW() WHERE id = $2 RETURNING *`,
        [displayName, user.id]
      );
      user = rows[0];
    }

    user = await ensureWorkerRecord(user, displayName);

    if (user.status !== "active") {
      return res.status(403).json({ error: "Conta desativada. Contacte o administrador." });
    }

    const token = issueBackendToken(user);

    res.json({
      token,
      user: mapUser(user),
    });
  })
);

router.post(
  "/logout",
  authenticate,
  asyncHandler(async (req, res) => {
    res.json({ success: true });
  })
);

router.get(
  "/me",
  authenticate,
  asyncHandler(async (req, res) => {
    const { rows } = await query(
      `SELECT * FROM users WHERE id = $1 LIMIT 1`,
      [req.user.id]
    );
    const user = rows[0];
    if (!user) {
      return res.status(404).json({ error: "Utilizador não encontrado" });
    }
    res.json(mapUser(user));
  })
);

export default router;
