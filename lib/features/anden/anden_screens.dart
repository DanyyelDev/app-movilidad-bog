import 'dart:async';

import 'package:flutter/material.dart';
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
import '../../core/widgets/chips.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../compare/search_screen.dart';
import '../prudencia/led/prudencia_led.dart';

class _T {
  static const title = 'El Andén';
  static const subtitle = 'Museo de memoria sobre la calle';
  static const activate = 'Escanea el código de la entrada para activar el Modo Andén.';
  static const scan = 'Escanear código QR';
  static const welcome = '¡Bienvenida, bienvenido a El Andén! Recorre las cinco zonas y escanea los códigos.';
  static const zones = 'Zonas del museo';
  static String stamps(int n) => '$n de 5 sellos';
  static const experiences = 'Experiencias';
  static const external = 'Puntos externos';
  static const contributions = 'Tus aportes';
  static const noCar = 'Llegué sin carro';
  static const noCarDone = 'Sello «Llegué sin carro» obtenido';
  static const noCarNote = 'Se registra automáticamente si cierras un viaje sostenible hasta el museo. En la muestra también puedes declararlo.';
  static const exit = 'Salir del museo';
  static const howToGet = 'Cómo llegar al museo';
  static const visited = 'Visitada';
  // Escáner
  static const scanTitle = 'Escanear código';
  static const scanHint = 'Apunta al código QR de la pieza';
  static const scanSim = 'Muestra: la cámara está simulada. Toca un código de ejemplo o escribe el código impreso.';
  static const manual = 'Código impreso';
  static const go = 'Abrir';
  static const unknown = 'No reconocemos ese código. Revisa que esté completo.';
  static const examples = 'Códigos de ejemplo';
  // Experiencia
  static const listen = 'Escuchar audio';
  static const pause = 'Pausar';
  static String audio(int s) => 'Audio de ${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')} (simulado)';
  static const didYouKnow = '¿Sabías que…?';
  static const results = 'Así respondió la gente';
  static const yourAnswer = 'Tu respuesta';
  static const write = 'Escribe aquí';
  static const anonymous = 'Publicar como anónimo';
  static const keep = 'Conservar este aporte aunque borre mi cuenta';
  static const sendContribution = 'Enviar al archivo';
  static const sent = 'Tu aporte quedó en el archivo colectivo. ¡Gracias!';
  static const register = 'Inscribirme (simulado)';
  static const registered = 'Inscripción registrada';
  static const notFound = 'Esta experiencia no existe o ya no está disponible.';
  static const stampNew = 'Nuevo sello';
  // Compromiso
  static const commitTitle = 'Antes de irte';
  static const commitQ = '¿Qué te comprometes a probar los próximos 7 días?';
  static const reminder = 'Recordármelo (máximo una notificación al día)';
  static const commit = 'Me comprometo';
  static const skip = 'Salir sin compromiso';
  static const committed = 'Tu reto quedó en tu inicio. ¡Vamos!';
  static String progress(int d) => '$d de 7 días cumplidos';
}

class AndenHomeScreen extends StatelessWidget {
  const AndenHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final stampsN = AndenZone.values.where((z) => state.stamps.containsKey(z.name)).length;
    final inside = andenExperiences.where((e) => !e.external).toList();
    final ext = andenExperiences.where((e) => e.external).toList();
    final onAnden = c.sobreAnden;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: c.anden,
        foregroundColor: onAnden,
        title: const Text(_T.title),
        actions: [IconButton(tooltip: _T.scan, icon: const Icon(Icons.qr_code_scanner_rounded), onPressed: () => context.push('/anden/scan'))],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          Container(
            color: c.anden,
            padding: const EdgeInsets.only(bottom: Sp.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.m),
            child: Text(_T.subtitle, style: context.tt.bodyMedium!.copyWith(color: CT.alpha(onAnden, 0.8))),
          ),
          if (!state.andenMode)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_T.activate, style: context.tt.bodyLarge),
                  const SizedBox(height: Sp.m),
                  PrimaryButton(label: _T.scan, icon: Icons.qr_code_scanner_rounded, onPressed: () => context.push('/anden/scan')),
                  LinkButton(label: _T.howToGet, icon: Icons.directions_rounded, onPressed: () => planAndShow(context, state.here, placeById('anden'))),
                ],
              ),
            )
          else
            AppCard(
              color: c.superficie,
              child: Row(
                children: [
                  PrudenciaLed(state: PrudenciaState.saluda, size: 48),
                  const SizedBox(width: Sp.m),
                  Expanded(child: Text(_T.welcome, style: context.tt.bodyMedium)),
                ],
              ),
            ),
          // Mapa de zonas
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.xl, Sp.margin, Sp.s),
            child: Row(children: [
              Expanded(child: Semantics(header: true, child: Text(_T.zones, style: context.tt.titleLarge!.copyWith(color: onAnden)))),
              Text(_T.stamps(stampsN), style: context.meta.copyWith(color: onAnden)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: Wrap(
              spacing: Sp.s,
              runSpacing: Sp.s,
              children: [
                for (final z in AndenZone.values)
                  Semantics(
                    label: '${z.label}${state.stamps.containsKey(z.name) ? ', sello obtenido' : ''}',
                    excludeSemantics: true,
                    child: Container(
                      width: 104,
                      padding: const EdgeInsets.all(Sp.m),
                      decoration: BoxDecoration(
                        color: state.stamps.containsKey(z.name) ? c.andenAcento : CT.alpha(onAnden, 0.1),
                        borderRadius: BorderRadius.circular(Rd.card),
                        border: Border.all(color: CT.alpha(onAnden, 0.3)),
                      ),
                      child: Column(
                        children: [
                          Icon(z.icon, color: state.stamps.containsKey(z.name) ? c.anden : onAnden, size: 30),
                          const SizedBox(height: Sp.xs),
                          Text(z.label, textAlign: TextAlign.center, style: context.tt.labelMedium!.copyWith(color: state.stamps.containsKey(z.name) ? c.anden : onAnden)),
                          if (state.stamps.containsKey(z.name)) Icon(Icons.verified_rounded, size: 16, color: c.anden),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
              ],
            ),
          ),
          SectionTitle(_T.experiences),
          for (final e in inside) _ExpTile(e: e),
          SectionTitle(_T.external),
          for (final e in ext) _ExpTile(e: e),
          if (state.contributions.isNotEmpty) ...[
            SectionTitle(_T.contributions),
            for (final cn in state.contributions.take(5))
              AppCard(
                margin: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('«${cn.text}»', style: context.tt.bodyMedium),
                    Text('${cn.anonymous ? 'Anónimo' : state.displayName} · ${formatDateNumeric(cn.at)}', style: context.meta),
                  ],
                ),
              ),
          ],
          const SizedBox(height: Sp.l),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [Icon(Icons.no_crash_rounded, color: c.texto), const SizedBox(width: Sp.s), Expanded(child: Text(_T.noCar, style: context.tt.titleMedium))]),
                const SizedBox(height: Sp.xs),
                Text(_T.noCarNote, style: context.meta),
                const SizedBox(height: Sp.s),
                if (state.stamps.containsKey('sin-carro'))
                  TagLabel(_T.noCarDone)
                else
                  SecondaryButton(label: _T.noCar, onPressed: () => state.update(() => state.stamps['sin-carro'] = DateTime.now())),
              ],
            ),
          ),
          if (state.andenMode)
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.l, Sp.margin, 0),
              child: PrimaryButton(label: _T.exit, icon: Icons.logout_rounded, onPressed: () => context.push('/anden/commitment')),
            ),
        ],
      ),
    );
  }
}

class _ExpTile extends StatelessWidget {
  const _ExpTile({required this.e});

  final AndenExperience e;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final visited = state.visitedExperiences.contains(e.qrId);
    return AppCard(
      margin: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.s),
      onTap: () => context.push('/anden/exp/${e.qrId}'),
      child: Row(
        children: [
          IconCircle(e.zone.icon, size: 40, background: c.anden, color: c.sobreAnden),
          const SizedBox(width: Sp.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Overline(e.zone.label),
                Text(e.name, style: context.tt.titleSmall),
              ],
            ),
          ),
          if (visited) Tooltip(message: _T.visited, child: Icon(Icons.check_circle_rounded, color: c.verdeProfundo)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Escáner (simulado: la cámara requiere un paquete nativo)
// ---------------------------------------------------------------------------

class AndenScanScreen extends StatefulWidget {
  const AndenScanScreen({super.key});

  @override
  State<AndenScanScreen> createState() => _AndenScanScreenState();
}

class _AndenScanScreenState extends State<AndenScanScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _line = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  final _code = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!reduceMotion(context)) _line.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _line.dispose();
    _code.dispose();
    super.dispose();
  }

  void _open(String raw) {
    final code = raw.trim().toLowerCase();
    final state = AppScope.read(context);
    if (code == andenEntryQr) {
      state.enterAnden();
      context.pushReplacement('/anden');
      return;
    }
    if (experienceByQr(code) != null) {
      if (!state.andenMode && !experienceByQr(code)!.external) state.enterAnden();
      context.pushReplacement('/anden/exp/$code');
      return;
    }
    setState(() => _error = _T.unknown);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.scanTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          Semantics(
            label: _T.scanHint,
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFF0E1116), borderRadius: BorderRadius.circular(Rd.card)),
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(border: Border.all(color: c.primario, width: 3), borderRadius: BorderRadius.circular(Rd.card)),
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _line,
                      builder: (_, __) => Align(
                        alignment: Alignment(0, -0.55 + 1.1 * _line.value),
                        child: Container(width: 190, height: 2, color: c.primario),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: Sp.l,
                      child: Text(_T.scanHint, textAlign: TextAlign.center, style: context.tt.bodyMedium!.copyWith(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: Sp.m),
          NoticeBox(text: _T.scanSim, kind: NoticeKind.info, margin: EdgeInsets.zero),
          const SizedBox(height: Sp.m),
          Text(_T.examples, style: context.tt.titleSmall),
          const SizedBox(height: Sp.s),
          Wrap(
            spacing: Sp.s,
            runSpacing: Sp.s,
            children: [
              ActionChip(avatar: const Icon(Icons.qr_code_2_rounded, size: 18), label: const Text('Entrada'), onPressed: () => _open(andenEntryQr)),
              for (final e in andenExperiences.take(6))
                ActionChip(avatar: const Icon(Icons.qr_code_2_rounded, size: 18), label: Text(e.name, overflow: TextOverflow.ellipsis), onPressed: () => _open(e.qrId)),
            ],
          ),
          const SizedBox(height: Sp.l),
          TextField(
            controller: _code,
            textInputAction: TextInputAction.go,
            onSubmitted: _open,
            decoration: InputDecoration(labelText: _T.manual, errorText: _error, hintText: 'presente-mapa'),
          ),
          const SizedBox(height: Sp.m),
          PrimaryButton(label: _T.go, onPressed: () => _open(_code.text)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ficha de experiencia
// ---------------------------------------------------------------------------

class AndenExperienceScreen extends StatefulWidget {
  const AndenExperienceScreen({super.key, required this.qrId});

  final String qrId;

  @override
  State<AndenExperienceScreen> createState() => _AndenExperienceScreenState();
}

class _AndenExperienceScreenState extends State<AndenExperienceScreen> {
  Timer? _audio;
  int _pos = 0;
  final _text = TextEditingController();
  bool _anon = true;
  bool _keep = true;
  bool _newStamp = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final e = experienceByQr(widget.qrId);
      if (e == null) return;
      final state = AppScope.read(context);
      final had = state.stamps.containsKey(e.zone.name);
      if (!state.visitedExperiences.contains(e.qrId)) state.visitExperience(e);
      if (!had && state.stamps.containsKey(e.zone.name) && !e.external) setState(() => _newStamp = true);
    });
  }

  @override
  void dispose() {
    _audio?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _toggleAudio(int total) {
    if (_audio != null) {
      _audio!.cancel();
      setState(() => _audio = null);
      return;
    }
    if (_pos >= total) _pos = 0;
    setState(() {
      _audio = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        setState(() => _pos++);
        if (_pos >= total) {
          t.cancel();
          setState(() => _audio = null);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final e = experienceByQr(widget.qrId);
    if (e == null) return Scaffold(appBar: AppBar(), body: ErrorState(message: _T.notFound, onRetry: () => context.go('/anden')));
    final state = AppScope.of(context);
    final c = context.ct;
    final answer = state.andenAnswers[e.qrId];

    return Scaffold(
      appBar: AppBar(title: Text(e.zone.label)),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          if (_newStamp) ...[
            AppCard(
              margin: EdgeInsets.zero,
              color: c.andenAcento,
              borderColor: Colors.transparent,
              child: Row(children: [
                Icon(Icons.verified_rounded, color: c.anden),
                const SizedBox(width: Sp.s),
                Expanded(child: Text('${_T.stampNew}: ${e.zone.label}', style: context.announce(size: 22, color: c.anden))),
              ]),
            ),
            const SizedBox(height: Sp.m),
          ],
          Overline(e.external ? 'Punto externo · ${e.zone.label}' : e.zone.label, color: c.andenAcento),
          const SizedBox(height: Sp.xs),
          Semantics(header: true, child: Text(e.name, style: context.tt.headlineMedium)),
          const SizedBox(height: Sp.m),
          Text(e.text, style: context.tt.bodyLarge),
          if (e.audioSeconds > 0) ...[
            const SizedBox(height: Sp.l),
            AppCard(
              margin: EdgeInsets.zero,
              child: Row(
                children: [
                  IconButton.filled(
                    tooltip: _audio == null ? _T.listen : _T.pause,
                    onPressed: () => _toggleAudio(e.audioSeconds),
                    icon: Icon(_audio == null ? Icons.play_arrow_rounded : Icons.pause_rounded),
                  ),
                  const SizedBox(width: Sp.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_T.audio(e.audioSeconds), style: context.meta),
                        const SizedBox(height: Sp.xs),
                        LinearProgressIndicator(value: _pos / e.audioSeconds, color: c.andenAcento, backgroundColor: c.fondoSeccion),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (e.fact != null) ...[
            const SizedBox(height: Sp.l),
            NoticeBox(title: _T.didYouKnow, text: e.fact!, kind: e.kind == 'aire' ? NoticeKind.info : NoticeKind.yellow, icon: e.kind == 'aire' ? Icons.air_rounded : Icons.lightbulb_rounded, margin: EdgeInsets.zero),
          ],
          // Módulo de participación
          if (e.question != null) ...[
            const SizedBox(height: Sp.l),
            Text(e.question!, style: context.tt.titleMedium),
            const SizedBox(height: Sp.s),
            if (answer == null)
              for (var i = 0; i < e.options.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Sp.s),
                  child: SecondaryButton(label: e.options[i], onPressed: () => state.answerAnden(e.qrId, i)),
                )
            else ...[
              Text(_T.results, style: context.tt.titleSmall),
              const SizedBox(height: Sp.s),
              _Results(options: e.options, votes: [for (var i = 0; i < e.options.length; i++) e.sampleVotes[i] + (i == answer ? 1 : 0)], mine: answer),
            ],
          ],
          // Testimonio, propuesta o archivo
          if (e.kind == 'testimonio' || e.kind == 'propuesta' || e.kind == 'archivo') ...[
            const SizedBox(height: Sp.l),
            TextField(controller: _text, maxLines: 4, maxLength: 500, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: _T.write)),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text(_T.anonymous), value: _anon, onChanged: (v) => setState(() => _anon = v)),
            if (_anon) CheckboxListTile(contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: const Text(_T.keep), value: _keep, onChanged: (v) => setState(() => _keep = v ?? true)),
            PrimaryButton(
              label: _T.sendContribution,
              icon: Icons.archive_rounded,
              onPressed: _text.text.trim().isEmpty
                  ? null
                  : () {
                      if (!_anon && !requireAccount(context)) return;
                      state.addContribution(Contribution(kind: e.kind, text: _text.text.trim(), anonymous: _anon, at: DateTime.now(), keepIfDeleted: _anon && _keep));
                      _text.clear();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.sent)));
                    },
            ),
          ],
          if (e.kind == 'agenda') ...[
            const SizedBox(height: Sp.l),
            PrimaryButton(
              label: state.dialogRegistrations.contains(e.qrId) ? _T.registered : _T.register,
              icon: Icons.event_available_rounded,
              onPressed: state.dialogRegistrations.contains(e.qrId)
                  ? null
                  : () {
                      if (!requireAccount(context)) return;
                      state.update(() => state.dialogRegistrations.add(e.qrId));
                    },
            ),
          ],
          const SizedBox(height: Sp.xl),
          SecondaryButton(label: S.askPrudencia, icon: Icons.chat_rounded, onPressed: () => context.go('/prudencia')),
          LinkButton(label: _T.scan, icon: Icons.qr_code_scanner_rounded, onPressed: () => context.pushReplacement('/anden/scan')),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.options, required this.votes, required this.mine});

  final List<String> options;
  final List<int> votes;
  final int mine;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final total = votes.fold<int>(0, (s, v) => s + v);
    return Column(
      children: [
        for (var i = 0; i < options.length; i++)
          Semantics(
            label: '${options[i]}: ${(votes[i] * 100 / total).round()} %${i == mine ? ', ${_T.yourAnswer}' : ''}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.only(bottom: Sp.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(options[i], style: context.tt.bodyMedium!.copyWith(fontWeight: i == mine ? FontWeight.w700 : null))),
                    Text('${(votes[i] * 100 / total).round()} %', style: context.figure(14)),
                  ]),
                  const SizedBox(height: 2),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(value: votes[i] / total, minHeight: 12, color: i == mine ? c.andenAcento : c.textoSuave, backgroundColor: c.fondoSeccion),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Compromiso de salida (7 días)
// ---------------------------------------------------------------------------

class AndenCommitmentScreen extends StatefulWidget {
  const AndenCommitmentScreen({super.key});

  @override
  State<AndenCommitmentScreen> createState() => _AndenCommitmentScreenState();
}

class _AndenCommitmentScreenState extends State<AndenCommitmentScreen> {
  late String? _choice = AppScope.read(context).commitment?.choice;
  bool _reminder = true;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.commitTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          Row(children: [
            PrudenciaLed(state: PrudenciaState.saluda, size: 96),
            const SizedBox(width: Sp.m),
            Expanded(child: Text(_T.commitQ, style: context.tt.headlineSmall)),
          ]),
          if (state.commitment != null) ...[
            const SizedBox(height: Sp.m),
            TagLabel('${state.commitment!.choice} · ${_T.progress(state.commitmentDays)}'),
          ],
          const SizedBox(height: Sp.l),
          Wrap(
            spacing: Sp.s,
            runSpacing: Sp.s,
            children: [for (final (label, icon) in commitmentChoices) AppChip(large: true, label: label, icon: icon, selected: _choice == label, onTap: () => setState(() => _choice = label))],
          ),
          const SizedBox(height: Sp.m),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text(_T.reminder), value: _reminder, onChanged: (v) => setState(() => _reminder = v)),
          const SizedBox(height: Sp.l),
          PrimaryButton(
            label: _T.commit,
            icon: Icons.flag_rounded,
            onPressed: _choice == null
                ? null
                : () {
                    state.setCommitment(_choice!, reminder: _reminder);
                    state.exitAnden();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.committed)));
                    context.go('/compare');
                  },
          ),
          const SizedBox(height: Sp.s),
          SecondaryButton(
            label: _T.skip,
            onPressed: () {
              state.exitAnden();
              context.go('/compare');
            },
          ),
          const SizedBox(height: Sp.m),
          Text(S.sourceLine('El Andén', formatDateNumeric(sampleDate)), style: context.meta.copyWith(color: c.textoSuave)),
        ],
      ),
    );
  }
}

// Hoja rápida de El Andén reutilizable desde otras pantallas.
Future<void> showAndenInfo(BuildContext context) => showAppSheet<void>(
      context,
      title: _T.title,
      child: Text(_T.subtitle, style: context.tt.bodyMedium),
    );
