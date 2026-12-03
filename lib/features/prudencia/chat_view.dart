import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../l10n/strings.dart';
import '../compare/route_planner.dart';
import 'engine.dart';
import 'led/prudencia_led.dart';

/// Ejecuta una acción de una respuesta de Prudencia.
void runPrudenciaAction(BuildContext context, PrudenciaAction a, {bool inSheet = false}) {
  final state = AppScope.read(context);
  final router = GoRouter.of(context);
  void close() {
    if (inSheet) Navigator.of(context).pop();
  }

  switch (a.kind) {
    case PrudenciaActionKind.openLink:
      if (a.url != null) launchUrl(Uri.parse(a.url!), mode: LaunchMode.externalApplication);
    case PrudenciaActionKind.save:
      if (a.origin != null && a.dest != null) {
        final plan = RoutePlanner().plan(origin: a.origin!, destination: a.dest!, filters: state.filters);
        final best = plan.options.firstWhere((o) => o.mostSustainable);
        if (!state.isRouteSaved(plan, best)) state.toggleSavedRoute(plan, best);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.routeSaved)));
      }
    case PrudenciaActionKind.openCompare:
      close();
      if (a.origin != null && a.dest != null) {
        state.setPlan(RoutePlanner().plan(origin: a.origin!, destination: a.dest!, filters: state.filters));
        router.go('/compare/results');
      } else {
        router.go('/compare/search');
      }
    case PrudenciaActionKind.openMap:
      close();
      router.go('/compare/map${a.layer == null ? '' : '?layer=${a.layer!.name}'}');
    case PrudenciaActionKind.openVehicles:
      close();
      router.go('/compare/vehicles');
    case PrudenciaActionKind.openImpact:
      close();
      router.go('/compare/impact');
    case PrudenciaActionKind.openArticle:
      close();
      router.go('/news/${a.articleId}');
  }
}

/// Conversación con Prudencia (pestaña y hoja inferior).
class PrudenciaChat extends StatefulWidget {
  const PrudenciaChat({super.key, this.contextLabel, this.initialQuestion, this.inSheet = false, this.scrollController});

  final String? contextLabel;
  final String? initialQuestion;
  final bool inSheet;
  final ScrollController? scrollController;

  @override
  State<PrudenciaChat> createState() => _PrudenciaChatState();
}

class _PrudenciaChatState extends State<PrudenciaChat> {
  final _input = TextEditingController();
  late final ScrollController _scroll = widget.scrollController ?? ScrollController();

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuestion;
    if (q != null) WidgetsBinding.instance.addPostFrameCallback((_) => _send(q));
  }

  @override
  void dispose() {
    _input.dispose();
    if (widget.scrollController == null) _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    _input.clear();
    final f = AppScope.read(context).ask(text, contextLabel: widget.contextLabel);
    _toEnd();
    await f;
    _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        }
      });

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(Sp.margin, 8, Sp.margin, 16),
            children: [
              // Cartel de bienvenida.
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  PrudenciaLed(state: state.prudenciaTyping ? PrudenciaState.piensa : PrudenciaState.saluda, size: 96),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(S.prudenciaHello(state.displayName), style: context.tt.headlineSmall!.copyWith(color: c.tituloMarca)),
                        const SizedBox(height: 4),
                        Text(S.prudenciaIntro, style: context.tt.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              if (widget.contextLabel != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(S.prudenciaContext(widget.contextLabel!), style: context.meta),
                ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in S.prudenciaSuggestions)
                    ActionChip(
                      label: Text(s),
                      onPressed: state.prudenciaTyping ? null : () => _send(s),
                      backgroundColor: c.limaSuave,
                      side: BorderSide(color: c.dark ? c.primario : c.titulo, width: 1.5),
                      shape: const StadiumBorder(),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final m in state.chat) m.fromUser ? _UserBubble(m.text) : _ReplyBubble(m, inSheet: widget.inSheet),
              if (state.prudenciaTyping)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const PrudenciaLed(state: PrudenciaState.piensa, size: 44),
                      const SizedBox(width: 8),
                      Text(S.prudenciaThinking, style: context.meta),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(color: c.superficieElevada, border: Border(top: BorderSide(color: c.borde))),
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _send,
                    decoration: InputDecoration(hintText: S.prudenciaHint),
                  ),
                ),
                IconButton(
                  tooltip: S.voiceTooltip,
                  icon: const Icon(Icons.mic_rounded),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.voiceSoon))),
                ),
                IconButton.filled(
                  tooltip: S.send,
                  style: IconButton.styleFrom(backgroundColor: c.primario, foregroundColor: c.sobrePrimario, minimumSize: const Size(48, 48)),
                  onPressed: state.prudenciaTyping ? null : () => _send(_input.text),
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: c.fondoSeccion,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomLeft: Radius.circular(16), bottomRight: Radius.circular(4)),
        ),
        child: Text(text, style: context.tt.bodyMedium),
      ),
    );
  }
}

class _ReplyBubble extends StatelessWidget {
  const _ReplyBubble(this.m, {required this.inSheet});

  final ChatMessage m;
  final bool inSheet;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final r = m.reply;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.limaSuave,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(16), bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(S.prudencia, style: context.tt.labelMedium!.copyWith(fontWeight: FontWeight.w600)),
              const Spacer(),
              if (r != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: c.superficie, borderRadius: BorderRadius.circular(Rd.field)),
                  child: Text(r.claim.label, style: context.tt.labelSmall),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(m.text, style: context.tt.bodyMedium),
          if (r != null) ...[
            for (final card in r.cards)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.superficie,
                  borderRadius: BorderRadius.circular(Rd.card),
                  border: Border.all(color: card.highlight ? (c.dark ? c.primario : c.titulo) : c.borde, width: card.highlight ? 2 : 1),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (card.icon != null) ...[Icon(card.icon, size: 22, color: c.texto), const SizedBox(width: 10)],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(card.title, style: context.tt.titleSmall!.copyWith(fontWeight: FontWeight.w600)),
                          for (final l in card.lines) Text(l, style: context.tt.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            for (final s in r.sources)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(S.sourceLine(s.label, formatDateNumeric(s.updatedAt)), style: context.meta),
              ),
            if (r.actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final a in r.actions)
                      OutlinedButton.icon(
                        onPressed: () => runPrudenciaAction(context, a, inSheet: inSheet),
                        icon: Icon(a.icon, size: 18),
                        label: Text(a.label),
                      ),
                  ],
                ),
              ),
            Row(
              children: [
                Text(S.wasUseful, style: context.meta),
                IconButton(
                  tooltip: S.useful,
                  icon: Icon(m.helpful == true ? Icons.thumb_up_rounded : Icons.thumb_up_outlined, size: 20),
                  onPressed: () => AppScope.read(context).update(() => m.helpful = true),
                ),
                IconButton(
                  tooltip: S.notUseful,
                  icon: Icon(m.helpful == false ? Icons.thumb_down_rounded : Icons.thumb_down_outlined, size: 20),
                  onPressed: () => AppScope.read(context).update(() => m.helpful = false),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Fuente de la configuración visible para la persona (sdmPhone, etc.).
String prudenciaChannel() => S.sdmChannel(sdmPhone);
