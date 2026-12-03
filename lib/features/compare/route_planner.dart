import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/util/geo.dart';

/// Motor de rutas SIMULADO (en el producto final: POST /plans sobre
/// OpenTripPlanner con GTFS y OpenStreetMap). Estima con la distancia en
/// línea recta y los factores de configuración; las cifras se marcan como
/// estimación en la interfaz.
class RoutePlanner {
  RoutePlanner([AppConfig? config]) : cfg = config ?? AppConfig.instance;

  final AppConfig cfg;

  TripPlan plan({
    required Place origin,
    required Place destination,
    TripFilters filters = const TripFilters(),
    TimeMode timeMode = TimeMode.now,
    TimeOfDay? time,
  }) {
    final d = distanceKm(origin.point, destination.point);
    final hill = hasStrongHill(origin.point, destination.point);
    final all = <TripOption>[
      _walk(d, origin, destination),
      _bike(d, origin, destination, hill && filters.avoidHills),
      _transit(d, origin, destination),
      if (d > 3) _combined(d, origin, destination, hill && filters.avoidHills),
      _shared(d, origin, destination),
      _car(d, origin, destination),
    ];

    final excluded = <String>[];
    final options = <TripOption>[];
    for (final o in all) {
      if (filters.reducedMobility && (o.mode == TravelMode.bicycle || o.mode == TravelMode.combined)) {
        excluded.add('${o.mode.label}: oculta por el filtro «Movilidad reducida».');
        continue;
      }
      if (filters.withKids && o.mode == TravelMode.combined) {
        excluded.add('${o.mode.label}: oculta por el filtro «Voy con niños».');
        continue;
      }
      options.add(o);
    }

    sortByTiers(options);
    tag(options);

    return TripPlan(
      planId: 'plan-${DateTime.now().millisecondsSinceEpoch}',
      origin: origin,
      destination: destination,
      filters: filters,
      timeMode: timeMode,
      time: time,
      options: options,
      excluded: excluded,
    );
  }

  /// Orden por niveles (7.1): nivel fijo por modo; dentro del nivel por tiempo
  /// y luego transbordos; las poco prácticas bajan al final, con aviso.
  static void sortByTiers(List<TripOption> options) {
    options.sort((a, b) {
      if (a.practical != b.practical) return a.practical ? -1 : 1;
      final t = a.mode.tier.compareTo(b.mode.tier);
      if (t != 0) return t;
      final m = a.durationMin.compareTo(b.durationMin);
      if (m != 0) return m;
      return a.transfers.compareTo(b.transfers);
    });
  }

  /// Etiquetas «La más sostenible» (menor CO₂ por persona; empate: menor
  /// nivel) y «La más rápida» (menor tiempo). Nunca se oculta la más rápida.
  static void tag(List<TripOption> options) {
    if (options.isEmpty) return;
    final candidates = options.where((o) => o.practical).toList();
    final pool = candidates.isEmpty ? options : candidates;
    TripOption best = pool.first;
    for (final o in pool) {
      if (o.co2g < best.co2g || (o.co2g == best.co2g && o.mode.tier < best.mode.tier)) best = o;
    }
    best.mostSustainable = true;
    TripOption fastest = options.first;
    for (final o in options) {
      if (o.durationMin < fastest.durationMin) fastest = o;
    }
    fastest.fastest = true;
  }

  // --- Referencia: el mismo viaje en carro (para el triple beneficio) -------

  double _carKm(double d) => d * 1.35;
  int _carMinutes(double d) => (_carKm(d) / cfg.v('velCarroPico') * 60 + cfg.v('busquedaParqueo')).round();
  int _carCost(double d) => (_carKm(d) * cfg.v('costoKmCarro') + cfg.v('parqueoViaje')).round();
  int _carCo2PerPerson(double d) => (_carKm(d) * cfg.v('feCarro') / cfg.v('ocupCarro')).round();

  Benefits _benefits(double d, {required int cost, required int co2, required int activeMin, required int minutes}) {
    return Benefits(
      moneySavedCOP: math.max(0, _carCost(d) - cost),
      co2AvoidedG: math.max(0, _carCo2PerPerson(d) - co2),
      activeMin: activeMin,
      timeRecoveredMin: math.max(0, _carMinutes(d) - minutes),
    );
  }

  TripOption _walk(double d, Place o, Place t) {
    final km = d * 1.3;
    final min = (km / cfg.v('velCaminar') * 60).round();
    final practical = min <= cfg.v('maxCaminarMin');
    return TripOption(
      optionId: 'walk',
      mode: TravelMode.walk,
      km: km,
      durationMin: min,
      costCOP: 0,
      co2g: 0,
      energyMJ: km * cfg.v('ceCaminar'),
      transfers: 0,
      legs: [Leg(mode: TravelMode.walk, minutes: min, instruction: 'Camina hasta ${t.name}', detail: 'Prefiere andenes anchos y cruces semaforizados')],
      benefits: _benefits(d, cost: 0, co2: 0, activeMin: min, minutes: min),
      path: approximatePath(o.point, t.point, bend: 0.14),
      practical: practical,
      warnings: [if (!practical) 'Caminata de más de ${cfg.v('maxCaminarMin').round()} minutos: poco práctica'],
    );
  }

  TripOption _bike(double d, Place o, Place t, bool hillAvoided) {
    final km = d * 1.25;
    final min = (km / cfg.v('velBici') * 60 + 3).round();
    final practical = min <= cfg.v('maxBiciMin') && !hillAvoided;
    return TripOption(
      optionId: 'bicycle',
      mode: TravelMode.bicycle,
      km: km,
      durationMin: min,
      costCOP: 0,
      co2g: 0,
      energyMJ: km * cfg.v('ceBici'),
      transfers: 0,
      legs: [
        Leg(mode: TravelMode.bicycle, minutes: min - 3, instruction: 'Pedalea por la ciclorruta más cercana', detail: 'Ciclorruta NQS o Calle 26 según el tramo (trazado aproximado)'),
        Leg(mode: TravelMode.walk, minutes: 3, instruction: 'Deja la bici en un biciparqueadero cerca de ${t.name}'),
      ],
      benefits: _benefits(d, cost: 0, co2: 0, activeMin: min - 3, minutes: min),
      path: approximatePath(o.point, t.point, bend: 0.07),
      practical: practical,
      warnings: [
        if (min > cfg.v('maxBiciMin')) 'Más de ${cfg.v('maxBiciMin').round()} minutos en bici: poco práctica',
        if (hillAvoided) 'Tiene una subida fuerte y pediste evitarlas',
      ],
    );
  }

  TripOption _transit(double d, Place o, Place t) {
    final km = d * 1.35;
    final transfers = (d > 9 ? 1 : 0) + (d > 18 ? 1 : 0);
    final ride = (km / cfg.v('velTransporte') * 60).round();
    final wait = cfg.v('esperaTransporte').round();
    final min = ride + wait + transfers * 6;
    final co2 = (km * cfg.v('feTransporte')).round();
    final fare = cfg.v('tarifaTransporte').round();
    return TripOption(
      optionId: 'transit',
      mode: TravelMode.transit,
      km: km,
      durationMin: min,
      costCOP: fare,
      co2g: co2,
      energyMJ: km * cfg.v('ceTransporte'),
      transfers: transfers,
      legs: [
        Leg(mode: TravelMode.walk, minutes: (wait / 2).round(), instruction: 'Camina a la estación o paradero más cercano', detail: 'Espera promedio incluida (estimado)'),
        Leg(mode: TravelMode.transit, minutes: transfers > 0 ? (ride / 2).round() : ride, instruction: 'Toma TransMilenio o SITP', detail: 'Ruta y estación exactas en la versión final (GTFS)'),
        if (transfers > 0) Leg(mode: TravelMode.transit, minutes: ride - (ride / 2).round() + transfers * 6, instruction: 'Haz transbordo y continúa', detail: '$transfers transbordo${transfers > 1 ? 's' : ''}'),
        Leg(mode: TravelMode.walk, minutes: wait - (wait / 2).round(), instruction: 'Camina hasta ${t.name}'),
      ],
      benefits: _benefits(d, cost: fare, co2: co2, activeMin: wait, minutes: min),
      path: approximatePath(o.point, t.point, bend: 0.0),
    );
  }

  TripOption _combined(double d, Place o, Place t, bool hillAvoided) {
    final km = d * 1.35;
    const bikeKm = 2.0;
    final bikeMin = (bikeKm / cfg.v('velBici') * 60).round();
    final transfers = d > 18 ? 1 : 0;
    final ride = (math.max(0.0, km - bikeKm) / cfg.v('velTransporte') * 60).round();
    final min = bikeMin + 4 + ride + 3 + transfers * 6;
    final co2 = (math.max(0.0, km - bikeKm) * cfg.v('feTransporte')).round();
    final fare = cfg.v('tarifaTransporte').round();
    return TripOption(
      optionId: 'combined',
      mode: TravelMode.combined,
      km: km,
      durationMin: min,
      costCOP: fare,
      co2g: co2,
      energyMJ: bikeKm * cfg.v('ceBici') + math.max(0.0, km - bikeKm) * cfg.v('ceTransporte'),
      transfers: transfers,
      legs: [
        Leg(mode: TravelMode.bicycle, minutes: bikeMin, instruction: 'Pedalea hasta el portal o estación', detail: 'Unos 2 km'),
        const Leg(mode: TravelMode.walk, minutes: 4, instruction: 'Deja la bici en el biciparqueadero'),
        Leg(mode: TravelMode.transit, minutes: ride + transfers * 6, instruction: 'Continúa en TransMilenio'),
        Leg(mode: TravelMode.walk, minutes: 3, instruction: 'Camina hasta ${t.name}'),
      ],
      benefits: _benefits(d, cost: fare, co2: co2, activeMin: bikeMin + 7, minutes: min),
      path: approximatePath(o.point, t.point, bend: -0.05),
      practical: !hillAvoided,
      warnings: [if (hillAvoided) 'El tramo en bici tiene una subida fuerte'],
    );
  }

  TripOption _shared(double d, Place o, Place t) {
    final km = d * 1.35;
    final min = (km / cfg.v('velCarroPico') * 60 + 6).round();
    final cost = (cfg.v('tarifaTaxiBase') + cfg.v('tarifaTaxiKm') * km).round();
    final co2 = (km * cfg.v('feCarro') / cfg.v('ocupCompartido')).round();
    return TripOption(
      optionId: 'shared',
      mode: TravelMode.shared,
      km: km,
      durationMin: min,
      costCOP: cost,
      co2g: co2,
      energyMJ: km * cfg.v('ceCarro') / cfg.v('ocupCompartido'),
      transfers: 0,
      legs: [
        const Leg(mode: TravelMode.walk, minutes: 4, instruction: 'Espera el carro compartido o taxi'),
        Leg(mode: TravelMode.shared, minutes: min - 4, instruction: 'Viaja compartiendo el carro hasta ${t.name}'),
      ],
      benefits: _benefits(d, cost: cost, co2: co2, activeMin: 0, minutes: min),
      path: approximatePath(o.point, t.point, bend: -0.09),
    );
  }

  TripOption _car(double d, Place o, Place t) {
    final km = _carKm(d);
    final min = _carMinutes(d);
    final cost = _carCost(d);
    final co2 = _carCo2PerPerson(d);
    return TripOption(
      optionId: 'car',
      mode: TravelMode.car,
      km: km,
      durationMin: min,
      costCOP: cost,
      co2g: co2,
      energyMJ: km * cfg.v('ceCarro') / cfg.v('ocupCarro'),
      transfers: 0,
      legs: [
        Leg(mode: TravelMode.car, minutes: min - cfg.v('busquedaParqueo').round(), instruction: 'Maneja hasta ${t.name}', detail: 'Tiempo en hora pico (estimado)'),
        Leg(mode: TravelMode.walk, minutes: cfg.v('busquedaParqueo').round(), instruction: 'Busca parqueadero'),
      ],
      benefits: Benefits.zero,
      path: approximatePath(o.point, t.point, bend: -0.12),
      warnings: const ['Revisa si hoy aplica pico y placa para tu placa'],
    );
  }
}

/// Nivel 0–3 de cada ícono de beneficio (moneda, corazón con personas, hoja).
class BenefitLevels {
  const BenefitLevels(this.money, this.people, this.air);

  final int money;
  final int people;
  final int air;

  factory BenefitLevels.of(Benefits b) {
    int lv(num v, num a, num b2, num c) => v <= a ? 0 : (v < b2 ? 1 : (v < c ? 2 : 3));
    return BenefitLevels(
      lv(b.moneySavedCOP, 0, 4000, 9000),
      lv(b.activeMin + b.timeRecoveredMin ~/ 2, 0, 10, 25),
      lv(b.co2AvoidedG, 0, 400, 1200),
    );
  }
}
