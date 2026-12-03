import 'package:callejero/data/sample_data.dart';
import 'package:callejero/models/models.dart';
import 'package:callejero/services/cost_calculator.dart';
import 'package:callejero/services/prudencia_engine.dart';
import 'package:callejero/services/trip_planner.dart';
import 'package:callejero/util/format.dart';
import 'package:callejero/util/geo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Formato', () {
    test('pesos colombianos con puntos de miles', () {
      expect(formatCop(1234567), '\$ 1.234.567');
      expect(formatCop(0), '\$ 0');
      expect(formatCop(-3200), '-\$ 3.200');
    });

    test('normaliza tildes', () {
      expect(normalize('¿Cómo LLEGO a Usaquén?'), '¿como llego a usaquen?');
    });
  });

  group('Geo', () {
    test('distancia aproximada Plaza de Bolívar – Universidad Nacional', () {
      final km = distanceKm(placeById('bolivar').point, placeById('unal').point);
      expect(km, inInclusiveRange(4, 6));
    });

    test('las zonas de privacidad recortan ambas puntas', () {
      final full = approximatePath(placeById('anden').point, placeById('simon').point);
      final trimmed = trimPath(full, 400);
      expect(trimmed, isNotEmpty);
      expect(distanceMeters(full.first, trimmed.first), closeTo(400, 60));
      expect(distanceMeters(full.last, trimmed.last), closeTo(400, 60));
    });

    test('un trayecto muy corto no se puede publicar con zonas de privacidad', () {
      final a = placeById('anden').point;
      final b = lerp(a, placeById('bolivar').point, 0.2);
      expect(trimPath(approximatePath(a, b), 400), isEmpty);
    });
  });

  group('Planificador', () {
    test('caminar no es viable en trayectos largos y queda al final', () {
      final options = const TripPlanner().plan(placeById('pnorte'), placeById('pamericas'), Weights());
      final walk = options.firstWhere((o) => o.mode == TravelMode.walk);
      expect(walk.viable, isFalse);
      expect(options.last.viable, isFalse);
    });

    test('con prioridad solo en impacto, gana una opción sin emisiones', () {
      final w = Weights(time: 0, cost: 0, impact: 2, comfort: 0);
      final options = const TripPlanner().plan(placeById('unal'), placeById('anden'), w);
      expect(options.first.co2Grams, 0);
    });

    test('los puntajes están entre 0 y 100', () {
      final options = const TripPlanner().plan(placeById('usaquen'), placeById('anden'), Weights());
      for (final o in options) {
        expect(o.score, inInclusiveRange(0, 100));
      }
    });
  });

  group('Calculadora ¿Necesito carro?', () {
    test('con los supuestos de ejemplo, las alternativas cuestan menos', () {
      final r = const CostCalculator().compute(CostParams());
      expect(r.owningTotal, greaterThan(r.alternativesTotal));
      expect(r.yearlySavings, closeTo(r.monthlySavings * 12, 0.01));
    });

    test('el eléctrico cambia energía y mantenimiento', () {
      final gas = CostParams();
      final ev = CostParams()..setElectric(true);
      final rGas = const CostCalculator().compute(gas);
      final rEv = const CostCalculator().compute(ev);
      expect(rEv.owningTotal, lessThan(rGas.owningTotal));
    });

    test('más viajes en bici reducen el gasto en pasajes', () {
      final low = CostParams()..bikeShare = 0;
      final high = CostParams()..bikeShare = 0.8;
      double transit(CostParams p) =>
          const CostCalculator().compute(p).alternatives.firstWhere((l) => l.label.startsWith('TransMilenio')).monthly;
      expect(transit(high), lessThan(transit(low)));
    });
  });

  group('Prudencia simulada', () {
    const engine = SimulatedPrudencia();

    test('remite trámites a la entidad oficial', () async {
      final r = await engine.answer('¿Cómo funciona el pico y placa?', weights: Weights(), costParams: CostParams());
      expect(r.claimType, ClaimType.unknown);
      expect(r.sources, isNotEmpty);
    });

    test('compara rutas cuando reconoce dos lugares', () async {
      final r = await engine.answer('¿Cómo llego de la Universidad Nacional a Usaquén?', weights: Weights(), costParams: CostParams());
      expect(r.cards, isNotEmpty);
      expect(r.actions.first.kind, PrudenciaActionKind.openPlanner);
      expect(r.actions.first.origin?.id, 'unal');
      expect(r.actions.first.dest?.id, 'usaquen');
    });

    test('dice que no sabe en vez de inventar', () async {
      final r = await engine.answer('¿Quién ganó el partido de ayer?', weights: Weights(), costParams: CostParams());
      expect(r.claimType, ClaimType.unknown);
    });
  });
}
