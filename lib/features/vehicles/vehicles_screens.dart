import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../prudencia/led/prudencia_led.dart';
import '../prudencia/prudencia_ui.dart';
import 'tco.dart';

class _T {
  static const title = 'Comparar vehículos';
  static const pause = 'Antes de comprar, hagamos una pausa: ¿lo necesitas o hay otra forma de moverte?';
  static const q1 = '¿Cuántos kilómetros recorres al mes?';
  static const q2 = '¿Para qué lo usarías sobre todo?';
  static const q3 = '¿Cuánto podrías invertir?';
  static const q4 = '¿Tienes dónde cargar en casa?';
  static const uses = ['Ir al trabajo o estudio', 'Trabajo con el vehículo', 'Paseos de fin de semana'];
  static const budgets = ['Hasta \$10 M', 'Hasta \$100 M', 'Más de \$100 M'];
  static const yes = 'Sí';
  static const no = 'No';
  static const alternatives = 'Si no compras, cubrir esos kilómetros cuesta al año:';
  static const kind = 'Tipo';
  static const all = 'Todos';
  static const tco5 = 'Costo total a 5 años';
  static const co2Year = 'CO₂ al año';
  static const range = 'Autonomía en Bogotá';
  static String declared(int km) => 'declarada: $km km';
  static const compare = 'Comparar';
  static String compareN(int n) => 'Comparar ($n de 3)';
  static const max3 = 'Puedes comparar hasta 3 vehículos.';
  static const order = 'Ordenamos por tecnología (eléctricos y micromovilidad primero), costo total y emisiones. Nunca por marca ni por acuerdos comerciales.';
  static const noLinks = 'CALLEJERO no vende vehículos ni tiene enlaces de compra.';
  static const chargers = 'Ver electrolineras en el mapa';
  static const noHomeCharge = 'Sin carga en casa, un eléctrico depende de electrolineras públicas: revisa cuáles te quedan cerca.';
  static const empty = 'No hay vehículos con ese filtro';
  static const emptyText = 'Prueba con otro tipo o presupuesto.';
  static const sample = 'Modelos ficticios de ejemplo: la muestra no publica fichas reales sin verificar.';
  static const residual = 'Valor de reventa';
  static const total = 'Total';
  static const specs = 'Ficha';
  static const price = 'Precio';
  static const warranty = 'Garantía';
  static const battery = 'Batería';
  static const charge = 'Carga';
  static const incentives = 'Incentivos';
  static const none = 'Ninguno';
  static const saveCmp = 'Guardar comparación';
  static const savedCmp = 'Comparación guardada en tu perfil';
  static const notEnough = 'Elige al menos 2 vehículos para comparar.';
  static const formula = 'Costo total = compra + energía + mantenimiento + seguros + impuestos + parqueo − valor de reventa';
}

/// Estado de las preguntas (se conserva mientras la app está abierta).
class _Answers {
  static double kmMonth = 600;
  static int use = 0;
  static int budget = 1;
  static bool? homeCharge;
  static VehicleKind? kind;
  static final Set<String> selected = {};
}

int _budgetMax(int i) => switch (i) { 0 => 10000000, 1 => 100000000, _ => 1 << 40 };

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final calc = TcoCalculator(state.config);
    final results = [
      for (final v in sampleVehicles)
        if ((_Answers.kind == null || v.kind == _Answers.kind) && v.priceCOP <= _budgetMax(_Answers.budget)) calc.compute(v, _Answers.kmMonth),
    ]..sort((a, b) {
        final t = TcoCalculator.techRank(a.vehicle).compareTo(TcoCalculator.techRank(b.vehicle));
        if (t != 0) return t;
        final m = a.y5.total.compareTo(b.y5.total);
        if (m != 0) return m;
        return a.co2KgYear.compareTo(b.co2KgYear);
      });
    final alt = calc.alternativesYear(_Answers.kmMonth);
    final sel = _Answers.selected;

    return Scaffold(
      appBar: AppBar(title: const Text(_T.title), actions: const [PrudenciaHeaderButton(contextLabel: 'Comparar vehículos')]),
      bottomNavigationBar: sel.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, Sp.s),
                child: PrimaryButton(
                  label: _T.compareN(sel.length),
                  icon: Icons.compare_rounded,
                  onPressed: sel.length < 2
                      ? () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.notEnough)))
                      : () => context.go('/compare/vehicles/compare?ids=${sel.join(',')}'),
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          const SizedBox(height: Sp.s),
          // Pausa de Prudencia en rojo: siempre visible en este módulo.
          PrudenciaAppearance(screenKey: 'vehicles', message: _T.pause, state: PrudenciaState.pausa, tone: AppearanceTone.red, important: true),
          // 3 preguntas + carga en casa
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.l, Sp.margin, 0),
            child: Row(children: [Expanded(child: Text(_T.q1, style: context.tt.titleSmall)), Text('${_Answers.kmMonth.round()} km', style: context.figure(16))]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.s),
            child: Slider(
              value: _Answers.kmMonth,
              min: 100,
              max: 3000,
              divisions: 29,
              label: '${_Answers.kmMonth.round()} km',
              onChanged: (v) => setState(() => _Answers.kmMonth = v),
            ),
          ),
          _question(_T.q2, [for (var i = 0; i < _T.uses.length; i++) AppChip(label: _T.uses[i], selected: _Answers.use == i, onTap: () => setState(() => _Answers.use = i))]),
          _question(_T.q3, [for (var i = 0; i < _T.budgets.length; i++) AppChip(label: _T.budgets[i], selected: _Answers.budget == i, onTap: () => setState(() => _Answers.budget = i))]),
          _question(_T.q4, [
            AppChip(label: _T.yes, selected: _Answers.homeCharge == true, onTap: () => setState(() => _Answers.homeCharge = true)),
            AppChip(label: _T.no, selected: _Answers.homeCharge == false, onTap: () => setState(() => _Answers.homeCharge = false)),
          ]),
          if (_Answers.homeCharge == false) ...[
            const SizedBox(height: Sp.s),
            NoticeBox(
              text: _T.noHomeCharge,
              kind: NoticeKind.yellow,
              trailing: TextButton(onPressed: () => context.go('/compare/map?layer=charging'), child: const Text(_T.chargers)),
            ),
          ],
          // Alternativas
          const SizedBox(height: Sp.l),
          AppCard(
            color: c.limaSuave,
            borderColor: Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_T.alternatives, style: context.tt.titleSmall),
                const SizedBox(height: Sp.s),
                for (final e in alt.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(children: [Expanded(child: Text(e.key, style: context.tt.bodyMedium)), Text(formatCop(e.value), style: context.figure(15))]),
                  ),
              ],
            ),
          ),
          // Filtros
          SectionTitle(_T.kind),
          ChipWrap(children: [
            AppChip(label: _T.all, selected: _Answers.kind == null, onTap: () => setState(() => _Answers.kind = null)),
            for (final k in VehicleKind.values) AppChip(label: k.label, icon: k.icon, selected: _Answers.kind == k, onTap: () => setState(() => _Answers.kind = k)),
          ]),
          const SizedBox(height: Sp.m),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.margin), child: Text(_T.order, style: context.meta)),
          const SizedBox(height: Sp.m),
          if (results.isEmpty) const EmptyState(icon: Icons.search_off_rounded, title: _T.empty, text: _T.emptyText),
          for (final r in results)
            _VehicleCard(
              r: r,
              selected: sel.contains(r.vehicle.id),
              onToggle: () => setState(() {
                if (sel.contains(r.vehicle.id)) {
                  sel.remove(r.vehicle.id);
                } else if (sel.length >= 3) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.max3)));
                } else {
                  sel.add(r.vehicle.id);
                }
              }),
            ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.margin), child: Text('${_T.sample} ${_T.noLinks}', style: context.meta)),
        ],
      ),
    );
  }

  Widget _question(String q, List<Widget> chips) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.margin, Sp.s), child: Text(q, style: context.tt.titleSmall)),
          ChipWrap(children: chips),
        ],
      );
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.r, required this.selected, required this.onToggle});

  final TcoResult r;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final v = r.vehicle;
    return AppCard(
      margin: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.m),
      stripe: v.powertrain.electric ? c.primario : c.carro,
      onTap: onToggle,
      semanticLabel: '${v.model}, ${v.powertrain.label}. ${_T.tco5}: ${formatCop(r.y5.total)}. ${_T.co2Year}: ${formatDecimal(r.co2KgYear, 0)} kg. ${selected ? 'Seleccionado' : ''}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(v.kind.icon, size: 28, color: c.texto),
              const SizedBox(width: Sp.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(v.model, style: context.tt.titleMedium),
                    Text('${v.kind.label} · ${v.powertrain.label} · ${formatCop(v.priceCOP)}', style: context.meta),
                  ],
                ),
              ),
              Checkbox(value: selected, onChanged: (_) => onToggle()),
            ],
          ),
          const SizedBox(height: Sp.s),
          Row(
            children: [
              Expanded(child: _kv(context, _T.tco5, formatCopShort(r.y5.total))),
              Expanded(child: _kv(context, _T.co2Year, '${formatDecimal(r.co2KgYear, 0)} kg')),
              Expanded(child: _kv(context, _T.range, '${v.rangeBogotaKm} km')),
            ],
          ),
          Text(_T.declared(v.rangeDeclaredKm), style: context.meta),
          if (r.incentives.isNotEmpty) ...[
            const SizedBox(height: Sp.s),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final i in r.incentives) TagLabel(i)]),
          ],
        ],
      ),
    );
  }

  Widget _kv(BuildContext context, String k, String v) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(v, style: context.figure(16)), Text(k, style: context.meta)],
      );
}

// ---------------------------------------------------------------------------
// Comparación lado a lado (hasta 3)
// ---------------------------------------------------------------------------

class VehicleCompareScreen extends StatefulWidget {
  const VehicleCompareScreen({super.key, required this.ids});

  final List<String> ids;

  @override
  State<VehicleCompareScreen> createState() => _VehicleCompareScreenState();
}

class _VehicleCompareScreenState extends State<VehicleCompareScreen> {
  int _years = 5;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final calc = TcoCalculator(state.config);
    final rs = [
      for (final id in widget.ids)
        for (final v in sampleVehicles)
          if (v.id == id) calc.compute(v, _Answers.kmMonth),
    ];
    if (rs.length < 2) {
      return Scaffold(appBar: AppBar(title: const Text(_T.compare)), body: ErrorState(message: _T.notEnough, onRetry: () => context.go('/compare/vehicles')));
    }
    final max = rs.map((r) => r.years(_years).parts.fold<int>(0, (s, p) => s + p.$2)).reduce((a, b) => a > b ? a : b);
    final partColors = [c.carro, c.amarillo, c.info, c.transporte, c.rojo, c.bicicleta];

    return Scaffold(
      appBar: AppBar(title: const Text(_T.compare), actions: const [PrudenciaHeaderButton(contextLabel: 'Comparación de vehículos')]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.margin, 0),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 1, label: Text('1 año')),
                ButtonSegment(value: 3, label: Text('3 años')),
                ButtonSegment(value: 5, label: Text('5 años')),
              ],
              selected: {_years},
              onSelectionChanged: (s) => setState(() => _years = s.first),
            ),
          ),
          const SizedBox(height: Sp.l),
          for (final r in rs) _StackedBar(r: r, years: _years, max: max, colors: partColors),
          // Leyenda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: Wrap(
              spacing: Sp.m,
              runSpacing: Sp.xs,
              children: [
                for (var i = 0; i < rs.first.y1.parts.length; i++)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 12, height: 12, color: partColors[i]),
                    const SizedBox(width: 4),
                    Text(rs.first.y1.parts[i].$1, style: context.meta),
                  ]),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.margin, 0), child: Text(_T.formula, style: context.meta)),
          SectionTitle(_T.specs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: DataTable(
              columnSpacing: Sp.l,
              columns: [const DataColumn(label: Text('')), for (final r in rs) DataColumn(label: SizedBox(width: 120, child: Text(r.vehicle.model, maxLines: 2)))],
              rows: [
                _row(_T.price, rs, (r) => formatCop(r.vehicle.priceCOP)),
                _row('${_T.total} ($_years a.)', rs, (r) => formatCop(r.years(_years).total)),
                _row(_T.residual, rs, (r) => formatCop(r.years(_years).residual)),
                _row(_T.co2Year, rs, (r) => '${formatDecimal(r.co2KgYear, 0)} kg'),
                _row(_T.range, rs, (r) => '${r.vehicle.rangeBogotaKm} km'),
                _row(_T.warranty, rs, (r) => '${r.vehicle.warrantyYears} años${r.vehicle.warrantyKm > 0 ? ' / ${r.vehicle.warrantyKm} km' : ''}'),
                _row(_T.battery, rs, (r) => r.vehicle.batteryKWh == null ? '—' : '${formatDecimal(r.vehicle.batteryKWh!, 1)} kWh · ${r.vehicle.batteryWarrantyYears ?? '—'} años'),
                _row(_T.charge, rs, (r) => r.vehicle.chargingOptions.join(', ')),
                _row(_T.incentives, rs, (r) => r.incentives.isEmpty ? _T.none : r.incentives.join('\n')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.l, Sp.margin, 0),
            child: Column(
              children: [
                SecondaryButton(
                  label: _T.saveCmp,
                  icon: Icons.bookmark_add_rounded,
                  onPressed: () {
                    if (!requireAccount(context)) return;
                    state.update(() => state.savedComparisons.add([for (final r in rs) r.vehicle.id]));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.savedCmp)));
                  },
                ),
                LinkButton(label: _T.chargers, icon: Icons.ev_station_rounded, onPressed: () => context.go('/compare/map?layer=charging')),
                Text('${_T.sample} ${_T.noLinks}', style: context.meta),
                const SizedBox(height: Sp.s),
                Text(S.sourceLine(rs.first.vehicle.source.label, formatDateNumeric(rs.first.vehicle.source.updatedAt)), style: context.meta),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _row(String label, List<TcoResult> rs, String Function(TcoResult) f) => DataRow(cells: [
        DataCell(Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        for (final r in rs) DataCell(Text(f(r))),
      ]);
}

class _StackedBar extends StatelessWidget {
  const _StackedBar({required this.r, required this.years, required this.max, required this.colors});

  final TcoResult r;
  final int years;
  final int max;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final b = r.years(years);
    final parts = b.parts;
    return Semantics(
      label: '${r.vehicle.model}: ${_T.total} ${formatCop(b.total)} en $years años, ${parts.map((p) => '${p.$1} ${formatCop(p.$2)}').join(', ')}, menos reventa ${formatCop(b.residual)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Expanded(child: Text(r.vehicle.model, style: context.tt.titleSmall)), Text(formatCopShort(b.total), style: context.figure(16))]),
            const SizedBox(height: Sp.xs),
            LayoutBuilder(
              builder: (_, box) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Row(
                  children: [
                    for (var i = 0; i < parts.length; i++)
                      if (parts[i].$2 > 0) Container(width: box.maxWidth * parts[i].$2 / max, height: 22, color: colors[i]),
                  ],
                ),
              ),
            ),
            Text('${_T.residual}: −${formatCopShort(b.residual)}', style: context.meta),
          ],
        ),
      ),
    );
  }
}
