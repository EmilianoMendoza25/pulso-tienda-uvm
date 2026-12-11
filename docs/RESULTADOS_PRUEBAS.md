# Registro de pruebas ejecutadas, 10/12/2026

## Ambiente de verificación

- Entorno de ejecución: navegador Chromium sin conexión a Firebase, JavaScript en modo local (adaptador `localStorage`).
- Software ejecutado: Node.js, Python, Playwright y Chromium.
- No se dispuso del SDK Flutter ni de Android Studio para compilar un APK y ejecutar MobSF.

## Unitarias de modelo de datos

`node --test tests/model.test.mjs`

1. Crear conserva ID y fechas: aprobado.
2. Rechazar descripción insuficiente: aprobado.
3. Rechazar prioridad no permitida: aprobado.
4. Rechazar estado fuera de catálogo: aprobado.
5. Actualizar conserva fecha de creación: aprobado.
6. Escapado HTML de entrada: aprobado.

**Resultado:** 6/6 pruebas exitosas.

## Revisión estática automatizada

`python tests/security_review.py`

1. Sin reglas globales que autoricen acceso universal: aprobado.
2. Ruta de datos separada por UID: aprobado.
3. Autenticación y concordancia de UID en las reglas: aprobado.
4. Lista blanca de campos y límites: aprobado.
5. Escapado de texto en representación: aprobado.
6. Ausencia de claves privadas en el código web: aprobado.

**Resultado:** 6/6 comprobaciones aprobadas. Una revisión estática NO acredita que las reglas se hayan publicado en Firebase ni que resistan todos los ataques.

## Prueba dinámica de interfaz (web, local)

`python tests/browser_smoke.py`

- Creación de una incidencia ficticia: aprobada.
- Consulta y visualización del folio: aprobada.
- Edición de descripción y cambio de estado: aprobadas.
- Eliminación, confirmación y lista vacía: aprobadas.

**Resultado:** flujo CRUD local aprobado. Esto no equivale a una prueba dinámica contra Firestore ni a una prueba instrumentada de APK.

## Pruebas pendientes para completar la rúbrica al 100%

- Ejecutar Flutter en dispositivo o emulador y verificar CRUD conectado a Firestore.
- Probar que otro usuario anónimo no puede consultar o editar folios ajenos.
- Ejecutar MobSF sobre APK para detectar permisos inseguros, exposición de claves o configuración de red.
- Compilar el APK y comprobar su instalación y operación.
- Subir repositorio a GitHub/Drive y añadir enlace verificable en el reporte.
