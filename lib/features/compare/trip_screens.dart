import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/a11y/motion.dart';
import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/map_view.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../avatar/avatar_view.dart';
import '../prudencia/led/prudencia_led.dart';

class _T {
  static const inProgress = 'Viaje en curso';
  static const next = 'Siguiente indicación';
  static String remaining(String t) => 'Faltan $t aprox.';
  static const finish = 'Terminé';
  static const report = 'Reportar';
  static const cancel = 'Cancelar viaje';
  static const cancelQ = '¿Cancelar el viaje? No se registrará.';
  static const keep = 'Seguir';
  static const simulated = 'Muestra: el avance se simula. En la versión final usa tu ubicación.';
  static const noTrip = 'No hay un viaje en curso';
  static const toHome = 'Volver a Comparar';
  static const skip = 'Saltar';
  static String great(String n) => '¡Bien hecho, $n!';
  static const carDone = 'Viaje registrado';
  static const money = 'Ahorrado';
  static const co2 = 'CO₂ evitado';
  static const active = 'Min. activos';
  static String streak(int w) => w == 1 ? 'Racha: 1 semana' : 'Racha: $w semanas';
  static const dayAdded = '¡Sumaste un día a tu racha!';
  static const dayAlready = 'Hoy ya sumaste tu día. Este viaje cuenta en tus beneficios.';
  static const limit = 'Llegaste al máximo de viajes del día que suman a la racha.';
  static String consecutive(int d, String mode) => '$d días seguidos en $mode';
  static const newItem = '¡Nuevo coleccionable!';
  static const shareAchievement = 'Compartir logro';
  static const publish = 'Publicar recorrido';
  static const done = 'Listo';
  static const copied = 'Copiamos tu logro para que lo compartas.';
  static const carText = 'Este viaje no suma a la racha. Así fue en números:';
  static const cost = 'Costo';
  static const emissions = 'CO₂ emitido';
  static const time = 'Tiempo';
  static const tryNext = 'La próxima vez, compara antes de salir: hay opciones que te ahorran dinero.';
}

/// Último cierre de viaje (para la pantalla de celebración).
TripResult? lastTripResult;

String collectibleName(String id) {
  final parts = id.split(':');
  final key = parts.length > 1 ? parts[1] : id;
  switch (parts.first) {
    case 'bg':
      return 'Fondo ${backgroundUnlocks.firstWhere((b) => b.$1 == key, orElse: () => (key, key, 0.0)).$2}';
    case 'outfit':
      return outfitUnlocks.firstWhere((o) => o.$1 == key, orElse: () => (key, key, 0)).$2;
    case 'stamp':
      return key == 'sin-carro' ? 'Sello «Llegué sin carro»' : 'Sello de la zona ${AndenZone.values.byName(key).label}';
    case 'badge':
      return badgeDefs.firstWhere((b) => b.$1 == key, orElse: () => (key, key)).$2;
  }
  return id;
}

class TripScreen extends StatefulWidget {
  const TripScreen({super.key, required this.tripId});

  final String tripId;

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  int _leg = 0;
  int _elapsed = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Simulación: cada 3 s avanza un minuto del viaje.
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      final o = AppScope.read(context).currentOption;
      if (o == null || !mounted) return;
      setState(() {
        _elapsed = math.min(o.durationMin, _elapsed + 1);
        var acc = 0;
        for (var i = 0; i < o.legs.length; i++) {
          acc += o.legs[i].minutes;
          if (_elapsed < acc) {
            _leg = i;
            break;
          }
          _leg = o.legs.length - 1;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final o = state.currentOption;
    final trip = state.currentTrip;
    final c = context.ct;
    if (o == null || trip == null || trip.tripId != widget.tripId) {
      return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.route_rounded, title: _T.noTrip, text: '', actionLabel: _T.toHome, onAction: () => context.go('/compare')));
    }
    final leg = o.legs[_leg];
    final plan = state.lastPlan;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmCancel(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(_T.inProgress),
          leading: IconButton(tooltip: _T.cancel, icon: const Icon(Icons.close_rounded), onPressed: () => _confirmCancel(context)),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: Sp.section),
          children: [
            if (plan != null)
              CallejeroMap(
                height: 240,
                margin: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, 0),
                lines: [MapLine(points: o.path, color: o.mode.color(c), width: 6)],
                pins: [
                  MapPin(point: o.path[(o.path.length - 1) * _elapsed ~/ math.max(1, o.durationMin)], icon: o.mode.icon, color: o.mode.color(c), label: 'Vas aquí'),
                  MapPin(point: plan.destination.point, icon: Icons.place_rounded, color: c.rojo, label: plan.destination.name),
                ],
              ),
            const SizedBox(height: Sp.m),
            AppCard(
              stripe: leg.mode.color(c),
              child: Semantics(
                liveRegion: true,
                child: Row(
                  children: [
                    Icon(leg.mode.icon, size: 36, color: leg.mode.color(c)),
                    const SizedBox(width: Sp.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Overline(_T.next),
                          Text(leg.instruction, style: context.tt.titleMedium),
                          if (leg.detail != null) Text(leg.detail!, style: context.meta),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Sp.m),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_T.remaining(formatMinutes(math.max(0, o.durationMin - _elapsed))), style: context.figure(22)),
                  const SizedBox(height: Sp.s),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: _elapsed / math.max(1, o.durationMin), minHeight: 10, color: c.primario, backgroundColor: c.fondoSeccion),
                  ),
                  const SizedBox(height: Sp.s),
                  Text(_T.simulated, style: context.meta),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.xl, Sp.margin, 0),
              child: Column(
                children: [
                  PrimaryButton(
                    label: _T.finish,
                    icon: Icons.flag_rounded,
                    onPressed: () {
                      lastTripResult = state.finishTrip();
                      if (state.settings.haptics) HapticFeedback.mediumImpact();
                      context.pushReplacement('/compare/trip/${widget.tripId}/done');
                    },
                  ),
                  const SizedBox(height: Sp.s),
                  SecondaryButton(label: _T.report, icon: Icons.campaign_rounded, onPressed: () => context.go('/compare/report')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: const Text(_T.cancelQ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text(_T.keep)),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text(_T.cancel)),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      AppScope.read(context).cancelTrip();
      context.go('/compare');
    }
  }
}

// ---------------------------------------------------------------------------
// Cierre del viaje: celebración (≈2 s, se puede saltar)
// ---------------------------------------------------------------------------

class TripDoneScreen extends StatefulWidget {
  const TripDoneScreen({super.key, required this.tripId});

  final String tripId;

  @override
  State<TripDoneScreen> createState() => _TripDoneScreenState();
}

class _TripDoneScreenState extends State<TripDoneScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _confetti = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000));
  bool _celebrating = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final r = lastTripResult;
      if (r == null || !r.celebrate || reduceMotion(context)) {
        setState(() => _celebrating = false);
        return;
      }
      _confetti.forward().whenComplete(() {
        if (mounted) setState(() => _celebrating = false);
      });
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final r = lastTripResult;
    final c = context.ct;
    if (r == null || r.trip.tripId != widget.tripId) {
      return Scaffold(appBar: AppBar(), body: EmptyState(icon: Icons.route_rounded, title: _T.noTrip, text: '', actionLabel: _T.toHome, onAction: () => context.go('/compare')));
    }
    final t = r.trip;
    if (!r.celebrate) return _CarSummary(trip: t);

    final streakMsg = r.dayAdded ? _T.dayAdded : (t.countsForStreak ? _T.dayAlready : _T.limit);
    return Scaffold(
      backgroundColor: c.fondoNatural,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(Sp.margin),
              children: [
                const SizedBox(height: Sp.l),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (state.avatar != null) AvatarView(config: state.avatar!, size: 130),
                    const SizedBox(width: Sp.s),
                    PrudenciaLed(state: PrudenciaState.celebra, size: 120),
                  ],
                ),
                const SizedBox(height: Sp.l),
                Semantics(
                  liveRegion: true,
                  child: Text(_T.great(state.displayName), textAlign: TextAlign.center, style: context.celebration(size: 34, color: c.titulo)),
                ),
                const SizedBox(height: Sp.s),
                Text('${t.mode.label} · ${t.originName} → ${t.destName}', textAlign: TextAlign.center, style: context.meta),
                const SizedBox(height: Sp.l),
                AppCard(
                  margin: EdgeInsets.zero,
                  child: Row(
                    children: [
                      Expanded(child: StatFigure(value: formatCopShort(t.benefits.moneySavedCOP), label: _T.money, icon: Icons.savings_rounded, size: 22)),
                      Expanded(child: StatFigure(value: formatCo2(t.benefits.co2AvoidedG), label: _T.co2, icon: Icons.eco_rounded, size: 22)),
                      Expanded(child: StatFigure(value: '${t.benefits.activeMin}', label: _T.active, icon: Icons.favorite_rounded, size: 22)),
                    ],
                  ),
                ),
                const SizedBox(height: Sp.m),
                AppCard(
                  margin: EdgeInsets.zero,
                  stripe: c.primario,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_T.streak(r.streakWeeks), style: context.tt.titleMedium),
                      Text(streakMsg, style: context.tt.bodyMedium),
                      if (r.consecutiveDays >= 2) Text(_T.consecutive(r.consecutiveDays, t.mode.label.toLowerCase()), style: context.meta),
                    ],
                  ),
                ),
                for (final id in r.newCollectibles) ...[
                  const SizedBox(height: Sp.m),
                  AppCard(
                    margin: EdgeInsets.zero,
                    color: c.amarilloSuave,
                    borderColor: Colors.transparent,
                    child: Row(
                      children: [
                        if (id.startsWith('bg:')) BackgroundSwatch(id: id.substring(3), size: 56) else Icon(Icons.workspace_premium_rounded, size: 40, color: c.dark ? c.amarillo : c.amarilloTexto),
                        const SizedBox(width: Sp.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_T.newItem, style: context.announce(size: 22)),
                              Text(collectibleName(id), style: context.tt.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: Sp.xl),
                PrimaryButton(label: _T.done, onPressed: () => context.go('/compare')),
                const SizedBox(height: Sp.s),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: _T.shareAchievement,
                        icon: Icons.share_rounded,
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: 'Hoy fui en ${t.mode.label.toLowerCase()} y evité ${formatCo2(t.benefits.co2AvoidedG)} de CO₂ con CALLEJERO.'));
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.copied)));
                        },
                      ),
                    ),
                    const SizedBox(width: Sp.s),
                    Expanded(
                      child: SecondaryButton(
                        label: _T.publish,
                        icon: Icons.public_rounded,
                        onPressed: () {
                          if (!requireAccount(context)) return;
                          context.go('/community/new?trip=${t.tripId}');
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (_celebrating) ...[
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _confetti,
                    builder: (_, __) => CustomPaint(painter: ConfettiPainter(_confetti.value, [c.primario, c.amarillo, c.rojo, c.info, c.verdeProfundo])),
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: TextButton(
                  onPressed: () {
                    _confetti.stop();
                    setState(() => _celebrating = false);
                  },
                  child: Text(_T.skip),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CarSummary extends StatelessWidget {
  const _CarSummary({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(_T.carDone), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          Text(_T.carText, style: context.tt.bodyLarge),
          const SizedBox(height: Sp.l),
          AppCard(
            margin: EdgeInsets.zero,
            child: Row(
              children: [
                Expanded(child: StatFigure(value: formatCop(trip.costCOP), label: _T.cost, icon: Icons.payments_rounded, size: 20)),
                Expanded(child: StatFigure(value: formatCo2(trip.co2g), label: _T.emissions, icon: Icons.cloud_rounded, size: 20)),
                Expanded(child: StatFigure(value: formatMinutes(trip.durationMin), label: _T.time, icon: Icons.schedule_rounded, size: 20)),
              ],
            ),
          ),
          const SizedBox(height: Sp.m),
          NoticeBox(text: _T.tryNext, kind: NoticeKind.info, margin: EdgeInsets.zero),
          const SizedBox(height: Sp.xl),
          PrimaryButton(label: _T.done, onPressed: () => context.go('/compare')),
          const SizedBox(height: Sp.s),
          SecondaryButton(label: S.askPrudencia, icon: Icons.chat_rounded, onPressed: () => context.go('/prudencia')),
        ],
      ),
    );
  }
}

/// Confeti en colores de marca. Cae y se desvanece.
class ConfettiPainter extends CustomPainter {
  ConfettiPainter(this.t, this.colors);

  final double t;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(7);
    final fade = t < 0.75 ? 1.0 : (1 - (t - 0.75) / 0.25);
    for (var i = 0; i < 70; i++) {
      final x0 = r.nextDouble() * size.width;
      final speed = 0.6 + r.nextDouble() * 0.8;
      final y = -20 + (size.height * 0.9) * t * speed + r.nextDouble() * 40;
      final x = x0 + math.sin(t * 6 + i) * 18;
      final paint = Paint()..color = CT.alpha(colors[i % colors.length], fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 8 + i);
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -7, 8, 14), const Radius.circular(2)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) => oldDelegate.t != t;
}
