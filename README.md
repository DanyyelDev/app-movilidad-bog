# Callejero · prototipo funcional (Flutter / Android)

**Versión 0.2 · diseño «Noche bogotana»:** tema oscuro (fondo tinta, acento lima), títulos en Space Grotesk y textos
en Inter (paquete `google_fonts`, se descargan la primera vez que la app tiene internet), Prudencia en el centro de la
barra inferior y Mi perfil en el avatar de cada encabezado. Componentes compartidos en `lib/ui/widgets/common.dart`
(`AppCard`, `Pill`, `SelectChip`, `IconTile`, `ScreenHeader`, `RouteSketch`…) y paleta en `lib/theme.dart` (`CColors`).

Prototipo de la app de movilidad de **El Andén** para Bogotá. Incluye las cinco
secciones del documento conceptual, con datos de ejemplo locales:

| Sección | Qué hace en el prototipo |
| --- | --- |
| **Inicio** | Buscador «¿A dónde quieres ir?», accesos rápidos, puente con el museo, noticia destacada y rutas recomendadas. |
| **Comparar** | Planificador con puntaje transparente y prioridades ajustables · Calculadora **«¿Necesito carro?»** · Comparador de vehículos con «Opción 0: no comprar» y comparación lado a lado · Mapa de infraestructura con capas. |
| **Actualidad** | Noticia destacada, filtros por sección, etiquetas Noticia/Análisis/Opinión/Patrocinado, fuente y fecha, guardado y encuesta «Participa y opina». |
| **Comunidad** | Mapa de recorridos, rutas recomendadas (me gusta, guardar, reportar, comparar alternativas), comunidades y publicación con **zonas de privacidad** y moderación previa. |
| **Prudencia** | Botón flotante en toda la app. Asistente simulado con reglas que usa los cálculos reales del prototipo, cita fuentes, distingue dato/estimación/recomendación, dice cuándo no sabe y abre otros módulos. |
| **Mi perfil** | Preferencias, prioridades, guardados, publicaciones, privacidad, modo de bajo consumo de datos y borrado de datos. |

> Todos los datos (lugares, tarifas, vehículos, puntos de carga, noticias de ejemplo)
> son **ilustrativos** y están marcados así en la interfaz. Los modelos de vehículos son ficticios.

## Requisitos

- Flutter 3.22 o superior (Dart 3.4+): <https://docs.flutter.dev/get-started/install>
- Android Studio con un emulador, o un teléfono Android con depuración USB.

## Primer arranque

```bash
cd callejero
bash tool/setup_android.sh   # crea android/, ajusta permisos y descarga dependencias
flutter run
```

### Windows + VS Code (recomendado)

En PowerShell, desde la carpeta del proyecto:

```powershell
powershell -ExecutionPolicy Bypass -File tool\setup_windows.ps1
```

El script instala Flutter si falta, usa el SDK de Android que ya tengas, crea el emulador
`Callejero_Pixel`, prepara `android/` y `web/`, instala la extensión Flutter de VS Code y abre el emulador.
Después, en VS Code: **F5** → «Callejero · emulador Android». Al guardar un archivo, la app se recarga sola (hot reload).

Para mirar cambios de diseño aún más rápido, usa «Callejero · vista rápida en Chrome» y la vista de
dispositivo móvil de Chrome (F12 → Ctrl+Shift+M).

Pruebas de la lógica (planificador, calculadora, privacidad, Prudencia):

```bash
flutter test
```

APK para instalar en teléfonos de prueba:

```bash
flutter build apk --release
# queda en build/app/outputs/flutter-apk/app-release.apk
```

## Estructura

```
lib/
  main.dart, app.dart, theme.dart
  models/models.dart            Modelos de dominio (modos, lugares, vehículos, artículos, rutas, Prudencia)
  data/sample_data.dart         Datos de ejemplo (se reemplazan por la API en el MVP)
  services/
    trip_planner.dart           Estimaciones por modo + puntaje 0–100 con pesos del usuario
    cost_calculator.dart        «¿Necesito carro?»: costo mensual de tener vehículo vs. alternativas
    prudencia_engine.dart       Interfaz PrudenciaEngine + SimulatedPrudencia (reglas)
  state/app_state.dart          Estado global (ChangeNotifier + AppScope) y persistencia local
  ui/                           Pantallas por módulo y widgets comunes (mapa, fuentes, avisos)
test/widget_test.dart           Pruebas unitarias de la lógica
tool/setup_android.sh           Genera android/ y ajusta el manifiesto
```

## Del prototipo al MVP

| Pieza del prototipo | Reemplazo en el MVP |
| --- | --- |
| `sample_data.dart` | Repositorios que consumen la API propia (contenidos, vehículos verificados, infraestructura). |
| `TripPlanner` (línea recta × factores) | Endpoint de rutas sobre OpenTripPlanner con el GTFS de TransMilenio/SITP y OpenStreetMap. |
| `SimulatedPrudencia` | `RemotePrudencia` que llama a la API: RAG sobre una base curada + herramientas (rutas, calculadora). La llave del modelo de IA vive solo en el servidor. |
| Selección de lugares de una lista | Búsqueda de direcciones (geocodificación) y ubicación «solo mientras se usa la app». |
| Publicaciones guardadas en el teléfono | Backend con autenticación opcional y cola de moderación. |
| Teselas de tile.openstreetmap.org | Proveedor de teselas con acuerdo de uso (la política de OSM no permite uso intensivo en producción). |

## Principios aplicados en el código

- **Neutralidad:** el orden de alternativas sale de un puntaje público; los patrocinados llevan etiqueta y nunca entran en las respuestas de Prudencia.
- **Privacidad (Ley 1581 de 2012):** modo invitado, sin ubicación, chat no persistido, recorte de ~400 m en las puntas de los recorridos, borrado de datos con un toque.
- **Accesibilidad:** etiquetas semánticas, información que no depende solo del color, objetivos táctiles amplios y respeto del tamaño de letra del sistema.
- **Bajo consumo de datos:** interruptor que desactiva la descarga de mapas.
# app-movilidad-bog
