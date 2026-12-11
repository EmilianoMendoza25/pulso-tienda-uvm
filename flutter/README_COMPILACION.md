# Pulso Tienda — proyecto Flutter para Android

Este directorio contiene `lib/` y `test/`. El esqueleto de Android lo genera Flutter en tu equipo; no se incluye un APK compilado ni se declara que ya se probó en un dispositivo.

## Preparación

1. Instala Flutter estable y Android Studio en Windows. Ejecuta `flutter doctor` y corrige los avisos.
2. Crea un proyecto nuevo desde una terminal: `flutter create --platforms=android pulso_tienda`.
3. Copia `flutter/lib/main.dart` y `flutter/lib/incident_model.dart` dentro de `pulso_tienda/lib/`. Copia `flutter/test/incident_model_test.dart` dentro de `pulso_tienda/test/`.
4. Dentro de `pulso_tienda`, ejecuta `flutter pub add firebase_core firebase_auth cloud_firestore`.
5. En Firebase Console, crea preferentemente un proyecto NUEVO para Etapa 3, registra la plataforma Android con `com.example.pulso_tienda` (o el identificador real que genere Flutter), activa Authentication > Anónimo, crea Firestore Standard.
6. Desde el proyecto: `dart pub global activate flutterfire_cli` y `flutterfire configure`. Esto genera `lib/firebase_options.dart` para tu proyecto. La configuración de cada plataforma se genera desde tu cuenta; no se incluye ninguna clave privada.
7. Publica las reglas del archivo `../firestore.rules` en el nuevo proyecto de Firebase. **No reemplaces las reglas de tu actividad 4** si decides reutilizar el mismo proyecto: combina ambas rutas y conserva permisos previos.
8. Ejecuta `flutter test`, luego `flutter analyze` y después `flutter run` con el teléfono/emulador Android conectado.
9. Verifica agregar, recuperar, actualizar y eliminar una incidencia; haz capturas en el teléfono y de Cloud Firestore. Realiza pruebas de permisos con un segundo usuario anónimo cuando sea posible.
10. Genera un APK de prueba con `flutter build apk --debug`; quedará en `build/app/outputs/flutter-apk/app-debug.apk`. Si requiere una entrega release, configura firma y usa `flutter build apk --release`. Nunca afirmes que el APK está probado hasta instalarlo y ejecutar un CRUD.

## Diferencia entre arquitectura propuesta y piloto

La Etapa 2 propuso Flutter -> FastAPI -> PostgreSQL. Para la versión demostrativa en la Etapa 3, Flutter consulta Firestore directamente para completar el CRUD con el servicio en la nube exigido por Blackboard. La API de FastAPI, los roles de gerencia y el historial inmutable se mantienen como trabajo futuro; esta versión no implementa políticas empresariales de acceso por roles.

## Alcance y limitaciones

Implementa CRUD, filtros, estados, prioridad y responsable por usuario anónimo. No incluye fotografías ni reglas de separación de permisos por cargo. Las cuentas anónimas NO son adecuadas por sí solas para un despliegue empresarial. La eliminación es física (sin bitácora de auditoría); en producción debe preferirse baja lógica con retención y supervisión de permisos.
