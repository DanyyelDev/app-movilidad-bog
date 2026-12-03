import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:url_launcher/url_launcher.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../util/format.dart';
import '../../util/geo.dart';
import '../profile/profile_screen.dart';

Future<void> openExternal(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok) {
    messenger.showSnackBar(const SnackBar(content: Text('No se pudo abrir el enlace.')));
  }
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

// ---------------------------------------------------------------------------
// Estructura de pantalla
// ---------------------------------------------------------------------------

/// Encabezado de las pantallas principales: título grande, subtítulo opcional
/// y el acceso a Mi perfil a la derecha.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.subtitle, this.trailing, this.padding});

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 13, color: CColors.muted)),
                  Text(title, style: display(26)),
                ],
              ),
            ),
          ),
          trailing ?? const ProfileButton(),
        ],
      ),
    );
  }
}

class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: Icons.person_outline_rounded,
      tooltip: 'Mi perfil',
      onPressed: () => openProfile(context),
    );
  }
}

/// Botón circular de 44 px con borde sutil.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton(
      {super.key, required this.icon, required this.tooltip, required this.onPressed, this.size = 44});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: CColors.surface,
          shape: const CircleBorder(side: BorderSide(color: CColors.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(width: size, height: size, child: Icon(icon, size: 22, color: CColors.text)),
          ),
        ),
      ),
    );
  }
}

/// Tarjeta base: superficie, borde de 1 px y radio de 22.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(horizontal: 20),
    this.onTap,
    this.highlight = false,
    this.color = CColors.surface,
  });

  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final VoidCallback? onTap;
  final bool highlight;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(CRadius.card),
      side: BorderSide(color: highlight ? CColors.lime : CColors.line, width: highlight ? 1.5 : 1),
    );
    return Padding(
      padding: margin,
      child: Material(
        color: color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
  }
}

/// Etiqueta pequeña en mayúsculas para secciones dentro de tarjetas.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.9, color: CColors.muted),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 10),
      child: Row(
        children: [
          Expanded(child: Semantics(header: true, child: Text(text, style: display(18)))),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Insignia: rellena (lima) o con borde (color dado).
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color = CColors.lime, this.filled = false});

  final String text;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color : Colors.transparent,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: filled ? CColors.onLime : color,
        ),
      ),
    );
  }
}

/// Ícono dentro de un cuadrado redondeado (modo, categoría, acción).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.color = CColors.text, this.size = 44, this.background = CColors.surface2});

  final IconData icon;
  final Color color;
  final double size;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.3)),
        child: Icon(icon, color: color, size: size * 0.52),
      ),
    );
  }
}

class ModeAvatar extends StatelessWidget {
  const ModeAvatar(this.mode, {super.key, this.size = 44, this.emphasize = false});

  final TravelMode mode;
  final double size;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => IconTile(mode.icon, color: emphasize ? CColors.lime : mode.color, size: size);
}

/// Barra de progreso fina con color propio.
class ThinBar extends StatelessWidget {
  const ThinBar({super.key, required this.value, this.color = CColors.lime, this.height = 6});

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0).toDouble(),
        minHeight: height,
        color: color,
        backgroundColor: CColors.surface2,
      ),
    );
  }
}

/// Fila de chips desplazable horizontalmente.
class ChipRow extends StatelessWidget {
  const ChipRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: children.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => Center(child: children[i]),
      ),
    );
  }
}

/// Chip seleccionable con el estilo de la app.
class SelectChip extends StatelessWidget {
  const SelectChip(
      {super.key, required this.label, required this.selected, required this.onTap, this.icon, this.iconColor});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? CColors.onLime : CColors.text;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? CColors.lime : CColors.surface,
        shape: StadiumBorder(side: BorderSide(color: selected ? CColors.lime : CColors.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: selected ? fg : (iconColor ?? fg)),
                    const SizedBox(width: 6),
                  ],
                  Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 13)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Aviso visible de que los datos son de ejemplo (transparencia).
class SampleDataBanner extends StatelessWidget {
  const SampleDataBanner({super.key, this.text = 'Prototipo · datos de ejemplo, no oficiales'});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      child: ExcludeSemantics(
        child: Row(
          children: [
            const Icon(Icons.science_outlined, size: 16, color: CColors.warn),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(color: CColors.warn, fontSize: 12.5))),
          ],
        ),
      ),
    );
  }
}

/// Fuente y fecha de actualización, tocable si hay enlace.
class SourceLine extends StatelessWidget {
  const SourceLine(this.source, {super.key});

  final Source source;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 12, color: CColors.muted);
    final text = 'Fuente: ${source.label} · ${formatDate(source.checkedOn)}';
    final url = source.url;
    if (url == null) return Text(text, style: style);
    return InkWell(
      onTap: () => openExternal(context, url),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
                child: Text(text,
                    style: style.copyWith(decoration: TextDecoration.underline, decorationColor: CColors.muted))),
            const Icon(Icons.open_in_new, size: 14, color: CColors.muted),
          ],
        ),
      ),
    );
  }
}

class KindBadge extends StatelessWidget {
  const KindBadge(this.kind, {super.key});

  final ContentKind kind;

  @override
  Widget build(BuildContext context) =>
      Pill(kind.label, color: kind == ContentKind.sponsored ? CColors.warn : CColors.lime);
}

/// Ilustración decorativa de un recorrido sobre una cuadrícula de calles.
class RouteSketch extends StatelessWidget {
  const RouteSketch({super.key, this.height = 120, this.accent = CColors.lime, this.seed = 0});

  final double height;
  final Color accent;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CRadius.tile),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(painter: _RouteSketchPainter(accent, seed)),
        ),
      ),
    );
  }
}

class _RouteSketchPainter extends CustomPainter {
  _RouteSketchPainter(this.accent, this.seed);

  final Color accent;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = CColors.bg);
    final grid = Paint()
      ..color = CColors.line
      ..strokeWidth = 1;
    for (final f in [0.25, 0.58, 0.88]) {
      canvas.drawLine(Offset(0, size.height * f), Offset(size.width, size.height * f), grid);
    }
    for (final f in [0.17, 0.43, 0.69, 0.89]) {
      canvas.drawLine(Offset(size.width * f, 0), Offset(size.width * f, size.height), grid);
    }
    final shift = (seed % 3) * 0.05;
    final start = Offset(size.width * 0.11, size.height * (0.77 - shift));
    final end = Offset(size.width * 0.86, size.height * (0.22 + shift));
    final main = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
          size.width * 0.26, start.dy, size.width * 0.29, size.height * 0.43, size.width * 0.46, size.height * 0.43)
      ..cubicTo(size.width * 0.62, size.height * 0.43, size.width * 0.72, end.dy + 4, end.dx, end.dy);
    final alt = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(size.width * 0.31, size.height * 0.92, size.width * 0.57, size.height * 0.75, end.dx, end.dy);
    _dashed(
        canvas,
        alt,
        Paint()
          ..color = CColors.muted
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
      main,
      Paint()
        ..color = accent
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(start, 7, Paint()..color = CColors.bg);
    canvas.drawCircle(
        start,
        7,
        Paint()
          ..color = CColors.text
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3);
    canvas.drawCircle(end, 8, Paint()..color = accent);
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 4, metric.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RouteSketchPainter old) => old.accent != accent || old.seed != seed;
}

// ---------------------------------------------------------------------------
// Mapa
// ---------------------------------------------------------------------------

class MapLine {
  const MapLine({required this.points, required this.color, this.width = 4});

  final List<LatLng> points;
  final Color color;
  final double width;
}

class MapPin {
  const MapPin({required this.point, required this.icon, required this.color, required this.label, this.onTap});

  final LatLng point;
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;
}

/// Mapa con teselas de OpenStreetMap en modo oscuro. En modo de bajo consumo
/// de datos no descarga teselas y muestra un aviso.
class CallejeroMap extends StatelessWidget {
  const CallejeroMap({
    super.key,
    this.lines = const [],
    this.pins = const [],
    this.height = 260,
    this.fitTo,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final List<MapLine> lines;
  final List<MapPin> pins;
  final double height;
  final EdgeInsets padding;

  /// Puntos a encuadrar; si es null se usan todos los de líneas y pines.
  final List<LatLng>? fitTo;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final all = fitTo ?? [for (final l in lines) ...l.points, for (final p in pins) p.point];
    final view = frame(all);

    if (state.lowDataMode) {
      return Padding(
        padding: padding,
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: CColors.surface,
            border: Border.all(color: CColors.line),
            borderRadius: BorderRadius.circular(CRadius.card),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16),
          child: const Text(
            'Mapa desactivado por el modo de bajo consumo de datos.\nPuedes activarlo en Mi perfil.',
            textAlign: TextAlign.center,
            style: TextStyle(color: CColors.muted),
          ),
        ),
      );
    }

    return Padding(
      padding: padding,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          border: Border.all(color: CColors.line),
          borderRadius: BorderRadius.circular(CRadius.card),
        ),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          label: 'Mapa con ${lines.length} trazados y ${pins.length} puntos',
          child: FlutterMap(
            key: ValueKey(
                '${view.center.latitude},${view.center.longitude},${view.zoom},${lines.length},${pins.length}'),
            options: MapOptions(
              initialCenter: view.center,
              initialZoom: view.zoom,
              backgroundColor: CColors.bg,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'co.elanden.callejero',
                tileBuilder: darkModeTileBuilder,
              ),
              PolylineLayer(
                polylines: [
                  for (final l in lines) Polyline(points: l.points, color: l.color, strokeWidth: l.width),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (final p in pins)
                    Marker(
                      point: p.point,
                      width: 44,
                      height: 44,
                      child: Semantics(
                        button: p.onTap != null,
                        label: p.label,
                        child: GestureDetector(
                          onTap: p.onTap,
                          child: Container(
                            margin: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: CColors.bg,
                              shape: BoxShape.circle,
                              border: Border.all(color: p.color, width: 2.5),
                            ),
                            child: Icon(p.icon, color: p.color, size: 16),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => openExternal(context, 'https://www.openstreetmap.org/copyright'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Editor de prioridades del puntaje (se usa en Comparar y en Mi perfil).
class WeightsEditor extends StatelessWidget {
  const WeightsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final w = state.weights;

    Widget slider(String label, String help, double value, void Function(double) assign) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
              Text(_weightLabel(value), style: const TextStyle(color: CColors.muted, fontSize: 13)),
            ],
          ),
          Text(help, style: const TextStyle(color: CColors.muted, fontSize: 12.5)),
          Slider(
            value: value,
            min: 0,
            max: 2,
            divisions: 4,
            label: _weightLabel(value),
            semanticFormatterCallback: (v) => '$label: ${_weightLabel(v)}',
            onChanged: (v) {
              assign(v);
              state.setWeights(w);
            },
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        slider('Tiempo', 'Llegar rápido', w.time, (v) => w.time = v),
        slider('Costo', 'Gastar menos en el viaje', w.cost, (v) => w.cost = v),
        slider('Impacto ambiental', 'Emitir menos', w.impact, (v) => w.impact = v),
        slider('Comodidad', 'Ir sentado, sin esfuerzo ni clima', w.comfort, (v) => w.comfort = v),
      ],
    );
  }

  static String _weightLabel(double v) {
    if (v == 0) return 'No importa';
    if (v <= 0.5) return 'Poco';
    if (v <= 1.0) return 'Normal';
    if (v <= 1.5) return 'Importante';
    return 'Muy importante';
  }
}

/// Ícono de Prudencia. Usa el pictograma oficial de la Secretaría Distrital de
/// Movilidad si existe en assets/brand/prudencia.png (silueta de un solo color
/// sobre fondo transparente; se tiñe con [color]). Mientras no esté el archivo,
/// muestra un ícono genérico.
class PrudenciaMark extends StatelessWidget {
  const PrudenciaMark({super.key, this.size = 22, this.color});

  static const asset = 'assets/brand/prudencia.png';

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? CColors.text;
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        asset,
        color: c,
        colorBlendMode: BlendMode.srcIn,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => Icon(Icons.auto_awesome, size: size, color: c),
      ),
    );
  }
}
