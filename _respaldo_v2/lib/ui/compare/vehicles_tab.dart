import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../services/cost_calculator.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../util/format.dart';
import '../shell.dart';
import '../widgets/common.dart';

class VehiclesTab extends StatefulWidget {
  const VehiclesTab({super.key});

  @override
  State<VehiclesTab> createState() => _VehiclesTabState();
}

class _VehiclesTabState extends State<VehiclesTab> with AutomaticKeepAliveClientMixin {
  final Set<VehicleType> _types = {...VehicleType.values};
  double _maxPrice = 250000000;
  double _minRange = 0;
  final List<Vehicle> _selected = [];

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = AppScope.of(context);
    final alternatives = const CostCalculator().compute(state.costParams).alternativesTotal;
    final list = sampleVehicles
        .where((v) => _types.contains(v.type) && v.priceCop <= _maxPrice && v.estimatedBogotaRangeKm >= _minRange)
        .toList()
      ..sort((a, b) => a.priceCop.compareTo(b.priceCop));

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 96),
          children: [
            // Primera opción siempre: no comprar.
            AppCard(
              highlight: true,
              onTap: () => state.openCompareSub(CompareTabs.calculator),
              child: Row(
                children: [
                  const IconTile(Icons.directions_bus_outlined, color: CColors.lime),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Pill('Opción 0', filled: true),
                        const SizedBox(height: 6),
                        Text('No comprar', style: display(19)),
                        const SizedBox(height: 2),
                        Text(
                          'Combinar TransMilenio, bici y taxi: ~${formatCop(alternatives)} al mes según tu calculadora.',
                          style: const TextStyle(fontSize: 13, color: CColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: CColors.muted),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ChipRow(
              children: [
                for (final t in VehicleType.values)
                  SelectChip(
                    icon: t.icon,
                    label: t.label,
                    selected: _types.contains(t),
                    onTap: () => setState(() => _types.contains(t) ? _types.remove(t) : _types.add(t)),
                  ),
              ],
            ),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Presupuesto máximo', style: TextStyle(color: CColors.muted))),
                      Text(formatCopShort(_maxPrice), style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Slider(
                    value: _maxPrice,
                    min: 5000000,
                    max: 250000000,
                    divisions: 49,
                    label: formatCopShort(_maxPrice),
                    onChanged: (v) => setState(() => _maxPrice = v),
                  ),
                  Row(
                    children: [
                      const Expanded(child: Text('Autonomía mínima en Bogotá', style: TextStyle(color: CColors.muted))),
                      Text('${_minRange.round()} km', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Slider(
                    value: _minRange,
                    min: 0,
                    max: 500,
                    divisions: 20,
                    label: '${_minRange.round()} km',
                    onChanged: (v) => setState(() => _minRange = v),
                  ),
                ],
              ),
            ),
            SectionTitle('${list.length} modelos · elige hasta 3'),
            for (final v in list)
              _VehicleCard(
                vehicle: v,
                selected: _selected.contains(v),
                onToggle: () => setState(() {
                  if (_selected.contains(v)) {
                    _selected.remove(v);
                  } else if (_selected.length < 3) {
                    _selected.add(v);
                  } else {
                    showSnack(context, 'Puedes comparar hasta 3 modelos.');
                  }
                }),
                onOpen: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => VehicleDetailScreen(vehicle: v)),
                ),
              ),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Ningún modelo cumple los filtros. Prueba con otro presupuesto o tipo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: CColors.muted),
                ),
              ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                'Neutralidad: el orden es por precio y ninguna marca paga por aparecer. '
                'Los datos de fabricantes se verifican y se presentan con los mismos criterios.',
                style: TextStyle(fontSize: 12, color: CColors.muted),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: SampleDataBanner(text: 'Modelos ficticios de ejemplo, no fichas reales.'),
            ),
          ],
        ),
        if (_selected.length >= 2)
          Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => VehicleCompareScreen(vehicles: List.of(_selected))),
              ),
              icon: const Icon(Icons.compare_arrows_rounded),
              label: Text('Comparar ${_selected.length} modelos'),
            ),
          ),
      ],
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.selected, required this.onToggle, required this.onOpen});

  final Vehicle vehicle;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final v = vehicle;
    return AppCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      highlight: selected,
      onTap: onOpen,
      child: Row(
        children: [
          IconTile(v.type.icon, color: v.type.isElectric ? CColors.lime : CColors.text),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text('${v.type.label} · ${formatCopShort(v.priceCop)}', style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 2),
                Text(
                  v.type.isElectric
                      ? '${v.rangeKm.round()} km declarados · ~${v.estimatedBogotaRangeKm.round()} km en Bogotá'
                      : 'Por tanque: ~${v.rangeKm.round()} km',
                  style: const TextStyle(fontSize: 12, color: CColors.muted),
                ),
              ],
            ),
          ),
          Checkbox(
            value: selected,
            onChanged: (_) => onToggle(),
            semanticLabel: 'Seleccionar ${v.name} para comparar',
          ),
        ],
      ),
    );
  }
}

List<(String, String Function(Vehicle))> _specRows() => [
      ('Tipo', (Vehicle v) => v.type.label),
      ('Precio de referencia', (Vehicle v) => formatCop(v.priceCop)),
      ('Autonomía declarada', (Vehicle v) => '${v.rangeKm.round()} km'),
      ('Autonomía estimada en Bogotá', (Vehicle v) => v.type.isElectric ? '~${v.estimatedBogotaRangeKm.round()} km' : '—'),
      ('Batería', (Vehicle v) => v.batteryKwh == null ? '—' : '${formatDecimal(v.batteryKwh!)} kWh'),
      ('Carga AC (0–100 %)', (Vehicle v) => v.acChargeHours == null ? '—' : '${formatDecimal(v.acChargeHours!, 0)} h'),
      ('Carga rápida DC (10–80 %)', (Vehicle v) => v.dcChargeMinutes == null ? '—' : '${v.dcChargeMinutes!.round()} min'),
      ('Energía por km', (Vehicle v) => formatCop(v.energyCostPerKm)),
      ('Mantenimiento al año', (Vehicle v) => formatCop(v.maintenanceYearCop)),
      ('Garantía', (Vehicle v) => '${v.warrantyYears} años'),
      ('Puestos', (Vehicle v) => '${v.seats}'),
    ];

class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final v = vehicle;
    return Scaffold(
      appBar: AppBar(title: Text(v.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconTile(v.type.icon, color: CColors.lime, size: 60),
                const SizedBox(width: 16),
                Expanded(
                  child: Text('${v.type.label} · ${formatCopShort(v.priceCop)}', style: display(22)),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SampleDataBanner(text: 'Ficha de ejemplo, sin verificar. No es un modelo real.'),
          ),
          const SizedBox(height: 8),
          for (final row in _specRows())
            ListTile(dense: true, title: Text(row.$1), trailing: Text(row.$2(v), style: const TextStyle(fontWeight: FontWeight.w600))),
          if (v.type.isElectric)
            const Padding(
              padding: EdgeInsets.fromLTRB(0, 8, 0, 0),
              child: AppCard(
                margin: EdgeInsets.symmetric(horizontal: 16),
                child: Padding(
                  padding: EdgeInsets.zero,
                  child: Text(
                    'Por qué la autonomía real es menor: la cifra declarada se mide en laboratorio. '
                    'En Bogotá influyen la altura, las pendientes, el tráfico, la climatización y la forma de conducir. '
                    'Usamos un factor de ejemplo de 85 %, que se validará con datos reales.',
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SourceLine(v.source),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(
              'Incentivos y requisitos: consúltalos siempre en fuentes oficiales vigentes.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => openPrudencia(context, question: '¿Qué debo tener en cuenta antes de comprar un vehículo eléctrico?'),
              icon: const PrudenciaMark(),
              label: const Text('Preguntar a Prudencia'),
            ),
          ),
        ],
      ),
    );
  }
}

class VehicleCompareScreen extends StatelessWidget {
  const VehicleCompareScreen({super.key, required this.vehicles});

  final List<Vehicle> vehicles;

  @override
  Widget build(BuildContext context) {
    final rows = _specRows();
    return Scaffold(
      appBar: AppBar(title: const Text('Comparación lado a lado')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: SampleDataBanner(text: 'Mismos campos para todos los modelos. Datos de ejemplo.'),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 20,
              columns: [
                const DataColumn(label: Text('')),
                for (final v in vehicles) DataColumn(label: SizedBox(width: 120, child: Text(v.name, maxLines: 2))),
              ],
              rows: [
                for (final r in rows)
                  DataRow(cells: [
                    DataCell(Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w600))),
                    for (final v in vehicles) DataCell(Text(r.$2(v))),
                  ]),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Recuerda: el costo total incluye seguro, impuestos, parqueadero y depreciación. Revísalo en «¿Necesito carro?».'),
          ),
        ],
      ),
    );
  }
}
