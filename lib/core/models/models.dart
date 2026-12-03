import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../theme/tokens.dart';

// ---------------------------------------------------------------------------
// Modos de transporte
// ---------------------------------------------------------------------------

/// Modos de la guía (8.1 TripOption.mode) más moto para el perfil.
enum TravelMode { walk, bicycle, transit, combined, shared, car, moto }

extension TravelModeX on TravelMode {
  String get label => switch (this) {
        TravelMode.walk => 'Caminar',
        TravelMode.bicycle => 'Bicicleta',
        TravelMode.transit => 'Transporte público',
        TravelMode.combined => 'Bici + transporte público',
        TravelMode.shared => 'Compartido',
        TravelMode.car => 'Carro particular',
        TravelMode.moto => 'Moto',
      };

  String get short => switch (this) {
        TravelMode.walk => 'A pie',
        TravelMode.bicycle => 'Bici',
        TravelMode.transit => 'TransMilenio',
        TravelMode.combined => 'Bici + TM',
        TravelMode.shared => 'Compartido',
        TravelMode.car => 'Carro',
        TravelMode.moto => 'Moto',
      };

  IconData get icon => switch (this) {
        TravelMode.walk => Icons.directions_walk_rounded,
        TravelMode.bicycle => Icons.pedal_bike_rounded,
        TravelMode.transit => Icons.directions_bus_rounded,
        TravelMode.combined => Icons.transfer_within_a_station_rounded,
        TravelMode.shared => Icons.people_alt_rounded,
        TravelMode.car => Icons.directions_car_rounded,
        TravelMode.moto => Icons.two_wheeler_rounded,
      };

  /// Nivel fijo del orden de resultados (sección 7.1).
  int get tier => switch (this) {
        TravelMode.walk => 1,
        TravelMode.bicycle => 2,
        TravelMode.transit => 3,
        TravelMode.combined => 4,
        TravelMode.shared => 5,
        TravelMode.car => 6,
        TravelMode.moto => 6,
      };

  bool get sustainable => this != TravelMode.car && this != TravelMode.moto;

  bool get active => this == TravelMode.walk || this == TravelMode.bicycle || this == TravelMode.combined;

  /// Color por modo; siempre acompañado de ícono y nombre.
  Color color(CT c) => switch (this) {
        TravelMode.walk => c.caminar,
        TravelMode.bicycle => c.bicicleta,
        TravelMode.transit => c.transporte,
        TravelMode.combined => c.bicicleta,
        TravelMode.shared => c.compartido,
        TravelMode.car => c.carro,
        TravelMode.moto => c.carro,
      };
}

// ---------------------------------------------------------------------------
// Lugares y fuentes
// ---------------------------------------------------------------------------

class Place {
  Place({required this.id, required this.name, required this.zone, required this.point});

  final String id;
  final String name;

  /// Barrio o localidad: nunca una dirección exacta.
  final String zone;
  final LatLng point;

  @override
  bool operator ==(Object other) => other is Place && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Source {
  const Source({required this.label, this.url, required this.updatedAt});

  final String label;
  final String? url;
  final DateTime updatedAt;
}

// ---------------------------------------------------------------------------
// Rutas (TripPlan / TripOption)
// ---------------------------------------------------------------------------

class TripFilters {
  const TripFilters({this.withKids = false, this.reducedMobility = false, this.avoidHills = false});

  final bool withKids;
  final bool reducedMobility;
  final bool avoidHills;

  TripFilters copyWith({bool? withKids, bool? reducedMobility, bool? avoidHills}) => TripFilters(
        withKids: withKids ?? this.withKids,
        reducedMobility: reducedMobility ?? this.reducedMobility,
        avoidHills: avoidHills ?? this.avoidHills,
      );
}

enum TimeMode { now, departAt, arriveBy }

class Leg {
  const Leg({required this.mode, required this.minutes, required this.instruction, this.detail});

  final TravelMode mode;
  final int minutes;
  final String instruction;
  final String? detail;
}

class Benefits {
  const Benefits({
    required this.moneySavedCOP,
    required this.co2AvoidedG,
    required this.activeMin,
    required this.timeRecoveredMin,
  });

  final int moneySavedCOP;
  final int co2AvoidedG;
  final int activeMin;
  final int timeRecoveredMin;

  static const zero = Benefits(moneySavedCOP: 0, co2AvoidedG: 0, activeMin: 0, timeRecoveredMin: 0);

  Map<String, dynamic> toJson() => {'m': moneySavedCOP, 'c': co2AvoidedG, 'a': activeMin, 't': timeRecoveredMin};

  factory Benefits.fromJson(Map<String, dynamic> j) => Benefits(
        moneySavedCOP: (j['m'] as num).toInt(),
        co2AvoidedG: (j['c'] as num).toInt(),
        activeMin: (j['a'] as num).toInt(),
        timeRecoveredMin: (j['t'] as num).toInt(),
      );
}

class TripOption {
  TripOption({
    required this.optionId,
    required this.mode,
    required this.km,
    required this.durationMin,
    required this.costCOP,
    required this.co2g,
    required this.energyMJ,
    required this.transfers,
    required this.legs,
    required this.benefits,
    required this.path,
    this.practical = true,
    this.warnings = const [],
  });

  final String optionId;
  final TravelMode mode;
  final double km;
  final int durationMin;
  final int costCOP;

  /// Gramos de CO₂ por persona.
  final int co2g;
  final double energyMJ;
  final int transfers;
  final List<Leg> legs;
  final Benefits benefits;
  final List<LatLng> path;
  final bool practical;
  final List<String> warnings;

  bool mostSustainable = false;
  bool fastest = false;
}

class TripPlan {
  TripPlan({
    required this.planId,
    required this.origin,
    required this.destination,
    required this.filters,
    required this.timeMode,
    required this.time,
    required this.options,
    required this.excluded,
  });

  final String planId;
  final Place origin;
  final Place destination;
  final TripFilters filters;
  final TimeMode timeMode;
  final TimeOfDay? time;
  final List<TripOption> options;

  /// Opciones descartadas por un filtro, con la explicación (7.1 punto 4).
  final List<String> excluded;

  TripOption? option(String id) {
    for (final o in options) {
      if (o.optionId == id) return o;
    }
    return null;
  }
}

/// Viaje registrado por la persona.
class Trip {
  Trip({
    required this.tripId,
    required this.mode,
    required this.km,
    required this.startedAt,
    required this.originName,
    required this.destName,
    required this.destId,
    required this.benefits,
    required this.co2g,
    required this.costCOP,
    this.endedAt,
    this.countsForStreak = false,
    this.durationMin = 0,
  });

  final String tripId;
  final TravelMode mode;
  final double km;
  final DateTime startedAt;
  DateTime? endedAt;
  final String originName;
  final String destName;
  final String destId;
  final Benefits benefits;
  final int co2g;
  final int costCOP;
  bool countsForStreak;
  final int durationMin;

  Map<String, dynamic> toJson() => {
        'id': tripId,
        'mode': mode.name,
        'km': km,
        'start': startedAt.toIso8601String(),
        'end': endedAt?.toIso8601String(),
        'o': originName,
        'd': destName,
        'did': destId,
        'b': benefits.toJson(),
        'co2': co2g,
        'cost': costCOP,
        'streak': countsForStreak,
        'dur': durationMin,
      };

  factory Trip.fromJson(Map<String, dynamic> j) => Trip(
        tripId: j['id'] as String,
        mode: TravelMode.values.byName(j['mode'] as String),
        km: (j['km'] as num).toDouble(),
        startedAt: DateTime.parse(j['start'] as String),
        endedAt: j['end'] == null ? null : DateTime.parse(j['end'] as String),
        originName: j['o'] as String,
        destName: j['d'] as String,
        destId: j['did'] as String,
        benefits: Benefits.fromJson((j['b'] as Map).cast<String, dynamic>()),
        co2g: (j['co2'] as num).toInt(),
        costCOP: (j['cost'] as num).toInt(),
        countsForStreak: j['streak'] as bool? ?? false,
        durationMin: (j['dur'] as num?)?.toInt() ?? 0,
      );
}

// ---------------------------------------------------------------------------
// Actualidad
// ---------------------------------------------------------------------------

enum ArticleCategory { featured, bogota, future, unseen, stories, anden }

extension ArticleCategoryX on ArticleCategory {
  String get label => switch (this) {
        ArticleCategory.featured => 'Destacada',
        ArticleCategory.bogota => 'Actualidad de Bogotá',
        ArticleCategory.future => 'El futuro se mueve',
        ArticleCategory.unseen => 'Lo que no vemos',
        ArticleCategory.stories => 'Historias de transformación',
        ArticleCategory.anden => 'El Andén',
      };
}

enum ArticleType { news, analysis, institutional, sponsored }

extension ArticleTypeX on ArticleType {
  String get label => switch (this) {
        ArticleType.news => 'Noticia',
        ArticleType.analysis => 'Análisis',
        ArticleType.institutional => 'Institucional',
        ArticleType.sponsored => 'Patrocinado',
      };
}

class Article {
  const Article({
    required this.id,
    required this.category,
    required this.type,
    required this.title,
    required this.summary,
    required this.body,
    required this.source,
    required this.icon,
    this.featured = false,
    this.prudenciaQuestion,
    this.action,
  });

  final String id;
  final ArticleCategory category;
  final ArticleType type;
  final String title;
  final String summary;
  final List<String> body;
  final Source source;
  final IconData icon;
  final bool featured;
  final String? prudenciaQuestion;

  /// Acción especial (por ejemplo «Cómo llegar» al museo).
  final String? action;
}

// ---------------------------------------------------------------------------
// Comunidad
// ---------------------------------------------------------------------------

enum Visibility3 { all, contacts, me }

extension Visibility3X on Visibility3 {
  String get label => switch (this) {
        Visibility3.all => 'Todos',
        Visibility3.contacts => 'Mis contactos',
        Visibility3.me => 'Solo yo',
      };
}

enum TimeBand { morning, afternoon, night }

extension TimeBandX on TimeBand {
  String get label => switch (this) {
        TimeBand.morning => 'en la mañana',
        TimeBand.afternoon => 'en la tarde',
        TimeBand.night => 'en la noche',
      };

  static TimeBand of(DateTime t) => t.hour < 12 ? TimeBand.morning : (t.hour < 18 ? TimeBand.afternoon : TimeBand.night);
}

class CommunityRoute {
  CommunityRoute({
    required this.id,
    required this.author,
    required this.avatarSeed,
    required this.mode,
    required this.km,
    required this.maskedPath,
    required this.safety,
    required this.lighting,
    required this.comment,
    required this.timeBand,
    required this.createdAt,
    required this.originId,
    required this.destId,
    this.visibility = Visibility3.all,
    this.goodRoute = 0,
    this.thanks = 0,
    this.ratings = const [],
    this.mine = false,
    this.photos = 0,
  });

  final String id;
  final String author;
  final int avatarSeed;
  final TravelMode mode;
  final double km;

  /// Trazado ya enmascarado (vacío si el recorrido es corto: solo resumen).
  final List<LatLng> maskedPath;
  final int safety;
  final int lighting;
  final String comment;
  final TimeBand timeBand;
  final DateTime createdAt;
  final String originId;
  final String destId;
  final Visibility3 visibility;
  final int goodRoute;
  final int thanks;

  /// Calificaciones de otras personas: [seguridad, iluminación, estado de la vía].
  final List<List<int>> ratings;
  final bool mine;
  final int photos;

  double get avgSafety => ratings.isEmpty ? safety.toDouble() : (ratings.fold<int>(safety, (s, r) => s + r[0]) / (ratings.length + 1));
  double get avgLighting => ratings.isEmpty ? lighting.toDouble() : (ratings.fold<int>(lighting, (s, r) => s + r[1]) / (ratings.length + 1));
  double get score => (avgSafety + avgLighting) / 2;

  Map<String, dynamic> toJson() => {
        'id': id,
        'author': author,
        'seed': avatarSeed,
        'mode': mode.name,
        'km': km,
        'path': [
          for (final p in maskedPath) [p.latitude, p.longitude]
        ],
        'safety': safety,
        'lighting': lighting,
        'comment': comment,
        'band': timeBand.name,
        'created': createdAt.toIso8601String(),
        'o': originId,
        'd': destId,
        'vis': visibility.name,
        'photos': photos,
      };

  factory CommunityRoute.fromJson(Map<String, dynamic> j) => CommunityRoute(
        id: j['id'] as String,
        author: j['author'] as String,
        avatarSeed: (j['seed'] as num).toInt(),
        mode: TravelMode.values.byName(j['mode'] as String),
        km: (j['km'] as num).toDouble(),
        maskedPath: [
          for (final p in (j['path'] as List)) LatLng(((p as List)[0] as num).toDouble(), (p[1] as num).toDouble())
        ],
        safety: (j['safety'] as num).toInt(),
        lighting: (j['lighting'] as num).toInt(),
        comment: j['comment'] as String,
        timeBand: TimeBand.values.byName(j['band'] as String),
        createdAt: DateTime.parse(j['created'] as String),
        originId: j['o'] as String,
        destId: j['d'] as String,
        visibility: Visibility3.values.byName(j['vis'] as String),
        photos: (j['photos'] as num?)?.toInt() ?? 0,
        mine: true,
      );
}

class CommunityGroup {
  const CommunityGroup({required this.id, required this.name, required this.theme, required this.members, required this.icon});

  final String id;
  final String name;
  final String theme;
  final int members;
  final IconData icon;
}

/// Persona con un trayecto parecido (coincidencia de viaje simulada).
class TravelMatch {
  const TravelMatch({required this.id, required this.alias, required this.seed, required this.description, required this.groupId});

  final String id;
  final String alias;
  final int seed;
  final String description;
  final String groupId;
}

// ---------------------------------------------------------------------------
// Vehículos
// ---------------------------------------------------------------------------

enum VehicleKind { car, moto, bike, scooter }

extension VehicleKindX on VehicleKind {
  String get label => switch (this) {
        VehicleKind.car => 'Carro',
        VehicleKind.moto => 'Moto',
        VehicleKind.bike => 'Bici eléctrica',
        VehicleKind.scooter => 'Patineta eléctrica',
      };

  IconData get icon => switch (this) {
        VehicleKind.car => Icons.directions_car_rounded,
        VehicleKind.moto => Icons.two_wheeler_rounded,
        VehicleKind.bike => Icons.electric_bike_rounded,
        VehicleKind.scooter => Icons.electric_scooter_rounded,
      };

  bool get micro => this == VehicleKind.bike || this == VehicleKind.scooter;
}

enum Powertrain { bev, phev, hev, ice }

extension PowertrainX on Powertrain {
  String get label => switch (this) {
        Powertrain.bev => 'Eléctrico',
        Powertrain.phev => 'Híbrido enchufable',
        Powertrain.hev => 'Híbrido',
        Powertrain.ice => 'Combustión',
      };

  bool get electric => this == Powertrain.bev || this == Powertrain.phev;
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.model,
    required this.kind,
    required this.powertrain,
    required this.priceCOP,
    required this.rangeDeclaredKm,
    required this.rangeBogotaKm,
    required this.warrantyYears,
    required this.warrantyKm,
    required this.maintenanceCOPYear,
    required this.kwhPerKm,
    required this.litersPerKm,
    required this.chargingOptions,
    required this.source,
    this.batteryKWh,
    this.chargeACh,
    this.chargeDCmin,
    this.batteryWarrantyYears,
  });

  final String id;
  final String model;
  final VehicleKind kind;
  final Powertrain powertrain;
  final int priceCOP;
  final int rangeDeclaredKm;
  final int rangeBogotaKm;
  final int warrantyYears;
  final int warrantyKm;
  final int maintenanceCOPYear;

  /// Consumo eléctrico (0 si no aplica).
  final double kwhPerKm;

  /// Consumo de gasolina (0 si no aplica).
  final double litersPerKm;
  final List<String> chargingOptions;
  final Source source;
  final double? batteryKWh;
  final double? chargeACh;
  final int? chargeDCmin;
  final int? batteryWarrantyYears;
}

// ---------------------------------------------------------------------------
// Reportes
// ---------------------------------------------------------------------------

enum ReportType { pothole, bikeLaneBlocked, trafficLight, darkZone, harassment, crash }

extension ReportTypeX on ReportType {
  String get label => switch (this) {
        ReportType.pothole => 'Hueco',
        ReportType.bikeLaneBlocked => 'Ciclorruta invadida',
        ReportType.trafficLight => 'Semáforo dañado',
        ReportType.darkZone => 'Zona oscura',
        ReportType.harassment => 'Acoso',
        ReportType.crash => 'Siniestro',
      };

  IconData get icon => switch (this) {
        ReportType.pothole => Icons.warning_rounded,
        ReportType.bikeLaneBlocked => Icons.do_not_disturb_on_rounded,
        ReportType.trafficLight => Icons.traffic_rounded,
        ReportType.darkZone => Icons.lightbulb_outline_rounded,
        ReportType.harassment => Icons.front_hand_rounded,
        ReportType.crash => Icons.car_crash_rounded,
      };
}

class Report {
  Report({required this.id, required this.type, required this.zone, required this.comment, required this.createdAt, this.photo = false, this.status = 'En cola'});

  final String id;
  final ReportType type;
  final String zone;
  final String comment;
  final DateTime createdAt;
  final bool photo;
  String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'zone': zone,
        'comment': comment,
        'created': createdAt.toIso8601String(),
        'photo': photo,
        'status': status,
      };

  factory Report.fromJson(Map<String, dynamic> j) => Report(
        id: j['id'] as String,
        type: ReportType.values.byName(j['type'] as String),
        zone: j['zone'] as String,
        comment: j['comment'] as String,
        createdAt: DateTime.parse(j['created'] as String),
        photo: j['photo'] as bool? ?? false,
        status: j['status'] as String? ?? 'En cola',
      );
}

// ---------------------------------------------------------------------------
// El Andén
// ---------------------------------------------------------------------------

enum AndenZone { presente, umbral, participacion, futuro, dialogo }

extension AndenZoneX on AndenZone {
  String get label => switch (this) {
        AndenZone.presente => 'Presente',
        AndenZone.umbral => 'Umbral',
        AndenZone.participacion => 'Participación',
        AndenZone.futuro => 'Futuro',
        AndenZone.dialogo => 'Diálogo',
      };

  IconData get icon => switch (this) {
        AndenZone.presente => Icons.sensors_rounded,
        AndenZone.umbral => Icons.door_sliding_rounded,
        AndenZone.participacion => Icons.how_to_vote_rounded,
        AndenZone.futuro => Icons.auto_awesome_rounded,
        AndenZone.dialogo => Icons.forum_rounded,
      };
}

class AndenExperience {
  const AndenExperience({
    required this.qrId,
    required this.zone,
    required this.name,
    required this.text,
    this.fact,
    this.question,
    this.options = const [],
    this.sampleVotes = const [],
    this.audioSeconds = 0,
    this.kind = 'ficha',
    this.external = false,
  });

  final String qrId;
  final AndenZone zone;
  final String name;
  final String text;
  final String? fact;
  final String? question;
  final List<String> options;
  final List<int> sampleVotes;
  final int audioSeconds;

  /// ficha | testimonio | participacion | propuesta | archivo | agenda | aire
  final String kind;
  final bool external;
}

// ---------------------------------------------------------------------------
// Coleccionables
// ---------------------------------------------------------------------------

enum CollectibleType { background, outfit, stamp, badge }

class Collectible {
  const Collectible({required this.id, required this.type, required this.name, required this.rule, required this.icon});

  final String id;
  final CollectibleType type;
  final String name;
  final String rule;
  final IconData icon;
}
