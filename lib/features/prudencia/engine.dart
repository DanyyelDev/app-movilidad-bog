import 'package:flutter/material.dart';

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/util/format.dart';
import '../compare/route_planner.dart';
import '../vehicles/tco.dart';

enum PrudenciaActionKind { openCompare, openMap, save, openVehicles, openImpact, openArticle, openLink }

class PrudenciaAction {
  const PrudenciaAction({required this.label, required this.kind, required this.icon, this.origin, this.dest, this.articleId, this.url, this.layer});

  final String label;
  final PrudenciaActionKind kind;
  final IconData icon;
  final Place? origin;
  final Place? dest;
  final String? articleId;
  final String? url;
  final LayerType? layer;
}

class ReplyCard {
  const ReplyCard({required this.title, required this.lines, this.icon, this.highlight = false});

  final String title;
  final List<String> lines;
  final IconData? icon;
  final bool highlight;
}

/// Tipo de afirmación: distingue datos, estimaciones y recomendaciones.
enum ClaimType { fact, estimate, recommendation, unknown }

extension ClaimTypeX on ClaimType {
  String get label => switch (this) {
        ClaimType.fact => 'Dato con fuente',
        ClaimType.estimate => 'Estimación',
        ClaimType.recommendation => 'Recomendación',
        ClaimType.unknown => 'Sin dato oficial',
      };
}

class PrudenciaReply {
  const PrudenciaReply({required this.text, this.claim = ClaimType.recommendation, this.cards = const [], this.sources = const [], this.actions = const []});

  final String text;
  final ClaimType claim;
  final List<ReplyCard> cards;
  final List<Source> sources;
  final List<PrudenciaAction> actions;
}

/// Interfaz del agente. En el producto final: POST /prudencia/chat (RAG solo
/// sobre fuentes oficiales + herramientas internas). Aquí: reglas.
abstract class PrudenciaEngine {
  Future<PrudenciaReply> answer(String question, {required AppState state, String? contextLabel});
}

/// Prudencia simulada. Las cifras siempre salen de las «herramientas» de la
/// app (planificador, costo total), nunca del texto.
class SimulatedPrudencia implements PrudenciaEngine {
  @override
  Future<PrudenciaReply> answer(String question, {required AppState state, String? contextLabel}) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    final q = normalize(question);
    bool has(List<String> w) => w.any(q.contains);
    final places = _findPlaces(q);
    final ctx = contextLabel == null ? '' : 'Sobre $contextLabel: ';

    // 1. Pico y placa (herramienta simulada).
    if (has(['pico y placa', 'pico placa'])) {
      final weekend = DateTime.now().weekday >= DateTime.saturday;
      return PrudenciaReply(
        text: weekend
            ? '${ctx}Hoy es fin de semana: no aplica pico y placa. (Dato de ejemplo de la muestra.)'
            : '${ctx}En la muestra no tengo la consulta oficial por placa. En la versión final te lo digo con tu último dígito. Mientras tanto, revisa la medida vigente en el portal de la Secretaría.',
        claim: weekend ? ClaimType.fact : ClaimType.unknown,
        sources: [sdmSource],
        actions: [
          PrudenciaAction(label: 'Portal de la SDM', kind: PrudenciaActionKind.openLink, icon: Icons.open_in_new_rounded, url: sdmSource.url),
          const PrudenciaAction(label: 'Comparar sin carro', kind: PrudenciaActionKind.openCompare, icon: Icons.alt_route_rounded),
        ],
      );
    }

    // 2. Normas, trámites y seguridad vial: canal oficial.
    if (has(['multa', 'comparendo', 'soat', 'licencia', 'tramite', 'tecnomecanica', 'accidente', 'norma'])) {
      return _noData(ctx);
    }

    // 3. Intención de compra de carro: costos ocultos primero (guía 6.3).
    if (has(['comprar', 'compro', 'necesito carro', 'necesito un carro', 'concesionario', 'que carro', 'cual carro'])) {
      final alt = TcoCalculator().alternativesYear(800);
      final tcoIce = TcoCalculator().compute(sampleVehicles.firstWhere((v) => v.id == 'v-ice'), 800);
      return PrudenciaReply(
        text: '${ctx}Antes de comprar, mira lo que no se ve en el precio: SOAT, impuesto, seguro, mantenimiento, parqueadero y lo que el carro pierde de valor cada año. '
            'Te muestro un ejemplo con 800 km al mes y las alternativas.',
        claim: ClaimType.estimate,
        cards: [
          ReplyCard(
            title: 'Carro a gasolina de ejemplo: 1 año',
            icon: Icons.directions_car_rounded,
            lines: [
              'Costo total: ${formatCopShort(tcoIce.y1.total)} (incluye ${formatCopShort(tcoIce.y1.parking)} de parqueo)',
              'Pierde de valor: ${formatCopShort(tcoIce.y1.purchase - tcoIce.y1.residual)} el primer año',
            ],
          ),
          ReplyCard(
            title: 'Las mismas distancias sin carro: 1 año',
            icon: Icons.directions_bus_rounded,
            highlight: true,
            lines: [for (final e in alt.entries) '${e.key}: ${formatCopShort(e.value)}'],
          ),
        ],
        sources: [Source(label: 'Cálculo de costo total CALLEJERO (factores de ejemplo)', updatedAt: sampleDate)],
        actions: const [
          PrudenciaAction(label: 'Comparar mis recorridos', kind: PrudenciaActionKind.openCompare, icon: Icons.alt_route_rounded),
          PrudenciaAction(label: 'Ir al comparador', kind: PrudenciaActionKind.openVehicles, icon: Icons.electric_car_rounded),
        ],
      );
    }

    // 4. Ruta entre dos lugares: herramienta «planificar ruta».
    if (places.length >= 2 || (places.length == 1 && has(['como llego', 'llegar', 'ir a', 'ir al']))) {
      final o = places.length >= 2 ? places[0] : state.here;
      final d = places.length >= 2 ? places[1] : places[0];
      final plan = RoutePlanner().plan(origin: o, destination: d, filters: state.filters);
      final top = plan.options.where((x) => x.practical).take(3).toList();
      final car = plan.options.firstWhere((x) => x.mode == TravelMode.car);
      final best = plan.options.firstWhere((x) => x.mostSustainable);
      final faster = car.durationMin - best.durationMin;
      return PrudenciaReply(
        text: '${ctx}De ${o.name} a ${d.name}: ${best.mode.label.toLowerCase()} es la opción más sostenible'
            '${faster > 0 ? ' y llegas $faster minutos antes que en carro' : ''}. Estas son las primeras opciones, en el orden de la app.',
        claim: ClaimType.estimate,
        cards: [
          for (final x in top)
            ReplyCard(
              title: x.mode.label,
              icon: x.mode.icon,
              highlight: x.mostSustainable,
              lines: ['${formatMinutes(x.durationMin)} · ${x.costCOP == 0 ? 'sin costo' : formatCop(x.costCOP)} · ${formatCo2(x.co2g)}'],
            ),
        ],
        sources: [Source(label: 'Planificador CALLEJERO (motor de rutas simulado)', updatedAt: sampleDate), tmSource],
        actions: [
          PrudenciaAction(label: 'Abrir en Comparar', kind: PrudenciaActionKind.openCompare, icon: Icons.alt_route_rounded, origin: o, dest: d),
          PrudenciaAction(label: 'Ver en el mapa', kind: PrudenciaActionKind.openMap, icon: Icons.map_rounded, layer: LayerType.bikeLane),
          PrudenciaAction(label: 'Guardar', kind: PrudenciaActionKind.save, icon: Icons.bookmark_add_rounded, origin: o, dest: d),
        ],
      );
    }
    if (has(['como llego', 'llegar', 'ruta', 'sin carro'])) {
      return PrudenciaReply(
        text: '${ctx}¿A dónde quieres ir? Escríbeme el destino (por ejemplo «al Museo El Andén») o ábrelo en Comparar y te muestro caminar, bici, TransMilenio y más, en ese orden.',
        actions: const [PrudenciaAction(label: 'Abrir en Comparar', kind: PrudenciaActionKind.openCompare, icon: Icons.alt_route_rounded)],
      );
    }

    // 5. Calidad del aire (herramienta simulada).
    if (has(['calidad del aire', 'aire', 'contaminacion del aire', 'material particulado'])) {
      final loc = state.user.locality ?? 'Bogotá';
      return PrudenciaReply(
        text: '${ctx}Calidad del aire hoy en $loc: ${todayNotice(state.user.locality, DateTime.now()).kind == 'aire' ? 'regular' : 'aceptable'} (dato de ejemplo). '
            'Si vas a pedalear, prefiere calles con menos tráfico pesado.',
        claim: ClaimType.estimate,
        sources: [ambienteSource],
        actions: const [PrudenciaAction(label: 'Ver en el mapa', kind: PrudenciaActionKind.openMap, icon: Icons.air_rounded, layer: LayerType.air)],
      );
    }

    // 6. Qué contamina menos: calculadora de impacto.
    if (has(['contamina', 'emision', 'co2', 'ambiente', 'espacio'])) {
      final rows = ImpactCalculator().compute(km: 5, carOccupants: state.config.v('ocupCarro'));
      return PrudenciaReply(
        text: '${ctx}Caminar y pedalear no emiten. El transporte público reparte sus emisiones entre muchas personas; el carro con poca gente es el que más emite. Ejemplo para 5 km:',
        claim: ClaimType.estimate,
        cards: [
          ReplyCard(title: 'Gramos de CO₂ por persona (5 km)', icon: Icons.eco_rounded, lines: [for (final r in rows) '${r.label}: ${formatCo2(r.gCo2)}']),
        ],
        sources: [Source(label: 'UPME FECOC+ y TransMilenio (factores de ejemplo de la muestra)', updatedAt: sampleDate)],
        actions: const [
          PrudenciaAction(label: 'Calculadora de impacto', kind: PrudenciaActionKind.openImpact, icon: Icons.calculate_rounded),
          PrudenciaAction(label: 'Lo que no vemos', kind: PrudenciaActionKind.openArticle, icon: Icons.article_rounded, articleId: 'espacio'),
        ],
      );
    }

    // 7. Vehículo eléctrico, autonomía y carga.
    if (has(['electrico', 'autonomia', 'carga', 'electrolinera', 'bateria'])) {
      return PrudenciaReply(
        text: '${ctx}Antes de un eléctrico, confirma que de verdad necesitas un vehículo. Si sí: revisa dónde vas a cargar, la autonomía real en Bogotá (menor que la del catálogo por las pendientes y el tráfico) y el costo total, no solo el precio.',
        claim: ClaimType.recommendation,
        cards: const [
          ReplyCard(title: 'Beneficios para eléctricos', icon: Icons.bolt_rounded, lines: [
            'Impuesto vehicular con tope del 1 % (Ley 1964 de 2019)',
            'Exención de pico y placa (verifica el decreto vigente)',
          ]),
        ],
        sources: [Source(label: 'Ley 1964 de 2019', url: 'https://www.funcionpublica.gov.co', updatedAt: DateTime(2019, 7, 11)), minTransporteSource],
        actions: const [
          PrudenciaAction(label: 'Ir al comparador', kind: PrudenciaActionKind.openVehicles, icon: Icons.electric_car_rounded),
          PrudenciaAction(label: 'Ver electrolineras', kind: PrudenciaActionKind.openMap, icon: Icons.ev_station_rounded, layer: LayerType.charging),
        ],
      );
    }

    // 8. Tiempo real y datos abiertos.
    if (has(['tiempo real', 'datos abiertos', 'gtfs'])) {
      final a = sampleArticles.firstWhere((x) => x.id == 'gtfs-rt');
      return PrudenciaReply(
        text: '${ctx}TransMilenio publicó sus servicios en GTFS Realtime. Con eso, la versión final de CALLEJERO podrá mostrar tiempos de espera reales en lugar de promedios.',
        claim: ClaimType.fact,
        sources: [a.source, tmSource],
        actions: const [PrudenciaAction(label: 'Leer la noticia', kind: PrudenciaActionKind.openArticle, icon: Icons.article_rounded, articleId: 'gtfs-rt')],
      );
    }

    // 9. Bici.
    if (has(['bici', 'ciclorruta', 'pedalear'])) {
      return PrudenciaReply(
        text: '${ctx}En trayectos de 3 a 10 km la bici suele ser de lo más rápido en la ciudad. Usa ciclorrutas, evita vías con tráfico pesado y deja la bici en biciparqueaderos de portal.',
        actions: const [
          PrudenciaAction(label: 'Ver ciclorrutas', kind: PrudenciaActionKind.openMap, icon: Icons.route_rounded, layer: LayerType.bikeLane),
        ],
      );
    }

    // 10. Saludo.
    if (has(['hola', 'buenas', 'quien eres'])) {
      return PrudenciaReply(
        text: '¡Hola, ${state.displayName}! Soy Prudencia. Te ayudo a moverte mejor por Bogotá: pregúntame cómo llegar, qué contamina menos o qué saber antes de comprar un vehículo.',
      );
    }

    return _noData(ctx);
  }

  PrudenciaReply _noData(String ctx) => PrudenciaReply(
        text: '${ctx}No tengo un dato oficial sobre eso. Puedes consultarlo en la línea $sdmPhone o en el chat del portal de la Secretaría de Movilidad.',
        claim: ClaimType.unknown,
        sources: [sdmSource],
        actions: [PrudenciaAction(label: 'Portal de la SDM', kind: PrudenciaActionKind.openLink, icon: Icons.open_in_new_rounded, url: sdmSource.url)],
      );

  List<Place> _findPlaces(String q) {
    final found = <(int, Place)>[];
    for (final p in samplePlaces) {
      final keys = <String>{normalize(p.name), ..._aliases[p.id] ?? const <String>[]};
      for (final k in keys) {
        final i = q.indexOf(k);
        if (i >= 0) {
          found.add((i, p));
          break;
        }
      }
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final f in found) f.$2];
  }

  static const Map<String, List<String>> _aliases = {
    'anden': ['el anden', 'museo'],
    'unal': ['la nacional', 'universidad nacional'],
    'simon': ['simon bolivar'],
    'p93': ['la 93', 'parque 93'],
    'pnorte': ['portal norte'],
    'psuba': ['portal de suba', 'suba'],
    'pamericas': ['americas', 'portal americas'],
    'eldorado': ['aeropuerto', 'el dorado'],
    'bolivar': ['plaza de bolivar', 'candelaria'],
    'bosa': ['bosa'],
    'tunal': ['tunal', 'tunjuelito'],
    'monserrate': ['monserrate'],
  };
}
