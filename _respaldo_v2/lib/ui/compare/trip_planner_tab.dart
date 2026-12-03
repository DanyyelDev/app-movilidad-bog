import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../services/trip_planner.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../util/format.dart';
import '../shell.dart';
import '../widgets/common.dart';

class TripPlannerTab extends StatelessWidget {
  const TripPlannerTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final origin = state.plannerOrigin;
    final dest = state.plannerDest;
    final ready = origin != null && dest != null && origin != dest;
    // Valores no nulos para la rama "ready" (Dart no promueve a través de `ready`).
    final Place from = origin ?? samplePlaces.first;
    final Place to = dest ?? samplePlaces.first;
    final options = ready ? const TripPlanner().plan(from, to, state.weights) : <TripOption>[];
    final viable = options.where((o) => o.viable).toList();
    final rest = options.where((o) => o != (viable.isEmpty ? null : viable.first)).toList();
    final saved = ready && state.isTripSaved(from, to);

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
          child: Row(
            children: [
              const _RouteDots(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  children: [
                    _PlacePicker(label: 'Desde', value: origin, onChanged: (p) => state.setPlannerPlaces(p, dest)),
                    const Divider(),
                    _PlacePicker(label: 'Hasta', value: dest, onChanged: (p) => state.setPlannerPlaces(origin, p)),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              CircleIconButton(
                icon: Icons.swap_vert_rounded,
                tooltip: 'Intercambiar origen y destino',
                onPressed: () => state.setPlannerPlaces(dest, origin),
              ),
            ],
          ),
        ),
        if (!ready)
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
            child: Column(
              children: [
                const IconTile(Icons.alt_route, color: CColors.lime, size: 64),
                const SizedBox(height: 16),
                Text(
                  origin != null && origin == dest ? 'El origen y el destino son iguales' : 'Elige origen y destino',
                  style: display(20),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Compararemos caminar, bicicleta, transporte público, movilidad compartida y vehículo particular.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: CColors.muted),
                ),
              ],
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${options.length} formas de ir · estimado',
                    style: const TextStyle(color: CColors.muted, fontSize: 13),
                  ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                  onPressed: () => _showWeights(context),
                  icon: const Icon(Icons.tune_rounded, size: 18),
                  label: const Text('Mis prioridades'),
                ),
              ],
            ),
          ),
          if (viable.isNotEmpty) _BestCard(option: viable.first),
          const SizedBox(height: 12),
          CallejeroMap(
            height: 200,
            lines: [
              for (final o in viable.take(3).toList().reversed)
                MapLine(points: o.path, color: o.mode.color, width: o == viable.first ? 6.0 : 3.5),
            ],
            pins: [
              MapPin(point: from.point, icon: Icons.trip_origin, color: CColors.text, label: 'Origen: ${from.name}'),
              MapPin(point: to.point, icon: Icons.place, color: CColors.lime, label: 'Destino: ${to.name}'),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Column(
              children: [
                for (var i = 0; i < rest.length; i++) ...[
                  if (i > 0) const Divider(),
                  _OptionRow(option: rest[i], rank: i + 2),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      state.toggleSavedTrip(from, to);
                      showSnack(context, saved ? 'Comparación eliminada de guardados.' : 'Comparación guardada en Mi perfil.');
                    },
                    icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 18),
                    label: Text(saved ? 'Guardada' : 'Guardar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openPrudencia(
                      context,
                      question: '¿Qué diferencia hay entre las opciones para ir de ${from.name} a ${to.name}?',
                    ),
                    icon: const PrudenciaMark(size: 18),
                    label: const Text('Explicar'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: CColors.surface2, foregroundColor: CColors.text),
              onPressed: () => state.openCompareSub(CompareTabs.calculator),
              icon: const Icon(Icons.calculate_outlined, size: 18),
              label: const Text('¿Y si comparo el costo de tener carro?'),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: SampleDataBanner(text: 'Estimaciones con trazados aproximados, no rutas reales por calles.'),
          ),
        ],
      ],
    );
  }

  void _showWeights(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('¿Qué es importante para ti?', style: display(22)),
              const SizedBox(height: 6),
              const Text(
                'El orden de las alternativas cambia según estas prioridades. Ningún aliado puede pagar por aparecer primero.',
                style: TextStyle(color: CColors.muted),
              ),
              const SizedBox(height: 16),
              const WeightsEditor(),
              const SizedBox(height: 8),
              TextButton(onPressed: () => _showMethod(context), child: const Text('¿Cómo se calcula el puntaje?')),
            ],
          ),
        ),
      ),
    );
  }

  void _showMethod(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CColors.surface,
        title: Text('¿Cómo ordenamos?', style: display(20)),
        content: const SingleChildScrollView(
          child: Text(
            'Cada alternativa recibe un puntaje de 0 a 100.\n\n'
            '1. Comparamos tiempo, costo, emisiones y comodidad entre las opciones viables.\n'
            '2. La mejor en cada criterio recibe el máximo y la peor el mínimo.\n'
            '3. Sumamos los criterios según tus prioridades.\n\n'
            'Caminar y bicicleta se marcan como no viables en distancias largas. '
            'Los valores del prototipo son estimaciones de ejemplo y ninguna marca influye en el orden.',
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
      ),
    );
  }
}

class _RouteDots extends StatelessWidget {
  const _RouteDots();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: CColors.text, width: 2)),
          ),
          Container(width: 2, height: 34, color: CColors.line),
          Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: CColors.lime)),
        ],
      ),
    );
  }
}

class _PlacePicker extends StatelessWidget {
  const _PlacePicker({required this.label, required this.value, required this.onChanged});

  final String label;
  final Place? value;
  final ValueChanged<Place?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Place>(
          isExpanded: true,
          value: value,
          dropdownColor: CColors.surface2,
          borderRadius: BorderRadius.circular(CRadius.tile),
          icon: const Icon(Icons.expand_more_rounded, color: CColors.muted),
          hint: Text('$label: elegir lugar', style: const TextStyle(color: CColors.muted, fontSize: 15)),
          selectedItemBuilder: (_) => [
            for (final p in samplePlaces)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
              ),
          ],
          items: [
            for (final p in samplePlaces)
              DropdownMenuItem(value: p, child: Text(p.name, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _BestCard extends StatelessWidget {
  const _BestCard({required this.option});

  final TripOption option;

  @override
  Widget build(BuildContext context) {
    final o = option;
    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Pill('Mejor para ti', filled: true),
              const Spacer(),
              Semantics(
                label: 'Puntaje ${o.score.round()} de 100',
                child: ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Puntaje ', style: TextStyle(fontSize: 12, color: CColors.muted)),
                        TextSpan(text: '${o.score.round()}', style: display(22, weight: FontWeight.w700)),
                        const TextSpan(text: '/100', style: TextStyle(fontSize: 12, color: CColors.muted)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ModeAvatar(o.mode, size: 52, emphasize: true),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o.mode.label, style: display(24)),
                    const SizedBox(height: 2),
                    Text(o.reasons.join(' · '), style: const TextStyle(fontSize: 13, color: CColors.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              _Metric(icon: Icons.schedule_rounded, text: formatMinutes(o.minutes)),
              _Metric(icon: Icons.payments_outlined, text: o.costCop == 0 ? 'Sin costo' : formatCop(o.costCop)),
              _Metric(icon: Icons.eco_outlined, text: formatCo2(o.co2Grams)),
              if (o.transfers > 0) _Metric(icon: Icons.sync_alt, text: '${o.transfers} transbordo${o.transfers > 1 ? 's' : ''}'),
            ],
          ),
          const SizedBox(height: 12),
          ThinBar(value: o.score / 100),
          const SizedBox(height: 10),
          for (final n in o.notes) Text('· $n', style: const TextStyle(fontSize: 12, color: CColors.muted)),
        ],
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.option, required this.rank});

  final TripOption option;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final o = option;
    final muted = !o.viable;
    return Opacity(
      opacity: muted ? 0.55 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModeAvatar(o.mode, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(muted ? o.mode.label : '$rank. ${o.mode.label}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(
                    '${formatMinutes(o.minutes)} · ${o.costCop == 0 ? 'sin costo' : formatCop(o.costCop)} · ${formatCo2(o.co2Grams)}'
                    '${o.transfers > 0 ? ' · ${o.transfers} transb.' : ''}',
                    style: const TextStyle(fontSize: 12.5, color: CColors.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    muted ? o.notes.first : o.reasons.join(' · '),
                    style: const TextStyle(fontSize: 12, color: CColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (o.viable)
              Semantics(
                label: 'Puntaje ${o.score.round()} de 100',
                child: ExcludeSemantics(child: Text('${o.score.round()}', style: display(20))),
              )
            else
              const Pill('No viable', color: CColors.muted),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: CColors.muted),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}
