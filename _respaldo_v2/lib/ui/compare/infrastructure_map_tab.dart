import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../widgets/common.dart';

class InfrastructureMapTab extends StatelessWidget {
  const InfrastructureMapTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final layers = state.mapLayers;
    final points = sampleInfra.where((p) => layers.contains(p.type)).toList();
    final lanes = layers.contains(InfraType.bikeLane) ? sampleBikeLanes : <BikeLane>[];

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      children: [
        ChipRow(
          children: [
            for (final t in InfraType.values)
              SelectChip(
                icon: t.icon,
                iconColor: t.color,
                label: t.label,
                selected: layers.contains(t),
                onTap: () => state.toggleMapLayer(t),
              ),
          ],
        ),
        const SizedBox(height: 8),
        CallejeroMap(
          height: 340,
          fitTo: [for (final p in samplePlaces) p.point],
          lines: [
            for (final l in lanes) MapLine(points: l.points, color: InfraType.bikeLane.color, width: 5),
          ],
          pins: [
            for (final p in points)
              MapPin(
                point: p.point,
                icon: p.type.icon,
                color: p.type.color,
                label: p.name,
                onTap: () => _showPoint(context, p),
              ),
          ],
        ),
        SectionTitle('${points.length} puntos${lanes.isEmpty ? '' : ' y ${lanes.length} ciclorrutas'}'),
        for (final p in points)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: IconTile(p.type.icon, color: p.type.color, size: 40),
            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(p.detail, style: const TextStyle(color: CColors.muted)),
            onTap: () => _showPoint(context, p),
          ),
        for (final l in lanes)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: IconTile(InfraType.bikeLane.icon, color: InfraType.bikeLane.color, size: 40),
            title: Text(l.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: SampleDataBanner(text: 'Ubicaciones aproximadas y de ejemplo. En el MVP: datos de TransMilenio, IDU y operadores de carga.'),
        ),
      ],
    );
  }

  void _showPoint(BuildContext context, InfraPoint p) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconTile(p.type.icon, color: p.type.color, size: 40),
                  const SizedBox(width: 12),
                  Expanded(child: Text(p.name, style: display(18))),
                ],
              ),
              const SizedBox(height: 8),
              Text(p.detail),
              const SizedBox(height: 8),
              SourceLine(p.source),
            ],
          ),
        ),
      ),
    );
  }
}
