import 'package:flutter/material.dart';

import '../../core/data/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../l10n/strings.dart';
import 'chat_view.dart';
import 'led/prudencia_led.dart';

/// Abre el chat de Prudencia en una hoja inferior con el contexto de la
/// pantalla de origen (ruta, artículo, vehículo).
Future<void> showPrudenciaSheet(BuildContext context, {String? contextLabel, String? question}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (ctx, controller) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: PrudenciaChat(contextLabel: contextLabel, initialQuestion: question, inSheet: true, scrollController: controller),
      ),
    ),
  );
}

/// Ícono de Prudencia del encabezado (44 dp): abre la hoja con el contexto.
class PrudenciaHeaderButton extends StatelessWidget {
  const PrudenciaHeaderButton({super.key, this.contextLabel});

  final String? contextLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Tooltip(
      message: S.askPrudencia,
      child: Semantics(
        button: true,
        label: S.askPrudencia,
        excludeSemantics: true,
        child: Material(
          color: c.dark ? c.superficie : const Color(0xFF121A21),
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showPrudenciaSheet(context, contextLabel: contextLabel),
            child: const SizedBox(width: 44, height: 44, child: Center(child: PrudenciaLed(state: PrudenciaState.reposo, size: 34))),
          ),
        ),
      ),
    );
  }
}

/// Aparición de Prudencia en contexto (guía 6.2): una por pantalla, siempre
/// cerrable, mensajes de máximo dos líneas con datos reales.
class PrudenciaAppearance extends StatelessWidget {
  const PrudenciaAppearance({
    super.key,
    required this.screenKey,
    required this.message,
    this.state = PrudenciaState.saluda,
    this.important = false,
    this.tone = AppearanceTone.lime,
    this.margin = const EdgeInsets.symmetric(horizontal: Sp.margin),
    this.action,
  });

  final String screenKey;
  final String message;
  final PrudenciaState state;
  final bool important;
  final AppearanceTone tone;
  final EdgeInsets margin;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (!app.showAppearance(screenKey, important: important)) return const SizedBox.shrink();
    final c = context.ct;
    final (bg, fg) = switch (tone) {
      AppearanceTone.lime => (c.limaSuave, c.texto),
      AppearanceTone.yellow => (c.amarilloSuave, c.dark ? c.texto : c.amarilloTexto),
      AppearanceTone.red => (c.rojoSuave, c.dark ? c.texto : c.rojoTexto),
    };
    return Padding(
      padding: margin,
      child: Semantics(
        container: true,
        label: '${PrudenciaLed.defaultLabel(state)}: $message',
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Rd.card)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: PrudenciaLed(state: state, size: 48)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      child: Text(message, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.tt.bodyMedium!.copyWith(color: fg)),
                    ),
                    if (action != null) action!,
                  ],
                ),
              ),
              IconButton(
                tooltip: S.close,
                icon: Icon(Icons.close_rounded, color: c.textoSuave),
                onPressed: () => app.dismissAppearance(screenKey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum AppearanceTone { lime, yellow, red }
