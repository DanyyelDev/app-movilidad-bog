import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'avatar_model.dart';

/// Dibuja el avatar «Ciudadano Callejero» por capas a partir de su
/// configuración. Ilustración plana, sin degradados (guía 3.5).
class AvatarView extends StatelessWidget {
  const AvatarView({super.key, required this.config, this.size = 96, this.showBackground = true, this.semanticLabel});

  final AvatarConfig config;
  final double size;
  final bool showBackground;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final badge = config.support != Support.none;
    return Semantics(
      image: true,
      label: semanticLabel ?? 'Avatar${badge ? ' con ${config.support.label.toLowerCase()}' : ''}',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipOval(
                child: CustomPaint(painter: _AvatarPainter(config, showBackground)),
              ),
            ),
            if (badge && size >= 56)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.34,
                  height: size * 0.34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0943B5),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: math.max(1.5, size * 0.025)),
                  ),
                  child: Icon(config.support.icon, color: Colors.white, size: size * 0.2),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AvatarPainter extends CustomPainter {
  _AvatarPainter(this.c, this.bg);

  final AvatarConfig c;
  final bool bg;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    if (bg) paintBackground(canvas, s, c.background);

    final skin = AvatarConfig.skinTones[c.skin];
    final hair = AvatarConfig.hairColors[c.hairColor];
    final shirt = AvatarConfig.shirtColors[c.shirt];
    final ink = const Color(0xFF1E1A17);
    final p = Paint()..isAntiAlias = true;

    final cx = w / 2;
    final headCy = h * 0.42;
    final headW = w * (c.faceShape == 2 ? 0.40 : (c.faceShape == 1 ? 0.36 : 0.40));
    final headH = h * (c.faceShape == 1 ? 0.46 : 0.42);

    // Cabello trasero (largo, trenzas, moño).
    p.color = hair;
    if (c.hairStyle == 3) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, headCy + h * 0.1), width: headW * 1.25, height: headH * 1.25), Radius.circular(w * 0.18)), p);
    } else if (c.hairStyle == 5) {
      for (final dx in [-1.0, 1.0]) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx + dx * headW * 0.55, headCy + h * 0.16), width: w * 0.09, height: h * 0.34), Radius.circular(w * 0.05)), p);
      }
    } else if (c.hairStyle == 4) {
      canvas.drawCircle(Offset(cx, headCy - headH * 0.62), w * 0.1, p);
    }

    // Cuerpo y hombros.
    final bodyW = w * (0.62 + c.build * 0.08);
    final bodyTop = h * 0.7;
    final body = RRect.fromRectAndCorners(
      Rect.fromLTWH(cx - bodyW / 2, bodyTop, bodyW, h * 0.4),
      topLeft: Radius.circular(w * 0.2),
      topRight: Radius.circular(w * 0.2),
    );
    p.color = c.outfit.contains('impermeable') ? const Color(0xFFFAB625) : shirt;
    canvas.drawRRect(body, p);
    if (c.outfit.contains('ruana')) {
      p.color = const Color(0xFF6A4C93);
      final ruana = Path()
        ..moveTo(cx - bodyW * 0.55, h)
        ..lineTo(cx - bodyW * 0.42, bodyTop + h * 0.02)
        ..lineTo(cx + bodyW * 0.42, bodyTop + h * 0.02)
        ..lineTo(cx + bodyW * 0.55, h)
        ..close();
      canvas.drawPath(ruana, p);
      p.color = const Color(0xFFE7EEAA);
      canvas.drawRect(Rect.fromLTWH(cx - bodyW * 0.48, bodyTop + h * 0.16, bodyW * 0.96, h * 0.025), p);
    }
    if (c.outfit.contains('reflectivo')) {
      p.color = const Color(0xFFBED000);
      canvas.drawRect(Rect.fromLTWH(cx - bodyW * 0.36, bodyTop + h * 0.03, bodyW * 0.18, h * 0.3), p);
      canvas.drawRect(Rect.fromLTWH(cx + bodyW * 0.18, bodyTop + h * 0.03, bodyW * 0.18, h * 0.3), p);
      p.color = const Color(0xFFEDEFF0);
      canvas.drawRect(Rect.fromLTWH(cx - bodyW * 0.36, bodyTop + h * 0.14, bodyW * 0.72, h * 0.022), p);
    }
    if (c.outfit.contains('morral')) {
      p.color = const Color(0xFF363636);
      canvas.drawRect(Rect.fromLTWH(cx - bodyW * 0.3, bodyTop, w * 0.035, h * 0.3), p);
      canvas.drawRect(Rect.fromLTWH(cx + bodyW * 0.3 - w * 0.035, bodyTop, w * 0.035, h * 0.3), p);
    }
    if (c.outfit.contains('tullave')) {
      final lanyard = Paint()
        ..color = const Color(0xFFC62828)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.012;
      canvas.drawLine(Offset(cx - w * 0.05, bodyTop), Offset(cx, bodyTop + h * 0.12), lanyard);
      canvas.drawLine(Offset(cx + w * 0.05, bodyTop), Offset(cx, bodyTop + h * 0.12), lanyard);
      p.color = const Color(0xFFC62828);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, bodyTop + h * 0.15), width: w * 0.1, height: h * 0.07), Radius.circular(w * 0.01)), p);
    }
    if (c.outfit.contains('pin')) {
      p.color = const Color(0xFFFAB625);
      canvas.drawCircle(Offset(cx + bodyW * 0.22, bodyTop + h * 0.1), w * 0.035, p);
      final bolt = Path()
        ..moveTo(cx + bodyW * 0.22 + w * 0.008, bodyTop + h * 0.075)
        ..lineTo(cx + bodyW * 0.22 - w * 0.015, bodyTop + h * 0.105)
        ..lineTo(cx + bodyW * 0.22 + w * 0.002, bodyTop + h * 0.105)
        ..lineTo(cx + bodyW * 0.22 - w * 0.008, bodyTop + h * 0.128)
        ..lineTo(cx + bodyW * 0.22 + w * 0.016, bodyTop + h * 0.095)
        ..lineTo(cx + bodyW * 0.22, bodyTop + h * 0.095)
        ..close();
      p.color = ink;
      canvas.drawPath(bolt, p);
    }

    // Cuello y cabeza.
    p.color = skin;
    canvas.drawRect(Rect.fromCenter(center: Offset(cx, h * 0.66), width: w * 0.13, height: h * 0.12), p);
    final headRect = Rect.fromCenter(center: Offset(cx, headCy), width: headW, height: headH);
    final headRadius = c.faceShape == 2 ? Radius.circular(w * 0.08) : Radius.elliptical(headW / 2, headH / 2);
    canvas.drawCircle(Offset(cx - headW / 2, headCy + h * 0.02), w * 0.04, p);
    canvas.drawCircle(Offset(cx + headW / 2, headCy + h * 0.02), w * 0.04, p);
    canvas.drawRRect(RRect.fromRectAndRadius(headRect, headRadius), p);

    // Barba.
    if (c.beard > 0) {
      p.color = hair;
      final beardRect = Rect.fromLTWH(headRect.left + headW * 0.08, headCy + headH * (c.beard == 2 ? 0.05 : 0.2), headW * 0.84, headH * (c.beard == 2 ? 0.45 : 0.3));
      canvas.drawRRect(RRect.fromRectAndCorners(beardRect, bottomLeft: Radius.circular(w * 0.12), bottomRight: Radius.circular(w * 0.12)), p);
      p.color = skin;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, headCy + headH * 0.3), width: headW * 0.34, height: headH * 0.1), Radius.circular(w * 0.03)), p);
    }

    // Cabello frontal.
    p.color = hair;
    final top = headRect.top;
    switch (c.hairStyle) {
      case 0:
        canvas.drawArc(Rect.fromLTWH(headRect.left, top - h * 0.01, headW, headH * 0.6), math.pi, math.pi, true, p..color = Color.lerp(hair, skin, 0.45)!);
      case 2:
        for (var i = 0; i < 7; i++) {
          final a = math.pi + i * math.pi / 6;
          canvas.drawCircle(Offset(cx + math.cos(a) * headW * 0.48, headCy - headH * 0.12 + math.sin(a) * headH * 0.5), w * 0.07, p);
        }
      default:
        canvas.drawArc(Rect.fromLTWH(headRect.left - w * 0.01, top - h * 0.03, headW + w * 0.02, headH * 0.7), math.pi, math.pi, true, p);
        canvas.drawRect(Rect.fromLTWH(headRect.left - w * 0.01, top + headH * 0.3 - h * 0.03, w * 0.05, headH * 0.25), p);
        canvas.drawRect(Rect.fromLTWH(headRect.right - w * 0.04, top + headH * 0.3 - h * 0.03, w * 0.05, headH * 0.25), p);
    }

    // Casco (sobre el cabello).
    if (c.outfit.contains('casco') || c.outfit.contains('casco-verde')) {
      p.color = c.outfit.contains('casco-verde') ? const Color(0xFF3B6E22) : const Color(0xFF0943B5);
      canvas.drawArc(Rect.fromLTWH(headRect.left - w * 0.03, top - h * 0.05, headW + w * 0.06, headH * 0.75), math.pi, math.pi, true, p);
      p.color = const Color(0xFFBED000);
      canvas.drawRect(Rect.fromLTWH(cx - w * 0.015, top - h * 0.045, w * 0.03, headH * 0.3), p);
    }

    // Ojos, cejas, nariz, boca.
    final eyeY = headCy + headH * 0.02;
    final eyeDx = headW * 0.2;
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.2, w * 0.018);
    p.color = ink;
    for (final sx in [-1.0, 1.0]) {
      final e = Offset(cx + sx * eyeDx, eyeY);
      switch (c.eyes) {
        case 1:
          canvas.drawOval(Rect.fromCenter(center: e, width: w * 0.06, height: h * 0.035), p);
        case 2:
          canvas.drawArc(Rect.fromCenter(center: e, width: w * 0.07, height: h * 0.05), math.pi, math.pi, false, stroke);
        case 3:
          canvas.drawCircle(e, w * 0.022, p);
          canvas.drawCircle(e, w * 0.055, stroke);
        default:
          canvas.drawCircle(e, w * (c.expression == 3 ? 0.03 : 0.022), p);
      }
      // Cejas.
      final by = eyeY - h * (c.expression == 3 ? 0.075 : 0.06);
      final browStroke = Paint()
        ..color = hair == const Color(0xFFEDEDED) ? const Color(0xFF9B9B9B) : Color.lerp(hair, ink, 0.4)!
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.2, w * (c.brows == 1 ? 0.03 : 0.018));
      if (c.brows == 2) {
        canvas.drawArc(Rect.fromCenter(center: Offset(e.dx, by + h * 0.01), width: w * 0.08, height: h * 0.04), math.pi, math.pi, false, browStroke);
      } else {
        final tilt = c.expression == 2 ? 0.012 * sx : 0.0;
        canvas.drawLine(Offset(e.dx - w * 0.035, by + h * tilt), Offset(e.dx + w * 0.035, by - h * tilt), browStroke);
      }
    }
    if (c.eyes == 3) {
      canvas.drawLine(Offset(cx - eyeDx + w * 0.055, eyeY), Offset(cx + eyeDx - w * 0.055, eyeY), stroke);
    }

    // Pecas.
    if (c.freckles) {
      final fp = Paint()..color = Color.lerp(skin, const Color(0xFF6B4129), 0.5)!;
      for (final sx in [-1.0, 1.0]) {
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(Offset(cx + sx * (eyeDx + w * (i - 1) * 0.025), eyeY + h * (0.055 + (i % 2) * 0.012)), w * 0.008, fp);
        }
      }
    }

    // Nariz.
    final noseW = w * (0.025 + c.nose * 0.012);
    canvas.drawArc(Rect.fromCenter(center: Offset(cx, eyeY + h * 0.06), width: noseW * 2, height: h * 0.04), 0.2, math.pi - 0.4, false, stroke);

    // Boca según expresión.
    final my = headCy + headH * 0.27;
    final mw = w * 0.13;
    final mouthStyle = c.expression == 3 ? 2 : (c.expression == 1 ? 1 : c.mouth);
    switch (mouthStyle) {
      case 1:
        canvas.drawLine(Offset(cx - mw / 2.4, my), Offset(cx + mw / 2.4, my), stroke);
      case 2:
        p.color = const Color(0xFF7A1F1F);
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, my), width: mw * 0.55, height: h * 0.05), p);
      case 3:
        canvas.drawArc(Rect.fromCenter(center: Offset(cx + mw * 0.1, my - h * 0.01), width: mw * 0.8, height: h * 0.04), 0.3, math.pi * 0.6, false, stroke);
      default:
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, my - h * 0.015), width: mw, height: h * 0.05), 0.15, math.pi - 0.3, false, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter old) => true;
}

/// Fondos de Bogotá (coleccionables): escenas planas y simples.
void paintBackground(Canvas canvas, Size s, String id) {
  final w = s.width;
  final h = s.height;
  final p = Paint()..isAntiAlias = true;
  Color sky;
  switch (id) {
    case 'ciclovia':
      sky = const Color(0xFFE7EEAA);
    case 'corredor':
      sky = const Color(0xFFD9EFD0);
    case 'metro':
      sky = const Color(0xFFDCE6F7);
    case 'cable':
      sky = const Color(0xFFFFF4D6);
    case 'monserrate':
      sky = const Color(0xFFCFE3F2);
    case 'bolivar':
      sky = const Color(0xFFF3E3D3);
    default:
      sky = const Color(0xFFEDEFF0);
  }
  canvas.drawRect(Offset.zero & s, p..color = sky);
  switch (id) {
    case 'ciclovia':
      p.color = const Color(0xFF8A8F94);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.78, w, h * 0.22), p);
      p.color = const Color(0xFFFAB625);
      for (var i = 0; i < 5; i++) {
        canvas.drawRect(Rect.fromLTWH(i * w * 0.24, h * 0.88, w * 0.12, h * 0.02), p);
      }
    case 'corredor':
      p.color = const Color(0xFF3B6E22);
      for (var i = 0; i < 4; i++) {
        canvas.drawCircle(Offset(w * (0.1 + i * 0.27), h * 0.3), w * 0.1, p);
      }
      p.color = const Color(0xFF7BC24F);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.8, w, h * 0.2), p);
    case 'metro':
      p.color = const Color(0xFF8DB0FF);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.22, w, h * 0.05), p);
      for (var i = 0; i < 5; i++) {
        canvas.drawRect(Rect.fromLTWH(w * (0.05 + i * 0.22), h * 0.27, w * 0.04, h * 0.4), p);
      }
    case 'cable':
      final line = Paint()
        ..color = const Color(0xFF363636)
        ..strokeWidth = w * 0.01;
      canvas.drawLine(Offset(0, h * 0.35), Offset(w, h * 0.12), line);
      p.color = const Color(0xFFC62828);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.12, h * 0.3, w * 0.12, h * 0.09), Radius.circular(w * 0.02)), p);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.76, h * 0.14, w * 0.12, h * 0.09), Radius.circular(w * 0.02)), p);
    case 'monserrate':
      p.color = const Color(0xFF3B6E22);
      final m = Path()
        ..moveTo(0, h * 0.6)
        ..lineTo(w * 0.35, h * 0.12)
        ..lineTo(w * 0.62, h * 0.45)
        ..lineTo(w * 0.82, h * 0.25)
        ..lineTo(w, h * 0.5)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(m, p);
      p.color = const Color(0xFFF2F5F7);
      canvas.drawRect(Rect.fromLTWH(w * 0.32, h * 0.08, w * 0.06, h * 0.05), p);
    case 'bolivar':
      p.color = const Color(0xFFCFB497);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.2, w, h * 0.35), p);
      p.color = const Color(0xFFF2F5F7);
      for (var i = 0; i < 6; i++) {
        canvas.drawRect(Rect.fromLTWH(w * (0.04 + i * 0.17), h * 0.24, w * 0.05, h * 0.3), p);
      }
    default:
      p.color = const Color(0xFFD8DEE2);
      canvas.drawRect(Rect.fromLTWH(w * 0.05, h * 0.3, w * 0.14, h * 0.4), p);
      canvas.drawRect(Rect.fromLTWH(w * 0.78, h * 0.22, w * 0.16, h * 0.5), p);
  }
}

/// Vista previa de un fondo (para la colección y el creador).
class BackgroundSwatch extends StatelessWidget {
  const BackgroundSwatch({super.key, required this.id, this.size = 56});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(width: size, height: size, child: CustomPaint(painter: _BgPainter(id))),
      );
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) => paintBackground(canvas, size, id);

  @override
  bool shouldRepaint(covariant _BgPainter old) => old.id != id;
}
