import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../services/trip_planner.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../util/format.dart';
import '../community/community_screen.dart';
import '../news/article_screen.dart';
import '../widgets/common.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final featured = sampleArticles.firstWhere((a) => a.featured);

    // Trayecto frecuente: el primero guardado o uno de ejemplo hacia el museo.
    final saved = state.savedTrips.isNotEmpty ? state.savedTrips.first : null;
    final origin = saved != null ? placeById(saved.originId) : placeById('unal');
    final dest = saved != null ? placeById(saved.destId) : placeById('anden');
    final options = const TripPlanner().plan(origin, dest, state.weights);
    final top3 = options.where((o) => o.viable).take(3).toList();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          ScreenHeader(
            title: state.alias == 'Invitado' ? 'Hola' : 'Hola, ${state.alias}',
            subtitle: 'Callejero · El Andén',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: _SearchBox(onTap: () => _pickDestination(context)),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Tu trayecto frecuente', style: display(17))),
                    const Text('Estimación de ejemplo', style: TextStyle(fontSize: 11, color: CColors.muted)),
                  ],
                ),
                const SizedBox(height: 10),
                _RouteLine(from: origin.name, to: dest.name),
                const SizedBox(height: 12),
                const RouteSketch(height: 112),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < top3.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _ModeMini(option: top3[i], best: i == 0)),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => state.openPlanner(origin: origin, dest: dest),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text('Ver las ${options.length} formas de ir'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () => state.openCompareSub(CompareTabs.calculator),
            child: const Row(
              children: [
                IconTile(Icons.calculate_outlined, color: CColors.lime),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('¿Necesito carro?', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                      SizedBox(height: 2),
                      Text('Compara lo que cuesta tener uno', style: TextStyle(fontSize: 13, color: CColors.muted)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: CColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () => openArticle(context, 'espacio'),
            child: const Row(
              children: [
                IconTile(Icons.museum_outlined, color: CColors.cyan),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Desde El Andén', style: TextStyle(fontSize: 12, color: CColors.muted)),
                      SizedBox(height: 2),
                      Text('¿Cuánto espacio ocupa moverse?', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: CColors.muted),
              ],
            ),
          ),
          SectionTitle(
            'Actualidad',
            action: TextButton(onPressed: () => state.goToTab(Tabs.news), child: const Text('Ver todo')),
          ),
          AppCard(
            onTap: () => openArticle(context, featured.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    KindBadge(featured.kind),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${featured.source.label} · ${formatDate(featured.published)}',
                        style: const TextStyle(fontSize: 12, color: CColors.muted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(featured.title, style: display(19, height: 1.2)),
              ],
            ),
          ),
          SectionTitle(
            'Rutas de la comunidad',
            action: TextButton(onPressed: () => state.goToTab(Tabs.community), child: const Text('Ver más')),
          ),
          SizedBox(
            height: 138,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: sampleRoutes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final r = sampleRoutes[i];
                return SizedBox(
                  width: 230,
                  child: AppCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.all(14),
                    onTap: () => openRouteDetail(context, r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ModeAvatar(r.mode, size: 32),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                r.mode.label,
                                style: const TextStyle(fontSize: 12, color: CColors.muted),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Text(
                          '${r.minutes != null ? '${formatMinutes(r.minutes!)} · ' : ''}★ ${formatDecimal(r.rating)}',
                          style: const TextStyle(fontSize: 12, color: CColors.muted),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: SampleDataBanner(),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDestination(BuildContext context) async {
    final state = AppScope.read(context);
    final dest = await showModalBottomSheet<Place>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        builder: (context, controller) => ListView(
          controller: controller,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
              child: Text('¿A dónde quieres ir?', style: display(22)),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'En el prototipo eliges entre lugares de ejemplo. El MVP tendrá búsqueda de direcciones.',
                style: TextStyle(color: CColors.muted, fontSize: 13),
              ),
            ),
            for (final p in samplePlaces)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: const IconTile(Icons.place_outlined, size: 40),
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(p.zone, style: const TextStyle(color: CColors.muted)),
                onTap: () => Navigator.pop(context, p),
              ),
          ],
        ),
      ),
    );
    if (dest != null) {
      state.openPlanner(
        origin: state.plannerOrigin ?? (dest.id == 'anden' ? placeById('unal') : placeById('anden')),
        dest: dest,
      );
    }
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '¿A dónde quieres ir? Buscar destino',
      child: Material(
        color: CColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: const SizedBox(
            height: 56,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: CColors.muted),
                    SizedBox(width: 12),
                    Text('¿A dónde quieres ir?', style: TextStyle(fontSize: 16, color: CColors.muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RouteLine extends StatelessWidget {
  const _RouteLine({required this.from, required this.to});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 13, color: CColors.muted);
    return Semantics(
      label: 'De $from a $to',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: CColors.text, width: 2)),
            ),
            const SizedBox(width: 6),
            Flexible(child: Text(from, style: style, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            const Expanded(child: Divider()),
            const SizedBox(width: 8),
            Container(width: 9, height: 9, decoration: const BoxDecoration(shape: BoxShape.circle, color: CColors.lime)),
            const SizedBox(width: 6),
            Flexible(child: Text(to, style: style, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}

class _ModeMini extends StatelessWidget {
  const _ModeMini({required this.option, required this.best});

  final TripOption option;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final o = option;
    return Semantics(
      label: '${o.mode.label}: ${formatMinutes(o.minutes)}, '
          '${o.costCop == 0 ? 'sin costo' : formatCop(o.costCop)}, ${formatCo2(o.co2Grams)}${best ? ', mejor opción' : ''}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: CColors.surface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: best ? CColors.lime : CColors.line, width: best ? 1.5 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(o.mode.icon, size: 20, color: best ? CColors.lime : CColors.text),
                  const Spacer(),
                  if (best) const Pill('Mejor', filled: true),
                ],
              ),
              const SizedBox(height: 8),
              Text(_short(o.mode), style: const TextStyle(fontSize: 12.5, color: CColors.muted), overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '${o.minutes.round()}', style: display(26, height: 1.1)),
                    const TextSpan(text: ' min', style: TextStyle(fontSize: 13, color: CColors.muted)),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                o.costCop == 0 ? 'Sin costo' : formatCopShort(o.costCop),
                style: const TextStyle(fontSize: 12, color: CColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _short(TravelMode m) => switch (m) {
        TravelMode.transit => 'TransMilenio',
        TravelMode.shared => 'Taxi',
        TravelMode.bikeTransit => 'Bici + TM',
        TravelMode.ev => 'Eléctrico',
        TravelMode.car => 'Carro',
        _ => m.label,
      };
}
