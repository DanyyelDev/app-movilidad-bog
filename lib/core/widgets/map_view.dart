import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/strings.dart';
import '../theme/tokens.dart';
import '../util/geo.dart';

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

/// Mapa base: claro de día y versión nocturna en modo oscuro (guía 3.5).
/// En la muestra usa teselas de OpenStreetMap; el producto final usa
/// teselas propias y el mapa del área de Bogotá descargado para uso sin red.
class CallejeroMap extends StatelessWidget {
  const CallejeroMap({
    super.key,
    this.lines = const [],
    this.pins = const [],
    this.height = 240,
    this.fitTo,
    this.margin = const EdgeInsets.symmetric(horizontal: Sp.margin),
    this.onTap,
    this.semanticLabel,
  });

  final List<MapLine> lines;
  final List<MapPin> pins;
  final double height;
  final List<LatLng>? fitTo;
  final EdgeInsets margin;
  final void Function(LatLng point)? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final all = fitTo ?? [for (final l in lines) ...l.points, for (final p in pins) p.point];
    final view = frame(all);
    return Padding(
      padding: margin,
      child: Container(
        height: height,
        decoration: BoxDecoration(border: Border.all(color: c.borde), borderRadius: BorderRadius.circular(Rd.card)),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          label: semanticLabel ?? S.mapA11y(lines.length, pins.length),
          child: FlutterMap(
            key: ValueKey('${view.center.latitude}-${view.center.longitude}-${view.zoom}-${lines.length}-${pins.length}-${c.dark}'),
            options: MapOptions(
              initialCenter: view.center,
              initialZoom: view.zoom,
              backgroundColor: c.fondoSeccion,
              onTap: onTap == null ? null : (_, p) => onTap!(p),
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'co.elanden.callejero',
                tileBuilder: c.dark ? darkModeTileBuilder : null,
              ),
              PolylineLayer(polylines: [for (final l in lines) Polyline(points: l.points, color: l.color, strokeWidth: l.width)]),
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
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: c.superficie,
                              shape: BoxShape.circle,
                              border: Border.all(color: p.color, width: 2.5),
                            ),
                            child: Icon(p.icon, color: p.color, size: 17),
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
                    onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'), mode: LaunchMode.externalApplication),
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
