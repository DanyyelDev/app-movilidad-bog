import 'package:flutter/material.dart';

import '../../services/cost_calculator.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../util/format.dart';
import '../shell.dart';
import '../widgets/common.dart';

/// "¿Necesito carro?": costo mensual de tener un vehículo frente a combinar
/// alternativas. Es la puerta de entrada al comparador de vehículos.
class CostCalculatorTab extends StatefulWidget {
  const CostCalculatorTab({super.key});

  @override
  State<CostCalculatorTab> createState() => _CostCalculatorTabState();
}

class _CostCalculatorTabState extends State<CostCalculatorTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = AppScope.of(context);
    final p = state.costParams;
    final r = const CostCalculator().compute(p);
    final saves = r.monthlySavings > 0;

    void change(VoidCallback fn) => setState(fn);

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      children: [
        // --- Resultado primero: es lo que la persona vino a ver ---
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(saves ? 'Ahorro estimado al combinar alternativas' : 'Con estos supuestos'),
              const SizedBox(height: 10),
              Semantics(
                label: saves
                    ? 'Ahorrarías ${formatCop(r.monthlySavings)} al mes'
                    : 'Tener carro cuesta ${formatCop(-r.monthlySavings)} menos al mes',
                child: ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: formatCopShort(r.monthlySavings.abs()),
                          style: display(44, weight: FontWeight.w700, color: saves ? CColors.lime : CColors.warn, height: 1),
                        ),
                        const TextSpan(text: '  al mes', style: TextStyle(fontSize: 14, color: CColors.muted)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                saves
                    ? 'Unos ${formatCopShort(r.yearlySavings)} al año frente a tener carro ${p.electric ? 'eléctrico' : 'a gasolina'}.'
                    : 'Tener carro sale más barato. Revisa si tu uso es realista y compara modelos con criterios iguales.',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              _CostBar(
                icon: Icons.directions_car_outlined,
                label: 'Tener carro',
                value: r.owningTotal,
                max: r.owningTotal > r.alternativesTotal ? r.owningTotal : r.alternativesTotal,
                color: CColors.muted,
              ),
              const SizedBox(height: 12),
              _CostBar(
                icon: Icons.directions_bus_outlined,
                label: 'Combinar alternativas',
                value: r.alternativesTotal,
                max: r.owningTotal > r.alternativesTotal ? r.owningTotal : r.alternativesTotal,
                color: CColors.lime,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Cómo te mueves'),
              const SizedBox(height: 8),
              _SliderRow(
                label: 'Días a la semana',
                value: p.daysPerWeek,
                min: 1,
                max: 7,
                divisions: 6,
                display: '${p.daysPerWeek.round()} días',
                onChanged: (v) => change(() => p.daysPerWeek = v),
              ),
              _SliderRow(
                label: 'Kilómetros por día (ida y vuelta)',
                value: p.kmPerDay,
                min: 2,
                max: 80,
                divisions: 39,
                display: '${p.kmPerDay.round()} km',
                onChanged: (v) => change(() => p.kmPerDay = v),
              ),
              _SliderRow(
                label: 'Viajes en bici',
                value: p.bikeShare,
                min: 0,
                max: 1,
                divisions: 10,
                display: '${(p.bikeShare * 100).round()} %',
                onChanged: (v) => change(() => p.bikeShare = v),
              ),
              _SliderRow(
                label: 'Viajes en taxi o app al mes',
                value: p.taxiTripsPerMonth,
                min: 0,
                max: 40,
                divisions: 40,
                display: '${p.taxiTripsPerMonth.round()}',
                onChanged: (v) => change(() => p.taxiTripsPerMonth = v),
              ),
              const SizedBox(height: 8),
              const SectionLabel('El vehículo que considerarías'),
              const SizedBox(height: 10),
              _Segmented(
                options: const ['Gasolina', 'Eléctrico'],
                selected: p.electric ? 1 : 0,
                onSelect: (i) => change(() => p.setElectric(i == 1)),
              ),
              const SizedBox(height: 14),
              _MoneyField(label: 'Precio del vehículo', value: p.vehiclePrice, onChanged: (v) => change(() => p.vehiclePrice = v)),
              const SizedBox(height: 4),
              _SliderRow(
                label: 'Parqueadero mensual',
                value: p.parkingMonth,
                min: 0,
                max: 600000,
                divisions: 24,
                display: formatCop(p.parkingMonth),
                onChanged: (v) => change(() => p.parkingMonth = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: const Text('Detalle y supuestos', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Valores de ejemplo, editables', style: TextStyle(color: CColors.muted, fontSize: 13)),
              childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Breakdown(title: 'Tener carro', lines: r.owning)),
                    const SizedBox(width: 16),
                    Expanded(child: _Breakdown(title: 'Alternativas', lines: r.alternatives)),
                  ],
                ),
                const SizedBox(height: 16),
                _MoneyField(label: 'Pasaje TransMilenio / SITP', value: p.transitFare, onChanged: (v) => change(() => p.transitFare = v)),
                _MoneyField(label: 'Costo promedio de un viaje en taxi', value: p.taxiTripCost, onChanged: (v) => change(() => p.taxiTripCost = v)),
                _MoneyField(label: 'SOAT al año', value: p.soatYear, onChanged: (v) => change(() => p.soatYear = v)),
                _PercentField(label: 'Depreciación anual', value: p.depreciationRate, onChanged: (v) => change(() => p.depreciationRate = v)),
                _PercentField(label: 'Seguro anual (sobre el precio)', value: p.insuranceRate, onChanged: (v) => change(() => p.insuranceRate = v)),
                _PercentField(key: ValueKey('tax-${p.electric}'), label: 'Impuesto vehicular anual', value: p.taxRate, onChanged: (v) => change(() => p.taxRate = v)),
                _MoneyField(key: ValueKey('energy-${p.electric}'), label: p.electric ? 'Energía por km' : 'Combustible por km', value: p.energyPerKm, onChanged: (v) => change(() => p.energyPerKm = v)),
                _MoneyField(key: ValueKey('maint-${p.electric}'), label: 'Mantenimiento por km', value: p.maintenancePerKm, onChanged: (v) => change(() => p.maintenancePerKm = v)),
                _MoneyField(label: 'Alquiler de carro por día', value: p.carRentalPerDay, onChanged: (v) => change(() => p.carRentalPerDay = v)),
                _SliderRow(
                  label: 'Días de alquiler al año',
                  value: p.carRentalDaysPerYear,
                  min: 0,
                  max: 30,
                  divisions: 30,
                  display: '${p.carRentalDaysPerYear.round()} días',
                  onChanged: (v) => change(() => p.carRentalDaysPerYear = v),
                ),
                Text(
                  'Uso estimado: ${p.kmPerMonth.round()} km al mes. No incluye crédito, intereses ni el valor de tu tiempo. '
                  'Las restricciones como el pico y placa cambian: consulta la medida vigente.',
                  style: const TextStyle(fontSize: 12, color: CColors.muted),
                ),
              ],
            ),
          ),
        ),
        const SectionTitle('Antes de decidir, pregúntate'),
        const _Question('¿Cuántos de tus viajes de la semana realmente necesitan un carro?'),
        const _Question('¿Podrías resolver los viajes ocasionales con alquiler, taxi o carro compartido?'),
        const _Question('¿Dónde vas a parquear y, si es eléctrico, dónde vas a cargar?'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: OutlinedButton.icon(
            onPressed: () => state.openCompareSub(CompareTabs.vehicles),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text('Si lo necesitas: comparar vehículos'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: OutlinedButton.icon(
            onPressed: () => openPrudencia(context, question: '¿Realmente necesito un carro?'),
            icon: const PrudenciaMark(size: 18),
            label: const Text('Hablarlo con Prudencia'),
          ),
        ),
      ],
    );
  }
}

class _CostBar extends StatelessWidget {
  const _CostBar({required this.icon, required this.label, required this.value, required this.max, required this.color});

  final IconData icon;
  final String label;
  final double value;
  final double max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fraction = max <= 0 ? 0.0 : value / max;
    return Semantics(
      label: '$label: ${formatCop(value)} al mes',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
                Text(formatCop(value), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 6),
            ThinBar(value: fraction, color: color, height: 10),
          ],
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.options, required this.selected, required this.onSelect});

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: CColors.surface2, borderRadius: BorderRadius.circular(CRadius.tile)),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == selected,
                child: Material(
                  color: i == selected ? CColors.text : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelect(i),
                    child: SizedBox(
                      height: 42,
                      child: Center(
                        child: Text(
                          options[i],
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: i == selected ? CColors.bg : CColors.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String display;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(color: CColors.muted, fontSize: 14))),
              Text(display, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Slider(
          value: value.clamp(min, max).toDouble(),
          min: min,
          max: max,
          divisions: divisions,
          label: display,
          semanticFormatterCallback: (_) => '$label: $display',
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _MoneyField extends StatelessWidget {
  const _MoneyField({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        initialValue: value.round().toString(),
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, prefixText: '\$ ', helperText: formatCop(value)),
        onChanged: (t) {
          final v = parseNumber(t);
          if (v != null && v >= 0) onChanged(v);
        },
      ),
    );
  }
}

class _PercentField extends StatelessWidget {
  const _PercentField({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        initialValue: formatDecimal(value * 100, 1),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: '%'),
        onChanged: (t) {
          final v = double.tryParse(t.replaceAll(',', '.'));
          if (v != null && v >= 0 && v <= 100) onChanged(v / 100);
        },
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.title, required this.lines});

  final String title;
  final List<CostLine> lines;

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12, color: CColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(l.label, style: small)),
                Text(formatCopShort(l.monthly), style: small.copyWith(color: CColors.text)),
              ],
            ),
          ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.help_outline_rounded, size: 18, color: CColors.lime),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }
}
