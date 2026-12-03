import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../news/article_screen.dart';
import '../widgets/common.dart';

/// Módulo Prudencia: asistente de movilidad. En el prototipo las respuestas
/// son simuladas con reglas y usan los cálculos de la propia app.
class PrudenciaScreen extends StatefulWidget {
  const PrudenciaScreen({super.key, this.initialQuestion});

  final String? initialQuestion;

  @override
  State<PrudenciaScreen> createState() => _PrudenciaScreenState();
}

class _PrudenciaScreenState extends State<PrudenciaScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  static const _suggestions = [
    '¿Cómo llego de la Universidad Nacional a Usaquén?',
    '¿Qué alternativa contamina menos?',
    '¿Realmente necesito un carro?',
    '¿Qué debo saber antes de comprar un vehículo eléctrico?',
    '¿Dónde puedo consultar puntos de carga?',
    '¿Qué significa la autonomía de un vehículo eléctrico?',
  ];

  static const _quick = [
    '¿Qué contamina menos?',
    '¿Necesito carro?',
    'Puntos de carga',
    '¿Qué es la autonomía?',
  ];

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuestion;
    if (q != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _send(q));
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    _input.clear();
    final future = AppScope.read(context).ask(text);
    _scrollToEnd();
    await future;
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _runAction(PrudenciaAction a) {
    final state = AppScope.read(context);
    switch (a.kind) {
      case PrudenciaActionKind.openArticle:
        if (a.articleId != null) openArticle(context, a.articleId!);
        return;
      case PrudenciaActionKind.openLink:
        if (a.url != null) openExternal(context, a.url!);
        return;
      case PrudenciaActionKind.openPlanner:
        Navigator.of(context).pop();
        state.openPlanner(origin: a.origin, dest: a.dest);
      case PrudenciaActionKind.openCalculator:
        Navigator.of(context).pop();
        state.openCompareSub(CompareTabs.calculator);
      case PrudenciaActionKind.openVehicles:
        Navigator.of(context).pop();
        state.openCompareSub(CompareTabs.vehicles);
      case PrudenciaActionKind.openMap:
        Navigator.of(context).pop();
        state.openMap(only: a.infraType);
      case PrudenciaActionKind.openCommunity:
        Navigator.of(context).pop();
        state.goToTab(Tabs.community);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final empty = state.chat.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  CircleIconButton(icon: Icons.close_rounded, tooltip: 'Cerrar', onPressed: () => Navigator.of(context).pop()),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: const BoxDecoration(color: CColors.lime, shape: BoxShape.circle),
                            child: const Center(child: PrudenciaMark(size: 24, color: CColors.onLime)),
                          ),
                          const SizedBox(width: 8),
                          Text('Prudencia', style: display(18)),
                        ],
                      ),
                    ),
                  ),
                  CircleIconButton(
                    icon: empty ? Icons.shield_outlined : Icons.delete_outline_rounded,
                    tooltip: empty ? 'Alcance y límites' : 'Borrar conversación',
                    onPressed: empty ? () => _showLimits(context) : state.clearChat,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  if (empty) _Welcome(suggestions: _suggestions, onTap: _send, onLimits: () => _showLimits(context)),
                  if (!empty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Center(
                        child: Text('Esta conversación no se guarda', style: TextStyle(fontSize: 12, color: CColors.muted)),
                      ),
                    ),
                  for (final m in state.chat)
                    m.fromUser
                        ? _UserBubble(text: m.text)
                        : _PrudenciaBubble(
                            message: m,
                            onAction: _runAction,
                            onRate: (v) => state.rateMessage(m, v),
                          ),
                  if (state.prudenciaTyping)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 10),
                          Text('Prudencia está consultando sus fuentes…', style: TextStyle(color: CColors.muted)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: CColors.bg,
                border: Border(top: BorderSide(color: CColors.line)),
              ),
              padding: const EdgeInsets.only(top: 10, bottom: 12),
              child: Column(
                children: [
                  if (!empty)
                    ChipRow(
                      children: [
                        for (final q in _quick)
                          SelectChip(label: q, selected: false, onTap: state.prudenciaTyping ? () {} : () => _send(q)),
                      ],
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _input,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _send,
                            decoration: InputDecoration(
                              hintText: 'Pregúntale sobre movilidad',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: const BorderSide(color: CColors.line)),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: const BorderSide(color: CColors.line)),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: const BorderSide(color: CColors.lime, width: 1.5)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: 'Enviar',
                          style: IconButton.styleFrom(
                            backgroundColor: CColors.lime,
                            foregroundColor: CColors.onLime,
                            disabledBackgroundColor: CColors.surface2,
                            minimumSize: const Size(52, 52),
                          ),
                          onPressed: state.prudenciaTyping ? null : () => _send(_input.text),
                          icon: const Icon(Icons.arrow_upward_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLimits(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Qué puede y qué no puede hacer', style: display(20)),
              const SizedBox(height: 14),
              const _LimitRow(icon: Icons.check_circle_outline_rounded, color: CColors.lime, text: 'Comparar formas de moverte, explicar conceptos, estimar costos y abrir las herramientas de la app.'),
              const _LimitRow(icon: Icons.block_rounded, color: CColors.danger, text: 'Inventar rutas, tarifas o especificaciones, o reemplazar información oficial sobre normas, trámites o seguridad vial.'),
              const _LimitRow(icon: Icons.verified_outlined, color: CColors.warn, text: 'Cada respuesta indica si es un dato con fuente, una estimación o una recomendación. Ninguna marca influye en lo que dice.'),
              const _LimitRow(icon: Icons.lock_outline_rounded, color: CColors.cyan, text: 'Esta conversación no se guarda en el servidor. En el prototipo las respuestas son simuladas.'),
            ],
          ),
        ),
      ),
    );
  }
}

class _LimitRow extends StatelessWidget {
  const _LimitRow({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(height: 1.45))),
        ],
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.suggestions, required this.onTap, required this.onLimits});

  final List<String> suggestions;
  final ValueChanged<String> onTap;
  final VoidCallback onLimits;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text('Hola, soy Prudencia', style: display(30)),
        const SizedBox(height: 10),
        const Text(
          'Te ayudo a decidir cómo moverte: comparo alternativas, explico conceptos y te digo de dónde sale cada dato. '
          'Si no sé algo, te lo digo.',
          style: TextStyle(fontSize: 15, height: 1.5, color: CColors.muted),
        ),
        const SizedBox(height: 14),
        const SampleDataBanner(text: 'Respuestas simuladas del prototipo, con datos de ejemplo.'),
        const SizedBox(height: 24),
        const SectionLabel('Puedes preguntarme'),
        const SizedBox(height: 10),
        for (final s in suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              onTap: () => onTap(s),
              child: Row(
                children: [
                  Expanded(child: Text(s, style: const TextStyle(fontWeight: FontWeight.w500))),
                  const Icon(Icons.arrow_forward_rounded, size: 18, color: CColors.muted),
                ],
              ),
            ),
          ),
        TextButton.icon(
          onPressed: onLimits,
          icon: const Icon(Icons.shield_outlined, size: 18),
          label: const Text('Qué puede y qué no puede hacer'),
        ),
      ],
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: CColors.lime,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(6),
          ),
        ),
        child: Text(text, style: const TextStyle(color: CColors.onLime, fontSize: 15, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

class _PrudenciaBubble extends StatelessWidget {
  const _PrudenciaBubble({required this.message, required this.onAction, required this.onRate});

  final ChatMessage message;
  final ValueChanged<PrudenciaAction> onAction;
  final ValueChanged<bool> onRate;

  @override
  Widget build(BuildContext context) {
    final r = message.reply!;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: CColors.surface,
        border: Border.all(color: CColors.line),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PrudenciaMark(size: 18, color: CColors.lime),
              const SizedBox(width: 6),
              const Text('Prudencia', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: CColors.muted)),
              const Spacer(),
              _ClaimPill(type: r.claimType),
            ],
          ),
          const SizedBox(height: 10),
          Text(r.text, style: const TextStyle(fontSize: 15, height: 1.5)),
          for (var i = 0; i < r.cards.length; i++)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: CColors.surface2,
                borderRadius: BorderRadius.circular(CRadius.tile),
                border: Border.all(color: i == 0 && r.claimType == ClaimType.estimate && r.cards.length > 2 ? CColors.lime : CColors.line),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (r.cards[i].icon != null) ...[
                    Icon(r.cards[i].icon, size: 20, color: i == 0 ? CColors.lime : CColors.text),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.cards[i].title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        for (final l in r.cards[i].lines)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(l, style: const TextStyle(fontSize: 12.5, color: CColors.muted, height: 1.4)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (r.sources.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final s in r.sources) SourceLine(s),
          ],
          if (r.actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < r.actions.length; i++)
                  i == 0
                      ? FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: CColors.text,
                            foregroundColor: CColors.bg,
                            minimumSize: const Size(0, 42),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => onAction(r.actions[i]),
                          icon: Icon(r.actions[i].icon, size: 18),
                          label: Text(r.actions[i].label),
                        )
                      : OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42), shape: const StadiumBorder()),
                          onPressed: () => onAction(r.actions[i]),
                          icon: Icon(r.actions[i].icon, size: 18),
                          label: Text(r.actions[i].label),
                        ),
              ],
            ),
          ],
          Row(
            children: [
              const Text('¿Te sirvió?', style: TextStyle(fontSize: 12, color: CColors.muted)),
              IconButton(
                tooltip: 'Sí, me sirvió',
                icon: Icon(message.helpful == true ? Icons.thumb_up_rounded : Icons.thumb_up_outlined, size: 18,
                    color: message.helpful == true ? CColors.lime : CColors.muted),
                onPressed: () => onRate(true),
              ),
              IconButton(
                tooltip: 'No me sirvió',
                icon: Icon(message.helpful == false ? Icons.thumb_down_rounded : Icons.thumb_down_outlined, size: 18,
                    color: message.helpful == false ? CColors.warn : CColors.muted),
                onPressed: () => onRate(false),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClaimPill extends StatelessWidget {
  const _ClaimPill({required this.type});

  final ClaimType type;

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      ClaimType.fact => CColors.lime,
      ClaimType.estimate => CColors.warn,
      ClaimType.recommendation => CColors.cyan,
      ClaimType.unknown => CColors.danger,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(12)),
      child: Text(type.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
