// DATOS DE LA MUESTRA. Simulan lo que en el producto final entregan las API
// (rutas, contenidos, comunidad, vehículos, El Andén). Todo lo que no es un
// dato oficial está marcado como «ejemplo» en la interfaz.
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../models/models.dart';
import '../util/geo.dart';

final DateTime sampleDate = DateTime(2026, 11, 28);

final Source exampleSource = Source(label: 'Dato de ejemplo de la muestra', updatedAt: sampleDate);
final Source sdmSource = Source(label: 'Secretaría Distrital de Movilidad', url: 'https://www.movilidadbogota.gov.co', updatedAt: sampleDate);
final Source tmSource = Source(label: 'TransMilenio S.A.', url: 'https://www.transmilenio.gov.co', updatedAt: sampleDate);
final Source ambienteSource = Source(label: 'Secretaría Distrital de Ambiente', url: 'https://www.ambientebogota.gov.co', updatedAt: sampleDate);
final Source minTransporteSource = Source(label: 'Ministerio de Transporte', url: 'https://www.mintransporte.gov.co', updatedAt: sampleDate);

const String sdmPhone = '(601) 364 9400';

// ---------------------------------------------------------------------------
// Localidades y lugares (siempre por barrio o localidad, nunca direcciones)
// ---------------------------------------------------------------------------

const List<String> localidades = [
  'Usaquén', 'Chapinero', 'Santa Fe', 'San Cristóbal', 'Usme', 'Tunjuelito', 'Bosa',
  'Kennedy', 'Fontibón', 'Engativá', 'Suba', 'Barrios Unidos', 'Teusaquillo', 'Los Mártires',
  'Antonio Nariño', 'Puente Aranda', 'La Candelaria', 'Rafael Uribe Uribe', 'Ciudad Bolívar', 'Sumapaz',
];

final Map<String, LatLng> localidadCentro = {
  'Usaquén': LatLng(4.7150, -74.0300),
  'Chapinero': LatLng(4.6450, -74.0600),
  'Santa Fe': LatLng(4.6050, -74.0650),
  'San Cristóbal': LatLng(4.5600, -74.0850),
  'Usme': LatLng(4.4800, -74.1200),
  'Tunjuelito': LatLng(4.5750, -74.1350),
  'Bosa': LatLng(4.6100, -74.1900),
  'Kennedy': LatLng(4.6300, -74.1550),
  'Fontibón': LatLng(4.6750, -74.1450),
  'Engativá': LatLng(4.7050, -74.1100),
  'Suba': LatLng(4.7400, -74.0800),
  'Barrios Unidos': LatLng(4.6650, -74.0750),
  'Teusaquillo': LatLng(4.6400, -74.0850),
  'Los Mártires': LatLng(4.6050, -74.0900),
  'Antonio Nariño': LatLng(4.5900, -74.1000),
  'Puente Aranda': LatLng(4.6150, -74.1150),
  'La Candelaria': LatLng(4.5970, -74.0730),
  'Rafael Uribe Uribe': LatLng(4.5700, -74.1150),
  'Ciudad Bolívar': LatLng(4.5500, -74.1500),
  'Sumapaz': LatLng(4.6000, -74.1000),
};

final List<Place> samplePlaces = [
  Place(id: 'anden', name: 'Museo El Andén', zone: 'Santa Fe (ubicación de ejemplo)', point: LatLng(4.6097, -74.0705)),
  Place(id: 'bolivar', name: 'Plaza de Bolívar', zone: 'La Candelaria', point: LatLng(4.5981, -74.0760)),
  Place(id: 'unal', name: 'Universidad Nacional', zone: 'Teusaquillo', point: LatLng(4.6381, -74.0840)),
  Place(id: 'simon', name: 'Parque Simón Bolívar', zone: 'Teusaquillo', point: LatLng(4.6584, -74.0938)),
  Place(id: 'p93', name: 'Parque de la 93', zone: 'Chapinero', point: LatLng(4.6767, -74.0483)),
  Place(id: 'usaquen', name: 'Usaquén', zone: 'Usaquén', point: LatLng(4.6949, -74.0307)),
  Place(id: 'pnorte', name: 'Portal Norte', zone: 'Usaquén', point: LatLng(4.7546, -74.0461)),
  Place(id: 'psuba', name: 'Portal de Suba', zone: 'Suba', point: LatLng(4.7466, -74.0955)),
  Place(id: 'pamericas', name: 'Portal Américas', zone: 'Kennedy', point: LatLng(4.6290, -74.1717)),
  Place(id: 'eldorado', name: 'Aeropuerto El Dorado', zone: 'Fontibón', point: LatLng(4.7016, -74.1469)),
  Place(id: 'bosa', name: 'Bosa Centro', zone: 'Bosa', point: LatLng(4.6180, -74.1890)),
  Place(id: 'tunal', name: 'Parque El Tunal', zone: 'Tunjuelito', point: LatLng(4.5760, -74.1310)),
  Place(id: 'monserrate', name: 'Monserrate (estación del teleférico)', zone: 'Santa Fe', point: LatLng(4.6058, -74.0560)),
];

Place placeById(String id) => samplePlaces.firstWhere((p) => p.id == id, orElse: () => samplePlaces.first);

/// Ubicación actual simulada: el centro de la localidad de la persona.
Place currentLocationFor(String? locality) {
  final loc = (locality != null && locality != 'Sumapaz') ? locality : 'Teusaquillo';
  return Place(id: 'here', name: 'Mi ubicación', zone: '$loc (aprox.)', point: localidadCentro[loc] ?? LatLng(4.6400, -74.0850));
}

/// Lugar aproximado por barrio para Casa / Trabajo.
Place neighborhoodPlace(String label, String locality) => Place(
      id: 'np-$label-$locality',
      name: '$label · $locality',
      zone: locality,
      point: localidadCentro[locality] ?? LatLng(4.6400, -74.0850),
    );

/// Subidas fuertes simuladas: cerros orientales y sur de la ciudad.
bool hasStrongHill(LatLng a, LatLng b) =>
    a.longitude > -74.058 || b.longitude > -74.058 || a.latitude < 4.565 || b.latitude < 4.565;

// ---------------------------------------------------------------------------
// Mapa de infraestructura
// ---------------------------------------------------------------------------

enum LayerType { bikeLane, bikeParking, transit, charging, air, anden, community }

extension LayerTypeX on LayerType {
  String get label => switch (this) {
        LayerType.bikeLane => 'Ciclorrutas',
        LayerType.bikeParking => 'Biciparqueaderos',
        LayerType.transit => 'Estaciones y paraderos',
        LayerType.charging => 'Electrolineras',
        LayerType.air => 'Calidad del aire',
        LayerType.anden => 'Puntos El Andén',
        LayerType.community => 'Rutas recomendadas',
      };

  IconData get icon => switch (this) {
        LayerType.bikeLane => Icons.route_rounded,
        LayerType.bikeParking => Icons.local_parking_rounded,
        LayerType.transit => Icons.directions_bus_rounded,
        LayerType.charging => Icons.ev_station_rounded,
        LayerType.air => Icons.air_rounded,
        LayerType.anden => Icons.museum_rounded,
        LayerType.community => Icons.thumb_up_alt_rounded,
      };
}

class MapPoint {
  const MapPoint({required this.id, required this.type, required this.name, required this.point, required this.detail, required this.source, this.placeId});

  final String id;
  final LayerType type;
  final String name;
  final LatLng point;
  final String detail;
  final Source source;
  final String? placeId;
}

final List<MapPoint> mapPoints = [
  MapPoint(id: 'bp1', type: LayerType.bikeParking, name: 'Biciparqueadero Portal Américas', point: LatLng(4.6300, -74.1700), detail: 'Biciparqueadero de portal (ejemplo)', source: exampleSource),
  MapPoint(id: 'bp2', type: LayerType.bikeParking, name: 'Biciparqueadero Portal Norte', point: LatLng(4.7530, -74.0455), detail: 'Biciparqueadero de portal (ejemplo)', source: exampleSource),
  MapPoint(id: 'bp3', type: LayerType.bikeParking, name: 'Biciparqueadero Universidad Nacional', point: LatLng(4.6370, -74.0830), detail: 'Abierto al público (ejemplo)', source: exampleSource),
  MapPoint(id: 'bp4', type: LayerType.bikeParking, name: 'Biciparqueadero Portal de Suba', point: LatLng(4.7460, -74.0945), detail: 'Biciparqueadero de portal (ejemplo)', source: exampleSource),
  MapPoint(id: 't1', type: LayerType.transit, name: 'Portal Norte', point: LatLng(4.7546, -74.0461), detail: 'Portal TransMilenio · ubicación aproximada', source: tmSource),
  MapPoint(id: 't2', type: LayerType.transit, name: 'Portal de Suba', point: LatLng(4.7466, -74.0955), detail: 'Portal TransMilenio · ubicación aproximada', source: tmSource),
  MapPoint(id: 't3', type: LayerType.transit, name: 'Portal Américas', point: LatLng(4.6290, -74.1717), detail: 'Portal TransMilenio · ubicación aproximada', source: tmSource),
  MapPoint(id: 't4', type: LayerType.transit, name: 'Estación Museo del Oro', point: LatLng(4.6019, -74.0721), detail: 'Estación TransMilenio · ubicación aproximada', source: tmSource),
  MapPoint(id: 't5', type: LayerType.transit, name: 'Estación Calle 100', point: LatLng(4.6866, -74.0560), detail: 'Estación TransMilenio · ubicación aproximada', source: tmSource),
  MapPoint(id: 't6', type: LayerType.transit, name: 'Paradero SITP Bosa', point: LatLng(4.6150, -74.1850), detail: 'Paradero zonal · ubicación aproximada', source: tmSource),
  MapPoint(id: 'c1', type: LayerType.charging, name: 'Electrolinera Calle 26 (ejemplo)', point: LatLng(4.6480, -74.1030), detail: 'Carga rápida DC · 2 conectores (ejemplo)', source: exampleSource),
  MapPoint(id: 'c2', type: LayerType.charging, name: 'Electrolinera Usaquén (ejemplo)', point: LatLng(4.7000, -74.0400), detail: 'Carga AC · 4 conectores (ejemplo)', source: exampleSource),
  MapPoint(id: 'c3', type: LayerType.charging, name: 'Electrolinera Kennedy (ejemplo)', point: LatLng(4.6300, -74.1500), detail: 'Carga AC (ejemplo)', source: exampleSource),
  MapPoint(id: 'c4', type: LayerType.charging, name: 'Electrolinera Chapinero (ejemplo)', point: LatLng(4.6550, -74.0600), detail: 'Carga AC y DC (ejemplo)', source: exampleSource),
  MapPoint(id: 'a1', type: LayerType.air, name: 'Estación de calidad del aire · Kennedy', point: LatLng(4.6250, -74.1610), detail: 'Calidad del aire hoy: Regular (dato de ejemplo)', source: ambienteSource),
  MapPoint(id: 'a2', type: LayerType.air, name: 'Estación de calidad del aire · Usaquén', point: LatLng(4.7100, -74.0300), detail: 'Calidad del aire hoy: Buena (dato de ejemplo)', source: ambienteSource),
  MapPoint(id: 'a3', type: LayerType.air, name: 'Sensor del colegio · Bosa', point: LatLng(4.6080, -74.1950), detail: 'Sensor armado por estudiantes · Regular (dato de ejemplo)', source: exampleSource),
  MapPoint(id: 'a4', type: LayerType.air, name: 'Sensor del colegio · Tunjuelito', point: LatLng(4.5780, -74.1330), detail: 'Sensor armado por estudiantes · Moderada (dato de ejemplo)', source: exampleSource),
  MapPoint(id: 'm1', type: LayerType.anden, name: 'Museo El Andén', point: LatLng(4.6097, -74.0705), detail: 'Museo de memoria sobre la calle (ubicación de ejemplo)', source: exampleSource, placeId: 'anden'),
  MapPoint(id: 'm2', type: LayerType.anden, name: 'Laboratorio móvil de cultura ciudadana', point: LatLng(4.6290, -74.1600), detail: 'Punto externo con código QR (ubicación de ejemplo)', source: exampleSource),
];

class BikeLane {
  const BikeLane({required this.name, required this.points});

  final String name;
  final List<LatLng> points;
}

final List<BikeLane> bikeLanes = [
  BikeLane(name: 'Ciclorruta Calle 26 (trazado aproximado)', points: [LatLng(4.6100, -74.0700), LatLng(4.6280, -74.0850), LatLng(4.6450, -74.1000), LatLng(4.6600, -74.1150), LatLng(4.6826, -74.1300)]),
  BikeLane(name: 'Ciclovía Carrera 7 (trazado aproximado)', points: [LatLng(4.6000, -74.0710), LatLng(4.6250, -74.0650), LatLng(4.6500, -74.0580), LatLng(4.6750, -74.0450), LatLng(4.6950, -74.0310)]),
  BikeLane(name: 'Ciclorruta NQS (trazado aproximado)', points: [LatLng(4.6100, -74.0900), LatLng(4.6350, -74.0850), LatLng(4.6600, -74.0800), LatLng(4.6850, -74.0750), LatLng(4.7000, -74.0700)]),
  BikeLane(name: 'Ciclorruta Av. Américas (trazado aproximado)', points: [LatLng(4.6180, -74.1000), LatLng(4.6230, -74.1250), LatLng(4.6280, -74.1500), LatLng(4.6300, -74.1700)]),
];

// ---------------------------------------------------------------------------
// Actualidad
// ---------------------------------------------------------------------------

final Source _editorial = Source(label: 'Contenido de ejemplo · Equipo editorial', updatedAt: sampleDate);

final List<Article> sampleArticles = [
  Article(
    id: 'gtfs-rt',
    category: ArticleCategory.bogota,
    type: ArticleType.news,
    featured: true,
    title: 'TransMilenio abre sus datos en tiempo real',
    summary: 'El sistema publicó sus servicios en el estándar GTFS Realtime: apps e investigadores pueden conocer la operación casi al instante.',
    body: [
      'TransMilenio puso a disposición de la ciudadanía sus servicios bajo el estándar internacional GTFS Realtime, a través del portal de datos abiertos.',
      'Para CALLEJERO esto permite, en la versión final, mostrar tiempos de espera reales en lugar de promedios.',
    ],
    source: Source(label: 'Bogotá.gov.co', url: 'https://bogota.gov.co/mi-ciudad/movilidad/2026-11/transmilenio-conecta-la-operacion-del-sistema-con-tecnologia-bogota', updatedAt: DateTime(2026, 11, 4)),
    icon: Icons.sensors_rounded,
    prudenciaQuestion: '¿Qué significa que TransMilenio tenga datos en tiempo real para mis recorridos?',
  ),
  Article(
    id: 'tarifa-2026',
    category: ArticleCategory.bogota,
    type: ArticleType.institutional,
    title: 'La tarifa del sistema en 2026 es de \$3.550',
    summary: 'El pasaje de TransMilenio, TransMiZonal y TransMiCable en 2026, según la Alcaldía de Bogotá.',
    body: [
      'El pasaje de TransMilenio, TransMiZonal y TransMiCable en 2026 es de \$3.550, según la Alcaldía de Bogotá.',
      'CALLEJERO usa esta tarifa para calcular cuánto cuesta cada opción de viaje y cuánto ahorras frente al carro.',
    ],
    source: Source(label: 'Alcaldía de Bogotá, tarifa SITP 2026', url: 'https://bogota.gov.co', updatedAt: DateTime(2026, 1, 1)),
    icon: Icons.confirmation_number_rounded,
  ),
  Article(
    id: 'espacio',
    category: ArticleCategory.unseen,
    type: ArticleType.analysis,
    title: '¿Cuánto espacio ocupa moverse?',
    summary: 'Un carro con una persona usa mucho más espacio de calle por pasajero que un bus o una bici.',
    body: [
      'Imagina sesenta personas cruzando una calle: en carros con una persona cada uno ocupan varias cuadras; en un bus caben en un solo vehículo; en bici ocupan una fracción del espacio.',
      'Ese espacio es el que deja de estar disponible para andenes, árboles, ciclorrutas o plazas. Las cifras exactas dependen de la ocupación y la velocidad.',
    ],
    source: _editorial,
    icon: Icons.space_dashboard_rounded,
    prudenciaQuestion: '¿Qué alternativa contamina menos y ocupa menos espacio?',
  ),
  Article(
    id: 'trancon',
    category: ArticleCategory.unseen,
    type: ArticleType.analysis,
    title: '117 horas al año en el trancón',
    summary: 'Según el TomTom Traffic Index 2025, quien maneja en Bogotá pierde casi cinco días al año en trancones.',
    body: [
      'El TomTom Traffic Index 2025 ubicó a Bogotá como la séptima ciudad más congestionada del mundo: 117 horas al año en trancones para quien maneja.',
      'Muchas veces la alternativa está a una cuadra, a un pedalazo o a una estación de distancia.',
    ],
    source: Source(label: 'TomTom Traffic Index 2025, en La República', url: 'https://www.larepublica.co', updatedAt: DateTime(2026, 1, 20)),
    icon: Icons.timer_rounded,
    prudenciaQuestion: '¿Cuánto tiempo pierdo en carro frente a otras opciones?',
  ),
  Article(
    id: 'aire',
    category: ArticleCategory.unseen,
    type: ArticleType.analysis,
    title: 'Lo que respiramos en el trayecto',
    summary: 'La exposición a contaminantes depende de la ruta y la hora, no solo del medio de transporte.',
    body: [
      'Las calles con menos tráfico pesado y con arbolado suelen ser mejores para caminar y pedalear.',
      'La Secretaría Distrital de Ambiente publica el estado de la calidad del aire: consúltalo antes de hacer ejercicio al aire libre.',
    ],
    source: _editorial,
    icon: Icons.air_rounded,
  ),
  Article(
    id: 'buses-electricos',
    category: ArticleCategory.future,
    type: ArticleType.analysis,
    title: 'Ciudades que electrifican su transporte público',
    summary: 'Varias ciudades latinoamericanas incorporan buses eléctricos. ¿Qué cambia para quien viaja?',
    body: [
      'La electrificación de flotas reduce emisiones locales y ruido en las calles.',
      'Para quien viaja se nota en menos ruido y vibración; para la ciudad, en la calidad del aire.',
    ],
    source: _editorial,
    icon: Icons.electric_bolt_rounded,
  ),
  Article(
    id: 'barrio-calle',
    category: ArticleCategory.stories,
    type: ArticleType.news,
    title: 'Una calle que volvió a ser de la gente',
    summary: 'Historia ilustrativa de un barrio que convirtió una calle de paso en un espacio para caminar y comerciar.',
    body: [
      'Vecinos, comerciantes y la alcaldía local probaron cerrar una cuadra al tráfico los fines de semana.',
      'Historia ilustrativa de la muestra: en la app final cada historia enlaza a su fuente original.',
    ],
    source: _editorial,
    icon: Icons.storefront_rounded,
  ),
  Article(
    id: 'patrocinado',
    category: ArticleCategory.future,
    type: ArticleType.sponsored,
    title: 'Así funciona una red de carga',
    summary: 'Ejemplo de cómo se ve un contenido patrocinado: etiquetado y separado de las recomendaciones.',
    body: [
      'Los cargadores AC suelen usarse en casa o donde se permanece varias horas; los DC rápidos, en paradas cortas.',
      'Lo patrocinado nunca influye en el orden de los resultados ni en lo que dice Prudencia.',
    ],
    source: Source(label: 'Marca aliada (ejemplo)', updatedAt: sampleDate),
    icon: Icons.ev_station_rounded,
  ),
  Article(
    id: 'anden-que-es',
    category: ArticleCategory.anden,
    type: ArticleType.institutional,
    title: 'El Andén, un museo para repensar la calle',
    summary: 'Un museo de memoria sobre cómo nos movemos hoy, qué dejamos de ver y cómo podría ser mañana.',
    body: [
      'El Andén recorre cinco zonas: Presente, Umbral, el módulo de participación, Futuro y Diálogo.',
      'Escanea el código QR de la entrada para activar el Modo Andén en CALLEJERO.',
      'Horarios: [por confirmar con el equipo del museo].',
    ],
    source: _editorial,
    icon: Icons.museum_rounded,
    action: 'como-llegar',
  ),
  Article(
    id: 'anden-agenda',
    category: ArticleCategory.anden,
    type: ArticleType.institutional,
    title: 'Agenda de Diálogo',
    summary: 'Encuentros abiertos sobre movilidad y ciudad. Fechas por confirmar con el equipo museográfico.',
    body: [
      'Los encuentros de Diálogo reúnen a ciudadanía, colectivos e instituciones.',
      'Fechas e inscripción: [por confirmar]. En la muestra la inscripción es simulada.',
    ],
    source: _editorial,
    icon: Icons.forum_rounded,
    action: 'agenda',
  ),
];

// ---------------------------------------------------------------------------
// Comunidad
// ---------------------------------------------------------------------------

List<LatLng> _masked(String a, String b, double bend) =>
    maskPath(approximatePath(placeById(a).point, placeById(b).point, bend: bend), 400, 1.2);

final List<CommunityRoute> sampleRoutes = [
  CommunityRoute(id: 'r1', author: 'Laura_bici', avatarSeed: 3, mode: TravelMode.bicycle, km: 5.1, maskedPath: _masked('unal', 'anden', -0.1), safety: 5, lighting: 4, comment: 'Por la ciclovía de la Séptima los domingos es una delicia. Entre semana salgo antes de las 7.', timeBand: TimeBand.morning, createdAt: DateTime(2026, 11, 20), originId: 'unal', destId: 'anden', goodRoute: 48, thanks: 12, ratings: const [[5, 4, 4], [4, 4, 5]]),
  CommunityRoute(id: 'r2', author: 'Caminantes_Centro', avatarSeed: 7, mode: TravelMode.walk, km: 1.6, maskedPath: _masked('bolivar', 'anden', 0.2), safety: 4, lighting: 5, comment: 'Ideal para visitantes del museo. Calles empedradas: ve con calzado cómodo.', timeBand: TimeBand.afternoon, createdAt: DateTime(2026, 11, 18), originId: 'bolivar', destId: 'anden', goodRoute: 35, thanks: 9, ratings: const [[4, 5, 3]]),
  CommunityRoute(id: 'r3', author: 'Santi_Bosa', avatarSeed: 11, mode: TravelMode.combined, km: 9.8, maskedPath: _masked('bosa', 'pamericas', 0.06), safety: 5, lighting: 4, comment: 'Vamos en grupo en bici hasta el portal y seguimos en TransMilenio. Hay biciparqueadero.', timeBand: TimeBand.morning, createdAt: DateTime(2026, 11, 15), originId: 'bosa', destId: 'pamericas', goodRoute: 27, thanks: 14, ratings: const [[5, 4, 4], [5, 5, 4], [4, 4, 4]]),
  CommunityRoute(id: 'r4', author: 'Mafe_al_trabajo', avatarSeed: 5, mode: TravelMode.bicycle, km: 6.2, maskedPath: _masked('anden', 'simon', 0.05), safety: 4, lighting: 3, comment: 'Ciclorruta amplia, poca pendiente. Ojo en los cruces con la NQS.', timeBand: TimeBand.afternoon, createdAt: DateTime(2026, 11, 10), originId: 'anden', destId: 'simon', goodRoute: 52, thanks: 20, ratings: const [[4, 3, 4]]),
  CommunityRoute(id: 'r5', author: 'Jorge_Usaquén', avatarSeed: 9, mode: TravelMode.walk, km: 2.8, maskedPath: _masked('usaquen', 'p93', 0.12), safety: 4, lighting: 4, comment: 'Unos 40 minutos por calles arboladas. Mejor que buscar parqueadero.', timeBand: TimeBand.morning, createdAt: DateTime(2026, 11, 5), originId: 'usaquen', destId: 'p93', goodRoute: 19, thanks: 4),
  CommunityRoute(id: 'r6', author: 'Marce_Kennedy', avatarSeed: 2, mode: TravelMode.transit, km: 7.4, maskedPath: _masked('pamericas', 'tunal', -0.08), safety: 3, lighting: 3, comment: 'El SITP me deja a dos cuadras. En la noche prefiero el paradero más iluminado.', timeBand: TimeBand.night, createdAt: DateTime(2026, 11, 2), originId: 'pamericas', destId: 'tunal', goodRoute: 11, thanks: 7),
];

const List<CommunityGroup> sampleGroups = [
  CommunityGroup(id: 'g1', name: 'Ciclistas del Norte', theme: 'Rodadas y rutas seguras en el norte', members: 1240, icon: Icons.pedal_bike_rounded),
  CommunityGroup(id: 'g2', name: 'Caminantes del Centro', theme: 'Recorridos a pie por el centro y su patrimonio', members: 860, icon: Icons.directions_walk_rounded),
  CommunityGroup(id: 'g3', name: 'Visitantes de El Andén', theme: 'Para seguir la conversación después del museo', members: 210, icon: Icons.museum_rounded),
  CommunityGroup(id: 'g4', name: 'Estudiantes de Bosa en bici', theme: 'Grupos para ir juntos al portal', members: 320, icon: Icons.school_rounded),
];

const List<TravelMatch> sampleMatches = [
  TravelMatch(id: 'u1', alias: 'Santi_Bosa', seed: 11, description: 'Bosa → Portal Américas, en bici, en la mañana', groupId: 'g4'),
  TravelMatch(id: 'u2', alias: 'Laura_bici', seed: 3, description: 'Teusaquillo → Centro, en bici, en la mañana', groupId: 'g1'),
  TravelMatch(id: 'u3', alias: 'Caminantes_Centro', seed: 7, description: 'La Candelaria → Santa Fe, a pie, en la tarde', groupId: 'g2'),
];

// ---------------------------------------------------------------------------
// Vehículos (modelos ficticios: la muestra no publica fichas reales sin verificar)
// ---------------------------------------------------------------------------

final List<Vehicle> sampleVehicles = [
  Vehicle(id: 'v-ebike', model: 'Bici eléctrica B1 (ejemplo)', kind: VehicleKind.bike, powertrain: Powertrain.bev, priceCOP: 5500000, rangeDeclaredKm: 60, rangeBogotaKm: 48, warrantyYears: 2, warrantyKm: 0, maintenanceCOPYear: 250000, kwhPerKm: 0.012, litersPerKm: 0, chargingOptions: ['Toma de casa'], source: exampleSource, batteryKWh: 0.5, chargeACh: 4, batteryWarrantyYears: 2),
  Vehicle(id: 'v-scooter', model: 'Patineta eléctrica P1 (ejemplo)', kind: VehicleKind.scooter, powertrain: Powertrain.bev, priceCOP: 3200000, rangeDeclaredKm: 35, rangeBogotaKm: 27, warrantyYears: 1, warrantyKm: 0, maintenanceCOPYear: 180000, kwhPerKm: 0.011, litersPerKm: 0, chargingOptions: ['Toma de casa'], source: exampleSource, batteryKWh: 0.4, chargeACh: 5, batteryWarrantyYears: 1),
  Vehicle(id: 'v-emoto', model: 'Moto eléctrica M1 (ejemplo)', kind: VehicleKind.moto, powertrain: Powertrain.bev, priceCOP: 12000000, rangeDeclaredKm: 90, rangeBogotaKm: 72, warrantyYears: 2, warrantyKm: 20000, maintenanceCOPYear: 300000, kwhPerKm: 0.035, litersPerKm: 0, chargingOptions: ['Toma de casa', 'Batería extraíble'], source: exampleSource, batteryKWh: 3, chargeACh: 5, batteryWarrantyYears: 3),
  Vehicle(id: 'v-ev1', model: 'Urbano E1 (ejemplo)', kind: VehicleKind.car, powertrain: Powertrain.bev, priceCOP: 98000000, rangeDeclaredKm: 300, rangeBogotaKm: 255, warrantyYears: 5, warrantyKm: 100000, maintenanceCOPYear: 700000, kwhPerKm: 0.15, litersPerKm: 0, chargingOptions: ['AC tipo 2', 'DC CCS2'], source: exampleSource, batteryKWh: 38, chargeACh: 6, chargeDCmin: 40, batteryWarrantyYears: 8),
  Vehicle(id: 'v-ev2', model: 'Compacto E2 (ejemplo)', kind: VehicleKind.car, powertrain: Powertrain.bev, priceCOP: 135000000, rangeDeclaredKm: 420, rangeBogotaKm: 357, warrantyYears: 5, warrantyKm: 100000, maintenanceCOPYear: 800000, kwhPerKm: 0.16, litersPerKm: 0, chargingOptions: ['AC tipo 2', 'DC CCS2'], source: exampleSource, batteryKWh: 60, chargeACh: 9, chargeDCmin: 35, batteryWarrantyYears: 8),
  Vehicle(id: 'v-phev', model: 'Enchufable P1 (ejemplo)', kind: VehicleKind.car, powertrain: Powertrain.phev, priceCOP: 145000000, rangeDeclaredKm: 750, rangeBogotaKm: 640, warrantyYears: 5, warrantyKm: 100000, maintenanceCOPYear: 1200000, kwhPerKm: 0.08, litersPerKm: 0.03, chargingOptions: ['AC tipo 2'], source: exampleSource, batteryKWh: 13, chargeACh: 4, batteryWarrantyYears: 8),
  Vehicle(id: 'v-hev', model: 'Híbrido H1 (ejemplo)', kind: VehicleKind.car, powertrain: Powertrain.hev, priceCOP: 120000000, rangeDeclaredKm: 900, rangeBogotaKm: 780, warrantyYears: 5, warrantyKm: 100000, maintenanceCOPYear: 1400000, kwhPerKm: 0, litersPerKm: 0.055, chargingOptions: ['No requiere carga'], source: exampleSource, batteryWarrantyYears: 8),
  Vehicle(id: 'v-ice', model: 'Compacto G1 (ejemplo)', kind: VehicleKind.car, powertrain: Powertrain.ice, priceCOP: 78000000, rangeDeclaredKm: 550, rangeBogotaKm: 470, warrantyYears: 3, warrantyKm: 60000, maintenanceCOPYear: 1800000, kwhPerKm: 0, litersPerKm: 0.083, chargingOptions: ['Gasolina'], source: exampleSource),
  Vehicle(id: 'v-moto', model: 'Moto G150 (ejemplo)', kind: VehicleKind.moto, powertrain: Powertrain.ice, priceCOP: 9500000, rangeDeclaredKm: 400, rangeBogotaKm: 340, warrantyYears: 2, warrantyKm: 20000, maintenanceCOPYear: 700000, kwhPerKm: 0, litersPerKm: 0.025, chargingOptions: ['Gasolina'], source: exampleSource),
];

// ---------------------------------------------------------------------------
// El Andén (nombres según los documentos; contenidos ilustrativos)
// ---------------------------------------------------------------------------

const String andenEntryQr = 'anden-entrada';

const List<AndenExperience> andenExperiences = [
  AndenExperience(qrId: 'presente-mapa', zone: AndenZone.presente, name: 'Mapa vivo de recorridos y emociones', text: 'Así se está moviendo la ciudad ahora, con los recorridos que la gente decidió compartir.', fact: 'En la muestra el mapa usa recorridos de ejemplo.', audioSeconds: 45),
  AndenExperience(qrId: 'presente-sensores', zone: AndenZone.presente, name: 'Sensores en tiempo real', text: 'Lo que dicen los sensores del aire en este momento.', fact: 'PM2.5 hoy en el centro: 18 µg/m³ (dato de ejemplo).', kind: 'aire'),
  AndenExperience(qrId: 'presente-testimonio', zone: AndenZone.presente, name: 'Tu testimonio', text: '¿Cómo te sientes cuando te mueves por Bogotá? Déjalo en voz o texto.', kind: 'testimonio'),
  AndenExperience(qrId: 'umbral-llanta', zone: AndenZone.umbral, name: 'La llanta en movimiento perpetuo', text: 'Una llanta que no se detiene, como la ciudad que gira alrededor del carro.', fact: 'Quien maneja en Bogotá pierde cerca de 117 horas al año en trancones (TomTom Traffic Index 2025).', audioSeconds: 60),
  AndenExperience(qrId: 'umbral-senales', zone: AndenZone.umbral, name: 'Las señales perdidas', text: 'Señales que dejamos de ver de tanto verlas.', fact: 'Dato complementario por confirmar con el equipo museográfico.', audioSeconds: 40),
  AndenExperience(qrId: 'umbral-trancon', zone: AndenZone.umbral, name: 'El trancón verde', text: '¿Y si el trancón fuera de bicicletas y de gente caminando?', fact: 'Dato complementario por confirmar con el equipo museográfico.', audioSeconds: 50),
  AndenExperience(qrId: 'umbral-invisible', zone: AndenZone.umbral, name: 'Atravesar lo invisible', text: 'El aire que respiramos tiene partículas que no vemos.', fact: 'Material particulado hoy en Bogotá: Moderado (dato de ejemplo).', kind: 'aire'),
  AndenExperience(
    qrId: 'participacion-entramado',
    zone: AndenZone.participacion,
    name: 'El entramado ciudadano',
    text: 'Responde desde tu teléfono y mira cómo respondió el resto.',
    question: '¿Qué haces cuando el semáforo se pone en amarillo?',
    options: ['Acelero para alcanzar a pasar', 'Freno y espero', 'Depende del tráfico', 'Voy a pie: espero el verde'],
    sampleVotes: [38, 41, 27, 19],
    kind: 'participacion',
  ),
  AndenExperience(qrId: 'futuro-suenos', zone: AndenZone.futuro, name: 'La ciudad de nuestros sueños', text: '¿Cómo sería la calle de tus sueños? Tu propuesta queda en el archivo colectivo.', kind: 'propuesta'),
  AndenExperience(qrId: 'futuro-archivo', zone: AndenZone.futuro, name: 'Archivo de mitos y leyendas', text: 'Cuéntanos una historia, mito o leyenda de la calle bogotana.', kind: 'archivo'),
  AndenExperience(qrId: 'dialogo-agenda', zone: AndenZone.dialogo, name: 'Agenda de Diálogo', text: 'Encuentros abiertos sobre movilidad y ciudad. Fechas por confirmar.', kind: 'agenda'),
  AndenExperience(qrId: 'ext-laboratorio', zone: AndenZone.presente, name: 'Laboratorio móvil de cultura ciudadana', text: 'Punto externo del proyecto con actividades en barrios.', external: true),
  AndenExperience(qrId: 'ext-baraja', zone: AndenZone.futuro, name: 'Baraja «¿Y si nos movemos distinto?»', text: 'Cartas para conversar sobre otras formas de moverse.', external: true),
  AndenExperience(qrId: 'ext-sensores', zone: AndenZone.presente, name: 'Sensores de colegios', text: 'Sensores ambientales armados por estudiantes de colegios distritales.', fact: 'Lectura de ejemplo: calidad del aire moderada.', kind: 'aire', external: true),
];

AndenExperience? experienceByQr(String qr) {
  for (final e in andenExperiences) {
    if (e.qrId == qr) return e;
  }
  return null;
}

const List<(String, IconData)> commitmentChoices = [
  ('Caminar más', Icons.directions_walk_rounded),
  ('Probar la bici', Icons.pedal_bike_rounded),
  ('Usar TransMilenio', Icons.directions_bus_rounded),
  ('Compartir el carro', Icons.people_alt_rounded),
];

// ---------------------------------------------------------------------------
// Gamificación (umbrales y nombres de ejemplo, pendientes de validar con la SDM)
// ---------------------------------------------------------------------------

const List<(double, String)> levels = [
  (0, 'Peatón en camino'),
  (5, 'Caminante del barrio'),
  (15, 'Ciclista de la cuadra'),
  (40, 'Callejero'),
  (100, 'Guardián del aire'),
  (250, 'Leyenda de la Séptima'),
];

/// Fondos por hitos de CO₂ evitado (kg).
const List<(String, String, double)> backgroundUnlocks = [
  ('basico', 'Cielo de Bogotá', 0),
  ('ciclovia', 'Ciclovía', 5),
  ('corredor', 'Corredor Verde', 15),
  ('metro', 'Red Metro', 40),
  ('cable', 'TransMiCable', 80),
  ('monserrate', 'Monserrate', 150),
  ('bolivar', 'Plaza de Bolívar', 250),
];

/// Prendas por semanas de racha.
const List<(String, String, int)> outfitUnlocks = [
  ('ruana', 'Ruana reflectiva', 2),
  ('casco-verde', 'Casco del Corredor Verde', 4),
  ('tenis-ciclovia', 'Tenis de la Ciclovía', 8),
];

const List<(String, String)> badgeDefs = [
  ('primer-viaje', 'Primer viaje sostenible'),
  ('cuatro-bici', '4 días seguidos en bici'),
  ('meta-oms', '150 minutos activos en una semana'),
  ('primer-reporte', 'Primer reporte en la vía'),
  ('primera-ruta', 'Primera ruta compartida'),
  ('sin-carro', 'Llegué sin carro a El Andén'),
];

// ---------------------------------------------------------------------------
// Aviso del día (GET /today simulado)
// ---------------------------------------------------------------------------

class DailyNotice {
  const DailyNotice({required this.kind, required this.text, required this.source, this.important = false});

  /// pico | aire | cierre
  final String kind;
  final String text;
  final Source source;
  final bool important;
}

DailyNotice todayNotice(String? locality, DateTime now) {
  final loc = locality ?? 'Bogotá';
  if (now.weekday == DateTime.saturday || now.weekday == DateTime.sunday) {
    return DailyNotice(kind: 'pico', text: 'Hoy no aplica pico y placa. ¿A dónde vamos?', source: sdmSource);
  }
  if (loc == 'Kennedy' || loc == 'Bosa' || loc == 'Tunjuelito' || loc == 'Puente Aranda') {
    return DailyNotice(kind: 'aire', text: 'La calidad del aire en $loc está regular hoy (dato de ejemplo).', source: ambienteSource, important: true);
  }
  return DailyNotice(kind: 'pico', text: 'Revisa si hoy aplica pico y placa para tu placa (dato de ejemplo).', source: sdmSource);
}
