import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

// ---------------------------------------------------------------------------
// Modos de desplazamiento
// ---------------------------------------------------------------------------

enum TravelMode { walk, bike, transit, bikeTransit, shared, car, ev }

extension TravelModeInfo on TravelMode {
  String get label => switch (this) {
        TravelMode.walk => 'Caminar',
        TravelMode.bike => 'Bicicleta',
        TravelMode.transit => 'TransMilenio / SITP',
        TravelMode.bikeTransit => 'Bici + TransMilenio',
        TravelMode.shared => 'Taxi o plataforma',
        TravelMode.car => 'Carro particular',
        TravelMode.ev => 'Carro eléctrico',
      };

  IconData get icon => switch (this) {
        TravelMode.walk => Icons.directions_walk,
        TravelMode.bike => Icons.directions_bike,
        TravelMode.transit => Icons.directions_bus,
        TravelMode.bikeTransit => Icons.pedal_bike,
        TravelMode.shared => Icons.local_taxi,
        TravelMode.car => Icons.directions_car,
        TravelMode.ev => Icons.electric_car,
      };

  /// Colores distinguibles; la app nunca depende solo del color (siempre hay
  /// ícono y texto).
  /// Colores pensados para el tema oscuro; la app nunca depende solo del
  /// color (siempre hay ícono y texto).
  Color get color => switch (this) {
        TravelMode.walk => const Color(0xFF6FD3FF),
        TravelMode.bike => const Color(0xFFB8F26A),
        TravelMode.transit => const Color(0xFFFF8A7A),
        TravelMode.bikeTransit => const Color(0xFFC7A6FF),
        TravelMode.shared => const Color(0xFFFFB86B),
        TravelMode.car => const Color(0xFF9AA4B2),
        TravelMode.ev => const Color(0xFF7AB8FF),
      };

  bool get isActive =>
      this == TravelMode.walk ||
      this == TravelMode.bike ||
      this == TravelMode.bikeTransit;
}

// ---------------------------------------------------------------------------
// Lugares y fuentes
// ---------------------------------------------------------------------------

class Place {
  Place({
    required this.id,
    required this.name,
    required this.zone,
    required this.point,
  });

  final String id;
  final String name;
  final String zone;
  final LatLng point;

  @override
  bool operator ==(Object other) => other is Place && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Source {
  const Source({required this.label, this.url, required this.checkedOn});

  final String label;
  final String? url;
  final DateTime checkedOn;
}

// ---------------------------------------------------------------------------
// Comparar: recorridos
// ---------------------------------------------------------------------------

class Weights {
  Weights({
    this.time = 1.0,
    this.cost = 1.0,
    this.impact = 1.2,
    this.comfort = 0.6,
  });

  double time;
  double cost;
  double impact;
  double comfort;

  double get total => time + cost + impact + comfort;

  Map<String, dynamic> toJson() =>
      {'time': time, 'cost': cost, 'impact': impact, 'comfort': comfort};

  factory Weights.fromJson(Map<String, dynamic> json) => Weights(
        time: (json['time'] as num?)?.toDouble() ?? 1.0,
        cost: (json['cost'] as num?)?.toDouble() ?? 1.0,
        impact: (json['impact'] as num?)?.toDouble() ?? 1.2,
        comfort: (json['comfort'] as num?)?.toDouble() ?? 0.6,
      );
}

class TripOption {
  TripOption({
    required this.mode,
    required this.distanceKm,
    required this.minutes,
    required this.costCop,
    required this.co2Grams,
    required this.transfers,
    required this.comfort,
    required this.viable,
    required this.notes,
    required this.path,
  });

  final TravelMode mode;
  final double distanceKm;
  final double minutes;
  final double costCop;
  final double co2Grams;
  final int transfers;

  /// 1 (poco cómodo) a 5 (muy cómodo).
  final double comfort;
  final bool viable;
  final List<String> notes;
  final List<LatLng> path;

  /// 0–100, calculado por el planificador con los pesos del usuario.
  double score = 0;

  /// Frases cortas que explican el puntaje.
  List<String> reasons = [];
}

class SavedTrip {
  SavedTrip({required this.originId, required this.destId});

  final String originId;
  final String destId;

  Map<String, dynamic> toJson() => {'o': originId, 'd': destId};

  factory SavedTrip.fromJson(Map<String, dynamic> json) =>
      SavedTrip(originId: json['o'] as String, destId: json['d'] as String);
}

// ---------------------------------------------------------------------------
// Comparar: vehículos e infraestructura
// ---------------------------------------------------------------------------

enum VehicleType { ev, hybrid, gasoline, eMoto, eBike }

extension VehicleTypeInfo on VehicleType {
  String get label => switch (this) {
        VehicleType.ev => 'Eléctrico',
        VehicleType.hybrid => 'Híbrido',
        VehicleType.gasoline => 'Gasolina',
        VehicleType.eMoto => 'Moto eléctrica',
        VehicleType.eBike => 'Bicicleta eléctrica',
      };

  IconData get icon => switch (this) {
        VehicleType.ev => Icons.electric_car,
        VehicleType.hybrid => Icons.directions_car_filled,
        VehicleType.gasoline => Icons.directions_car,
        VehicleType.eMoto => Icons.electric_moped,
        VehicleType.eBike => Icons.electric_bike,
      };

  bool get isElectric =>
      this == VehicleType.ev ||
      this == VehicleType.eMoto ||
      this == VehicleType.eBike;
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.type,
    required this.priceCop,
    required this.rangeKm,
    required this.energyCostPerKm,
    required this.maintenanceYearCop,
    required this.warrantyYears,
    required this.seats,
    required this.source,
    this.batteryKwh,
    this.acChargeHours,
    this.dcChargeMinutes,
  });

  final String id;
  final String name;
  final VehicleType type;
  final double priceCop;

  /// Autonomía declarada (eléctricos) o por tanque (combustión).
  final double rangeKm;
  final double energyCostPerKm;
  final double maintenanceYearCop;
  final int warrantyYears;
  final int seats;
  final double? batteryKwh;
  final double? acChargeHours;
  final double? dcChargeMinutes;
  final Source source;

  /// Estimación simple para Bogotá: altura, pendientes y tráfico reducen la
  /// autonomía declarada. Factor de ejemplo, a validar con datos reales.
  double get estimatedBogotaRangeKm => rangeKm * 0.85;
}

enum InfraType { charging, transitStation, bikeParking, bikeLane }

extension InfraTypeInfo on InfraType {
  String get label => switch (this) {
        InfraType.charging => 'Carga eléctrica',
        InfraType.transitStation => 'Estaciones TM',
        InfraType.bikeParking => 'Cicloparqueaderos',
        InfraType.bikeLane => 'Ciclorrutas',
      };

  IconData get icon => switch (this) {
        InfraType.charging => Icons.ev_station,
        InfraType.transitStation => Icons.directions_bus_filled,
        InfraType.bikeParking => Icons.local_parking,
        InfraType.bikeLane => Icons.route,
      };

  Color get color => switch (this) {
        InfraType.charging => const Color(0xFF7AB8FF),
        InfraType.transitStation => const Color(0xFFFF8A7A),
        InfraType.bikeParking => const Color(0xFF6FD3FF),
        InfraType.bikeLane => const Color(0xFFB8F26A),
      };
}

class InfraPoint {
  InfraPoint({
    required this.id,
    required this.name,
    required this.type,
    required this.point,
    required this.detail,
    required this.source,
  });

  final String id;
  final String name;
  final InfraType type;
  final LatLng point;
  final String detail;
  final Source source;
}

class BikeLane {
  BikeLane({required this.name, required this.points, required this.source});

  final String name;
  final List<LatLng> points;
  final Source source;
}

// ---------------------------------------------------------------------------
// Actualidad
// ---------------------------------------------------------------------------

enum ArticleCategory { bogota, future, unseen, stories }

extension ArticleCategoryInfo on ArticleCategory {
  String get label => switch (this) {
        ArticleCategory.bogota => 'Actualidad de Bogotá',
        ArticleCategory.future => 'El futuro se mueve',
        ArticleCategory.unseen => 'Lo que no vemos',
        ArticleCategory.stories => 'Historias de transformación',
      };
}

/// Distingue noticia, análisis, opinión y contenido patrocinado.
enum ContentKind { news, analysis, opinion, sponsored, explainer }

extension ContentKindInfo on ContentKind {
  String get label => switch (this) {
        ContentKind.news => 'Noticia',
        ContentKind.analysis => 'Análisis',
        ContentKind.opinion => 'Opinión',
        ContentKind.sponsored => 'Patrocinado',
        ContentKind.explainer => 'Explicación',
      };
}

class Article {
  const Article({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.category,
    required this.kind,
    required this.source,
    required this.published,
    required this.icon,
    this.featured = false,
    this.prudenciaQuestion,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> body;
  final ArticleCategory category;
  final ContentKind kind;
  final Source source;
  final DateTime published;
  final IconData icon;
  final bool featured;

  /// Pregunta sugerida para continuar el tema con Prudencia.
  final String? prudenciaQuestion;
}

class Poll {
  const Poll({
    required this.id,
    required this.question,
    required this.options,
    required this.sampleVotes,
  });

  final String id;
  final String question;
  final List<String> options;
  final List<int> sampleVotes;
}

// ---------------------------------------------------------------------------
// Comunidad
// ---------------------------------------------------------------------------

enum RouteVisibility { public, communities, private }

extension RouteVisibilityInfo on RouteVisibility {
  String get label => switch (this) {
        RouteVisibility.public => 'Pública',
        RouteVisibility.communities => 'Solo mis comunidades',
        RouteVisibility.private => 'Solo yo',
      };
}

enum ModerationStatus { approved, pending }

class CommunityRoute {
  CommunityRoute({
    required this.id,
    required this.title,
    required this.mode,
    required this.originId,
    required this.destId,
    required this.points,
    required this.comment,
    required this.author,
    required this.createdAt,
    this.minutes,
    this.likes = 0,
    this.rating = 0,
    this.ratingCount = 0,
    this.visibility = RouteVisibility.public,
    this.status = ModerationStatus.approved,
    this.isMine = false,
  });

  final String id;
  final String title;
  final TravelMode mode;
  final String originId;
  final String destId;

  /// Trazado ya recortado con zonas de privacidad cuando aplica.
  final List<LatLng> points;
  final String comment;
  final String author;
  final DateTime createdAt;
  final int? minutes;
  final int likes;
  final double rating;
  final int ratingCount;
  final RouteVisibility visibility;
  final ModerationStatus status;
  final bool isMine;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'mode': mode.name,
        'o': originId,
        'd': destId,
        'pts': [
          for (final p in points) [p.latitude, p.longitude]
        ],
        'comment': comment,
        'author': author,
        'createdAt': createdAt.toIso8601String(),
        'minutes': minutes,
        'visibility': visibility.name,
        'status': status.name,
      };

  factory CommunityRoute.fromJson(Map<String, dynamic> json) => CommunityRoute(
        id: json['id'] as String,
        title: json['title'] as String,
        mode: TravelMode.values.byName(json['mode'] as String),
        originId: json['o'] as String,
        destId: json['d'] as String,
        points: [
          for (final p in (json['pts'] as List))
            LatLng(
              ((p as List)[0] as num).toDouble(),
              (p[1] as num).toDouble(),
            )
        ],
        comment: json['comment'] as String,
        author: json['author'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        minutes: json['minutes'] as int?,
        visibility: RouteVisibility.values.byName(json['visibility'] as String),
        status: ModerationStatus.values.byName(json['status'] as String),
        isMine: true,
      );
}

class CommunityGroup {
  const CommunityGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.members,
    required this.icon,
  });

  final String id;
  final String name;
  final String description;
  final int members;
  final IconData icon;
}

// ---------------------------------------------------------------------------
// Prudencia
// ---------------------------------------------------------------------------

enum PrudenciaActionKind {
  openPlanner,
  openCalculator,
  openVehicles,
  openMap,
  openArticle,
  openCommunity,
  openLink,
}

class PrudenciaAction {
  const PrudenciaAction({
    required this.label,
    required this.kind,
    required this.icon,
    this.origin,
    this.dest,
    this.articleId,
    this.infraType,
    this.url,
  });

  final String label;
  final PrudenciaActionKind kind;
  final IconData icon;
  final Place? origin;
  final Place? dest;
  final String? articleId;
  final InfraType? infraType;
  final String? url;
}

class ReplyCard {
  const ReplyCard({required this.title, required this.lines, this.icon});

  final String title;
  final List<String> lines;
  final IconData? icon;
}

/// Tipo de afirmación, para distinguir hechos, estimaciones y recomendaciones.
enum ClaimType { fact, estimate, recommendation, unknown }

extension ClaimTypeInfo on ClaimType {
  String get label => switch (this) {
        ClaimType.fact => 'Dato con fuente',
        ClaimType.estimate => 'Estimación',
        ClaimType.recommendation => 'Recomendación',
        ClaimType.unknown => 'Sin información suficiente',
      };
}

class PrudenciaReply {
  const PrudenciaReply({
    required this.text,
    this.claimType = ClaimType.recommendation,
    this.cards = const [],
    this.sources = const [],
    this.actions = const [],
  });

  final String text;
  final ClaimType claimType;
  final List<ReplyCard> cards;
  final List<Source> sources;
  final List<PrudenciaAction> actions;
}

class ChatMessage {
  ChatMessage.user(this.text)
      : fromUser = true,
        reply = null;

  ChatMessage.prudencia(PrudenciaReply this.reply)
      : fromUser = false,
        text = reply.text;

  final bool fromUser;
  final String text;
  final PrudenciaReply? reply;

  /// null = sin calificar, true = útil, false = no útil.
  bool? helpful;
}
