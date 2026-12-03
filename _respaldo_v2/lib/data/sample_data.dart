// DATOS DE EJEMPLO DEL PROTOTIPO.
//
// Coordenadas aproximadas, tarifas y fichas ilustrativas. Nada de este archivo
// debe usarse como información oficial. En el MVP se reemplaza por la API
// (GTFS de TransMilenio, capas del IDU, Open Charge Map, fichas verificadas).
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../models/models.dart';
import '../util/geo.dart';

final DateTime sampleCheckedOn = DateTime(2026, 11, 16);

final Source sampleSource = Source(
  label: 'Dato de ejemplo del prototipo (sin verificar)',
  checkedOn: sampleCheckedOn,
);

// ---------------------------------------------------------------------------
// Lugares
// ---------------------------------------------------------------------------

final List<Place> samplePlaces = [
  Place(id: 'anden', name: 'Museo El Andén', zone: 'Centro (ubicación de ejemplo)', point: LatLng(4.6097, -74.0705)),
  Place(id: 'bolivar', name: 'Plaza de Bolívar', zone: 'La Candelaria', point: LatLng(4.5981, -74.0760)),
  Place(id: 'unal', name: 'Universidad Nacional', zone: 'Teusaquillo', point: LatLng(4.6381, -74.0840)),
  Place(id: 'simon', name: 'Parque Simón Bolívar', zone: 'Teusaquillo', point: LatLng(4.6584, -74.0938)),
  Place(id: 'p93', name: 'Parque de la 93', zone: 'Chapinero', point: LatLng(4.6767, -74.0483)),
  Place(id: 'usaquen', name: 'Usaquén', zone: 'Usaquén', point: LatLng(4.6949, -74.0307)),
  Place(id: 'pnorte', name: 'Portal Norte', zone: 'Usaquén', point: LatLng(4.7546, -74.0461)),
  Place(id: 'psuba', name: 'Portal de Suba', zone: 'Suba', point: LatLng(4.7466, -74.0955)),
  Place(id: 'pamericas', name: 'Portal Américas', zone: 'Kennedy', point: LatLng(4.6290, -74.1717)),
  Place(id: 'eldorado', name: 'Aeropuerto El Dorado', zone: 'Fontibón', point: LatLng(4.7016, -74.1469)),
];

Place placeById(String id) => samplePlaces.firstWhere((p) => p.id == id);

// ---------------------------------------------------------------------------
// Infraestructura
// ---------------------------------------------------------------------------

final List<InfraPoint> sampleInfra = [
  // Carga eléctrica (ejemplos, no son estaciones reales verificadas)
  InfraPoint(id: 'c1', name: 'Punto de carga · ejemplo Calle 26', type: InfraType.charging, point: LatLng(4.6480, -74.1030), detail: 'Carga rápida DC · 2 conectores (ejemplo)', source: sampleSource),
  InfraPoint(id: 'c2', name: 'Punto de carga · ejemplo Usaquén', type: InfraType.charging, point: LatLng(4.7000, -74.0400), detail: 'Carga AC · 4 conectores (ejemplo)', source: sampleSource),
  InfraPoint(id: 'c3', name: 'Punto de carga · ejemplo Autopista Norte', type: InfraType.charging, point: LatLng(4.7300, -74.0500), detail: 'Carga rápida DC (ejemplo)', source: sampleSource),
  InfraPoint(id: 'c4', name: 'Punto de carga · ejemplo Kennedy', type: InfraType.charging, point: LatLng(4.6300, -74.1500), detail: 'Carga AC (ejemplo)', source: sampleSource),
  InfraPoint(id: 'c5', name: 'Punto de carga · ejemplo Chapinero', type: InfraType.charging, point: LatLng(4.6550, -74.0600), detail: 'Carga AC y DC (ejemplo)', source: sampleSource),
  // Estaciones TransMilenio (ubicación aproximada)
  InfraPoint(id: 't1', name: 'Portal Norte', type: InfraType.transitStation, point: LatLng(4.7546, -74.0461), detail: 'Portal · ubicación aproximada', source: sampleSource),
  InfraPoint(id: 't2', name: 'Portal de Suba', type: InfraType.transitStation, point: LatLng(4.7466, -74.0955), detail: 'Portal · ubicación aproximada', source: sampleSource),
  InfraPoint(id: 't3', name: 'Portal Américas', type: InfraType.transitStation, point: LatLng(4.6290, -74.1717), detail: 'Portal · ubicación aproximada', source: sampleSource),
  InfraPoint(id: 't4', name: 'Museo del Oro', type: InfraType.transitStation, point: LatLng(4.6019, -74.0721), detail: 'Estación · ubicación aproximada', source: sampleSource),
  InfraPoint(id: 't5', name: 'Calle 100', type: InfraType.transitStation, point: LatLng(4.6866, -74.0560), detail: 'Estación · ubicación aproximada', source: sampleSource),
  InfraPoint(id: 't6', name: 'Universidades', type: InfraType.transitStation, point: LatLng(4.6050, -74.0670), detail: 'Estación · ubicación aproximada', source: sampleSource),
  // Cicloparqueaderos (ejemplo)
  InfraPoint(id: 'b1', name: 'Cicloparqueadero · ejemplo Portal Américas', type: InfraType.bikeParking, point: LatLng(4.6300, -74.1700), detail: 'Gratuito con tarjeta (ejemplo)', source: sampleSource),
  InfraPoint(id: 'b2', name: 'Cicloparqueadero · ejemplo Portal Norte', type: InfraType.bikeParking, point: LatLng(4.7530, -74.0455), detail: 'Vigilado (ejemplo)', source: sampleSource),
  InfraPoint(id: 'b3', name: 'Cicloparqueadero · ejemplo Universidad Nacional', type: InfraType.bikeParking, point: LatLng(4.6370, -74.0830), detail: 'Abierto al público (ejemplo)', source: sampleSource),
];

final List<BikeLane> sampleBikeLanes = [
  BikeLane(name: 'Ciclorruta Calle 26 (trazado aproximado)', source: sampleSource, points: [LatLng(4.6100, -74.0700), LatLng(4.6280, -74.0850), LatLng(4.6450, -74.1000), LatLng(4.6600, -74.1150), LatLng(4.6826, -74.1300)]),
  BikeLane(name: 'Ciclovía Carrera 7 (trazado aproximado)', source: sampleSource, points: [LatLng(4.6000, -74.0710), LatLng(4.6250, -74.0650), LatLng(4.6500, -74.0580), LatLng(4.6750, -74.0450), LatLng(4.6950, -74.0310)]),
  BikeLane(name: 'Ciclorruta NQS (trazado aproximado)', source: sampleSource, points: [LatLng(4.6100, -74.0900), LatLng(4.6350, -74.0850), LatLng(4.6600, -74.0800), LatLng(4.6850, -74.0750), LatLng(4.7000, -74.0700)]),
];

// ---------------------------------------------------------------------------
// Vehículos (modelos ficticios: el prototipo no publica fichas reales sin verificar)
// ---------------------------------------------------------------------------

final List<Vehicle> sampleVehicles = [
  Vehicle(id: 'e1', name: 'Urbano E1 (ejemplo)', type: VehicleType.ev, priceCop: 98000000, rangeKm: 300, energyCostPerKm: 150, maintenanceYearCop: 700000, warrantyYears: 8, seats: 4, batteryKwh: 38, acChargeHours: 6, dcChargeMinutes: 40, source: sampleSource),
  Vehicle(id: 'e2', name: 'Compacto E2 (ejemplo)', type: VehicleType.ev, priceCop: 135000000, rangeKm: 420, energyCostPerKm: 160, maintenanceYearCop: 800000, warrantyYears: 8, seats: 5, batteryKwh: 60, acChargeHours: 9, dcChargeMinutes: 35, source: sampleSource),
  Vehicle(id: 'e3', name: 'SUV E3 (ejemplo)', type: VehicleType.ev, priceCop: 210000000, rangeKm: 480, energyCostPerKm: 190, maintenanceYearCop: 1000000, warrantyYears: 8, seats: 5, batteryKwh: 82, acChargeHours: 11, dcChargeMinutes: 30, source: sampleSource),
  Vehicle(id: 'h1', name: 'Híbrido H1 (ejemplo)', type: VehicleType.hybrid, priceCop: 120000000, rangeKm: 900, energyCostPerKm: 230, maintenanceYearCop: 1400000, warrantyYears: 5, seats: 5, source: sampleSource),
  Vehicle(id: 'g1', name: 'Compacto G1 (ejemplo)', type: VehicleType.gasoline, priceCop: 78000000, rangeKm: 550, energyCostPerKm: 350, maintenanceYearCop: 1800000, warrantyYears: 3, seats: 5, source: sampleSource),
  Vehicle(id: 'm1', name: 'Moto eléctrica M1 (ejemplo)', type: VehicleType.eMoto, priceCop: 12000000, rangeKm: 90, energyCostPerKm: 30, maintenanceYearCop: 300000, warrantyYears: 2, seats: 2, batteryKwh: 3, acChargeHours: 5, source: sampleSource),
  Vehicle(id: 'b1', name: 'Bicicleta eléctrica B1 (ejemplo)', type: VehicleType.eBike, priceCop: 5500000, rangeKm: 60, energyCostPerKm: 5, maintenanceYearCop: 250000, warrantyYears: 2, seats: 1, batteryKwh: 0.5, acChargeHours: 4, source: sampleSource),
];

// ---------------------------------------------------------------------------
// Actualidad
// ---------------------------------------------------------------------------

final Source _editorial = Source(label: 'Contenido de ejemplo · Equipo editorial Callejero', checkedOn: sampleCheckedOn);

final List<Article> sampleArticles = [
  Article(
    id: 'gtfs-rt',
    title: 'TransMilenio abre sus datos en tiempo real',
    summary: 'El sistema publicó sus servicios bajo el estándar GTFS Realtime, lo que permite a apps y a investigadores conocer la operación casi al instante.',
    body: [
      'TransMilenio puso a disposición de la ciudadanía sus servicios bajo el estándar internacional GTFS Realtime, a través del portal de datos abiertos.',
      'Para Callejero esto es clave: los tiempos de espera reales pueden sumarse al comparador de recorridos en una versión futura, en lugar de usar promedios.',
      'Los datos abiertos también sirven a universidades y colectivos para estudiar cómo se mueve la ciudad.',
    ],
    category: ArticleCategory.bogota,
    kind: ContentKind.news,
    source: Source(label: 'Bogotá.gov.co', url: 'https://bogota.gov.co/mi-ciudad/movilidad/2026-11/transmilenio-conecta-la-operacion-del-sistema-con-tecnologia-bogota', checkedOn: sampleCheckedOn),
    published: DateTime(2026, 11, 4),
    icon: Icons.sensors,
    featured: true,
    prudenciaQuestion: '¿Qué significa que TransMilenio tenga datos en tiempo real para mis recorridos?',
  ),
  Article(
    id: 'espacio',
    title: '¿Cuánto espacio ocupa moverse?',
    summary: 'Un carro con una persona usa mucho más espacio de calle por pasajero que un bus o una bicicleta. Lo explicamos con un ejemplo.',
    body: [
      'Imagina 60 personas cruzando una calle. En carros con una persona cada uno ocupan varias cuadras; en un bus articulado caben en un solo vehículo; en bicicleta ocupan una fracción del espacio de los carros.',
      'Ese espacio es el que deja de estar disponible para andenes, árboles, ciclorrutas o plazas.',
      'Las cifras exactas dependen de la ocupación y la velocidad; por eso en Callejero las presentamos como estimaciones, con su metodología.',
    ],
    category: ArticleCategory.unseen,
    kind: ContentKind.explainer,
    source: _editorial,
    published: DateTime(2026, 11, 10),
    icon: Icons.space_dashboard,
    prudenciaQuestion: '¿Qué alternativa contamina menos y ocupa menos espacio?',
  ),
  Article(
    id: 'aire',
    title: 'Calidad del aire: lo que respiramos en el trayecto',
    summary: 'Caminar o pedalear por vías con mucho tráfico expone más a material particulado. Elegir calles alternas reduce esa exposición.',
    body: [
      'La exposición a contaminantes depende de la ruta y la hora, no solo del medio de transporte.',
      'Las calles con menos tráfico pesado y con arbolado suelen ser mejores para caminar y pedalear.',
      'La Secretaría Distrital de Ambiente publica el estado de la calidad del aire; consúltalo antes de hacer ejercicio al aire libre.',
    ],
    category: ArticleCategory.unseen,
    kind: ContentKind.explainer,
    source: _editorial,
    published: DateTime(2026, 11, 8),
    icon: Icons.air,
    prudenciaQuestion: '¿Cómo puedo reducir la contaminación que respiro en mis recorridos en bici?',
  ),
  Article(
    id: 'buses-electricos',
    title: 'Ciudades que electrifican su transporte público',
    summary: 'Varias ciudades latinoamericanas han incorporado buses eléctricos a sus flotas. ¿Qué cambia para quien viaja?',
    body: [
      'La electrificación de flotas reduce emisiones locales y ruido en las calles.',
      'Para quien viaja, el cambio se nota en menos ruido y vibración; para la ciudad, en la calidad del aire.',
      'Bogotá es una de las ciudades de la región con más buses eléctricos en operación.',
    ],
    category: ArticleCategory.future,
    kind: ContentKind.analysis,
    source: _editorial,
    published: DateTime(2026, 11, 1),
    icon: Icons.electric_bolt,
    prudenciaQuestion: '¿Qué diferencia hay entre usar transporte público eléctrico y comprar un carro eléctrico?',
  ),
  Article(
    id: 'barrio-calle',
    title: 'Una calle que volvió a ser de la gente',
    summary: 'Historia de un barrio que convirtió una calle de paso en un espacio para caminar, jugar y comerciar.',
    body: [
      'Vecinos, comerciantes y la alcaldía local probaron cerrar una cuadra al tráfico los fines de semana.',
      'Tras varios meses, el comercio de la cuadra reportó más visitantes a pie y la comunidad pidió hacer el cambio permanente.',
      'Este es un caso ilustrativo para el prototipo; en la app real cada historia enlazará a su fuente original.',
    ],
    category: ArticleCategory.stories,
    kind: ContentKind.news,
    source: _editorial,
    published: DateTime(2026, 10, 28),
    icon: Icons.storefront,
  ),
  Article(
    id: 'opinion-carro',
    title: 'Opinión: el carro no es un plan de vida',
    summary: 'Una columna sobre por qué decidir cómo movernos es también decidir qué ciudad queremos.',
    body: [
      'Esta columna representa la opinión de su autora y no la posición de Callejero.',
      'Comprar un carro suele ser la segunda inversión más grande de un hogar. Antes de hacerla, vale la pena revisar cuántos viajes realmente lo necesitan.',
    ],
    category: ArticleCategory.future,
    kind: ContentKind.opinion,
    source: _editorial,
    published: DateTime(2026, 10, 20),
    icon: Icons.record_voice_over,
    prudenciaQuestion: '¿Realmente necesito un carro?',
  ),
  Article(
    id: 'patrocinado-carga',
    title: 'Así funciona una red de carga para vehículos eléctricos',
    summary: 'Contenido patrocinado por una marca aliada (ejemplo) sobre tipos de cargadores y tiempos de carga.',
    body: [
      'Este es un ejemplo de cómo se mostraría un contenido patrocinado: con etiqueta visible y separado de las recomendaciones.',
      'Los cargadores AC suelen usarse en casa o en lugares de larga permanencia; los DC rápidos, en trayectos largos o paradas cortas.',
    ],
    category: ArticleCategory.future,
    kind: ContentKind.sponsored,
    source: Source(label: 'Marca aliada (ejemplo)', checkedOn: sampleCheckedOn),
    published: DateTime(2026, 10, 15),
    icon: Icons.ev_station,
  ),
];

final Poll samplePoll = Poll(
  id: 'poll-1',
  question: '¿Qué te haría dejar el carro algunos días a la semana?',
  options: [
    'Ciclorrutas más seguras',
    'Transporte público más frecuente',
    'Andenes en mejor estado',
    'Saber cuánto me ahorraría',
  ],
  sampleVotes: [42, 31, 12, 15],
);

// ---------------------------------------------------------------------------
// Comunidad
// ---------------------------------------------------------------------------

List<LatLng> _path(String from, String to, double bend) =>
    trimPath(approximatePath(placeById(from).point, placeById(to).point, bend: bend), 400);

final List<CommunityRoute> sampleRoutes = [
  CommunityRoute(id: 'r1', title: 'De la Nacional al centro por la Carrera 7', mode: TravelMode.bike, originId: 'unal', destId: 'anden', points: _path('unal', 'anden', -0.10), comment: 'Ruta tranquila los domingos con ciclovía. Entre semana prefiero salir antes de las 7 a. m.', author: 'Laura · Ciclismo urbano', createdAt: DateTime(2026, 11, 12), minutes: 22, likes: 48, rating: 4.6, ratingCount: 19),
  CommunityRoute(id: 'r2', title: 'Caminata patrimonial por La Candelaria', mode: TravelMode.walk, originId: 'bolivar', destId: 'anden', points: approximatePath(placeById('bolivar').point, placeById('anden').point, bend: 0.2), comment: 'Ideal para visitantes del museo. Calles empedradas, ve con calzado cómodo.', author: 'Colectivo Caminantes', createdAt: DateTime(2026, 11, 9), minutes: 18, likes: 35, rating: 4.8, ratingCount: 22),
  CommunityRoute(id: 'r3', title: 'Bici + TransMilenio desde Suba', mode: TravelMode.bikeTransit, originId: 'psuba', destId: 'unal', points: _path('psuba', 'unal', 0.06), comment: 'Dejo la bici en el cicloparqueadero del portal y sigo en troncal. Me ahorra media hora frente al bus zonal.', author: 'Andrés', createdAt: DateTime(2026, 11, 5), minutes: 50, likes: 27, rating: 4.3, ratingCount: 11),
  CommunityRoute(id: 'r4', title: 'Por la Calle 26 hasta el Simón Bolívar', mode: TravelMode.bike, originId: 'anden', destId: 'simon', points: _path('anden', 'simon', 0.05), comment: 'Ciclorruta amplia, poca pendiente. Ojo en los cruces con la NQS.', author: 'Mafe · Bici al trabajo', createdAt: DateTime(2026, 10, 30), minutes: 25, likes: 52, rating: 4.5, ratingCount: 30),
  CommunityRoute(id: 'r5', title: 'Usaquén a la 93 caminando', mode: TravelMode.walk, originId: 'usaquen', destId: 'p93', points: _path('usaquen', 'p93', 0.12), comment: 'Unos 40 minutos por calles arboladas. Mejor que buscar parqueadero.', author: 'Jorge', createdAt: DateTime(2026, 10, 22), minutes: 40, likes: 19, rating: 4.1, ratingCount: 8),
];

final List<CommunityGroup> sampleGroups = [
  CommunityGroup(id: 'g1', name: 'Ciclismo urbano Bogotá', description: 'Rutas seguras, rodadas y mantenimiento básico.', members: 1240, icon: Icons.directions_bike),
  CommunityGroup(id: 'g2', name: 'Caminantes de la ciudad', description: 'Recorridos a pie por barrios y patrimonio.', members: 860, icon: Icons.directions_walk),
  CommunityGroup(id: 'g3', name: 'Movilidad sostenible', description: 'Debate y datos sobre el futuro de la movilidad.', members: 530, icon: Icons.eco),
  CommunityGroup(id: 'g4', name: 'Visitantes de El Andén', description: 'Para seguir la conversación después de la visita.', members: 210, icon: Icons.museum),
];
