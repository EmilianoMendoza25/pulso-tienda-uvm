# UVM · Actividad 8 · Proyecto integrador Etapa 3
## Pulso Tienda: desarrollo de aplicación móvil

**Carpeta de entrega técnica.** Este proyecto continúa Pulso Tienda de las etapas 1 y 2.

### Qué sí está preparado y verificado

- `web/`: prototipo web responsivo con alta, consulta, edición y eliminación de incidencias. Tiene modo **local** para hacer pruebas inmediatas y un adaptador para Cloud Firestore cuando se configura una app web Firebase.
- `flutter/lib/`: código fuente de una app Flutter Android con CRUD sobre Cloud Firestore, autenticación anónima y filtros por estado. **No se ha compilado ni ejecutado en un teléfono** en este entorno.
- `firestore.rules`: reglas de seguridad aisladas por UID para un proyecto nuevo (no usar sin revisar en un proyecto con reglas existentes).
- `tests/`: seis pruebas automatizadas del modelo JavaScript, seis comprobaciones estáticas de configuración y una prueba dinámica de navegador con CRUD local de principio a fin.
- `artifacts/`: capturas del prototipo web en ejecución local, no capturas de un APK ni de Firestore conectado.

### Cómo ejecutar el prototipo web inmediatamente

En Windows abre una terminal en `web/`:

```powershell
py -m http.server 8001
```

En Chrome abre `http://localhost:8001/`. El modo predeterminado es LOCAL. Prueba Crear, Consultar, Editar y Eliminar. Los datos se guardan en el navegador de ese mismo equipo.

### Cómo activar Firestore en el prototipo web

1. En Firebase Console crea preferentemente un nuevo proyecto `UVMPulsoTiendaE3` (no confundir con tu proyecto anterior `UVMProyectoA4`).
2. Crea Firestore Standard y Authentication > proveedor Anónimo. En `Firestore > Reglas` publica `firestore.rules` en el proyecto **nuevo**.
3. Registra una aplicación Web y copia `apiKey`, `authDomain`, `projectId` y `appId`.
4. En `web/firebase-config.js`, cambia `mode: 'local'` a `mode: 'firebase'` y reemplaza los cuatro valores. Las claves web de configuración no equivalen a contraseñas de administrador, pero jamás subas credenciales de cuenta de servicio.
5. Habilita `localhost` en Authentication > Configuración > Dominios autorizados si no aparece. Prueba el CRUD y comprueba la ruta `usuarios/{UID}/incidencias/{ID}` en Firestore.
6. Para recopilar evidencias auténticas, captura el navegador en modo Firebase y el documento en Firestore, con los datos de prueba.

### Cómo generar el APK (Flutter)

Ve a `flutter/README_COMPILACION.md`. Se requiere instalar Flutter, Android SDK/Android Studio y configurar Firebase Android para el proyecto. Una vez conectado y verificado, el APK debug se crea con `flutter build apk --debug`. **El ZIP no contiene APK precompilado.**

### Estado por entregable solicitado por Blackboard

| Entregable | Estado real |
|---|---|
| Diagrama con descripción funcional | Incluido en el reporte PDF/Word |
| Capturas de proceso de implementación | Incluidas del prototipo web local |
| Capturas de pruebas de seguridad | Se incluyen los resultados ejecutados de pruebas estáticas de reglas; MobSF y prueba dinámica de APK quedan pendientes |
| Repositorio de código / Drive | Código fuente entregado como ZIP; debes publicarlo en GitHub o subirlo a Drive y compartir enlace |
| APK / IPA | Pendiente de compilación y validación en tu equipo con SDK Android |

### Privacidad y limitaciones

Todos los datos usados en la demo son ficticios. La autenticación anónima verifica una identidad temporal, pero NO define roles empresariales ni permisos gerenciales. No hay fotos ni historial inmutable. El borrado es físico; para producción se requiere auditoría y control de roles. La arquitectura anterior Flutter / FastAPI / PostgreSQL se conserva como diseño objetivo, y Firebase se adopta como almacenamiento práctico del piloto académico.
