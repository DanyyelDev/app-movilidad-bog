import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';

/// Tarjeta: superficie, borde 1 px, radio 16, sombra única en claro.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(horizontal: Sp.margin),
    this.color,
    this.borderColor,
    this.stripe,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color? color;
  final Color? borderColor;

  /// Franja izquierda de 6 px (tarjetas de ruta).
  final Color? stripe;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    Widget inner = Padding(padding: padding, child: child);
    if (stripe != null) {
      inner = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 6, color: stripe),
            Expanded(child: Padding(padding: padding, child: child)),
          ],
        ),
      );
    }
    final card = Container(
      decoration: BoxDecoration(
        color: color ?? c.superficie,
        borderRadius: BorderRadius.circular(Rd.card),
        border: Border.all(color: borderColor ?? c.borde),
        boxShadow: c.sombra,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Rd.card - 1),
        child: Material(
          type: MaterialType.transparency,
          child: onTap == null ? inner : InkWell(onTap: onTap, child: inner),
        ),
      ),
    );
    return Padding(
      padding: margin,
      child: semanticLabel == null ? card : Semantics(label: semanticLabel, button: onTap != null, child: card),
    );
  }
}

enum NoticeKind { lime, yellow, red, info }

/// Caja de aviso: fondo de color, ícono a la izquierda, texto de contraste.
class NoticeBox extends StatelessWidget {
  const NoticeBox({super.key, required this.text, this.kind = NoticeKind.yellow, this.icon, this.title, this.trailing, this.margin = const EdgeInsets.symmetric(horizontal: Sp.margin)});

  final String text;
  final String? title;
  final NoticeKind kind;
  final IconData? icon;
  final Widget? trailing;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final (bg, fg, ic) = switch (kind) {
      NoticeKind.lime => (c.limaSuave, c.dark ? c.texto : c.titulo, Icons.eco_rounded),
      NoticeKind.yellow => (c.amarilloSuave, c.amarilloTexto, Icons.lightbulb_rounded),
      NoticeKind.red => (c.rojoSuave, c.rojoTexto, Icons.front_hand_rounded),
      NoticeKind.info => (CT.alpha(c.info, 0.12), c.dark ? c.info : c.info, Icons.info_rounded),
    };
    return Padding(
      padding: margin,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Rd.card)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(icon ?? ic, color: fg, size: 22)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) Text(title!, style: context.tt.titleSmall!.copyWith(color: fg, fontWeight: FontWeight.w600)),
                  Text(text, style: context.tt.bodyMedium!.copyWith(color: c.dark ? c.texto : fg)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

/// Título de sección (Montserrat 600, 20/28).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.padding = const EdgeInsets.fromLTRB(Sp.margin, Sp.xl, Sp.s, Sp.s)});

  final String text;
  final Widget? action;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(child: Semantics(header: true, child: Text(text, style: context.tt.headlineSmall))),
            if (action != null) action!,
          ],
        ),
      );
}

/// Sobretítulo (Work Sans 600 12, mayúsculas).
class Overline extends StatelessWidget {
  const Overline(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: context.overline.copyWith(color: color));
}

/// Etiqueta pequeña (tipo de contenido, estado).
class TagLabel extends StatelessWidget {
  const TagLabel(this.text, {super.key, this.background, this.foreground});

  final String text;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: background ?? c.limaSuave, borderRadius: BorderRadius.circular(Rd.field)),
      child: Text(text, style: context.tt.labelSmall!.copyWith(color: foreground ?? (c.dark ? c.texto : c.titulo), fontWeight: FontWeight.w600)),
    );
  }
}

/// Ícono en círculo (cuadrícula de reportes, accesos).
class IconCircle extends StatelessWidget {
  const IconCircle(this.icon, {super.key, this.size = 48, this.color, this.background});

  final IconData icon;
  final double size;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background ?? c.fondoSeccion, shape: BoxShape.circle),
        child: Icon(icon, size: size * 0.5, color: color ?? c.texto),
      ),
    );
  }
}

/// Cifra grande con etiqueta (cierre de viaje, perfil).
class StatFigure extends StatelessWidget {
  const StatFigure({super.key, required this.value, required this.label, this.icon, this.color, this.size = 28});

  final String value;
  final String label;
  final IconData? icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label: $value',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) Icon(icon, color: color ?? context.ct.texto, size: 22),
            Text(value, style: context.figure(size, color: color)),
            Text(label, style: context.meta),
          ],
        ),
      );
}

/// Anuncio (Barlow Condensed 800, mayúsculas, máx. 6 palabras).
class Announcement extends StatelessWidget {
  const Announcement(this.text, {super.key, this.positive = true});

  final String text;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: positive ? c.primario : c.rojo, borderRadius: BorderRadius.circular(Rd.card)),
      child: Text(
        text.toUpperCase(),
        maxLines: 2,
        style: context.announce(size: 28, color: positive ? (c.dark ? const Color(0xFF121A21) : const Color(0xFF4C531E)) : Colors.white),
      ),
    );
  }
}
