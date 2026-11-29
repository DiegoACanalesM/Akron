-- AKRON - Security roles and supporting indexes
-- Run after 06_compliance_schemas.sql and 07_compliance_reports_audit.sql.
-- Set the rol_aplicacion password separately in pgAdmin or with psql \password.
\set ON_ERROR_STOP on

-- Roles are cluster-level objects; create them only when absent.
DO $roles$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_lectura') THEN
        CREATE ROLE rol_lectura NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_operacion') THEN
        CREATE ROLE rol_operacion NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_administracion') THEN
        CREATE ROLE rol_administracion NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'rol_aplicacion') THEN
        CREATE ROLE rol_aplicacion LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE;
    END IF;
END
$roles$;

-- Normalize role attributes even if these roles existed before this migration.
ALTER ROLE rol_lectura NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
ALTER ROLE rol_operacion NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
ALTER ROLE rol_administracion NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE;
ALTER ROLE rol_aplicacion WITH LOGIN INHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE;

GRANT CONNECT ON DATABASE akron_db TO rol_aplicacion;

GRANT USAGE ON SCHEMA app, reportes TO rol_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA app TO rol_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA reportes TO rol_lectura;

GRANT USAGE ON SCHEMA app, reportes TO rol_operacion;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA app TO rol_operacion;
GRANT SELECT ON ALL TABLES IN SCHEMA reportes TO rol_operacion;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA app TO rol_operacion;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA app, reportes, audit TO rol_operacion;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA app, reportes, audit TO rol_operacion;

GRANT USAGE ON SCHEMA app, reportes, audit TO rol_administracion;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA app, audit TO rol_administracion;
GRANT SELECT ON ALL TABLES IN SCHEMA reportes TO rol_administracion;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA app, audit TO rol_administracion;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA app, reportes, audit TO rol_administracion;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA app, reportes, audit TO rol_administracion;

-- The application login inherits the operational and read-only permissions.
GRANT rol_operacion, rol_lectura TO rol_aplicacion;
GRANT USAGE ON SCHEMA app, reportes TO rol_aplicacion;

-- The validator requires that PUBLIC has no direct privileges on app tables.
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA app FROM PUBLIC;

-- Default schema resolution preserves Java's unqualified SQL statements.
ALTER ROLE rol_aplicacion IN DATABASE akron_db SET search_path TO app, public;

-- Indexes for foreign-key columns not already leading an existing index.
CREATE INDEX IF NOT EXISTS idx_user_roles_role_id ON app.user_roles(role_id);
CREATE INDEX IF NOT EXISTS idx_role_permissions_permission_id ON app.role_permissions(permission_id);
CREATE INDEX IF NOT EXISTS idx_user_permissions_permission_id ON app.user_permissions(permission_id);
CREATE INDEX IF NOT EXISTS idx_sales_payment_method_id ON app.sales(payment_method_id);
CREATE INDEX IF NOT EXISTS idx_inventory_movements_sale_detail_id
    ON app.inventory_movements(sale_detail_id);

-- Ensure the runtime role can use the application schema and sequences.
GRANT USAGE ON SCHEMA app TO rol_aplicacion;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA app TO rol_aplicacion;

-- IMPORTANT: set a strong password outside version control before configuring
-- AKRON_DB_USER=rol_aplicacion and AKRON_DB_PASSWORD in the runtime environment.
