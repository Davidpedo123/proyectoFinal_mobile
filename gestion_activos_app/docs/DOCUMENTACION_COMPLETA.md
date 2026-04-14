# Documentación Completa - Gestión de Activos TI (App Móvil)

> **Nombre de la aplicación**: Gestión Activos TI
> **Versión**: 1.0.0+1
> **Framework**: Flutter (Dart SDK ^3.11.1)
> **Plataforma**: Android / iOS
> **Fecha de documentación**: Abril 2026

---

## Tabla de Contenidos

1. [Documentación No Técnica](#1-documentación-no-técnica)
2. [Manual de Usuario](#2-manual-de-usuario)
3. [Documentación Técnica](#3-documentación-técnica)
4. [Documentación de Implementación](#4-documentación-de-implementación)
5. [Documentación de Ejecución](#5-documentación-de-ejecución)
6. [Componentes e Interacciones](#6-componentes-e-interacciones)

---

## 1. Documentación No Técnica

### 1.1 ¿Qué es Gestión de Activos TI?

Es una aplicación móvil diseñada para que técnicos y administradores de tecnología registren, controlen y auditen los activos tecnológicos de una organización (computadoras, impresoras, monitores, laptops, teléfonos, etc.).

### 1.2 ¿Qué problema resuelve?

En muchas organizaciones, el control de equipos tecnológicos se lleva en hojas de cálculo o papel, lo que genera:
- **Falta de trazabilidad**: No se sabe quién tuvo un equipo ni cuándo entró o salió.
- **Errores manuales**: Transcripción incorrecta de seriales o modelos.
- **Pérdida de información**: No hay historial de movimientos.
- **Falta de asignación**: No se registra a quién o qué departamento pertenece cada equipo.

Esta app soluciona esos problemas permitiendo:
- Escanear códigos de barras o QR para registrar activos automáticamente.
- Generar códigos QR y de barras para identificar equipos.
- Llevar un historial inmutable de cada movimiento (entradas, salidas, asignaciones, retiros).
- Asignar activos a usuarios y departamentos.
- Buscar y filtrar activos por múltiples criterios.
- Compartir códigos generados por WhatsApp, correo u otras apps.

### 1.3 ¿Quién la usa?

| Rol | Descripción |
|---|---|
| **Técnico de Campo** | Registra activos mediante escaneo, genera códigos, cambia estados de movimiento, asigna a usuarios. |
| **Administrador** | Además de lo anterior, puede eliminar activos y tiene visibilidad completa del sistema. |

> **Nota**: La sesión es local (sin autenticación LDAP). Cualquier usuario puede cambiar su rol desde la pestaña de perfil.

### 1.4 ¿Cómo funciona en pocas palabras?

1. **Escaneas** un código de barras o QR del equipo → la app identifica el serial y modelo.
2. **Registras** el activo como Entrada o Salida, eligiendo su categoría.
3. La app **genera automáticamente** un registro de auditoría (movimiento) que queda grabado para siempre.
4. Puedes **asignar** el activo a un usuario y departamento.
5. Puedes **cambiar** el movimiento (de Entrada a Salida o viceversa) en cualquier momento.
6. Puedes **generar y compartir** códigos QR/de barras para etiquetar físicamente el equipo.
7. Todo queda **registrado en el historial** de movimientos con fecha, usuario y observaciones.

### 1.5 Funcionalidades principales

| Funcionalidad | Descripción |
|---|---|
| Escaneo de códigos | Lee códigos de barras y QR con la cámara del dispositivo |
| Generación de códigos | Crea códigos QR y de barras (Code 128) |
| Registro de activos | Registra seriales, modelos, categorías y tipo de movimiento |
| Trazabilidad | Historial inmutable de movimientos por activo y global |
| Asignación | Asigna activos a usuarios y departamentos |
| Búsqueda y filtrado | Busca por serial, modelo, departamento, usuario; filtra por categoría y movimiento |
| Compartir | Comparte códigos generados como imagen PNG por cualquier app |
| Perfil de sesión | Configura quién está usando la app para auditoría |
| Persistencia local | Todos los datos se guardan en el dispositivo (SQLite) |

### 1.6 Categorías de activos disponibles

- Sin categoría
- Impresora
- Escáner
- PC
- Monitor
- Laptop
- Móvil
- Teléfono
- Otro

### 1.7 Tipos de movimiento

| Tipo | Icono | Color | Significado |
|---|---|---|---|
| Entrada | Flecha verde hacia adentro | Verde | El activo ingresa a la organización |
| Salida | Flecha roja hacia afuera | Rojo | El activo sale de la organización |
| Asignación | Persona con signo + | Azul | El activo se asigna a un usuario/departamento |
| Retiro | Persona con signo - | Naranja | El activo se elimina del sistema |

---

## 2. Manual de Usuario

### 2.1 Pantalla de Inicio (Dashboard)

Al abrir la app verás la pantalla principal con:

1. **Saludo personalizado**: "Hola, [tu nombre]" con tu rol visible.
2. **Tarjeta de estadísticas**: Muestra Total de activos, Entradas y Salidas.
3. **Acciones rápidas**: Dos botones grandes:
   - **Escanear**: Abre la cámara para leer un código.
   - **Generar**: Abre el formulario para crear un código nuevo.
4. **Registros recientes**: Los últimos 5 activos registrados. Toca cualquiera para ver detalles.

### 2.2 Escanear un código

1. Toca **"Escanear"** desde el Dashboard o la lista de activos.
2. Apunta la cámara al código de barras o QR del equipo.
3. La app detecta el código automáticamente y muestra una de dos situaciones:

#### Si el activo YA existe:
- Se muestra una tarjeta verde "Activo encontrado" con todos los datos.
- El serial se copia automáticamente al portapapeles.
- Puedes:
  - **Ver Detalles**: Abre la pantalla de detalle completo.
  - **Registrar Salida/Entrada**: Cambia el tipo de movimiento del activo.
  - **Generar Código**: Abre el generador con los datos del activo.
  - **Re-escanear**: Vuelve a la cámara para escanear otro código.

#### Si el activo NO existe:
- Se muestra un formulario "Registrar nuevo activo".
- Los campos de Serial y Modelo se pre-llenan con los datos del código.
- El serial se copia automáticamente al portapapeles.
- Selecciona:
  - **Tipo de movimiento**: Entrada (por defecto) o Salida.
  - **Categoría**: Impresora, PC, Laptop, etc.
- Puedes:
  - **Escanear Modelo**: Si el serial y modelo están en códigos separados, escanea primero el serial y luego el modelo con este botón.
  - **Registrar Activo**: Guarda el activo y vuelve al inicio.
  - **Generar Código**: Abre el generador con los datos.
  - **Re-escanear**: Vuelve a la cámara.

### 2.3 Formatos de código que reconoce el escáner

El escáner puede interpretar múltiples formatos:

| Formato | Ejemplo | Cómo funciona |
|---|---|---|
| SN:XXX\|MOD:YYY | SN:ABC-123\|MOD:Dell OptiPlex | Extrae serial y modelo separados por \| o ; |
| JSON | {"sn":"ABC","modelo":"Dell"} | Parsea el JSON |
| Texto libre | Serial:ABC Modelo:Dell | Detecta palabras clave |
| Separado por coma | ABC,Dell OptiPlex | Primera parte = serial, resto = modelo |
| Separado por salto de línea | ABC\nDell | Primera línea = serial, segunda = modelo |
| Valor único | ABC12345 | Todo el contenido es el serial |

### 2.4 Generar un código

1. Toca **"Generar"** desde el Dashboard o la lista de activos.
2. Ingresa:
   - **Serial Number (SN)**: Requerido. Ej: SN-001-2024.
   - **Modelo**: Opcional. Ej: Dell OptiPlex 7090.
   - **Tipo de movimiento**: Entrada o Salida.
3. Selecciona el **formato de salida**:
   - **QR**: Genera solo código QR.
   - **Barras**: Genera solo código de barras (Code 128).
   - **Ambos**: Genera ambos.
4. Toca **"Generar Código"**.
5. Se muestran los códigos generados con los datos: `SN:[serial]|MOD:[modelo]`.
6. Puedes:
   - **Compartir Código**: Abre un menú para compartir QR, barras o ambos como imagen PNG.
   - **Registrar Activo**: Guarda el activo en el sistema y vuelve al inicio.

### 2.5 Lista de Activos

1. Toca la pestaña **"Activos"** en la barra inferior.
2. Verás todos los activos registrados en tarjetas.
3. **Buscar**: Escribe en la barra de búsqueda para filtrar por serial, modelo, departamento o usuario.
4. **Filtrar**: Usa los chips superiores:
   - **Por movimiento**: Todos, Entrada, Salida.
   - **Por categoría**: Todas, Impresora, PC, Laptop, etc.
5. Toca un activo para ver su detalle completo.
6. Toca el botón **+** para agregar un activo nuevo (abre el generador).

### 2.6 Detalle de un Activo

Al tocar un activo, ves su información completa:

- **Tarjeta de información**: Serial, modelo, categoría, estado, departamento, usuario asignado, fecha de registro.
- **Chip de movimiento**: Verde (Entrada) o Rojo (Salida).
- **Acciones rápidas**: Movimiento, Asignar, Compartir.
- **Código QR**: Generado automáticamente con los datos del activo.
- **Código de barras**: Generado automáticamente con el serial.
- **Historial de movimientos**: Lista cronológica de todas las operaciones realizadas sobre este activo.

Acciones disponibles desde el menú (tres puntos en la esquina superior):
- **Cambiar movimiento**: Diálogo para cambiar Entrada ↔ Salida, con campo de observaciones.
- **Asignar a usuario**: Diálogo para registrar usuario y departamento.
- **Eliminar**: Confirmación → elimina el activo y registra un movimiento de Retiro.

### 2.7 Historial de Movimientos

1. Toca la pestaña **"Movimientos"** en la barra inferior.
2. Verás todos los movimientos registrados en orden cronológico.
3. **Filtrar**: Usa los chips: Todos, Entrada, Salida, Asignación, Retiro.
4. **Buscar**: Escribe serial o nombre de usuario para buscar.
5. Cada tarjeta muestra: tipo de movimiento, serial, modelo, usuario, fecha/hora, IP, observaciones.
6. **Desliza hacia abajo** para refrescar los datos.

### 2.8 Perfil de Sesión

1. Toca la pestaña **"Perfil"** en la barra inferior.
2. Verás tu nombre, rol y avatar.
3. En **"Configuración de sesión"** puedes cambiar:
   - **Nombre de usuario**: Tu identificador (ej: tecnico1).
   - **Nombre completo**: Tu nombre real.
   - **Rol**: Técnico o Administrador.
4. Toca **"Guardar sesión"** para aplicar los cambios.
5. En **"Resumen del sistema"** verás estadísticas: activos registrados, movimientos, entradas y salidas.

> **Importante**: El nombre de usuario se usa en cada movimiento registrado para saber quién realizó la operación. Cámbialo antes de operar si varias personas usan el mismo dispositivo.

### 2.9 Compartir códigos

1. Desde el generador o la pantalla de detalle, toca el botón de compartir.
2. Elige qué compartir:
   - **Compartir QR**: Envía solo la imagen del código QR.
   - **Compartir Código de Barras**: Envía solo la imagen del código de barras.
   - **Compartir Ambos**: Envía ambas imágenes.
3. Se abre el selector de apps del sistema (WhatsApp, correo, etc.).
4. Las imágenes se generan en formato PNG de alta resolución (3x pixel ratio).

---

## 3. Documentación Técnica

### 3.1 Arquitectura General

```
┌─────────────────────────────────────────────┐
│                 main.dart                     │
│           ChangeNotifierProvider              │
│              AssetProvider                    │
└──────────────┬──────────────────────────────┘
               │
       ┌───────┴───────┐
       │               │
┌──────▼──────┐  ┌─────▼──────┐
│   Screens    │  │  Services   │
│  (UI Layer)  │  │ (Data Layer)│
└──────┬──────┘  ┌─────┬──────┘
       │         │     │
       │    ┌────┘     └────┐
       │    │               │
┌──────▼────▼────┐  ┌───────▼───────┐
│  AssetProvider  │  │ DatabaseHelper │
│  (State Mgmt)   │  │   (SQLite)     │
└────────────────┘  └───────────────┘
       │                     │
       │    ┌────────────────┘
       │    │
┌──────▼────▼──────────┐
│      Models           │
│  Asset | Movement     │
│  User | SessionUser   │
└──────────────────────┘
```

**Patrón arquitectónico**: MVVM simplificado con Provider para gestión de estado.

- **Vista (Screens)**: Widgets de Flutter que observan el AssetProvider.
- **ViewModel (AssetProvider)**: ChangeNotifier que expone estado y operaciones.
- **Modelo (Models + DatabaseHelper)**: Clases de dominio + persistencia SQLite.

### 3.2 Estructura del Proyecto

```
gestion_activos_app/
├── lib/
│   ├── main.dart                    # Punto de entrada, configuración del Provider
│   ├── models/
│   │   ├── asset.dart               # Modelo de activo
│   │   ├── movement.dart            # Modelo de movimiento (auditoría)
│   │   └── user.dart                # Modelo de usuario
│   ├── screens/
│   │   ├── home_screen.dart         # Pantalla principal con 4 tabs
│   │   ├── scanner_screen.dart      # Escáner de códigos
│   │   ├── generator_screen.dart    # Generador de códigos
│   │   ├── asset_detail_screen.dart # Detalle del activo
│   │   └── movements_screen.dart   # Historial de movimientos
│   └── services/
│       ├── asset_provider.dart      # Gestión de estado y lógica de negocio
│       └── database_helper.dart     # Acceso a datos SQLite
├── test/
│   ├── widget_test.dart
│   ├── fixtures/
│   │   └── asset_fixtures.dart
│   ├── models/
│   │   └── asset_test.dart
│   ├── services/
│   │   ├── asset_provider_test.dart
│   │   └── database_and_environment_test.dart
│   └── screens/
│       ├── generator_screen_test.dart
│       └── scanner_screen_test.dart
├── pubspec.yaml
└── docs/
    ├── ADR-001-extension-dominio-movimientos.md
    └── DOCUMENTACION_COMPLETA.md (este archivo)
```

### 3.3 Dependencias

| Paquete | Versión | Propósito |
|---|---|---|
| `flutter` | SDK | Framework principal |
| `cupertino_icons` | ^1.0.8 | Iconos estilo iOS |
| `mobile_scanner` | ^6.0.7 | Escaneo de códigos de barras y QR |
| `qr_flutter` | ^4.1.0 | Generación visual de códigos QR |
| `barcode` | ^2.2.8 | Generación de códigos de barras (SVG) |
| `path_provider` | ^2.1.5 | Acceso a directorios del sistema |
| `share_plus` | ^10.1.4 | Compartir archivos con otras apps |
| `provider` | ^6.1.4 | Gestión de estado reactiva |
| `flutter_svg` | ^2.0.17 | Renderizado de SVG (para códigos de barras) |
| `sqflite` | ^2.3.0 | Base de datos SQLite local |
| `path` | ^1.8.3 | Manipulación de rutas de archivos |
| `shared_preferences` | ^2.2.2 | Almacenamiento clave-valor (sesión) |
| `intl` | ^0.19.0 | Formateo de fechas y localización |

### 3.4 Modelos de Datos

#### Asset

| Campo | Tipo Dart | Tipo SQLite | Restricciones |
|---|---|---|---|
| `id` | `int?` | `INTEGER` | PK AUTOINCREMENT |
| `serial` | `String` | `TEXT` | NOT NULL, UNIQUE |
| `modelo` | `String` | `TEXT` | NOT NULL |
| `fechaRegistro` | `DateTime` | `TEXT` (ISO8601) | NOT NULL |
| `categoria` | `String` | `TEXT` | DEFAULT 'Sin categoría' |
| `estado` | `String` | `TEXT` | DEFAULT 'Registrado' |
| `movimiento` | `String` | `TEXT` | DEFAULT 'Entrada' |
| `departamento` | `String` | `TEXT` | DEFAULT '' |
| `usuarioAsignado` | `String` | `TEXT` | DEFAULT '' |

Serialización:
- `toJson()` → Map para comunicación API (camelCase).
- `toMap()` → Map para SQLite (camelCase).
- `fromJson()` / `fromMap()` → Constructores factory desde Map.
- `copyWith()` → Inmutabilidad controlada.

#### Movement

| Campo | Tipo Dart | Tipo SQLite | Restricciones |
|---|---|---|---|
| `id` | `int?` | `INTEGER` | PK AUTOINCREMENT |
| `tipoMovimiento` | `String` | `TEXT` (snake_case: `tipo_movimiento`) | NOT NULL |
| `serial` | `String` | `TEXT` | NOT NULL |
| `modelo` | `String` | `TEXT` | NOT NULL |
| `usuarioSistema` | `String` | `TEXT` (snake_case: `usuario_sistema`) | NOT NULL |
| `fechaHora` | `DateTime` | `TEXT` (snake_case: `fecha_hora`, ISO8601) | NOT NULL |
| `ipOrigen` | `String` | `TEXT` (snake_case: `ip_origen`) | DEFAULT '' |
| `observaciones` | `String` | `TEXT` | DEFAULT '' |

Validación: `tipoMovimiento` solo acepta valores de `Movement.tiposValidos`: `['Entrada', 'Salida', 'Asignacion', 'Retiro']`. Lanza `ArgumentError` si es inválido.

Serialización dual:
- `toJson()` → usa snake_case para API (`tipo_movimiento`, `usuario_sistema`, etc.).
- `toMap()` → usa snake_case para SQLite (mismas claves).
- `fromJson()` / `fromMap()` → acepta tanto camelCase como snake_case (compatibilidad).

#### User (modelo, no persistido en DB)

| Campo | Tipo | Default |
|---|---|---|
| `id` | `int?` | — |
| `username` | `String` | Requerido |
| `nombre` | `String` | Requerido |
| `rol` | `String` | 'Tecnico' |
| `activo` | `bool` | true |
| `ultimoAcceso` | `DateTime?` | null |

Getters: `esAdministrador`, `esTecnico`.

> **Nota**: El modelo `User` existe para futura integración con API. La sesión actual usa `SessionUser` dentro de `AssetProvider`, persistido en `SharedPreferences`.

### 3.5 Base de Datos SQLite

**Nombre**: `gestion_activos.db`
**Versión actual**: 4

#### Tabla `assets`

```sql
CREATE TABLE assets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  serial TEXT NOT NULL UNIQUE,
  modelo TEXT NOT NULL,
  fechaRegistro TEXT NOT NULL,
  categoria TEXT NOT NULL DEFAULT 'Sin categoría',
  estado TEXT NOT NULL DEFAULT 'Registrado',
  movimiento TEXT NOT NULL DEFAULT 'Entrada',
  departamento TEXT NOT NULL DEFAULT '',
  usuarioAsignado TEXT NOT NULL DEFAULT ''
)
```

#### Tabla `movements`

```sql
CREATE TABLE movements (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tipo_movimiento TEXT NOT NULL,
  serial TEXT NOT NULL,
  modelo TEXT NOT NULL,
  usuario_sistema TEXT NOT NULL,
  fecha_hora TEXT NOT NULL,
  ip_origen TEXT NOT NULL DEFAULT '',
  observaciones TEXT NOT NULL DEFAULT ''
)

CREATE INDEX idx_movements_serial ON movements(serial)
CREATE INDEX idx_movements_fecha ON movements(fecha_hora)
```

#### Migraciones (onUpgrade)

| Versión | Cambio |
|---|---|
| v1 → v2 | `ALTER TABLE assets ADD COLUMN movimiento` |
| v2 → v3 | `ALTER TABLE assets ADD COLUMN departamento`, `ALTER TABLE assets ADD COLUMN usuarioAsignado` |
| v3 → v4 | `CREATE TABLE movements` + índices |

#### Métodos CRUD - DatabaseHelper

| Método | Operación | Retorna |
|---|---|---|
| `insertAsset(Asset)` | INSERT | `Asset` con ID asignado |
| `getAllAssets()` | SELECT * ORDER BY id DESC | `List<Asset>` |
| `getAssetBySerial(String)` | SELECT WHERE serial = ? | `Asset?` |
| `getAssetById(int)` | SELECT WHERE id = ? | `Asset?` |
| `updateAsset(Asset)` | UPDATE WHERE id = ? | `int` (filas afectadas) |
| `deleteAsset(int)` | DELETE WHERE id = ? | `int` (filas afectadas) |
| `deleteAssetBySerial(String)` | DELETE WHERE serial = ? | `int` |
| `assetExists(String)` | SELECT COUNT | `bool` |
| `getAssetCount()` | SELECT COUNT | `int` |
| `getEntradasCount()` | SELECT COUNT WHERE movimiento='Entrada' | `int` |
| `getSalidasCount()` | SELECT COUNT WHERE movimiento='Salida' | `int` |
| `searchAssets(String)` | SELECT WHERE LIKE | `List<Asset>` |
| `insertMovement(Movement)` | INSERT | `Movement` con ID |
| `getAllMovements()` | SELECT * ORDER BY id DESC | `List<Movement>` |
| `getMovementsBySerial(String)` | SELECT WHERE serial = ? | `List<Movement>` |
| `getMovementsByType(String)` | SELECT WHERE tipo = ? | `List<Movement>` |
| `getMovementCount()` | SELECT COUNT | `int` |

### 3.6 Gestión de Estado - AssetProvider

`AssetProvider` extiende `ChangeNotifier` y es inyectado globalmente mediante `ChangeNotifierProvider`.

**Estado interno**:
- `_assets: List<Asset>` — Lista en memoria de activos.
- `_movements: List<Movement>` — Lista en memoria de movimientos.
- `_currentUser: SessionUser` — Usuario de sesión actual.
- `_initialized: bool` — Flag de inicialización.
- `_isLoading: bool` — Flag de carga.
- `_error: String?` — Mensaje de error (no usado actualmente).

**Getters públicos** (vista inmutable):
- `assets` → `List.unmodifiable(_assets)`
- `movements` → `List.unmodifiable(_movements)`
- `currentUser`, `isLoading`, `error`
- `totalAssets`, `entradasCount`, `salidasCount`

**Ciclo de vida**:

```
main() → AssetProvider()..init()
  ├── _loadSession()      ← SharedPreferences
  ├── _loadAssets()        ← SQLite → _assets
  └── _loadMovements()     ← SQLite → _movements
```

**Métodos de negocio**:

| Método | Efecto | Movimiento registrado |
|---|---|---|
| `addAsset(Asset)` | INSERT activo si no existe por serial | Tipo = asset.movimiento, obs = "Registro inicial" |
| `removeAsset(String)` | DELETE activo por serial | Tipo = 'Retiro', obs = "Activo eliminado" |
| `updateAsset(Asset)` | UPDATE activo por serial | Solo si cambia `movimiento`: tipo = nuevo, obs = "Cambio de movimiento: X → Y" |
| `assignAsset(Asset, user, depto)` | UPDATE activo + cambia estado a 'Asignado' | Tipo = 'Asignacion', obs = "Asignado a user - depto" |
| `findBySerial(String)` | Busca en memoria, luego en SQLite | — |
| `searchAssets(String)` | Filtra en memoria por texto | — |
| `getMovementsForAsset(String)` | Filtra `_movements` por serial | — |
| `setSessionUser(username, nombre, rol)` | Actualiza sesión + SharedPreferences | — |
| `reload()` | Recarga activos y movimientos desde SQLite | — |

**Registro automático de movimientos**:

Toda operación CRUD sobre activos invoca internamente `_registerMovement()`, que:
1. Crea un `Movement` con `usuarioSistema = _currentUser.username` y `fechaHora = DateTime.now()`.
2. Lo persiste en SQLite.
3. Lo agrega al inicio de `_movements`.
4. Notifica a los listeners.

### 3.7 Sesión de Usuario

**Clase**: `SessionUser` (dentro de `asset_provider.dart`)
**Persistencia**: `SharedPreferences` con claves:
- `session_username` → username
- `session_nombre` → nombre
- `session_rol` → rol

**Usuario por defecto**:
```dart
SessionUser(username: 'tecnico', nombre: 'Técnico de Campo', rol: 'Tecnico')
```

---

## 4. Documentación de Implementación

### 4.1 Punto de Entrada (main.dart)

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();  // Requerido para plugins nativos
  runApp(const GestionActivosApp());
}
```

`GestionActivosApp` es un `StatelessWidget` que:
1. Crea un `ChangeNotifierProvider` con `AssetProvider()..init()`.
2. Configura `MaterialApp` con tema indigo (Material 3).
3. Establece `HomeScreen` como pantalla inicial.

### 4.2 HomeScreen — Navegación por Pestañas

Implementa `StatefulWidget` con `IndexedStack` para mantener el estado de cada tab.

**Estructura de widgets**:

```
HomeScreen (StatefulWidget)
├── IndexedStack
│   ├── _DashboardTab (StatelessWidget)
│   ├── _AssetListTab (StatefulWidget)
│   ├── MovementsScreen (StatefulWidget)
│   └── _ProfileTab (StatefulWidget)
└── NavigationBar (Material 3)
    ├── Inicio (Icons.dashboard)
    ├── Activos (Icons.inventory_2)
    ├── Movimientos (Icons.history)
    └── Perfil (Icons.person)
```

**_DashboardTab**:
- Usa `context.watch<AssetProvider>()` para escuchar cambios.
- Muestra estadísticas, acciones rápidas y últimos 5 activos.
- Al escanear/generar, recibe un `Asset?` como resultado y lo agrega al provider.

**_AssetListTab**:
- Barra de búsqueda con `SearchBar`.
- `FilterChip` por movimiento y categoría.
- Filtros aplicados en memoria con `_applyFilters()`.
- Lista con `_AssetTile` → navega a `AssetDetailScreen`.

**_ProfileTab**:
- Formulario con `TextField` para username/nombre y `DropdownButtonFormField` para rol.
- `_saveProfile()` valida campos vacíos y llama a `provider.setSessionUser()`.
- Muestra resumen del sistema (activos, movimientos, entradas, salidas).

### 4.3 ScannerScreen — Escaneo de Códigos

**Dependencias**: `mobile_scanner` (^6.0.7).

**Controlador**: `MobileScannerController` con detección normal y cámara trasera.

**Flujo de detección** (`_onDetect`):
1. Ignora si ya escaneó (`_scanned = true`) o si el código es igual al anterior.
2. Si `_pendingSerial != null` (flujo de escaneo de modelo), combina serial pendiente con modelo escaneado.
3. Parsea el valor escaneado con `_parseScannedValue()`.
4. Busca el serial en el provider (`findBySerial`).
5. Si existe → `_showAssetFoundSheet()`. Si no → `_showNewAssetSheet()`.

**Bottom sheets**:

`_AssetFoundSheet` (`DraggableScrollableSheet`):
- Muestra info del activo encontrado.
- Botones: Ver Detalles, Toggle Movimiento, Generar Código, Re-escanear.
- Al ver detalles, cierra el escáner y navega a `AssetDetailScreen`.

`_NewAssetSheet` (`DraggableScrollableSheet`, stateful):
- Formulario: Serial (pre-llenado), Modelo (pre-llenado), Movimiento (dropdown), Categoría (dropdown).
- Botones: Registrar Activo, Escanear Modelo, Generar Código, Re-escanear.
- `onScanModel`: Cierra el sheet, guarda el serial actual, reinicia el escáner para capturar el modelo.

**Parser de códigos** (`_parseScannedValue`):
Prioridad de formatos:
1. `SN:XXX|MOD:YYY` o `SN:XXX;MOD:YYY`
2. JSON `{"sn":"XXX","modelo":"YYY"}`
3. Texto `Serial:XXX Model:YYY`
4. Separado por coma `XXX,YYY`
5. Separado por salto de línea `XXX\nYYY`
6. Valor único → todo es serial

### 4.4 GeneratorScreen — Generación de Códigos

**Entrada**: Parámetros opcionales `initialSerial` e `initialModelo` (pre-cargados desde escáner).

**Estado**:
- `_selectedFormat`: 'qr', 'barcode', 'both'.
- `_movimiento`: 'Entrada' o 'Salida'.
- `_generated`: bool (auto-true si hay datos precargados).

**Generación**:
- QR: `QrImageView` con data `SN:[serial]|MOD:[modelo]`.
- Barras: `Barcode.code128().toSvg()` → `SvgPicture.string` con `ColorFiltered` (negro).
- Selector: `SegmentedButton` con 3 segmentos.

**Compartir**:
1. Captura el widget como imagen con `RepaintBoundary.toImage()` (pixelRatio: 3.0).
2. Guarda como PNG en directorio temporal.
3. Usa `Share.shareXFiles()` del paquete `share_plus`.

**Registro**:
- `_saveAsset()` crea un `Asset` con los datos del formulario y lo retorna via `Navigator.pop(context, asset)`.

### 4.5 AssetDetailScreen — Detalle y Operaciones

**Parámetro**: `Asset asset` (requerido).

**Controladores**: serial, modelo, departamento, usuario, observaciones.

**Operaciones**:

| Acción | Método | Flujo |
|---|---|---|
| Cambiar movimiento | `_showMovimientoDialog()` | `StatefulBuilder` con dropdown + observaciones → `provider.updateAsset()` |
| Asignar | `_showAssignDialog()` | Dialog con campos usuario/depto → `provider.assignAsset()` |
| Eliminar | `_confirmDelete()` | `AlertDialog` con confirmación → `provider.removeAsset()` |
| Compartir QR/Barras/Ambos | `_showShareSheet()` | Bottom sheet → captura + `Share.shareXFiles()` |

**Visualización**:
- Tarjeta de información con `_InfoRow`.
- Chip de movimiento (verde/rojo).
- Código QR y de barras generados dinámicamente.
- Historial de movimientos: `provider.getMovementsForAsset(asset.serial)` → lista de `_MovementCard`.

### 4.6 MovementsScreen — Auditoría de Movimientos

**Estado**: `_selectedFilter` (tipo), `_searchQuery` (texto).

**Filtros**:
- `FilterChip`: Todos, Entrada, Salida, Asignacion, Retiro.
- `SearchBar`: filtra por serial o usuarioSistema.

**Lista**:
- `Consumer<AssetProvider>` para reactividad.
- `RefreshIndicator` con pull-to-refresh → `provider.init()`.
- Empty states diferenciados: sin datos vs. sin resultados.
- Tarjetas con icono color-coded, serial, modelo, usuario, fecha, IP, observaciones.

### 4.7 Widgets Compartidos

| Widget | Ubicación | Uso |
|---|---|---|
| `_AssetTile` | home_screen.dart | Tarjeta de activo en lista (Dashboard + AssetList) |
| `_StatItem` | home_screen.dart | Ítem de estadística (icono + valor + label) |
| `_ActionCard` | home_screen.dart | Tarjeta de acción rápida (Dashboard) |
| `_InfoRow` | scanner_screen.dart, asset_detail_screen.dart | Fila label: valor |
| `_MovementCard` | asset_detail_screen.dart | Tarjeta de movimiento en historial |
| `_BarcodeWidget` | asset_detail_screen.dart | Renderizador de código de barras SVG |
| `_ProfileStatRow` | home_screen.dart | Fila de estadística en perfil |

---

## 5. Documentación de Ejecución

### 5.1 Requisitos Previos

| Requisito | Versión Mínima |
|---|---|
| Flutter SDK | 3.11.1+ |
| Dart SDK | 3.11.1+ |
| Android Studio / VS Code | Última estable |
| Dispositivo Android | API 21+ (Android 5.0) |
| Dispositivo iOS | iOS 12+ |
| Cámara | Requerida (para escaneo) |

### 5.2 Instalación del Entorno

```bash
# 1. Clonar el repositorio
git clone https://github.com/Davidpedo123/proyecto-final-arch.git
cd proyecto-final-arch/src/frontend/gestion_activos_app

# 2. Verificar Flutter
flutter doctor

# 3. Instalar dependencias
flutter pub get
```

### 5.3 Ejecución en Modo Desarrollo

```bash
# Con dispositivo conectado o emulador iniciado
flutter run

# Especificar dispositivo
flutter run -d <device_id>

# Ver dispositivos disponibles
flutter devices

# Modo release
flutter run --release
```

### 5.4 Generación de APK

```bash
# APK de depuración
flutter build apk --debug

# APK de producción
flutter build apk --release

# App Bundle (recomendado para Play Store)
flutter build appbundle --release
```

**Ubicación de salida**:
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- Bundle: `build/app/outputs/bundle/release/app-release.aab`

### 5.5 Ejecución de Tests

```bash
# Todos los tests
flutter test

# Test específico
flutter test test/models/asset_test.dart

# Test con cobertura
flutter test --coverage

# Test con salida verbosa
flutter test -r expanded
```

**Estructura de tests**:

| Archivo | Tipo | Qué prueba |
|---|---|---|
| `widget_test.dart` | Widget | Renderizado básico de la app |
| `asset_test.dart` | Unit | Modelo Asset (toMap, fromMap, copyWith, equality) |
| `asset_provider_test.dart` | Unit | Provider (addAsset, removeAsset, updateAsset, search) |
| `database_and_environment_test.dart` | Integration | SQLite (CRUD, migraciones, conteos, búsqueda) |
| `generator_screen_test.dart` | Widget | Pantalla de generación de códigos |
| `scanner_screen_test.dart` | Widget | Pantalla de escaneo |
| `asset_fixtures.dart` | Helper | Datos de prueba reutilizables |

### 5.6 Limpieza y Regeneración

```bash
# Limpiar build cache
flutter clean

# Regenerar dependencias
flutter pub get

# Regenerar código (si se usa build_runner)
flutter pub run build_runner build --delete-conflicting-outputs
```

### 5.7 Solución de Problemas Comunes

| Problema | Solución |
|---|---|
| `flutter pub get` falla | Verificar conexión a internet. Ejecutar `flutter clean` y reintentar. |
| La cámara no funciona en emulador | Usar dispositivo físico. Los emuladores no siempre soportan cámara. |
| SQLite error: "no such table" | Desinstalar la app del dispositivo y reinstalar. Esto recrea la BD. |
| El escáner no detecta códigos | Verificar permisos de cámara. En Android: Settings > Apps > Permissions. |
| Error al compartir imágenes | Verificar que el directorio temporal sea accesible. Ejecutar `flutter clean`. |
| Build falla en Windows | Verificar que no haya espacios en la ruta del proyecto (OneDrive puede causar problemas). |

---

## 6. Componentes e Interacciones

### 6.1 Diagrama de Interacción entre Componentes

```
┌─────────────┐     watch/read      ┌─────────────────┐
│   Screens    │ ◄────────────────── │  AssetProvider  │
│  (UI Layer)  │ ──── call methods ─►│ (State + Logic) │
└──────┬───────┘                     └────────┬────────┘
       │                                      │
       │ Navigator.push/                      │ CRUD + register
       │ Navigator.pop                         │ Movement
       │                                      │
┌──────▼───────┐                     ┌────────▼────────┐
│  Other        │                     │ DatabaseHelper   │
│  Screens      │                     │ (SQLite Access)  │
└──────────────┘                     └────────┬────────┘
                                              │
                                     ┌────────▼────────┐
                                     │  SQLite Database │
                                     │ gestion_activos  │
                                     │   .db            │
                                     └─────────────────┘
```

### 6.2 Flujo de Datos: Registro de Activo

```
Usuario toca "Escanear"
    │
    ▼
ScannerScreen abre cámara
    │
    ▼
Código detectado → _parseScannedValue()
    │
    ▼
findBySerial(serial) ──► ¿Existe?
    │                        │
    NO                       SÍ
    │                        │
    ▼                        ▼
_NewAssetSheet          _AssetFoundSheet
(Registrar nuevo)       (Ver detalles / Toggle)
    │                        │
    ▼                        │
onConfirm(serial, modelo, │
  movimiento, categoria)   │
    │                        │
    ▼                        ▼
AssetProvider.addAsset()   AssetProvider.updateAsset()
    │                        │
    ├── insertAsset()        ├── updateAsset()
    ├── _registerMovement()  └── _registerMovement()
    │     │                        │
    │     ├── insertMovement()     └── insertMovement()
    │     └── notifyListeners()       └── notifyListeners()
    │
    ▼
UI actualizada (Dashboard, AssetList, Movements)
```

### 6.3 Flujo de Datos: Generación de Código

```
Usuario toca "Generar"
    │
    ▼
GeneratorScreen (formulario)
    │
    ├── Ingresa Serial + Modelo
    ├── Selecciona Movimiento
    ├── Selecciona Formato (QR / Barras / Ambos)
    │
    ▼
_generar()
    │
    ├── QrImageView(data: "SN:XXX|MOD:YYY")
    ├── Barcode.code128().toSvg(serial)
    │
    ▼
Usuario elige:
    │
    ├── "Compartir Código" → RepaintBoundary → PNG → Share.shareXFiles()
    │
    └── "Registrar Activo" → AssetProvider.addAsset()
                               └── (mismo flujo que registro)
```

### 6.4 Flujo de Datos: Asignación de Activo

```
AssetDetailScreen → Menú → "Asignar a usuario"
    │
    ▼
_showAssignDialog()
    │
    ├── Ingresa usuario + departamento
    │
    ▼
AssetProvider.assignAsset(asset, usuario, depto)
    │
    ├── UPDATE assets SET usuarioAsignado, departamento, estado='Asignado'
    ├── _registerMovement(tipo='Asignacion', obs='Asignado a X - Y')
    │     ├── INSERT movements
    │     └── notifyListeners()
    │
    ▼
UI actualizada (detalle + historial)
```

### 6.5 Flujo de Datos: Eliminación de Activo

```
AssetDetailScreen → Menú → "Eliminar"
    │
    ▼
_confirmDelete() → AlertDialog
    │
    ▼ (confirmar)
AssetProvider.removeAsset(serial)
    │
    ├── DELETE FROM assets WHERE serial = ?
    ├── _registerMovement(tipo='Retiro', obs='Activo eliminado del sistema')
    │     ├── INSERT movements
    │     └── notifyListeners()
    │
    ▼
Navigator.pop() → Vuelve a la lista de activos
SnackBar: "Activo XXX eliminado"
```

### 6.6 Flujo de Sesión

```
App inicia → AssetProvider.init()
    │
    ├── _loadSession() ← SharedPreferences
    │     ├── session_username → 'tecnico' (default)
    │     ├── session_nombre → 'Técnico de Campo' (default)
    │     └── session_rol → 'Tecnico' (default)
    │
    ▼
_currentUser = SessionUser(username, nombre, rol)

Usuario cambia perfil → _saveProfile()
    │
    ▼
AssetProvider.setSessionUser(username, nombre, rol)
    │
    ├── _currentUser = SessionUser(...)
    ├── SharedPreferences.setString(...)
    └── notifyListeners()
    │
    ▼
Todos los movimientos futuros usarán el nuevo username
```

### 6.7 Interacción Pantalla a Pantalla

```
HomeScreen (Dashboard)
├── "Escanear" ──► ScannerScreen ──► Asset (return) ──► addAsset()
├── "Generar"  ──► GeneratorScreen ──► Asset (return) ──► addAsset()
└── Toca activo ──► AssetDetailScreen
                      ├── Compartir ──► Share (OS)
                      ├── Generar ──► GeneratorScreen ──► Asset (return)
                      ├── Cambiar movimiento ──► updateAsset()
                      ├── Asignar ──► assignAsset()
                      └── Eliminar ──► removeAsset() ──► pop()

HomeScreen (AssetList)
├── Buscar/Filtrar ──► Filtros en memoria
├── "+" ──► GeneratorScreen ──► Asset (return) ──► addAsset()
└── Toca activo ──► AssetDetailScreen

ScannerScreen
├── Activo encontrado ──► Ver Detalles ──► AssetDetailScreen ──► pop()
├── Activo encontrado ──► Toggle ──► updateAsset()
├── Activo encontrado ──► Generar ──► GeneratorScreen ──► Asset (return)
├── Nuevo activo ──► Registrar ──► Asset (return) ──► addAsset()
├── Nuevo activo ──► Escanear Modelo ──► (re-escanea con _pendingSerial)
└── Nuevo activo ──► Generar ──► GeneratorScreen ──► Asset (return)

MovementsScreen
├── Filtrar por tipo ──► Filtros en memoria
├── Buscar ──► Filtros en memoria
└── Pull-to-refresh ──► provider.init()

ProfileTab
└── Guardar sesión ──► setSessionUser() ──► SharedPreferences
```

### 6.8 Convenciones de Diseño

| Aspecto | Convención |
|---|---|
| Tema | Material 3, ColorScheme.fromSeed(seedColor: Colors.indigo) |
| Movimiento Entrada | Verde (Colors.green) |
| Movimiento Salida | Rojo (Colors.red) |
| Asignación | Azul (Colors.blue) |
| Retiro | Naranja (Colors.orange) |
| Chip de categoría | FilterChip |
| Búsqueda | SearchBar (Material 3) |
| Navegación | NavigationBar (Material 3) con 4 destinos |
| Bottom sheets | DraggableScrollableSheet |
| Diálogos | AlertDialog |
| Compartir | Bottom sheet + Share.shareXFiles() |
| Fechas | Formato `dd/MM/yyyy HH:mm` (intl) |
| Datos QR | `SN:[serial]\|MOD:[modelo]` |
| Datos Barras | Serial (Code 128) |
| Imágenes compartidas | PNG, pixelRatio 3.0 |

### 6.9 Diagrama de Estado de un Activo

```
                   ┌──────────────┐
                   │  Escaneado    │  (estado inicial al registrar por escáner)
                   └──────┬───────┘
                          │
                   ┌──────▼───────┐
                   │  Registrado  │  (estado inicial al registrar por generador)
                   └──────┬───────┘
                          │ assignAsset()
                   ┌──────▼───────┐
                   │   Asignado   │  (usuario + departamento asignados)
                   └──────────────┘

Movimiento (Entrada/Salida):
  ┌──────────┐   toggle    ┌──────────┐
  │ Entrada  │ ◄────────►  │  Salida  │
  └──────────┘              └──────────┘

Eliminación:
  Cualquier estado ──► removeAsset() ──► Movement tipo 'Retiro' ──► Activo eliminado
```

---

## Apéndice A: Estructura de Archivos de Test

```
test/
├── widget_test.dart                        # Smoke test de la app
├── fixtures/
│   └── asset_fixtures.dart                 # Datos de prueba reutilizables
├── models/
│   └── asset_test.dart                     # Tests del modelo Asset
├── services/
│   ├── asset_provider_test.dart            # Tests del provider
│   └── database_and_environment_test.dart  # Tests de SQLite y migraciones
└── screens/
    ├── generator_screen_test.dart          # Tests de la pantalla generadora
    └── scanner_screen_test.dart            # Tests de la pantalla escáner
```

## Apéndice B: Glosario

| Término | Definición |
|---|---|
| **Serial** | Número de serie único del activo tecnológico |
| **Modelo** | Modelo o descripción del equipo |
| **Movimiento** | Tipo de operación: Entrada, Salida, Asignación, Retiro |
| **Categoría** | Clasificación del activo (PC, Laptop, Impresora, etc.) |
| **Estado** | Condición del activo: Registrado, Escaneado, Asignado |
| **Movimiento (registro)** | Entrada inmutable en la tabla de auditoría |
| **Provider** | Patrón de gestión de estado reactivo en Flutter |
| **SessionUser** | Usuario actual de la app, almacenado en SharedPreferences |
| **RepaintBoundary** | Widget de Flutter que permite capturar una región como imagen |
| **IndexedStack** | Widget que muestra un hijo a la vez manteniendo el estado de todos |

## Apéndice C: Decisiones Arquitectónicas (ADR-001)

Para detalles sobre las decisiones de diseño que llevaron a la arquitectura actual, consultar:
- [`ADR-001-extension-dominio-movimientos.md`](ADR-001-extension-dominio-movimientos.md)

Decisiones clave:
- Sin autenticación LDAP (sesión local simple).
- Sin API externa (todo local en SQLite).
- Registros de movimiento inmutables por diseño de negocio.
- Modelo `Movement` desnormaliza `modelo` para consultas rápidas.
- Campo `ipOrigen` preparado para futura integración con API.