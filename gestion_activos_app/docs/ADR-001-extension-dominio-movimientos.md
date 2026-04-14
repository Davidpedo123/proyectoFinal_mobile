# ADR-001: Extensión del dominio de activos y auditoría de movimientos

## Estado
Propuesto

## Fecha
2026-04-11

## Contexto

La aplicación móvil existente (Flutter) implementaba el flujo básico de escaneo de seriales, generación de códigos QR/barras y persistencia local en SQLite. Sin embargo, carecía de funcionalidades clave del dominio de negocio descritas en la propuesta del proyecto:

- **Sin trazabilidad**: No existía registro de movimientos (entradas, salidas, asignaciones, retiros) ni auditoría inmutable (TI_Movimientos).
- **Sin asignación**: No se podía registrar a qué usuario o departamento se asignaba un activo.
- **Sin búsqueda/filtro**: La lista de activos no permitía buscar ni filtrar por categoría, movimiento o texto libre.
- **Sin edición/eliminación**: Una vez registrado un activo, no había forma de modificarlo o eliminarlo desde el UI.
- **Sin perfil de sesión**: No se registraba quién realizaba las operaciones, lo cual es requisito para la auditoría.
- **Sin historial por activo**: No se podía ver el historial de movimientos de un activo específico.

## Decisión

Se extiende el modelo de dominio y la capa de datos para cubrir las funcionalidades del negocio, manteniendo todo local (SQLite) sin dependencia de API externa.

### 1. Modelo Asset — Campos nuevos

| Campo | Tipo | Default | Justificación |
|---|---|---|---|
| `departamento` | String | `''` | Permite registrar a qué departamento pertenece el activo (requisito TI_Inventario) |
| `usuarioAsignado` | String | `''` | Permite registrar a quién se asigna el activo (requisito TI_Inventario) |

### 2. Modelo Movement — Nuevo modelo inmutable

Se crea el modelo `Movement` que representa la tabla `TI_Movimientos` del diseño original:

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | int? | PK autoincrement |
| `tipoMovimiento` | String | 'Entrada', 'Salida', 'Asignacion', 'Retiro' |
| `serial` | String | Serial del activo asociado |
| `modelo` | String | Modelo del activo (desnormalizado para consulta rápida) |
| `usuarioSistema` | String | Usuario que realizó la operación |
| `fechaHora` | DateTime | Timestamp de la operación |
| `ipOrigen` | String | IP de origen (preparado para cuando exista API) |
| `observaciones` | String | Notas adicionales |

**Regla de negocio**: Los registros de movimiento son inmutables — no se editan ni eliminan, solo se crean.

### 3. Modelo User — Sesión local simple

Modelo mínimo para rastrear quién usa la app (sin LDAP):

| Campo | Tipo | Descripción |
|---|---|---|
| `username` | String | Identificador del usuario |
| `nombre` | String | Nombre completo |
| `rol` | String | 'Tecnico' o 'Administrador' |

Se persiste en SharedPreferences. No requiere autenticación; se configura desde la pestaña de perfil.

### 4. DatabaseHelper — Schema v4

Cambios en el esquema SQLite:

- **v3**: Se agregan columnas `departamento` y `usuarioAsignado` a tabla `assets` (ALTER TABLE).
- **v4**: Se crea tabla `movements` con columnas en snake_case (`tipo_movimiento`, `usuario_sistema`, `fecha_hora`, `ip_origen`) e índices en `serial` y `fecha_hora`.

Nuevos métodos: `searchAssets()`, `insertMovement()`, `getAllMovements()`, `getMovementsBySerial()`, `getMovementsByType()`, `getMovementCount()`, `getEntradasCount()`, `getSalidasCount()`.

### 5. AssetProvider — Refactor completo

Se elimina el toggle de entorno (test/production) y se consolida en un único modo local (SQLite). Cambios principales:

- **Lista de movimientos**: Se mantiene `_movements` en memoria sincronizada con SQLite.
- **Sesión de usuario**: `SessionUser` interno con persistencia en SharedPreferences.
- **Registro automático de movimientos**: Toda operación CRUD sobre activos genera un `Movement`:
  - `addAsset()` → registra movimiento tipo 'Entrada' o 'Salida'
  - `removeAsset()` → registra movimiento tipo 'Retiro'
  - `updateAsset()` → si cambia `movimiento`, registra el nuevo tipo
  - `assignAsset()` → registra movimiento tipo 'Asignacion'
- **Búsqueda**: `searchAssets(query)` filtra por serial, modelo, categoría, departamento, usuarioAsignado.
- **Movimientos por activo**: `getMovementsForAsset(serial)` filtra la lista en memoria.

### 6. HomeScreen — 4 pestañas

La navegación inferior pasa de 2 a 4 tabs:

| Tab | Icono | Contenido |
|---|---|---|
| Inicio | `dashboard` | Saludo, estadísticas, acciones rápidas, últimos 5 activos |
| Activos | `inventory_2` | Lista con búsqueda, filtros por movimiento y categoría |
| Movimientos | `history` | Lista de todos los movimientos con filtros y búsqueda |
| Perfil | `person` | Configuración de sesión + resumen del sistema |

En la pestaña Activos se agregan:
- `SearchBar` con búsqueda por serial, modelo, departamento, usuario
- `FilterChip` por tipo de movimiento (Todos/Entrada/Salida)
- `FilterChip` por categoría

### 7. AssetDetailScreen — Operaciones de dominio

Se agregan acciones a través de menú popup y botones inline:

| Acción | Descripción |
|---|---|
| Editar | Permite modificar modelo, categoría, estado, departamento, usuario |
| Cambiar movimiento | Diálogo para Entrada↔Salida con observaciones |
| Asignar | Diálogo para registrar usuario y departamento |
| Eliminar | Confirmación → elimina activo + registra movimiento 'Retiro' |
| Compartir | Ya existente (QR, barras, ambos) |

Se agrega sección **Historial de movimientos** al final del detalle, mostrando todos los `Movement` asociados al serial.

### 8. MovementsScreen — Nueva pantalla

Pantalla completa de auditoría:
- FilterChips: Todos, Entrada, Salida, Asignacion, Retiro
- SearchBar: filtra por serial o usuarioSistema
- Lista de tarjetas con icono color-coded, serial, modelo, usuario, fecha, IP, observaciones
- Pull-to-refresh
- Empty states (sin datos / sin resultados)

### 9. Dependencias

Se agrega:
- `intl: ^0.19.0` — Formateo de fechas (`DateFormat`)

Se remueve del scope (no se instala):
- `http` — Sin API por ahora
- `connectivity_plus` — Sin detección de red por ahora

### 10. Archivos eliminados

Se remueven los archivos creados por agents que no corresponden al scope actual:
- `services/api_service.dart`
- `services/connectivity_service.dart`
- `services/auth_provider.dart`
- `screens/login_screen.dart`

## Consecuencias

### Positivas
- Trazabilidad completa: toda operación genera un registro de auditoría inmutable.
- Asignación de activos a usuarios y departamentos funcional.
- Búsqueda y filtrado operativos en la lista de activos.
- Edición, eliminación y cambio de movimiento desde el UI.
- Sesión de usuario local para registrar quién hace qué.
- Historial de movimientos por activo y global.
- Preparado para integración con API cuando el backend esté disponible (campos como `ipOrigen` ya existen en el modelo).

### Negativas
- Sin autenticación real: cualquier persona puede cambiar el usuario de sesión.
- Sin sincronización con servidor: los datos son solo locales.
- La desnormalización de `modelo` en `Movement` podría desincronizarse si se edita el modelo del activo sin crear un movimiento asociado.

### Riesgos
- Migración de schema SQLite de v2→v4: los ALTER TABLE son seguros, pero si un usuario tiene datos existentes debe probarse el upgrade path.
- Los registros de movimiento son inmutables por diseño de negocio, pero a nivel SQLite no hay constraint que lo proteja — se confía en la capa de aplicación.

## Alternativas consideradas

1. **Mantener el toggle test/production**: Se descartó porque la API no existe aún y agrega complejidad sin beneficio.
2. **LDAP local**: Se descartó por indicación del usuario — solo lógica de dominio.
3. **Tabla separada para asignaciones**: Se descartó — un `Movement` tipo 'Asignacion' cubre el caso de uso.