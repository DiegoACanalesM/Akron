# AKRON - Cumplimiento del verificador académico

Esta carpeta contiene una preparación SQL separada para los 27 criterios del
archivo oficial `verificar_proyecto.sql`. No modifica código Java.

## Estado y precauciones

- Los scripts originales `01_create_database.sql` a `05_initial_data.sql`
  se conservan.
- Los scripts de cumplimiento no se ejecutan automáticamente durante la
  instalación normal.
- No ejecutar una migración sobre una base con datos reales sin respaldo.
- `09_validation_seed.sql` utiliza datos ficticios y está destinado únicamente
  a una base desechable de evaluación.
- El validador oficial debe conservarse intacto.

## Orden para una base académica independiente

1. Crear la base y aplicar los scripts originales 01 a 05.
2. Ejecutar `06_compliance_schemas.sql`.
3. Ejecutar `07_compliance_reports_audit.sql`.
4. Ejecutar `08_compliance_security_indexes.sql`.
5. Ejecutar `09_validation_seed.sql`.
6. Ejecutar el verificador oficial `verificar_proyecto.sql` desde `psql` y
   guardar su salida como evidencia, cuando se disponga de PostgreSQL.

La semilla 09 crea un usuario técnico de validación si la base no tiene un
usuario activo. El valor almacenado en `password_hash` es un marcador inválido
deliberadamente: no constituye una contraseña ni permite autenticación. Por
eso, la preparación académica no necesita abrir la aplicación Java.

## Compatibilidad Java

Las tablas conservan sus nombres. El rol `rol_aplicacion` recibe
`search_path = app, public` para que consultas Java no calificadas como
`SELECT ... FROM products` resuelvan la tabla en el esquema `app`.

El cambio de `search_path` se aplica a conexiones nuevas. Reiniciar la
aplicación después de una migración y configurar las credenciales fuera del
repositorio.

## Seguridad

El rol `rol_aplicacion` se crea sin contraseña. Si se necesita ejecutar la
aplicación, establecer una contraseña local segura mediante `\\password
rol_aplicacion` en `psql`. No incluir contraseñas reales en SQL versionado.

Los tres roles de grupo son:
- `rol_lectura`: lectura.
- `rol_operacion`: operaciones CRUD de la aplicación.
- `rol_administracion`: administración de datos.

## Limitaciones y alcance de la revisión

- Los triggers de auditoría registran el usuario de PostgreSQL, no el usuario
  humano autenticado dentro de AKRON.
- El trigger de inventario comprueba que `stock_after` coincida con el stock
  actual del producto. Su comportamiento con ventas, reversiones y ajustes
  requiere pruebas reales antes de utilizarlo en producción.
- El verificador comprueba estructura y cantidades; no demuestra por sí solo
  la calidad funcional del sistema.
- Esta entrega fue revisada estáticamente. Sin ejecutar PostgreSQL no se puede
  certificar que los scripts compilen, que el verificador produzca todos los
  estados esperados ni que las operaciones funcionen en tiempo de ejecución.

## Convenciones académicas y compatibilidad

Las vistas oficiales están en `reportes` y usan el prefijo `v_`. Se conservan
alias de compatibilidad `public.vw_*` para no romper consultas existentes que
pudieran referenciar los nombres anteriores.

Los roles PostgreSQL usan el prefijo `rol_`: `rol_lectura`,
`rol_operacion`, `rol_administracion` y `rol_aplicacion`.

Los nombres plurales de las tablas se conservan por compatibilidad con las
consultas Java actuales. La guía del curso solicita tablas en singular; esta
diferencia queda documentada como decisión de compatibilidad y debe consultarse
con el docente.
