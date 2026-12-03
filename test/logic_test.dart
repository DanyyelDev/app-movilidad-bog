// Pruebas de las reglas de negocio de la guía (sección 7).
import 'package:callejero/core/config/app_config.dart';
import 'package:callejero/core/data/sample_data.dart';
import 'package:callejero/core/models/models.dart';
import 'package:callejero/core/util/geo.dart';
import 'package:callejero/features/compare/route_planner.dart';
import 'package:callejero/features/gamification/progress.dart';
import 'package:callejero/features/vehicles/tco.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  final cfg = AppConfig.instance;
  final planner = RoutePlanner(cfg);

  group('Orden de resultados (7.1)', () {
    test('las opciones prácticas van por nivel: caminar, bici, transporte, combinado, compartido, carro', () {
      final plan = planner.plan(origin: placeById('unal'), destination: placeById('simon'));
      final practical = plan.options.where((o) => o.practical).toList();
      for (var i = 1; i < practical.length; i++) {
        expect(practical[i - 1].mode.tier <= practical[i].mode.tier, isTrue, reason: '${practical[i - 1].mode} antes de ${practical[i].mode}');
      }
    });

    test('las poco prácticas quedan al final', () {
      final plan = planner.plan(origin: placeById('bosa'), destination: placeById('pnorte'));
      final firstImpractical = plan.options.indexWhere((o) => !o.practical);
      if (firstImpractical >= 0) {
        expect(plan.options.skip(firstImpractical).every((o) => !o.practical), isTrue);
      }
    });

    test('hay exactamente una «más sostenible» y una «más rápida»', () {
      final plan = planner.plan(origin: placeById('unal'), destination: placeById('anden'));
      expect(plan.options.where((o) => o.mostSustainable).length, 1);
      expect(plan.options.where((o) => o.fastest).length, 1);
      final fastest = plan.options.firstWhere((o) => o.fastest);
      expect(plan.options.every((o) => o.durationMin >= fastest.durationMin), isTrue);
    });

    test('movilidad reducida oculta bici y combinado y explica por qué', () {
      final plan = planner.plan(origin: placeById('bosa'), destination: placeById('anden'), filters: const TripFilters(reducedMobility: true));
      expect(plan.options.any((o) => o.mode == TravelMode.bicycle || o.mode == TravelMode.combined), isFalse);
      expect(plan.excluded, isNotEmpty);
    });
  });

  group('Triple beneficio frente al carro', () {
    test('el carro no tiene beneficio y las demás nunca son negativas', () {
      final plan = planner.plan(origin: placeById('unal'), destination: placeById('anden'));
      for (final o in plan.options) {
        if (o.mode == TravelMode.car) {
          expect(o.benefits.moneySavedCOP, 0);
          expect(o.benefits.co2AvoidedG, 0);
        }
        expect(o.benefits.moneySavedCOP >= 0, isTrue);
        expect(o.benefits.co2AvoidedG >= 0, isTrue);
      }
    });

    test('caminar evita todo el CO₂ del carro', () {
      final plan = planner.plan(origin: placeById('bolivar'), destination: placeById('anden'));
      final car = plan.options.firstWhere((o) => o.mode == TravelMode.car);
      final walk = plan.options.firstWhere((o) => o.mode == TravelMode.walk);
      expect(walk.co2g, 0);
      expect(walk.benefits.co2AvoidedG, car.co2g);
    });
  });

  group('Calculadora de impacto E = d × FE / O (7.3)', () {
    test('el carro con 2 personas emite la mitad por persona', () {
      final one = ImpactCalculator(cfg).compute(km: 10, carOccupants: 1).last;
      final two = ImpactCalculator(cfg).compute(km: 10, carOccupants: 2).last;
      expect(one.gCo2, closeTo(10 * cfg.v('feCarro'), 0.001));
      expect(two.gCo2, closeTo(one.gCo2 / 2, 0.001));
    });

    test('caminar y bici no emiten', () {
      final rows = ImpactCalculator(cfg).compute(km: 5, carOccupants: 1);
      expect(rows.where((r) => r.mode == TravelMode.walk || r.mode == TravelMode.bicycle).every((r) => r.gCo2 == 0), isTrue);
    });
  });

  group('Costo total de tenencia (7.4)', () {
    test('total = partes − valor residual', () {
      final v = sampleVehicles.firstWhere((v) => v.id == 'v-ice');
      final b = TcoCalculator(cfg).breakdown(v, 800, 5);
      final sum = b.parts.fold<int>(0, (s, p) => s + p.$2);
      expect(b.total, sum - b.residual);
      expect(b.residual < v.priceCOP, isTrue);
    });

    test('el costo crece con los años', () {
      final v = sampleVehicles.firstWhere((v) => v.id == 'v-ev1');
      final r = TcoCalculator(cfg).compute(v, 800);
      expect(r.y1.total < r.y3.total, isTrue);
      expect(r.y3.total < r.y5.total, isTrue);
    });

    test('la micromovilidad va primero en el orden por tecnología', () {
      final micro = sampleVehicles.firstWhere((v) => v.kind == VehicleKind.bike);
      final ice = sampleVehicles.firstWhere((v) => v.powertrain == Powertrain.ice && v.kind == VehicleKind.car);
      expect(TcoCalculator.techRank(micro) < TcoCalculator.techRank(ice), isTrue);
    });
  });

  group('Máscara de privacidad (7.5)', () {
    test('recorta el inicio y el final', () {
      final a = placeById('unal').point;
      final b = placeById('anden').point;
      final raw = approximatePath(a, b);
      final masked = maskPath(raw, 400, 1.2);
      expect(masked, isNotEmpty);
      expect(distanceMeters(masked.first, a) >= 350, isTrue);
      expect(distanceMeters(masked.last, b) >= 350, isTrue);
    });

    test('un recorrido de menos de 1,2 km solo publica el resumen', () {
      final a = LatLng(4.6097, -74.0705);
      final b = LatLng(4.6150, -74.0705); // unos 600 m
      final short = approximatePath(a, b);
      expect(pathLengthMeters(short) < 1200, isTrue);
      expect(maskPath(short, 400, 1.2), isEmpty);
    });
  });

  group('Racha y niveles (7.6)', () {
    Trip trip(DateTime d, {TravelMode mode = TravelMode.bicycle}) => Trip(
          tripId: 't${d.millisecondsSinceEpoch}',
          mode: mode,
          km: 5,
          startedAt: d,
          originName: 'A',
          destName: 'B',
          destId: 'b',
          benefits: const Benefits(moneySavedCOP: 5000, co2AvoidedG: 1000, activeMin: 20, timeRecoveredMin: 0),
          co2g: 0,
          costCOP: 0,
          countsForStreak: mode.sustainable,
        );

    test('3 días activos en la semana cumplen la meta', () {
      final now = DateTime(2026, 11, 27); // viernes
      final monday = Progress.weekStart(now);
      final trips = [for (var i = 0; i < 3; i++) trip(monday.add(Duration(days: i, hours: 8)))];
      final p = Progress(trips, now: now, config: cfg);
      expect(p.activeDaysOfWeek(now).length, 3);
      expect(p.streakWeeks, 1);
    });

    test('dos viajes el mismo día cuentan como un solo día', () {
      final now = DateTime(2026, 11, 27);
      final monday = Progress.weekStart(now);
      final p = Progress([trip(monday.add(const Duration(hours: 7))), trip(monday.add(const Duration(hours: 18)))], now: now, config: cfg);
      expect(p.activeDaysOfWeek(now).length, 1);
    });

    test('los viajes en carro no suman a la racha', () {
      final now = DateTime(2026, 11, 27);
      final p = Progress([trip(now, mode: TravelMode.car)], now: now, config: cfg);
      expect(p.activeDaysOfWeek(now), isEmpty);
    });

    test('el nivel sube con el CO₂ evitado', () {
      final now = DateTime(2026, 11, 27);
      final many = [for (var i = 0; i < 20; i++) trip(now.subtract(Duration(days: i)))];
      final p = Progress(many, now: now, config: cfg);
      expect(p.co2Kg, 20);
      expect(p.levelIndex >= 2, isTrue);
      expect(p.unlockedBackgrounds().contains('corredor'), isTrue);
    });
  });
}
