-- Habilitar geração de UUIDs
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Função utilitária para atualizar automaticamente o campo updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Sectores de Trabalho
CREATE TABLE IF NOT EXISTS sectors (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL UNIQUE,
  unit TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_sectors_updated ON sectors;
CREATE TRIGGER trg_sectors_updated
BEFORE UPDATE ON sectors
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TABLE IF NOT EXISTS provincia (
  id SERIAL PRIMARY KEY,
  nome TEXT NOT NULL UNIQUE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_provincia_updated ON provincia;
CREATE TRIGGER trg_provincia_updated
BEFORE UPDATE ON provincia
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TABLE IF NOT EXISTS distrito (
  id SERIAL PRIMARY KEY,
  nome TEXT NOT NULL UNIQUE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_distrito_updated ON distrito;
CREATE TRIGGER trg_distrito_updated
BEFORE UPDATE ON distrito
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TABLE IF NOT EXISTS unidade_sanitaria (
  id SERIAL PRIMARY KEY,
  provincia_id INTEGER NOT NULL REFERENCES provincia(id) ON DELETE RESTRICT,
  distrito_id INTEGER NOT NULL REFERENCES distrito(id) ON DELETE RESTRICT,
  nome TEXT NOT NULL UNIQUE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_unidade_sanitaria_updated ON unidade_sanitaria;
CREATE TRIGGER trg_unidade_sanitaria_updated
BEFORE UPDATE ON unidade_sanitaria
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TABLE IF NOT EXISTS workers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  full_name TEXT NOT NULL,
  sector_id UUID NOT NULL REFERENCES sectors(id) ON DELETE RESTRICT,
  health_unit_id INTEGER NOT NULL REFERENCES unidade_sanitaria(id) ON DELETE RESTRICT,
  position TEXT,
  vacation_balance NUMERIC(6,2) NOT NULL DEFAULT 0,
  supervisor_id UUID REFERENCES workers(id) ON DELETE SET NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO provincia (id, nome)
VALUES (1, 'Genérica')
ON CONFLICT (id) DO NOTHING;

INSERT INTO distrito (id, nome)
VALUES (1, 'Genérico')
ON CONFLICT (id) DO NOTHING;

INSERT INTO unidade_sanitaria (id, provincia_id, distrito_id, nome)
VALUES (1, 1, 1, 'Unidade Sanitária Genérica')
ON CONFLICT (id) DO NOTHING;

SELECT setval(
  pg_get_serial_sequence('provincia', 'id'),
  GREATEST((SELECT COALESCE(MAX(id), 1) FROM provincia), 1),
  TRUE
);

SELECT setval(
  pg_get_serial_sequence('distrito', 'id'),
  GREATEST((SELECT COALESCE(MAX(id), 1) FROM distrito), 1),
  TRUE
);

SELECT setval(
  pg_get_serial_sequence('unidade_sanitaria', 'id'),
  GREATEST((SELECT COALESCE(MAX(id), 1) FROM unidade_sanitaria), 1),
  TRUE
);

ALTER TABLE workers
  ADD COLUMN IF NOT EXISTS health_unit_id INTEGER REFERENCES unidade_sanitaria(id) ON DELETE RESTRICT;

UPDATE workers
SET health_unit_id = COALESCE(health_unit_id, 1)
WHERE health_unit_id IS NULL;

ALTER TABLE workers
  ALTER COLUMN health_unit_id SET NOT NULL;

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'workers' AND column_name = 'unit'
  ) THEN
    ALTER TABLE workers DROP COLUMN unit;
  END IF;
EXCEPTION WHEN undefined_column THEN
  NULL;
END $$;

CREATE INDEX IF NOT EXISTS idx_workers_sector ON workers(sector_id);
CREATE INDEX IF NOT EXISTS idx_workers_status ON workers(status);
CREATE INDEX IF NOT EXISTS idx_workers_health_unit ON workers(health_unit_id);

DROP TRIGGER IF EXISTS trg_workers_updated ON workers;
CREATE TRIGGER trg_workers_updated
BEFORE UPDATE ON workers
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Utilizadores
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  worker_id UUID REFERENCES workers(id) ON DELETE SET NULL,
  email TEXT NOT NULL UNIQUE,
  display_name TEXT,
  role TEXT NOT NULL CHECK (role IN ('SUPERVISOR', 'RH', 'ADMIN')),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'inactive')),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);

DROP TRIGGER IF EXISTS trg_users_updated ON users;
CREATE TRIGGER trg_users_updated
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Pedidos de férias
CREATE TABLE IF NOT EXISTS vacation_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  worker_id UUID NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'approved', 'rejected', 'cancelled')),
  approver_id UUID REFERENCES users(id) ON DELETE SET NULL,
  requested_by UUID REFERENCES users(id) ON DELETE SET NULL,
  business_days INTEGER NOT NULL DEFAULT 0,
  approved_at TIMESTAMPTZ,
  rejected_at TIMESTAMPTZ,
  cancelled_at TIMESTAMPTZ,
  notes TEXT,
  rejection_reason TEXT,
  cancel_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (end_date >= start_date)
);

CREATE INDEX IF NOT EXISTS idx_vacation_worker ON vacation_requests(worker_id);
CREATE INDEX IF NOT EXISTS idx_vacation_status ON vacation_requests(status);
CREATE INDEX IF NOT EXISTS idx_vacation_period ON vacation_requests(start_date, end_date);

DROP TRIGGER IF EXISTS trg_vacations_updated ON vacation_requests;
CREATE TRIGGER trg_vacations_updated
BEFORE UPDATE ON vacation_requests
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

ALTER TABLE vacation_requests
  ADD COLUMN IF NOT EXISTS requested_by UUID REFERENCES users(id) ON DELETE SET NULL;

ALTER TABLE vacation_requests
  ADD COLUMN IF NOT EXISTS business_days INTEGER DEFAULT 0;

ALTER TABLE vacation_requests
  ADD COLUMN IF NOT EXISTS holiday_days INTEGER DEFAULT 0;

ALTER TABLE vacation_requests
  ADD COLUMN IF NOT EXISTS weekend_days INTEGER DEFAULT 0;

ALTER TABLE vacation_requests
  ADD COLUMN IF NOT EXISTS approved_at TIMESTAMPTZ;

ALTER TABLE vacation_requests
  ADD COLUMN IF NOT EXISTS rejected_at TIMESTAMPTZ;

ALTER TABLE vacation_requests
  ADD COLUMN IF NOT EXISTS cancelled_at TIMESTAMPTZ;

UPDATE vacation_requests
SET business_days = CASE
  WHEN business_days IS NOT NULL AND business_days > 0 THEN business_days
  ELSE GREATEST(1, (DATE_PART('day', end_date::timestamp - start_date::timestamp) + 1))
END,
holiday_days = COALESCE(holiday_days, 0),
weekend_days = COALESCE(weekend_days, 0),
approved_at = CASE WHEN status = 'approved' AND approved_at IS NULL THEN updated_at ELSE approved_at END,
rejected_at = CASE WHEN status = 'rejected' AND rejected_at IS NULL THEN updated_at ELSE rejected_at END,
cancelled_at = CASE WHEN status = 'cancelled' AND cancelled_at IS NULL THEN updated_at ELSE cancelled_at END;

ALTER TABLE vacation_requests
  ALTER COLUMN business_days SET NOT NULL;

ALTER TABLE vacation_requests
  ALTER COLUMN holiday_days SET NOT NULL;

ALTER TABLE vacation_requests
  ALTER COLUMN weekend_days SET NOT NULL;

-- Notificações
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  message TEXT NOT NULL,
  related_entity_id UUID,
  read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(read);

DROP TRIGGER IF EXISTS trg_notifications_updated ON notifications;
CREATE TRIGGER trg_notifications_updated
BEFORE UPDATE ON notifications
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

ALTER TABLE notifications
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES users(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);

CREATE TABLE IF NOT EXISTS holidays (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  holiday_date DATE NOT NULL UNIQUE,
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_holidays_updated ON holidays;
CREATE TRIGGER trg_holidays_updated
BEFORE UPDATE ON holidays
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TABLE IF NOT EXISTS vacation_request_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  vacation_request_id UUID NOT NULL REFERENCES vacation_requests(id) ON DELETE CASCADE,
  action TEXT NOT NULL,
  details TEXT,
  performed_by UUID REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Logs de auditoria
CREATE TABLE IF NOT EXISTS audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  entity_type TEXT NOT NULL,
  entity_id UUID NOT NULL,
  action TEXT NOT NULL,
  actor_id UUID,
  description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_audit_entity_type ON audit_logs(entity_type);
CREATE INDEX IF NOT EXISTS idx_audit_entity_id ON audit_logs(entity_id);

-- Configurações globais
CREATE TABLE IF NOT EXISTS settings (
  id SMALLINT PRIMARY KEY DEFAULT 1,
  high_balance_threshold INTEGER NOT NULL DEFAULT 15,
  leave_year_start DATE,
  notify_pending BOOLEAN NOT NULL DEFAULT FALSE,
  notify_upcoming BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO settings (id)
VALUES (1)
ON CONFLICT (id) DO NOTHING;

-- Dados iniciais
INSERT INTO sectors (id, name, unit)
VALUES
  ('11111111-1111-1111-1111-111111111111', 'Recursos Humanos', 'Sede Central'),
  ('22222222-2222-2222-2222-222222222222', 'Operações', 'Unidade Provincial')
ON CONFLICT (name) DO NOTHING;

INSERT INTO workers (id, full_name, sector_id, health_unit_id, position, vacation_balance, status)
VALUES
  ('33333333-3333-3333-3333-333333333333', 'Ana Pereira', '11111111-1111-1111-1111-111111111111', 1, 'Especialista de RH', 18, 'active'),
  ('44444444-4444-4444-4444-444444444444', 'Carlos Silva', '22222222-2222-2222-2222-222222222222', 1, 'Coordenador Operacional', 23, 'active'),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'Agnaldo Samuel', '11111111-1111-1111-1111-111111111111', 1, 'Administrador de Sistemas', 22, 'active'),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'Salua Mamade', '11111111-1111-1111-1111-111111111111', 1, 'Especialista de RH', 20, 'active'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', 'Arlinda Chitlango', '11111111-1111-1111-1111-111111111111', 1, 'Gestora de Recursos Humanos', 18, 'active')
ON CONFLICT (id) DO NOTHING;

INSERT INTO users (id, worker_id, email, display_name, role, status)
VALUES
  ('55555555-5555-5555-5555-555555555555', '33333333-3333-3333-3333-333333333333', 'supervisor@sts.org', 'Supervisor Geral', 'SUPERVISOR', 'active'),
  ('66666666-6666-6666-6666-666666666666', '44444444-4444-4444-4444-444444444444', 'rh@sts.org', 'Recursos Humanos', 'RH', 'active'),
  ('dddddddd-dddd-dddd-dddd-dddddddddddd', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'agnaldosamuel@ccsaude.org.mz', 'Agnaldo Samuel', 'ADMIN', 'active'),
  ('eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'saluamamade@ccsaude.org.mz', 'Salua Mamade', 'RH', 'active'),
  ('ffffffff-ffff-ffff-ffff-ffffffffffff', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'arlindachitlango@ccsaude.org.mz', 'Arlinda Chitlango', 'RH', 'active')
ON CONFLICT (email) DO NOTHING;

INSERT INTO vacation_requests (id, worker_id, start_date, end_date, status, approver_id, business_days, holiday_days, weekend_days)
VALUES
  ('77777777-7777-7777-7777-777777777777', '33333333-3333-3333-3333-333333333333', DATE '2024-06-01', DATE '2024-06-10', 'approved', '66666666-6666-6666-6666-666666666666', 6, 0, 4),
  ('88888888-8888-8888-8888-888888888888', '44444444-4444-4444-4444-444444444444', DATE '2024-07-15', DATE '2024-07-25', 'pending', NULL, 9, 0, 2)
ON CONFLICT (id) DO NOTHING;

INSERT INTO notifications (id, type, message, related_entity_id)
VALUES
  ('99999999-9999-9999-9999-999999999999', 'approval', 'Pedido de férias vac-002 aguarda aprovação.', '88888888-8888-8888-8888-888888888888')
ON CONFLICT (id) DO NOTHING;
