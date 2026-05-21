# apellido-post2-u8

**Aplicaciones Móviles — Unidad 8: Rendimiento, Optimización y Experiencia Fluida**  
**Post-Contenido 2 | Ingeniería de Sistemas 2026**

---

## Descripción

Laboratorio de profiling en Flutter usando **Flutter DevTools Timeline**, migración de operaciones costosas al isolate secundario con **`compute()`**, e integración de **Firebase Performance Monitoring** con trazas personalizadas.

La app parsea un catálogo de 1000 productos en JSON y permite comparar tres modos de carga:
- ❌ **Bloqueante** en el main thread → genera jank (frames rojos en DevTools)
- ✅ **Optimizado** con `compute()` → Isolate secundario, sin jank (frames verdes)
- 🔥 **Firebase Tracing** → versión optimizada con traza `catalog_load` personalizada

---

## Estructura del proyecto

```
lib/
├── main.dart                     # Inicialización Firebase + MaterialApp
├── firebase_options.dart         # Generado por FlutterFire CLI (reemplazar)
├── models/
│   └── product_model.dart        # data class Product con factory fromJson
├── screens/
│   └── catalog_screen.dart       # Pantalla principal con los 3 modos de carga
└── utils/
    └── catalog_generator.dart    # Genera JSON de prueba con N productos
```

---

## Pasos del laboratorio

### Paso 1 — Catálogo bloqueante (baseline)
`_loadCatalogBlocking()` parsea el JSON directamente en el main thread con trazas `dart:developer`:
```dart
dev.Timeline.startSync('jsonDecode');
final List<dynamic> raw = jsonDecode(jsonString) as List;
dev.Timeline.finishSync();
```
Esto bloquea el UI thread y genera jank visible en DevTools.

### Paso 2 — Perfilado con Flutter DevTools Timeline
1. Ejecutar: `flutter run --profile`
2. Abrir DevTools desde la URL impresa en terminal
3. Ir a **Performance > Timeline**
4. Presionar "Record", luego tocar **Bloqueante** en la app
5. Detener y analizar → frames rojos/amarillos > 16ms
6. Capturar: `screenshots/devtools_timeline_baseline.png`

### Paso 3 — Migración con compute()
`_loadCatalogOptimized()` delega el parse a un Isolate secundario:
```dart
final products = await compute(_parseProducts, jsonString);
```
`_parseProducts` es una función top-level (requerido por `compute()`).

### Paso 4 — Firebase Performance Monitoring
`_loadCatalogWithTracing()` envuelve la carga con una traza personalizada:
```dart
final trace = FirebasePerformance.instance.newTrace('catalog_load');
await trace.start();
final products = await compute(_parseProducts, jsonString);
trace.putMetric('product_count', products.length);
await trace.stop();
```
Verificación inmediata en Logcat: buscar "Logging trace metric catalog_load".

---

## Métricas comparadas

| Métrica | Bloqueante (main thread) | Optimizado (compute) |
|---|---|---|
| Frames durante carga | Rojos/amarillos > 16ms | Verdes < 16ms |
| UI thread bloqueado | Si (jank visible) | No |
| Isolate secundario | No | Si |
| CircularProgressIndicator | Se congela | Gira continuamente |
| Firebase traza catalog_load | No | Registrada |

---

## Capturas del Profiler

> Capturas en la carpeta `/screenshots/`

| Archivo | Descripción |
|---|---|
| `devtools_timeline_baseline.png` | DevTools Timeline con frames rojos — versión bloqueante |
| `devtools_timeline_optimized.png` | DevTools Timeline con frames verdes — versión compute() |
| `logcat_firebase_trace.png` | Logcat mostrando "Logging trace metric catalog_load" |

---

## Cómo ejecutar

### Con Firebase (completo):
```bash
# 1. Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# 2. Conectar con tu proyecto Firebase
flutterfire configure

# 3. Modo profile para profiling DevTools
flutter run --profile

# 4. Modo debug para verificar Logcat de Firebase
flutter run --debug
```

### Verificar trazas Firebase en Logcat:
```bash
adb logcat -s FirebasePerformance
# Buscar: "Logging trace metric catalog_load"
```

---

## Configuración de Firebase

1. Crear proyecto en Firebase Console (https://console.firebase.google.com)
2. Activar Performance Monitoring en el proyecto
3. Ejecutar `flutterfire configure` para generar `lib/firebase_options.dart`
4. Reemplazar el stub actual con el archivo generado

---

## Commits

```
Integra Firebase Performance con traza personalizada
Migra parse a Isolate con compute()
Agrega catálogo bloqueante para baseline
```

---

## Entregables

- Repositorio GitHub público con nombre apellido-post2-u8
- README.md con descripcion, analisis de metricas y pasos
- Codigo fuente Flutter/Dart completo
- firebase_options.dart con credenciales reales (generado por FlutterFire CLI)
- Carpeta /screenshots con capturas de DevTools y Logcat
- Minimo 3 commits descriptivos en imperativo

---

## Requisitos tecnicos

- Flutter SDK 3.16+, Dart 3.2+
- VS Code o Android Studio con plugin Flutter
- Proyecto Firebase con firebase_core y firebase_performance
- Dispositivo/emulador con DevTools accesible
