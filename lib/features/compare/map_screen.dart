import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/map_view.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../prudencia/prudencia_ui.dart';
import 'search_screen.dart';

class _T {
  static const title = 'Mapa de la ciudad';
  static const legendNote = 'Trazados y ubicaciones aproximados en la muestra.';
  static String count(int n) => n == 1 ? '1 elemento' : '$n elementos';
}

Color layerColor(LayerType t, CT c) => switch (t) {
      LayerType.bikeLane => c.bicicleta,
      LayerType.bikeParking => c.bicicleta,
      LayerType.transit => c.transporte,
      LayerType.charging => c.info,
      LayerType.air => c.dark ? c.amarillo : c.amarilloTexto,
      LayerType.anden => c.andenAcento,
      LayerType.community => c.caminar,
    };

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.initialLayer});

  final String? initialLayer;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final Set<LayerType> _on = {
    if (widget.initialLayer != null && LayerType.values.any((l) => l.name == widget.initialLayer))
      LayerType.values.byName(widget.initialLayer!)
    else ...{LayerType.bikeLane, LayerType.transit, LayerType.anden},
  };

  void _openPoint(MapPoint p) {
    final c = context.ct;
    showAppSheet<void>(
      context,
      title: p.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [Icon(p.type.icon, color: layerColor(p.type, c)), const SizedBox(width: Sp.s), Text(p.type.label, style: context.tt.labelLarge)]),
          const SizedBox(height: Sp.s),
          Text(p.detail, style: context.tt.bodyMedium),
          const SizedBox(height: Sp.s),
          Text(S.sourceLine(p.source.label, formatDateNumeric(p.source.updatedAt)), style: context.meta),
          const SizedBox(height: Sp.l),
          PrimaryButton(
            label: S.howToGet,
            icon: Icons.directions_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              final dest = p.placeId != null ? placeById(p.placeId!) : Place(id: 'map-${p.id}', name: p.name, zone: p.detail, point: p.point);
              planAndShow(context, AppScope.read(context).here, dest);
            },
          ),
        ],
      ),
    );
  }

  void _openRoute(CommunityRoute r) {
    showAppSheet<void>(
      context,
      title: '${r.mode.label} · ${formatKm(r.km)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${r.author}: «${r.comment}»', style: context.tt.bodyMedium),
          const SizedBox(height: Sp.s),
          Text('Seguridad ${formatDecimal(r.avgSafety)} · Iluminación ${formatDecimal(r.avgLighting)} · ${r.timeBand.label}', style: context.meta),
          const SizedBox(height: Sp.l),
          PrimaryButton(
            label: S.howToGet,
            icon: Icons.directions_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              planAndShow(context, placeById(r.originId), placeById(r.destId));
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final state = AppScope.of(context);
    final points = mapPoints.where((p) => _on.contains(p.type)).toList();
    final routes = [...state.myRoutes.where((r) => r.visibility == Visibility3.all), ...sampleRoutes];
    final lines = <MapLine>[
      if (_on.contains(LayerType.bikeLane)) for (final l in bikeLanes) MapLine(points: l.points, color: c.bicicleta, width: 4),
      if (_on.contains(LayerType.community)) for (final r in routes) if (r.maskedPath.length > 1) MapLine(points: r.maskedPath, color: c.caminar, width: 5),
    ];
    final pins = <MapPin>[
      MapPin(point: state.here.point, icon: Icons.my_location_rounded, color: c.texto, label: state.here.name),
      for (final p in points) MapPin(point: p.point, icon: p.type.icon, color: layerColor(p.type, c), label: p.name, onTap: () => _openPoint(p)),
      if (_on.contains(LayerType.community))
        for (final r in routes)
          if (r.maskedPath.isNotEmpty)
            MapPin(point: r.maskedPath[r.maskedPath.length ~/ 2], icon: Icons.thumb_up_alt_rounded, color: c.caminar, label: 'Ruta de ${r.author}', onTap: () => _openRoute(r)),
    ];
    final all = <LatLng>[for (final p in mapPoints) p.point, state.here.point];

    return Scaffold(
      appBar: AppBar(title: const Text(_T.title), actions: const [PrudenciaHeaderButton(contextLabel: 'Mapa')]),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Sp.margin, vertical: Sp.s),
              children: [
                for (final l in LayerType.values)
                  Padding(
                    padding: const EdgeInsets.only(right: Sp.s),
                    child: AppChip(
                      label: l.label,
                      icon: l.icon,
                      selected: _on.contains(l),
                      onTap: () => setState(() => _on.contains(l) ? _on.remove(l) : _on.add(l)),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: CallejeroMap(
              height: double.infinity,
              margin: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.s),
              fitTo: all,
              lines: lines,
              pins: pins,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.m),
            child: Row(
              children: [
                Expanded(child: Text(_T.legendNote, style: context.meta)),
                Text(_T.count(points.length + lines.length), style: context.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
