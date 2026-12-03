import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/a11y/motion.dart';
import '../../../core/theme/tokens.dart';

/// Estados de Prudencia (guía 6.1): hablan con luces, como el semáforo.
enum PrudenciaState { celebra, saluda, piensa, pausa, reposo, triste }

/// Una pose es una matriz de LEDs encendidos ('1') o apagados ('0') en una
/// retícula escalonada, como el panel del semáforo peatonal. La pose
/// «brazo arriba» se obtuvo de la imagen de referencia entregada para la
/// muestra; nuevas poses requieren la ilustración oficial de la SDM.
class PrudenciaPose {
  const PrudenciaPose(this.id, this.rows);

  final String id;
  final List<String> rows;

  int get cols => rows.first.length;

  static const saluda = PrudenciaPose('saluda', [
    '00000000001010101000000000',
    '00000000010000000100000000',
    '00000000100000000010000000',
    '00000001000100010001000000',
    '10100010100000000010100000',
    '01010001010000000101010000',
    '00101000101010101010100000',
    '00010100000001000000000000',
    '00001010101010101010100000',
    '00000000000001000001010000',
    '00000000000010100000101000',
    '00000000000101010000010100',
    '00000000001010101000001010',
    '00000000010101010100000101',
    '00000000101010101010001010',
    '00000001010101010101010100',
    '00000010101010101010100000',
    '00000101010101010101010000',
    '00001010101010101010101000',
    '00000101000000000101000000',
    '00000010100000000010100000',
    '00000001010000000001010000',
    '00000000101000000000101000',
    '00000000010100000000010100',
    '00000010101000000010101000'

  ]);

  /// Relación entre el paso vertical y el horizontal de la retícula.
  static const rowRatio = 1.84;

  /// Ancho de la figura respecto a su alto.
  static double aspect(PrudenciaPose p) => p.cols / (p.rows.length * rowRatio);
}

/// Personaje LED animado. [size] es la altura en dp (44, 48, 96 o 200).
class PrudenciaLed extends StatefulWidget {
  const PrudenciaLed({
    super.key,
    this.state = PrudenciaState.reposo,
    this.size = 96,
    this.reveal,
    this.semanticLabel,
    this.pose = PrudenciaPose.saluda,
  });

  final PrudenciaState state;
  final double size;

  /// 0–1: enciende los LEDs uno a uno (pantalla de arranque).
  final double? reveal;
  final String? semanticLabel;
  final PrudenciaPose pose;

  static String defaultLabel(PrudenciaState s) => switch (s) {
        PrudenciaState.celebra => 'Prudencia celebra',
        PrudenciaState.saluda => 'Prudencia saluda',
        PrudenciaState.piensa => 'Prudencia está pensando',
        PrudenciaState.pausa => 'Prudencia te pide una pausa',
        PrudenciaState.reposo => 'Prudencia',
        PrudenciaState.triste => 'Prudencia está triste',
      };

  @override
  State<PrudenciaLed> createState() => _PrudenciaLedState();
}

class _PrudenciaLedState extends State<PrudenciaLed> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant PrudenciaLed old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final still = reduceMotion(context) || widget.state == PrudenciaState.pausa || widget.reveal != null;
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ct = context.ct;
    final color = switch (widget.state) {
      PrudenciaState.piensa => ct.amarillo,
      PrudenciaState.pausa => ct.dark ? const Color(0xFFFF6B7A) : ct.rojo,
      _ => ct.primario,
    };
    final h = widget.size;
    final w = h * PrudenciaPose.aspect(widget.pose);
    return Semantics(
      image: true,
      label: widget.semanticLabel ?? PrudenciaLed.defaultLabel(widget.state),
      child: SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: PrudenciaPainter(
              pose: widget.pose,
              color: color,
              state: widget.state,
              t: _c.value,
              animate: _c.isAnimating,
              reveal: widget.reveal,
              halo: ct.dark,
              offColor: ct.dark ? const Color(0x1FFFFFFF) : CT.alpha(color, 0.1),
            ),
          ),
        ),
      ),
    );
  }
}

class PrudenciaPainter extends CustomPainter {
  PrudenciaPainter({
    required this.pose,
    required this.color,
    required this.state,
    required this.t,
    required this.animate,
    required this.offColor,
    this.reveal,
    this.halo = false,
  });

  final PrudenciaPose pose;
  final Color color;
  final PrudenciaState state;
  final double t;
  final bool animate;
  final Color offColor;
  final double? reveal;
  final bool halo;

  static bool _arm(int r, int c) => r >= 4 && r <= 7 && c <= 5;

  // Puntos que se apagan en el estado triste (patrón fijo).
  static bool _sadOff(int r, int c) => (r * 7 + c * 3) % 5 == 0;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = pose.rows.length;
    final cols = pose.cols;
    final sy = size.height / rows;
    final sx = sy / PrudenciaPose.rowRatio;
    final radius = sx * 0.82;

    // Fotograma para el estado «celebra» (6 cuadros por segundo).
    final frame = (t * 18).floor();
    var dy = 0.0;
    if (state == PrudenciaState.celebra && animate) dy = frame.isEven ? -size.height * 0.035 : 0;

    if (halo) {
      final haloPaint = Paint()
        ..color = CT.alpha(color, 0.2)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.18);
      canvas.drawOval(Rect.fromCenter(center: size.center(Offset.zero), width: size.width * 0.9, height: size.height * 0.8), haloPaint);
    }

    // Orden de encendido para el arranque.
    var index = 0;
    var totalOn = 0;
    if (reveal != null) {
      for (final row in pose.rows) {
        totalOn += '1'.allMatches(row).length;
      }
    }

    final on = Paint()..isAntiAlias = true;
    final off = Paint()
      ..isAntiAlias = true
      ..color = offColor;

    for (var r = 0; r < rows; r++) {
      final row = pose.rows[r];
      for (var c = 0; c < cols; c++) {
        if ((r + c).isOdd) continue; // posiciones de la retícula escalonada
        final center = Offset(c * sx + sx / 2, r * sy + sy / 2 + dy);
        final lit = row.codeUnitAt(c) == 49; // '1'
        if (!lit) {
          canvas.drawCircle(center, radius * 0.8, off);
          continue;
        }
        var b = 1.0;
        if (reveal != null) {
          b = index < reveal! * totalOn ? 1.0 : 0.0;
          index++;
        } else if (animate) {
          switch (state) {
            case PrudenciaState.piensa:
              b = 0.35 + 0.65 * (math.sin(t * math.pi * 4 - r * 0.45) + 1) / 2;
            case PrudenciaState.reposo:
              b = 0.6 * (0.75 + 0.25 * math.sin(t * math.pi * 2));
            case PrudenciaState.saluda:
              if (_arm(r, c)) b = (frame ~/ 3).isEven ? 1.0 : 0.35;
            case PrudenciaState.triste:
              final wink = t > 0.85;
              b = (_sadOff(r, c) && !wink) ? 0.0 : 0.3;
            default:
              b = 1.0;
          }
        } else {
          b = switch (state) {
            PrudenciaState.reposo => 0.6,
            PrudenciaState.triste => _sadOff(r, c) ? 0.0 : 0.3,
            _ => 1.0,
          };
        }
        if (b <= 0) {
          canvas.drawCircle(center, radius * 0.8, off);
        } else {
          on.color = CT.alpha(color, b.clamp(0.0, 1.0).toDouble());
          canvas.drawCircle(center, radius, on);
        }
      }
    }

    // Chispas de LED al celebrar.
    if (state == PrudenciaState.celebra && animate) {
      final spark = Paint()..color = color;
      for (var i = 0; i < 8; i++) {
        if ((i + frame).isEven) continue;
        final a = i * math.pi / 4 + t * math.pi;
        final p = Offset(size.width / 2 + math.cos(a) * size.width * 0.62, size.height * 0.4 + math.sin(a) * size.height * 0.42);
        canvas.drawCircle(p, radius * 0.7, spark);
      }
    }
  }

  @override
  bool shouldRepaint(covariant PrudenciaPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.color != color ||
      oldDelegate.state != state ||
      oldDelegate.reveal != reveal ||
      oldDelegate.pose != pose ||
      oldDelegate.halo != halo;
}
