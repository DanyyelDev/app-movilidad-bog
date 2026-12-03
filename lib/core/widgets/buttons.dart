import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../a11y/motion.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

/// Botón principal (guía 3.4): fondo primario, texto sobrePrimario, alto 52,
/// radio 16 y borde inferior de 4 px; al presionar baja 4 px en 100 ms.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.expand = true});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onPressed == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final enabled = widget.onPressed != null;
    final bg = enabled ? c.primario : c.fondoSeccion;
    final fg = enabled ? c.sobrePrimario : c.textoSuave;
    final dur = motion(context, 100);
    final pressed = _down && !reduceMotion(context);
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[Icon(widget.icon, color: fg, size: 20), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: context.tt.labelLarge!.copyWith(color: fg),
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: Padding(
        padding: EdgeInsets.only(top: pressed ? 4 : 0),
        child: AnimatedContainer(
          duration: dur,
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(Rd.button),
            border: Border(bottom: BorderSide(color: enabled && !pressed ? c.primarioSombra : Colors.transparent, width: 4)),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(Rd.button),
              focusColor: CT.alpha(c.info, 0.3),
              onTapDown: (_) => _set(true),
              onTapUp: (_) => _set(false),
              onTapCancel: () => _set(false),
              onTap: enabled
                  ? () {
                      HapticFeedback.selectionClick();
                      widget.onPressed!();
                    }
                  : null,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14), child: content),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón secundario: fondoSeccion, borde 2 px, píldora, alto 48.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.icon, this.expand = true});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? OutlinedButton(onPressed: onPressed, child: Text(label, textAlign: TextAlign.center))
        : OutlinedButton.icon(onPressed: onPressed, icon: Icon(icon, size: 20), label: Text(label, textAlign: TextAlign.center));
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Botón de texto: color enlace, subrayado.
class LinkButton extends StatelessWidget {
  const LinkButton({super.key, required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => icon == null
      ? TextButton(onPressed: onPressed, child: Text(label))
      : TextButton.icon(onPressed: onPressed, icon: Icon(icon, size: 18), label: Text(label));
}

/// Botón circular de 44 × 44 para encabezados.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed, this.badge = false});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          style: IconButton.styleFrom(backgroundColor: c.fondoSeccion, minimumSize: const Size(44, 44)),
          icon: Icon(icon, color: c.texto),
        ),
        if (badge)
          Positioned(
            right: 8,
            top: 8,
            child: ExcludeSemantics(
              child: Container(width: 9, height: 9, decoration: BoxDecoration(color: c.rojo, shape: BoxShape.circle)),
            ),
          ),
      ],
    );
  }
}
