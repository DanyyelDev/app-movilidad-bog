import 'dart:math' as math;

import '../models/models.dart';
import '../util/format.dart';
import '../util/geo.dart';

/// Parámetros de ejemplo del planificador. En el MVP vienen de la API
/// (OpenTripPlanner + GTFS y tarifas vigentes).
class PlannerParams {
  const PlannerParams({
    this.transitFare = 3200,
    this.walkMaxKm = 5,
    this.bikeMaxKm = 15,
  });

  /// Tarifa de ejemplo: verificar la tarifa vigente de TransMilenio.
  final double transitFare;
  final double walkMaxKm;
  final double bikeMaxKm;
}

/// Planificador demostrativo. Estima tiempos, costos y emisiones a partir de
/// la distancia en línea recta y factores por modo. NO calcula rutas reales.
class TripPlanner {
  const TripPlanner([this.params = const PlannerParams()]);

  final PlannerParams params;

  List<TripOption> plan(Place origin, Place dest, Weights weights) {
    final d = distanceKm(origin.point, dest.point);
    final a = origin.point;
    final b = dest.point;

    final options = <TripOption>[];

    // Caminar
    final walkKm = d * 1.3;
    options.add(TripOption(
      mode: TravelMode.walk,
      distanceKm: walkKm,
      minutes: walkKm / 4.8 * 60,
      costCop: 0,
      co2Grams: 0,
      transfers: 0,
      comfort: 2,
      viable: walkKm <= params.walkMaxKm,
      notes: [
        if (walkKm > params.walkMaxKm)
          'Más de ${formatDecimal(params.walkMaxKm, 0)} km: combínalo con transporte público.'
        else
          'Suma actividad física a tu día.',
      ],
      path: approximatePath(a, b, bend: 0.14),
    ));

    // Bicicleta
    final bikeKm = d * 1.25;
    options.add(TripOption(
      mode: TravelMode.bike,
      distanceKm: bikeKm,
      minutes: bikeKm / 15 * 60 + 3,
      costCop: 0,
      co2Grams: 0,
      transfers: 0,
      comfort: 2.5,
      viable: bikeKm <= params.bikeMaxKm,
      notes: [
        if (bikeKm > params.bikeMaxKm)
          'Trayecto largo: considera Bici + TransMilenio.'
        else
          'Usa ciclorruta donde exista; casco y luces.',
      ],
      path: approximatePath(a, b, bend: 0.07),
    ));

    // Transporte público
    final transitKm = d * 1.35;
    final transfers = (d > 9 ? 1 : 0) + (d > 18 ? 1 : 0);
    options.add(TripOption(
      mode: TravelMode.transit,
      distanceKm: transitKm,
      minutes: transitKm / 19 * 60 + 12 + transfers * 6,
      costCop: params.transitFare,
      co2Grams: transitKm * 45,
      transfers: transfers,
      comfort: 3,
      viable: true,
      notes: [
        'Incluye caminata y espera promedio (estimado).',
        'Tarifa de ejemplo: verifica la vigente.',
      ],
      path: approximatePath(a, b, bend: 0.0),
    ));

    // Bici + TransMilenio (solo tiene sentido en trayectos medios o largos)
    if (d > 4) {
      const bikePart = 2.0;
      final rest = math.max(0.0, transitKm - bikePart);
      options.add(TripOption(
        mode: TravelMode.bikeTransit,
        distanceKm: transitKm,
        minutes: 8 + rest / 19 * 60 + 6 + transfers * 6,
        costCop: params.transitFare,
        co2Grams: rest * 45,
        transfers: transfers,
        comfort: 2.8,
        viable: true,
        notes: ['Bici hasta la estación (~2 km) y cicloparqueadero.'],
        path: approximatePath(a, b, bend: -0.05),
      ));
    }

    // Taxi o plataforma
    final roadKm = d * 1.35;
    options.add(TripOption(
      mode: TravelMode.shared,
      distanceKm: roadKm,
      minutes: roadKm / 17 * 60 + 6,
      costCop: 5200 + 1900 * roadKm,
      co2Grams: roadKm * 150,
      transfers: 0,
      comfort: 4,
      viable: true,
      notes: ['Tarifa estimada; varía con tráfico y demanda.'],
      path: approximatePath(a, b, bend: -0.09),
    ));

    // Carro particular (gasolina)
    options.add(TripOption(
      mode: TravelMode.car,
      distanceKm: roadKm,
      minutes: roadKm / 17 * 60 + 10,
      costCop: roadKm * (350 + 120) + 7000,
      co2Grams: roadKm * 190,
      transfers: 0,
      comfort: 4.5,
      viable: true,
      notes: [
        'Solo el costo del viaje: no incluye compra, seguro ni impuestos.',
        'Sujeto a pico y placa: consulta la medida vigente.',
      ],
      path: approximatePath(a, b, bend: -0.12),
    ));

    // Carro eléctrico
    options.add(TripOption(
      mode: TravelMode.ev,
      distanceKm: roadKm,
      minutes: roadKm / 17 * 60 + 10,
      costCop: roadKm * (150 + 60) + 7000,
      co2Grams: roadKm * 25,
      transfers: 0,
      comfort: 4.5,
      viable: true,
      notes: [
        'Solo el costo del viaje: no incluye compra ni seguro.',
        'Requiere acceso a carga en casa o cerca.',
      ],
      path: approximatePath(a, b, bend: -0.15),
    ));

    score(options, weights);
    options.sort((x, y) {
      if (x.viable != y.viable) return x.viable ? -1 : 1;
      return y.score.compareTo(x.score);
    });
    return options;
  }

  /// Puntaje transparente 0–100: cada criterio se normaliza entre la mejor y
  /// la peor alternativa viable y se pondera con los pesos del usuario.
  static void score(List<TripOption> options, Weights w) {
    final viable = options.where((o) => o.viable).toList();
    if (viable.isEmpty) return;

    double norm(double value, double min, double max) =>
        max - min < 1e-9 ? 0 : (value - min) / (max - min);

    final times = viable.map((o) => o.minutes);
    final costs = viable.map((o) => o.costCop);
    final co2s = viable.map((o) => o.co2Grams);
    final comforts = viable.map((o) => o.comfort);
    final tMin = times.reduce(math.min), tMax = times.reduce(math.max);
    final cMin = costs.reduce(math.min), cMax = costs.reduce(math.max);
    final eMin = co2s.reduce(math.min), eMax = co2s.reduce(math.max);
    final kMin = comforts.reduce(math.min), kMax = comforts.reduce(math.max);
    final total = w.total <= 0 ? 1.0 : w.total;

    for (final o in options) {
      if (!o.viable) {
        o.score = 0;
        o.reasons = ['No es viable para esta distancia.'];
        continue;
      }
      final t = 1 - norm(o.minutes, tMin, tMax);
      final c = 1 - norm(o.costCop, cMin, cMax);
      final e = 1 - norm(o.co2Grams, eMin, eMax);
      final k = norm(o.comfort, kMin, kMax);
      o.score = 100 * (w.time * t + w.cost * c + w.impact * e + w.comfort * k) / total;

      final reasons = <String>[];
      if (t >= 0.8) reasons.add('Entre las más rápidas');
      if (t <= 0.2) reasons.add('De las más lentas');
      if (c >= 0.95) reasons.add('Sin costo o el más barato');
      if (c <= 0.2) reasons.add('De las más costosas');
      if (e >= 0.95) reasons.add('Sin emisiones directas');
      if (e <= 0.2) reasons.add('De las que más emiten');
      if (k >= 0.8) reasons.add('Muy cómoda');
      o.reasons = reasons.isEmpty ? ['Equilibrada en todos los criterios'] : reasons;
    }
  }
}
