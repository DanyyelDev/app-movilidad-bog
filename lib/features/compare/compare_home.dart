import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../avatar/avatar_view.dart';
import '../prudencia/led/prudencia_led.dart';
import '../prudencia/prudencia_ui.dart';
import 'search_screen.dart';

class _T {
  static String hello(String n) => 'Hola, $n';
  static const searchHint = '¿A dónde quieres ir hoy?';
  static const home = 'Casa';
  static const work = 'Trabajo';
  static const notifications = 'Avisos';
  static const week = 'Tu semana';
  static String streak(int w) => w == 1 ? '1 semana de racha' : '$w semanas de racha';
  static String daysOf(int d, int t) => '$d de $t días esta semana';
  static const co2 = 'CO₂ evitado';
  static const money = 'Ahorrado';
  static const active = 'Minutos activos';
  static const streakLost = 'Perdiste la racha, pero no lo que avanzaste. Empecemos otra.';
  static const shortcuts = 'Atajos';
  static const map = 'Mapa';
  static const report = 'Reportar';
  static const calculator = 'Calculadora';
  static const vehicles = 'Comparar vehículos';
  static const vehiclesHint = '¿Piensas en cambiar de vehículo? Mira el costo real primero.';
  static String commitment(String c) => 'Tu reto: $c';
  static String commitmentDays(int d) => '$d de 7 días cumplidos';
  static const setPlace = '¿En qué localidad queda?';
  static const placeNote = 'Guardamos solo la localidad, nunca la dirección.';
  static const noNotices = 'No hay más avisos por hoy.';
  static const avatarA11y = 'Tu personaje. Abre tu perfil';
}

class CompareHomeScreen extends StatelessWidget {
  const CompareHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final p = state.progress;
    final notice = todayNotice(state.user.locality, DateTime.now());
    final target = p.daysTarget;
    final days = p.activeDaysOfWeek(DateTime.now()).length;
    final week = p.week;
    final metaOms = state.config.v('metaActividad');

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: Sp.section),
          children: [
            // Encabezado
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.s, 0),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: _T.avatarA11y,
                    excludeSemantics: true,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.go('/profile'),
                      child: state.avatar != null
                          ? AvatarView(config: state.avatar!, size: 48)
                          : CircleAvatar(radius: 24, backgroundColor: c.limaSuave, child: Icon(Icons.person_rounded, color: c.texto)),
                    ),
                  ),
                  const SizedBox(width: Sp.m),
                  Expanded(child: Text(_T.hello(state.displayName), style: context.tt.headlineSmall, overflow: TextOverflow.ellipsis)),
                  HeaderIconButton(
                    icon: Icons.notifications_rounded,
                    tooltip: _T.notifications,
                    badge: notice.important,
                    onPressed: () => showAppSheet<void>(
                      context,
                      title: _T.notifications,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NoticeBox(text: notice.text, kind: notice.important ? NoticeKind.yellow : NoticeKind.info, margin: EdgeInsets.zero),
                          const SizedBox(height: Sp.s),
                          Text(S.sourceLine(notice.source.label, formatDateNumeric(notice.source.updatedAt)), style: context.meta),
                          const SizedBox(height: Sp.m),
                          Text(_T.noNotices, style: context.meta),
                        ],
                      ),
                    ),
                  ),
                  const PrudenciaHeaderButton(contextLabel: 'Inicio'),
                ],
              ),
            ),
            // Aviso del día (una sola aparición de Prudencia en la pantalla)
            Padding(
              padding: const EdgeInsets.only(top: Sp.m),
              child: PrudenciaAppearance(
                screenKey: 'home',
                message: notice.text,
                important: notice.important,
                tone: notice.important ? AppearanceTone.yellow : AppearanceTone.lime,
                state: notice.important ? PrudenciaState.piensa : PrudenciaState.saluda,
              ),
            ),
            // Buscador
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.l, Sp.margin, 0),
              child: Semantics(
                button: true,
                label: _T.searchHint,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(Rd.card),
                  onTap: () => context.go('/compare/search'),
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: Sp.l),
                    decoration: BoxDecoration(
                      color: c.superficie,
                      borderRadius: BorderRadius.circular(Rd.card),
                      border: Border.all(color: c.bordeCampo, width: 1.5),
                      boxShadow: c.sombra,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: c.texto),
                        const SizedBox(width: Sp.m),
                        Expanded(child: Text(_T.searchHint, style: context.tt.bodyLarge!.copyWith(color: c.textoSuave))),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Casa, Trabajo y recientes
            SizedBox(
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, 0),
                children: [
                  _PlaceChip(label: _T.home, icon: Icons.home_rounded),
                  _PlaceChip(label: _T.work, icon: Icons.work_rounded),
                  for (final id in state.recents)
                    Padding(
                      padding: const EdgeInsets.only(right: Sp.s),
                      child: ActionChip(
                        avatar: const Icon(Icons.history_rounded, size: 18),
                        label: Text(placeById(id).name),
                        onPressed: () => planAndShow(context, state.here, placeById(id)),
                      ),
                    ),
                ],
              ),
            ),
            // Compromiso de El Andén
            if (state.commitment != null) ...[
              const SizedBox(height: Sp.m),
              AppCard(
                stripe: c.anden,
                onTap: () => context.push('/anden/commitment'),
                child: Row(
                  children: [
                    Icon(Icons.flag_rounded, color: c.andenAcento),
                    const SizedBox(width: Sp.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_T.commitment(state.commitment!.choice), style: context.tt.titleMedium),
                          Text(_T.commitmentDays(state.commitmentDays), style: context.meta),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              for (var i = 0; i < 7; i++)
                                Container(
                                  width: 20,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 4),
                                  decoration: BoxDecoration(
                                    color: i < state.commitmentDays ? c.primario : c.fondoSeccion,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            // Tu semana
            SectionTitle(_T.week, action: LinkButton(label: S.seeAll, onPressed: () => context.go('/profile'))),
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      _StreakRing(days: days, target: target),
                      const SizedBox(width: Sp.l),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_T.streak(p.streakWeeks), style: context.tt.titleMedium),
                            Text(_T.daysOf(days, target), style: context.meta),
                            const SizedBox(height: Sp.s),
                            Row(
                              children: [
                                for (var i = 0; i < 7; i++)
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(weekdayInitial(i), style: context.meta),
                                        const SizedBox(height: 2),
                                        Icon(
                                          p.weekMatrix()[i].isNotEmpty ? Icons.circle : Icons.circle_outlined,
                                          size: 14,
                                          color: p.weekMatrix()[i].isNotEmpty ? c.primarioSombra : c.borde,
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (p.streakLost) ...[
                    const SizedBox(height: Sp.m),
                    NoticeBox(text: _T.streakLost, kind: NoticeKind.info, margin: EdgeInsets.zero),
                  ],
                  const Divider(height: Sp.xl),
                  Row(
                    children: [
                      Expanded(child: StatFigure(value: formatKg(week.co2AvoidedG), label: _T.co2, icon: Icons.eco_rounded, size: 22)),
                      Expanded(child: StatFigure(value: formatCopShort(week.moneySavedCOP), label: _T.money, icon: Icons.savings_rounded, size: 22)),
                      Expanded(child: StatFigure(value: '${week.activeMin}/${metaOms.round()}', label: _T.active, icon: Icons.favorite_rounded, size: 22)),
                    ],
                  ),
                ],
              ),
            ),
            // Atajos
            SectionTitle(_T.shortcuts),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
              child: Row(
                children: [
                  Expanded(child: _Shortcut(icon: Icons.map_rounded, label: _T.map, onTap: () => context.go('/compare/map'))),
                  const SizedBox(width: Sp.s),
                  Expanded(child: _Shortcut(icon: Icons.campaign_rounded, label: _T.report, onTap: () => context.go('/compare/report'))),
                  const SizedBox(width: Sp.s),
                  Expanded(child: _Shortcut(icon: Icons.calculate_rounded, label: _T.calculator, onTap: () => context.go('/compare/impact'))),
                ],
              ),
            ),
            const SizedBox(height: Sp.m),
            // Comparar vehículos: secundario, en gris (guía 5.3)
            AppCard(
              color: c.fondoSeccion,
              onTap: () => context.go('/compare/vehicles'),
              child: Row(
                children: [
                  Icon(Icons.directions_car_filled_outlined, color: c.textoSuave),
                  const SizedBox(width: Sp.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_T.vehicles, style: context.tt.titleSmall!.copyWith(color: c.textoSuave)),
                        Text(_T.vehiclesHint, style: context.meta),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.textoSuave),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceChip extends StatelessWidget {
  const _PlaceChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final loc = state.savedPlaces[label];
    return Padding(
      padding: const EdgeInsets.only(right: Sp.s),
      child: ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(loc == null ? '$label · +' : label),
        onPressed: () async {
          if (loc != null) {
            planAndShow(context, state.here, neighborhoodPlace(label, loc));
            return;
          }
          if (!requireAccount(context)) return;
          final picked = await showAppSheet<String>(
            context,
            title: _T.setPlace,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(_T.placeNote, style: context.meta),
                for (final l in localidades) ListTile(title: Text(l), onTap: () => Navigator.of(context).pop(l)),
              ],
            ),
          );
          if (picked != null) state.update(() => state.savedPlaces[label] = picked);
        },
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return AppCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(vertical: Sp.l, horizontal: Sp.s),
      onTap: onTap,
      child: Column(
        children: [
          IconCircle(icon, size: 44, background: c.limaSuave, color: c.texto),
          const SizedBox(height: Sp.s),
          Text(label, textAlign: TextAlign.center, style: context.tt.labelLarge),
        ],
      ),
    );
  }
}

/// Anillo de racha: días cumplidos de la meta semanal.
class _StreakRing extends StatelessWidget {
  const _StreakRing({required this.days, required this.target});

  final int days;
  final int target;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      label: _T.daysOf(days, target),
      excludeSemantics: true,
      child: SizedBox(
        width: 72,
        height: 72,
        child: CustomPaint(
          painter: _RingPainter(math.min(1, days / target), c.primario, c.fondoSeccion),
          child: Center(child: Text('$days/$target', style: context.figure(18))),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track);

  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(5, 5, size.width - 10, size.height - 10);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    if (value > 0) canvas.drawArc(r, -math.pi / 2, math.pi * 2 * value, false, p..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.color != color;
}

/// Atajo para recalcular desde un destino.
void planFrom(BuildContext context, Place destination) => planAndShow(context, AppScope.read(context).here, destination);
