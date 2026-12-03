import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/models.dart';
import '../util/format.dart';
import 'cost_calculator.dart';
import 'trip_planner.dart';

/// Interfaz de Prudencia. En el MVP, [RemotePrudencia] llamará a la API propia
/// (RAG + herramientas). El prototipo usa [SimulatedPrudencia].
abstract class PrudenciaEngine {
  Future<PrudenciaReply> answer(String question, {required Weights weights, required CostParams costParams});
}

/// Prudencia simulada con reglas. Nunca inventa datos: usa el planificador y
/// la calculadora de la propia app, cita la fuente y dice cuando no sabe.
class SimulatedPrudencia implements PrudenciaEngine {
  const SimulatedPrudencia();

  static final Source _secretaria = Source(
    label: 'Secretaría Distrital de Movilidad',
    url: 'https://www.movilidadbogota.gov.co',
    checkedOn: sampleCheckedOn,
  );

  static final Source _transmilenio = Source(
    label: 'TransMilenio S.A.',
    url: 'https://www.transmilenio.gov.co',
    checkedOn: sampleCheckedOn,
  );

  static final Source _datosAbiertos = Source(
    label: 'Datos Abiertos Bogotá',
    url: 'https://datosabiertos.bogota.gov.co',
    checkedOn: sampleCheckedOn,
  );

  static final Source _appEstimate = Source(
    label: 'Estimación del comparador Callejero (valores de ejemplo)',
    checkedOn: sampleCheckedOn,
  );

  @override
  Future<PrudenciaReply> answer(String question, {required Weights weights, required CostParams costParams}) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final q = normalize(question);
    final places = _findPlaces(q);

    bool has(List<String> words) => words.any(q.contains);

    // 1. Trámites, normas y seguridad vial: remitir a la entidad competente.
    if (has(['pico y placa', 'multa', 'comparendo', 'soat', 'licencia', 'tramite', 'revision tecnico', 'accidente'])) {
      return PrudenciaReply(
        text: 'Ese tema depende de normas y trámites que cambian con frecuencia. '
            'No quiero darte una respuesta desactualizada: consulta directamente la información oficial.',
        claimType: ClaimType.unknown,
        sources: [_secretaria],
        actions: [
          PrudenciaAction(label: 'Ir a la Secretaría de Movilidad', kind: PrudenciaActionKind.openLink, icon: Icons.open_in_new, url: _secretaria.url),
        ],
      );
    }

    // 2. Rutas entre dos lugares conocidos: usar el planificador.
    if (places.length >= 2) {
      final o = places[0];
      final d = places[1];
      final options = const TripPlanner().plan(o, d, weights).where((x) => x.viable).take(4).toList();
      return PrudenciaReply(
        text: 'Comparé formas de ir de ${o.name} a ${d.name}. Son estimaciones del prototipo, '
            'ordenadas según tus prioridades. ${options.first.mode.label} queda primero.',
        claimType: ClaimType.estimate,
        cards: [
          for (final opt in options)
            ReplyCard(
              title: opt.mode.label,
              icon: opt.mode.icon,
              lines: [
                '${formatMinutes(opt.minutes)} · ${opt.costCop == 0 ? 'sin costo' : formatCop(opt.costCop)} · ${formatCo2(opt.co2Grams)}',
                opt.reasons.join(' · '),
              ],
            ),
        ],
        sources: [_appEstimate],
        actions: [
          PrudenciaAction(label: 'Abrir en Comparar', kind: PrudenciaActionKind.openPlanner, icon: Icons.alt_route, origin: o, dest: d),
        ],
      );
    }

    // 3. ¿Necesito carro?
    if (has(['necesito carro', 'necesito un carro', 'comprar carro', 'comprar un carro', 'vale la pena', 'cuanto cuesta tener'])) {
      final r = const CostCalculator().compute(costParams);
      final cheaper = r.monthlySavings > 0;
      return PrudenciaReply(
        text: cheaper
            ? 'Con tus supuestos actuales, combinar alternativas te costaría ${formatCop(r.monthlySavings)} menos al mes '
                '(${formatCopShort(r.yearlySavings)} al año) que tener carro. Ajusta los valores en la calculadora para tu caso.'
            : 'Con tus supuestos actuales, tener carro resulta más barato que las alternativas por ${formatCop(-r.monthlySavings)} al mes. '
                'Revisa si el uso que declaraste es realista y compara modelos con criterios iguales.',
        claimType: ClaimType.estimate,
        cards: [
          ReplyCard(title: 'Tener carro', icon: Icons.directions_car, lines: ['${formatCop(r.owningTotal)} al mes', 'Incluye depreciación, seguro, SOAT, impuesto, parqueo, energía y mantenimiento']),
          ReplyCard(title: 'Combinar alternativas', icon: Icons.directions_bus, lines: ['${formatCop(r.alternativesTotal)} al mes', 'TransMilenio, bici, taxi y alquiler ocasional']),
        ],
        sources: [_appEstimate],
        actions: const [
          PrudenciaAction(label: 'Abrir la calculadora', kind: PrudenciaActionKind.openCalculator, icon: Icons.calculate),
          PrudenciaAction(label: 'Ver vehículos', kind: PrudenciaActionKind.openVehicles, icon: Icons.electric_car),
        ],
      );
    }

    // 8. Tiempo real / datos abiertos
    if (has(['tiempo real', 'datos abiertos', 'gtfs'])) {
      return PrudenciaReply(
        text: 'TransMilenio publica datos abiertos de rutas y horarios, y desde noviembre de 2026 también en tiempo real (GTFS Realtime). '
            'Eso permitirá que Callejero muestre tiempos de espera reales en una próxima versión.',
        claimType: ClaimType.fact,
        sources: [sampleArticles.first.source, _transmilenio],
        actions: const [
          PrudenciaAction(label: 'Leer la noticia', kind: PrudenciaActionKind.openArticle, icon: Icons.article, articleId: 'gtfs-rt'),
        ],
      );
    }

    // 4. Carga eléctrica
    if (has(['punto de carga', 'puntos de carga', 'cargar', 'electrolinera', 'cargador'])) {
      return PrudenciaReply(
        text: 'En el mapa de infraestructura puedes ver puntos de carga con su fuente y fecha. '
            'En este prototipo los puntos son de ejemplo; en la versión final vendrán de operadores y bases abiertas.',
        claimType: ClaimType.fact,
        cards: const [
          ReplyCard(title: 'Tipos de carga', icon: Icons.ev_station, lines: [
            'AC (lenta): en casa o donde permaneces varias horas.',
            'DC (rápida): para paradas cortas o trayectos largos.',
          ]),
        ],
        sources: [_datosAbiertos],
        actions: const [
          PrudenciaAction(label: 'Ver puntos de carga', kind: PrudenciaActionKind.openMap, icon: Icons.map, infraType: InfraType.charging),
        ],
      );
    }

    // 5. Autonomía
    if (has(['autonomia'])) {
      return PrudenciaReply(
        text: 'La autonomía es la distancia que un vehículo eléctrico recorre con la batería llena. '
            'La cifra declarada se mide en condiciones de laboratorio; en Bogotá la real suele ser menor por la altura, las pendientes, el tráfico y el uso del aire acondicionado.',
        claimType: ClaimType.fact,
        cards: const [
          ReplyCard(title: 'Qué la reduce', icon: Icons.battery_alert, lines: [
            'Pendientes y aceleraciones bruscas',
            'Climatización y carga del vehículo',
            'Velocidades altas en vías rápidas',
          ]),
          ReplyCard(title: 'En el comparador', icon: Icons.info_outline, lines: [
            'Mostramos la autonomía declarada y una estimada para Bogotá (−15 %, factor de ejemplo).',
          ]),
        ],
        sources: [_appEstimate],
        actions: const [
          PrudenciaAction(label: 'Comparar vehículos', kind: PrudenciaActionKind.openVehicles, icon: Icons.compare),
        ],
      );
    }

    // 6. Vehículo eléctrico
    if (has(['electrico', 'electricos', 'ev '])) {
      return PrudenciaReply(
        text: 'Antes de comprar un vehículo eléctrico, primero confirma que lo necesitas; luego revisa estos puntos.',
        claimType: ClaimType.recommendation,
        cards: const [
          ReplyCard(title: 'Antes de comprar', icon: Icons.checklist, lines: [
            '¿Dónde vas a cargar? Casa, trabajo o red pública.',
            'Autonomía real para tus trayectos, no solo la declarada.',
            'Costo total: compra, seguro, energía y mantenimiento.',
            'Garantía de la batería y servicio técnico en Bogotá.',
            'Incentivos y beneficios vigentes en fuentes oficiales.',
          ]),
        ],
        sources: [_secretaria],
        actions: const [
          PrudenciaAction(label: '¿Necesito carro?', kind: PrudenciaActionKind.openCalculator, icon: Icons.calculate),
          PrudenciaAction(label: 'Comparar vehículos', kind: PrudenciaActionKind.openVehicles, icon: Icons.electric_car),
          PrudenciaAction(label: 'Puntos de carga', kind: PrudenciaActionKind.openMap, icon: Icons.ev_station, infraType: InfraType.charging),
        ],
      );
    }

    // 7. Emisiones / contaminación
    if (has(['contamina', 'emision', 'co2', 'ambiente', 'aire', 'espacio'])) {
      return PrudenciaReply(
        text: 'Caminar y pedalear no emiten directamente. El transporte público reparte sus emisiones entre muchos pasajeros; '
            'el carro con una sola persona es la opción que más emite y más espacio ocupa por pasajero.',
        claimType: ClaimType.estimate,
        cards: const [
          ReplyCard(title: 'Emisiones por pasajero y km (estimado)', icon: Icons.eco, lines: [
            'Caminar y bicicleta: 0 g',
            'Transporte público: ~45 g',
            'Carro eléctrico: ~25 g',
            'Taxi o plataforma: ~150 g',
            'Carro a gasolina con 1 persona: ~190 g',
          ]),
        ],
        sources: [_appEstimate],
        actions: const [
          PrudenciaAction(label: 'Lo que no vemos: espacio', kind: PrudenciaActionKind.openArticle, icon: Icons.article, articleId: 'espacio'),
          PrudenciaAction(label: 'Comparar un trayecto', kind: PrudenciaActionKind.openPlanner, icon: Icons.alt_route),
        ],
      );
    }

    // 9. Bicicleta
    if (has(['bici', 'bicicleta', 'ciclorruta', 'pedalear'])) {
      return PrudenciaReply(
        text: 'La bicicleta suele ser la opción más rápida en trayectos de 3 a 10 km en la ciudad. '
            'Busca ciclorrutas, evita vías con tráfico pesado y usa cicloparqueaderos vigilados.',
        claimType: ClaimType.recommendation,
        actions: const [
          PrudenciaAction(label: 'Ver ciclorrutas', kind: PrudenciaActionKind.openMap, icon: Icons.route, infraType: InfraType.bikeLane),
          PrudenciaAction(label: 'Rutas de la comunidad', kind: PrudenciaActionKind.openCommunity, icon: Icons.groups),
        ],
      );
    }

    // Ruta genérica sin lugares reconocidos
    if (has(['como llego', 'llegar', 'ruta', 'recorrido', 'sin carro', 'sin usar carro'])) {
      return PrudenciaReply(
        text: 'Puedo comparar caminar, bicicleta, transporte público y otras opciones para tu trayecto. '
            'Dime origen y destino (por ejemplo: "de la Universidad Nacional a Usaquén") o ábrelo directamente en Comparar.',
        claimType: ClaimType.recommendation,
        actions: [
          PrudenciaAction(label: 'Abrir el planificador', kind: PrudenciaActionKind.openPlanner, icon: Icons.alt_route, origin: places.isEmpty ? null : places.first),
        ],
      );
    }

    // 10. Sin información suficiente
    return const PrudenciaReply(
      text: 'No tengo información suficiente para responder eso con confianza, y prefiero no inventar. '
          'Puedo ayudarte a comparar un recorrido, calcular si necesitas carro, explicar la autonomía de un eléctrico o mostrarte puntos de carga.',
      claimType: ClaimType.unknown,
    );
  }

  /// Busca lugares conocidos en el texto, en el orden en que aparecen.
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
    'usaquen': ['usaquen'],
    'pnorte': ['portal norte'],
    'psuba': ['suba'],
    'pamericas': ['americas', 'kennedy'],
    'eldorado': ['aeropuerto', 'el dorado'],
    'bolivar': ['plaza de bolivar', 'candelaria'],
  };
}
