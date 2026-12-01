# Scripts PostgreSQL de AKRON

Este paquete contiene exclusivamente la base de datos PostgreSQL de AKRON.

## Instalación base

Ejecutar en este orden:

1. `01_create_database.sql` conectado a la base administrativa `postgres`.
2. Conectarse a `akron_db`.
3. `02_create_tables.sql`.
4. `03_create_indexes.sql`.
5. `04_create_views.sql`.
6. `05_initial_data.sql`.

## Desde pgAdmin

Abrir Query Tool conectado a `postgres` y ejecutar el primer script. Luego cambiar la conexión a `akron_db` y ejecutar los scripts restantes, uno por uno y en orden.

## Desde psql

```bash
psql -U postgres -d postgres -f database/01_create_database.sql
psql -U postgres -d akron_db -f database/02_create_tables.sql
psql -U postgres -d akron_db -f database/03_create_indexes.sql
psql -U postgres -d akron_db -f database/04_create_views.sql
psql -U postgres -d akron_db -f database/05_initial_data.sql
```

El primer script requiere privilegio `CREATEDB`. No se ejecuta conectado a `akron_db`.

## Preparación académica

Para preparar una base independiente de evaluación y cubrir la estructura solicitada por el verificador del curso, ejecutar también los scripts:

7. `06_compliance_schemas.sql`.
8. `07_compliance_reports_audit.sql`.
9. `08_compliance_security_indexes.sql`.
10. `09_validation_seed.sql`.

El script 09 crea un usuario técnico de validación solo si no existe un usuario activo. Su marcador de contraseña no es un hash válido y no permite iniciar sesión. No requiere abrir AKRON ni configurar Java.

La semilla 09 inserta datos ficticios y solo debe utilizarse en una base desechable de evaluación. No ejecutarla sobre una base con información real ni repetirla sobre la misma base ya sembrada.

## Alcance y seguridad

- Los scripts originales 01 a 05 crean la estructura funcional inicial de AKRON.
- Los scripts 06 a 08 agregan esquemas académicos, vistas, rutinas, auditoría, roles e índices.
- No se incluyen usuarios ni contraseñas reales.
- El rol `rol_aplicacion` se crea sin contraseña; si se usa la aplicación, establecerla por un canal local seguro.
- No ejecutar migraciones sobre una instalación existente sin respaldo.
- La revisión realizada sin PostgreSQL es estática: no equivale a una ejecución ni a un resultado del verificador.
