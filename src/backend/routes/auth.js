import express from "express";
import jwt from "jsonwebtoken";
import asyncHandler from "../middleware/asyncHandler.js";
import authenticate from "../middleware/authenticate.js";
import { query, getClient } from "../config/database.js";
import env from "../config/env.js";
import { verifyMicrosoftToken } from "../services/azureVerifier.js";
import { recordAudit } from "../utils/audit.js";

const router = express.Router();

const ROLE_OVERRIDES = {
  "agnaldosamuel@ccsaude.org.mz": "ADMIN",
  "saluamamade@ccsaude.org.mz": "RH",
  "arlindachitlango@ccsaude.org.mz": "RH",
};

const DEFAULT_SECTOR_NAME = "Default";
const DEFAULT_SUPERVISOR_POSITION = "Gestora de Recursos Humanos";

const createHttpError = (status, message) => {
  const error = new Error(message);
  error.status = status;
  return error;
};

const resolveFriendlyPosition = (role = "") => {
  const normalized = (role || "").toUpperCase();
  switch (normalized) {
    case "ADMIN":
      return "Administrador";
    case "RH":
      return "Recursos Humanos";
    case "SUPERVISOR":
      return "Supervisor";
    default:
      return "Colaborador";
  }
};

const runQuery = (client, text, params = []) =>
  client ? client.query(text, params) : query(text, params);

const resolveDefaultSectorId = async (client) => {
  const { rows } = await runQuery(
    client,
    `SELECT id FROM sectors WHERE LOWER(name) = LOWER($1) LIMIT 1`,
    [DEFAULT_SECTOR_NAME]
  );
  const sectorId = rows[0]?.id;
  if (!sectorId) {
    throw createHttpError(
      400,
      `O sector padrão ('${DEFAULT_SECTOR_NAME}') não foi encontrado. Contacte o administrador do sistema.`
    );
  }
  return sectorId;
};

const resolveDefaultSupervisorId = async (client) => {
  const { rows } = await runQuery(
    client,
    `SELECT id FROM workers WHERE lower(position) = lower($1) ORDER BY created_at ASC LIMIT 1`,
    [DEFAULT_SUPERVISOR_POSITION]
  );
  const supervisorId = rows[0]?.id;
  if (!supervisorId) {
    throw createHttpError(
      400,
      `Não foi encontrado um supervisor padrão com a posição '${DEFAULT_SUPERVISOR_POSITION}'. Contacte o administrador do sistema.`
    );
  }
  return supervisorId;
};

const resolveDefaultHealthUnitId = async (client) => {
  const { rows } = await runQuery(
    client,
    `SELECT id FROM unidade_sanitaria WHERE is_active = TRUE ORDER BY id ASC LIMIT 1`
  );
  const healthUnitId = rows[0]?.id;
  if (!healthUnitId) {
    throw createHttpError(
      400,
      "Nenhuma unidade sanitária ativa encontrada. Configure unidades sanitárias antes de permitir o acesso."
    );
  }
  return healthUnitId;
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

const createWorkerRecord = async ({ fullName, email, role }, client) => {
  const resolvedName = fullName?.trim();
  const safeFullName = resolvedName && resolvedName.length ? resolvedName : email;
  const sectorId = await resolveDefaultSectorId(client);
  const supervisorId = await resolveDefaultSupervisorId(client);
  const healthUnitId = await resolveDefaultHealthUnitId(client);
  const friendlyPosition = resolveFriendlyPosition(role);

  const { rows } = await runQuery(
    client,
    `INSERT INTO workers (full_name, sector_id, health_unit_id, position, vacation_balance, supervisor_id, status)
     VALUES ($1, $2, $3, $4, $5, $6, 'active')
     RETURNING *`,
    [safeFullName, sectorId, healthUnitId, friendlyPosition, 0, supervisorId]
  );

  return rows[0];
};

const ensureWorkerAssociation = async (user, displayName) => {
  if (user.worker_id) {
    return { user, worker: null };
  }

  const client = await getClient();
  const fallbackName =
    displayName?.trim() || user.display_name?.trim() || user.email;

  try {
    await client.query("BEGIN");
    const worker = await createWorkerRecord(
      { fullName: fallbackName, email: user.email, role: user.role },
      client
    );
    const { rows } = await client.query(
      `UPDATE users
       SET worker_id = $1,
           display_name = COALESCE(display_name, $2),
           updated_at = NOW()
       WHERE id = $3
       RETURNING *`,
      [worker.id, fallbackName, user.id]
    );
    await client.query("COMMIT");
    return { user: rows[0], worker };
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
};

const createUserWithWorker = async ({ email, displayName, role }) => {
  const client = await getClient();
  const safeDisplayName = (displayName || email).trim();

  try {
    await client.query("BEGIN");
    const worker = await createWorkerRecord(
      { fullName: safeDisplayName, email, role },
      client
    );
    const { rows } = await client.query(
      `INSERT INTO users (email, display_name, role, status, worker_id)
       VALUES ($1, $2, $3, 'active', $4)
       RETURNING *`,
      [email, safeDisplayName, role, worker.id]
    );
    await client.query("COMMIT");
    return { user: rows[0], worker };
  } catch (error) {
    await client.query("ROLLBACK");
    if (error.status) {
      throw error;
    }
    if (error.code === UNIQUE_VIOLATION) {
      const existing = await findUserByEmail(email);
      if (existing) {
        return { user: existing, worker: null };
      }
    }
    throw error;
  } finally {
    client.release();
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

    console.log("[AUTH] Azure callback", {
      email,
      displayName,
      hasClaims: Boolean(claims),
    });

    if (!ensureAllowedDomain(email)) {
      return res.status(403).json({ error: "Domínio de e-mail não autorizado" });
    }

    let user = await findUserByEmail(email);

    if (user) {
      console.log("[AUTH] Utilizador existente", {
        userId: user.id,
        role: user.role,
        workerId: user.worker_id,
      });
    }

    const desiredRole = ROLE_OVERRIDES[email] || "SUPERVISOR";
    let userCreated = false;
    let workerCreatedOnProvisioning = null;

    if (!user) {
      try {
        const creationResult = await createUserWithWorker({
          email,
          displayName,
          role: desiredRole,
        });
        user = creationResult.user;
        workerCreatedOnProvisioning = creationResult.worker;
        userCreated = Boolean(creationResult.worker);
        if (userCreated) {
          console.log("[AUTH] Utilizador criado", {
            userId: user.id,
            role: user.role,
            workerId: user.worker_id,
          });
        } else {
          console.log("[AUTH] Utilizador localizado após tentativa de criação", {
            email,
            userId: user.id,
          });
        }
      } catch (creationError) {
        if (creationError.status) {
          return res.status(creationError.status).json({ error: creationError.message });
        }
        throw creationError;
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

    let workerCreatedDuringEnsure = null;
    try {
      const ensured = await ensureWorkerAssociation(user, displayName);
      user = ensured.user;
      workerCreatedDuringEnsure = ensured.worker;
      if (ensured.worker) {
        console.log("[AUTH] Trabalhador associado a utilizador existente", {
          userId: user.id,
          workerId: user.worker_id,
        });
      } else {
        console.log("[AUTH] Trabalhador existente validado", {
          userId: user.id,
          workerId: user.worker_id,
        });
      }
    } catch (workerError) {
      if (workerError.status) {
        return res.status(workerError.status).json({ error: workerError.message });
      }
      console.error("[AUTH] Falha ao provisionar trabalhador", workerError);
      throw workerError;
    }

    if (userCreated) {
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

    const workerToAudit = workerCreatedDuringEnsure || workerCreatedOnProvisioning;
    if (workerToAudit) {
      try {
        await recordAudit({
          entityType: "worker",
          entityId: workerToAudit.id,
          action: "create",
          description: `Trabalhador ${workerToAudit.full_name} criado automaticamente durante provisionamento.`,
        });
      } catch (auditError) {
        console.warn("Não foi possível registar auditoria para novo trabalhador", auditError);
      }
    }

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
