import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/app_state.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/benefit_icons.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/map_view.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../prudencia/led/prudencia_led.dart';
import '../prudencia/prudencia_ui.dart';

class _T {
  static const title = 'Tus opciones';
  static const showMap = 'Ver mapa';
  static const hideMap = 'Ocultar mapa';
  static const edit = 'Editar';
  static const sustainable = 'La más sostenible';
  static const fastest = 'La más rápida';
  static const howCalc = '¿Cómo lo calculamos?';
  static const howCalcIntro = 'Usamos valores de configuración publicados por la Secretaría. Los marcados como ejemplo se reemplazan por los oficiales.';
  static const impractical = 'Poco práctica para este trayecto';
  static String transfers(int n) => n == 0 ? 'Sin transbordos' : (n == 1 ? '1 transbordo' : '$n transbordos');
  static const noPlan = 'Aún no has comparado un viaje';
  static const noPlanText = 'Elige a dónde quieres ir y te mostramos tus opciones.';
  static const search = 'Buscar destino';
  static const computing = 'Comparando opciones…';
  static const cached = 'Resultados guardados en el teléfono: pueden no reflejar el tráfico de ahora.';
  static const steps = 'Paso a paso';
  static const benefits = 'Frente a ir en carro';
  static const moneySaved = 'Ahorras';
  static const co2 = 'CO₂ evitado';
  static const active = 'Min. activos';
  static const recovered = 'Min. recuperados';
  static const go = 'Ir con esta opción';
  static const saveRoute = 'Guardar ruta';
  static const unsave = 'Quitar de guardados';
  static const shareCopied = 'Copiamos el resumen del viaje para que lo compartas.';
  static const notFound = 'Esta opción ya no está disponible. Vuelve a comparar.';
  static const tipFallback = 'Revisa el detalle de cada opción antes de salir.';
  static const carSummary = 'En carro no sumas a la racha, pero te mostramos su costo y emisiones para que compares.';
  static const time = 'Tiempo';
  static const cost = 'Costo';
  static const emissions = 'CO₂ por persona';
}

/// Consejo de Prudencia con cifras calculadas (no frases genéricas).
String prudenciaTip(TripPlan plan) {
  TripOption? car;
  for (final o in plan.options) {
    if (o.mode == TravelMode.car) car = o;
  }
  final best = plan.options.where((o) => o.mostSustainable).firstOrNull ?? plan.options.first;
  if (car == null || best.mode == TravelMode.car) return _T.tipFallback;
  final dt = car.durationMin - best.durationMin;
  final money = best.benefits.moneySavedCOP;
  final time = dt > 0 ? 'llegas ${formatMinutes(dt)} antes' : (dt == 0 ? 'tardas lo mismo' : 'tardas ${formatMinutes(-dt)} más');
  return '${best.mode.label}: ahorras ${formatCop(money)}, $time y evitas ${formatCo2(best.benefits.co2AvoidedG)} frente al carro.';
}

Future<void> showHowWeCalculate(BuildContext context) {
  final cfg = AppScope.read(context).config;
  const keys = ['tarifaTransporte', 'costoKmCarro', 'parqueoViaje', 'feCarro', 'feTransporte', 'ocupCarro', 'velCaminar', 'velBici', 'velTransporte', 'velCarroPico', 'esperaTransporte'];
  return showAppSheet<void>(
    context,
    title: _T.howCalc,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_T.howCalcIntro, style: context.tt.bodyMedium),
        const SizedBox(height: Sp.m),
        Text('Beneficio = valor en carro − valor de la opción\nCO₂ = distancia × factor de emisión ÷ ocupación', style: context.tt.bodySmall!.copyWith(fontFamily: 'monospace')),
        const SizedBox(height: Sp.m),
        for (final k in keys)
          Builder(builder: (_) {
            final item = cfg.item(k);
            return ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(item.label),
              subtitle: Text('${item.source} · ${formatDateNumeric(item.updatedAt)}${item.example ? ' · ${S.example}' : ''}'),
              trailing: Text('${formatDecimal(item.value, item.value == item.value.roundToDouble() ? 0 : 2)} ${item.unit}', style: context.figure(14)),
            );
          }),
      ],
    ),
  );
}

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _loading = true;
  bool _map = false;
  String? _planId;

  void _simulateLoad(String planId) {
    if (_planId == planId) return;
    _planId = planId;
    _loading = true;
    Future<void>.delayed(const Duration(milliseconds: 550), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final plan = state.lastPlan;
    final c = context.ct;
    if (plan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(_T.title)),
        body: EmptyState(icon: Icons.alt_route_rounded, title: _T.noPlan, text: _T.noPlanText, actionLabel: _T.search, onAction: () => context.go('/compare/search')),
      );
    }
    _simulateLoad(plan.planId);
    final selected = plan.options.first;

    return Scaffold(
      appBar: AppBar(
        title: Text('${plan.origin.name} → ${plan.destination.name}', overflow: TextOverflow.ellipsis),
        actions: [PrudenciaHeaderButton(contextLabel: 'Viaje a ${plan.destination.name}')],
      ),
      body: _loading
          ? const LoadingSkeleton(message: _T.computing)
          : ListView(
              padding: const EdgeInsets.only(bottom: Sp.section),
              children: [
                if (state.offline) ...[
                  const SizedBox(height: Sp.s),
                  NoticeBox(text: _T.cached, kind: NoticeKind.info),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.s, 0),
                  child: Row(
                    children: [
                      Expanded(child: Text(_summary(plan, context), style: context.meta)),
                      LinkButton(label: _T.edit, icon: Icons.tune_rounded, onPressed: () => context.go('/compare/search')),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _map = !_map),
                      icon: Icon(_map ? Icons.expand_less_rounded : Icons.map_rounded),
                      label: Text(_map ? _T.hideMap : _T.showMap),
                    ),
                  ),
                ),
                if (_map)
                  CallejeroMap(
                    height: 220,
                    lines: [for (final o in plan.options.reversed) MapLine(points: o.path, color: o.mode.color(c), width: o == selected ? 6 : 3)],
                    pins: [
                      MapPin(point: plan.origin.point, icon: Icons.trip_origin_rounded, color: c.texto, label: plan.origin.name),
                      MapPin(point: plan.destination.point, icon: Icons.place_rounded, color: c.rojo, label: plan.destination.name),
                    ],
                  ),
                const SizedBox(height: Sp.s),
                PrudenciaAppearance(screenKey: 'results', message: prudenciaTip(plan), state: PrudenciaState.saluda),
                for (final e in plan.excluded) ...[
                  const SizedBox(height: Sp.s),
                  NoticeBox(text: e, kind: NoticeKind.info, icon: Icons.info_outline_rounded),
                ],
                const SizedBox(height: Sp.m),
                for (final o in plan.options) _OptionCard(plan: plan, option: o),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
                  child: LinkButton(label: _T.howCalc, icon: Icons.help_outline_rounded, onPressed: () => showHowWeCalculate(context)),
                ),
              ],
            ),
    );
  }

  String _summary(TripPlan p, BuildContext context) {
    final parts = <String>[
      switch (p.timeMode) {
        TimeMode.now => 'Salir ahora',
        TimeMode.departAt => 'Salir a las ${p.time!.format(context)}',
        TimeMode.arriveBy => 'Llegar a las ${p.time!.format(context)}',
      },
      if (p.filters.withKids) 'con niños',
      if (p.filters.reducedMobility) 'movilidad reducida',
      if (p.filters.avoidHills) 'sin subidas',
    ];
    return parts.join(' · ');
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.plan, required this.option});

  final TripPlan plan;
  final TripOption option;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final o = option;
    final label = [
      o.mode.label,
      formatMinutes(o.durationMin),
      o.costCOP == 0 ? S.free : formatCop(o.costCOP),
      '${formatCo2(o.co2g)} de CO₂',
      if (o.mostSustainable) _T.sustainable,
      if (o.fastest) _T.fastest,
      if (!o.practical) _T.impractical,
    ].join(', ');
    return AppCard(
      margin: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.m),
      stripe: o.mode.color(c),
      semanticLabel: label,
      onTap: () => context.go('/compare/results/${o.optionId}'),
      child: Opacity(
        opacity: o.practical ? 1 : 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (o.mostSustainable || o.fastest)
              Padding(
                padding: const EdgeInsets.only(bottom: Sp.s),
                child: Wrap(
                  spacing: 6,
                  children: [
                    if (o.mostSustainable) TagLabel(_T.sustainable),
                    if (o.fastest) TagLabel(_T.fastest, background: c.amarilloSuave, foreground: c.dark ? c.texto : c.amarilloTexto),
                  ],
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconCircle(o.mode.icon, size: 44, color: o.mode.color(c), background: CT.alpha(o.mode.color(c), 0.14)),
                const SizedBox(width: Sp.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.mode.label, style: context.tt.titleMedium),
                      Text('${_T.transfers(o.transfers)} · ${formatKm(o.km)}', style: context.meta),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatMinutes(o.durationMin), style: context.figure(22)),
                    Text(o.costCOP == 0 ? S.free : formatCop(o.costCOP), style: context.meta),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Sp.s),
            Row(
              children: [
                BenefitIcons(benefits: o.benefits),
                const Spacer(),
                Text('${formatCo2(o.co2g)} CO₂', style: context.meta),
              ],
            ),
            for (final w in o.warnings) ...[
              const SizedBox(height: Sp.s),
              NoticeBox(text: w, kind: NoticeKind.yellow, icon: Icons.warning_amber_rounded, margin: EdgeInsets.zero),
            ],
            if (!o.practical) ...[
              const SizedBox(height: Sp.s),
              Text(_T.impractical, style: context.tt.bodySmall!.copyWith(color: c.rojoTexto, fontWeight: FontWeight.w600)),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Detalle de una opción
// ---------------------------------------------------------------------------

class OptionDetailScreen extends StatelessWidget {
  const OptionDetailScreen({super.key, required this.optionId});

  final String optionId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final plan = state.lastPlan;
    final o = plan?.option(optionId);
    final c = context.ct;
    if (plan == null || o == null) {
      return Scaffold(appBar: AppBar(), body: ErrorState(message: _T.notFound, onRetry: () => context.go('/compare/search')));
    }
    final saved = state.isRouteSaved(plan, o);
    final b = o.benefits;
    final isCar = o.mode == TravelMode.car;
    final tip = isCar
        ? _T.carSummary
        : (o.mode == TravelMode.bicycle || o.mode == TravelMode.combined)
            ? 'Usa la ciclorruta y lleva luces si sales después de las 6 p. m.'
            : o.mode == TravelMode.walk
                ? 'Camina por calles iluminadas y con andén amplio.'
                : 'Ten lista tu tarjeta TuLlave con saldo para el pasaje de ${formatCop(state.config.v('tarifaTransporte'))}.';

    return Scaffold(
      appBar: AppBar(
        title: Text(o.mode.label),
        actions: [PrudenciaHeaderButton(contextLabel: '${o.mode.label} a ${plan.destination.name}')],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          CallejeroMap(
            height: 200,
            margin: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, 0),
            lines: [MapLine(points: o.path, color: o.mode.color(c), width: 6)],
            pins: [
              MapPin(point: plan.origin.point, icon: Icons.trip_origin_rounded, color: c.texto, label: plan.origin.name),
              MapPin(point: plan.destination.point, icon: Icons.place_rounded, color: c.rojo, label: plan.destination.name),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.l, Sp.margin, 0),
            child: Row(
              children: [
                Expanded(child: StatFigure(value: formatMinutes(o.durationMin), label: _T.time, icon: Icons.schedule_rounded)),
                Expanded(child: StatFigure(value: o.costCOP == 0 ? S.free : formatCop(o.costCOP), label: _T.cost, icon: Icons.payments_rounded)),
                Expanded(child: StatFigure(value: formatCo2(o.co2g), label: _T.emissions, icon: Icons.cloud_rounded)),
              ],
            ),
          ),
          if (!isCar) ...[
            SectionTitle(_T.benefits),
            AppCard(
              color: c.limaSuave,
              borderColor: Colors.transparent,
              child: Row(
                children: [
                  Expanded(child: StatFigure(value: formatCopShort(b.moneySavedCOP), label: _T.moneySaved, icon: Icons.savings_rounded, size: 22)),
                  Expanded(child: StatFigure(value: formatCo2(b.co2AvoidedG), label: _T.co2, icon: Icons.eco_rounded, size: 22)),
                  Expanded(
                    child: StatFigure(
                      value: b.activeMin > 0 ? '${b.activeMin}' : '${b.timeRecoveredMin}',
                      label: b.activeMin > 0 ? _T.active : _T.recovered,
                      icon: b.activeMin > 0 ? Icons.favorite_rounded : Icons.hourglass_bottom_rounded,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: Sp.m),
          NoticeBox(text: tip, kind: NoticeKind.yellow, icon: Icons.lightbulb_rounded),
          for (final w in o.warnings) ...[
            const SizedBox(height: Sp.s),
            NoticeBox(text: w, kind: NoticeKind.yellow, icon: Icons.warning_amber_rounded),
          ],
          SectionTitle(_T.steps),
          for (var i = 0; i < o.legs.length; i++)
            _LegTile(leg: o.legs[i], last: i == o.legs.length - 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.xl, Sp.margin, 0),
            child: Column(
              children: [
                PrimaryButton(
                  label: _T.go,
                  icon: Icons.navigation_rounded,
                  onPressed: () {
                    final trip = state.startTrip(plan, o);
                    context.push('/compare/trip/${trip.tripId}');
                  },
                ),
                const SizedBox(height: Sp.s),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: saved ? _T.unsave : _T.saveRoute,
                        icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        onPressed: () {
                          if (!requireAccount(context)) return;
                          state.toggleSavedRoute(plan, o);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved ? S.routeRemoved : S.routeSaved)));
                        },
                      ),
                    ),
                    const SizedBox(width: Sp.s),
                    Expanded(
                      child: SecondaryButton(
                        label: S.share,
                        icon: Icons.share_rounded,
                        onPressed: () {
                          Clipboard.setData(ClipboardData(
                            text: 'CALLEJERO · ${plan.origin.name} → ${plan.destination.name}: ${o.mode.label}, ${formatMinutes(o.durationMin)}, '
                                '${o.costCOP == 0 ? S.free : formatCop(o.costCOP)}.',
                          ));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.shareCopied)));
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegTile extends StatelessWidget {
  const _LegTile({required this.leg, required this.last});

  final Leg leg;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final color = leg.mode.color(c);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                IconCircle(leg.mode.icon, size: 36, color: color, background: CT.alpha(color, 0.14)),
                if (!last) Expanded(child: Container(width: 3, color: CT.alpha(color, 0.4))),
              ],
            ),
            const SizedBox(width: Sp.m),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: Sp.l, top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(leg.instruction, style: context.tt.bodyLarge),
                    if (leg.detail != null) Text(leg.detail!, style: context.meta),
                  ],
                ),
              ),
            ),
            Padding(padding: const EdgeInsets.only(top: 8), child: Text(formatMinutes(leg.minutes), style: context.meta)),
          ],
        ),
      ),
    );
  }
}
