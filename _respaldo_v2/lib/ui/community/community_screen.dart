import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../util/format.dart';
import '../widgets/common.dart';
import 'publish_route_screen.dart';

/// Módulo Comunidad: ¿cómo se mueve Bogotá?
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  TravelMode? _mode;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final routes = state.visibleRoutes.where((r) => _mode == null || r.mode == _mode).toList();
    final modes = {for (final r in state.visibleRoutes) r.mode}.toList();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const ScreenHeader(title: 'Comunidad', subtitle: '¿Cómo se mueve Bogotá?'),
          ChipRow(
            children: [
              SelectChip(label: 'Todos', selected: _mode == null, onTap: () => setState(() => _mode = null)),
              for (final m in modes)
                SelectChip(
                  icon: m.icon,
                  iconColor: m.color,
                  label: m.label,
                  selected: _mode == m,
                  onTap: () => setState(() => _mode = m),
                ),
            ],
          ),
          const SizedBox(height: 8),
          CallejeroMap(
            height: 230,
            lines: [for (final r in routes) MapLine(points: r.points, color: r.mode.color, width: 4)],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      for (final m in modes) _Legend(color: m.color, label: _short(m)),
                    ],
                  ),
                ),
                const Icon(Icons.shield_outlined, size: 14, color: CColors.muted),
                const SizedBox(width: 4),
                const Text('Inicio y fin ocultos', style: TextStyle(fontSize: 11.5, color: CColors.muted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PublishRouteScreen()),
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Publicar mi recorrido'),
            ),
          ),
          SectionTitle(
            'Rutas recomendadas',
            action: IconButton(
              tooltip: 'Normas de la comunidad',
              icon: const Icon(Icons.shield_outlined, color: CColors.muted),
              onPressed: () => _showRules(context),
            ),
          ),
          for (final r in routes) RouteCard(route: r),
          const SectionTitle('Comunidades'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < sampleGroups.length; i++) ...[
                  if (i > 0) const Divider(),
                  _GroupRow(group: sampleGroups[i]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Pill('Versión 2', color: CColors.violet),
                    SizedBox(width: 8),
                    Expanded(child: Text('Personas con recorridos similares', style: TextStyle(fontWeight: FontWeight.w600))),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Para evitar el seguimiento de personas, las coincidencias se harán solo dentro de comunidades, '
                  'con aceptación mutua, mayoría de edad, bloqueo y reporte.',
                  style: TextStyle(color: CColors.muted, height: 1.45),
                ),
                TextButton(onPressed: () => _showRules(context), child: const Text('Ver normas de seguridad')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _short(TravelMode m) => switch (m) {
        TravelMode.bikeTransit => 'Bici + TM',
        TravelMode.transit => 'TransMilenio',
        TravelMode.walk => 'A pie',
        TravelMode.bike => 'Bici',
        _ => m.label,
      };

  void _showRules(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CColors.surface,
        title: Text('Normas y privacidad', style: display(20)),
        content: const SingleChildScrollView(
          child: Text(
            '· Publicar es siempre voluntario y puedes elegir quién lo ve.\n'
            '· Ocultamos ~400 m al inicio y al final de cada recorrido.\n'
            '· No mostramos ubicación en tiempo real ni horarios exactos.\n'
            '· Las publicaciones nuevas pasan por moderación antes de ser visibles.\n'
            '· Puedes reportar contenido inapropiado y bloquear personas.\n'
            '· No se permite información falsa, discriminatoria ni comercial encubierta.',
            style: TextStyle(height: 1.5),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 14, height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11.5, color: CColors.muted)),
      ],
    );
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({required this.group});

  final CommunityGroup group;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final g = group;
    final joined = state.joinedGroupIds.contains(g.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          IconTile(g.icon, color: CColors.lime, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '${g.members + (joined ? 1 : 0)} miembros (ejemplo)',
                  style: const TextStyle(fontSize: 12, color: CColors.muted),
                ),
              ],
            ),
          ),
          joined
              ? OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => state.toggleGroup(g.id),
                  child: const Text('Salir'),
                )
              : FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                  onPressed: () => state.toggleGroup(g.id),
                  child: const Text('Unirme'),
                ),
        ],
      ),
    );
  }
}

class RouteCard extends StatelessWidget {
  const RouteCard({super.key, required this.route});

  final CommunityRoute route;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final r = route;
    final liked = state.likedRouteIds.contains(r.id);
    final saved = state.savedRouteIds.contains(r.id);

    return AppCard(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 6),
      onTap: () => openRouteDetail(context, r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ModeAvatar(r.mode, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                      '${r.author}${r.minutes != null ? ' · ${formatMinutes(r.minutes!)}' : ''}',
                      style: const TextStyle(fontSize: 12, color: CColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(r.comment, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(height: 1.45)),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              IconButton(
                tooltip: liked ? 'Quitar me gusta' : 'Me gusta',
                icon: Icon(liked ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: liked ? CColors.lime : CColors.muted, size: 20),
                onPressed: () => state.toggleLike(r.id),
              ),
              Text('${r.likes + (liked ? 1 : 0)}', style: const TextStyle(color: CColors.muted, fontSize: 13)),
              IconButton(
                tooltip: saved ? 'Quitar de guardados' : 'Guardar ruta',
                icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: saved ? CColors.lime : CColors.muted, size: 20),
                onPressed: () => state.toggleSavedRoute(r.id),
              ),
              if (r.ratingCount > 0) Text('★ ${formatDecimal(r.rating)}', style: const TextStyle(color: CColors.muted, fontSize: 13)),
              const Spacer(),
              PopupMenuButton<String>(
                tooltip: 'Más opciones',
                color: CColors.surface2,
                icon: const Icon(Icons.more_horiz_rounded, color: CColors.muted),
                onSelected: (v) {
                  if (v == 'compare') {
                    state.openPlanner(origin: placeById(r.originId), dest: placeById(r.destId));
                  } else if (v == 'report') {
                    showSnack(context, 'Gracias. El equipo de moderación revisará este contenido.');
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'compare', child: Text('Comparar alternativas')),
                  PopupMenuItem(value: 'report', child: Text('Reportar contenido')),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> openRouteDetail(BuildContext context, CommunityRoute route) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => RouteDetailScreen(route: route)),
  );
}

class RouteDetailScreen extends StatelessWidget {
  const RouteDetailScreen({super.key, required this.route});

  final CommunityRoute route;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final r = route;
    final origin = placeById(r.originId);
    final dest = placeById(r.destId);
    return Scaffold(
      appBar: AppBar(title: Text(r.mode.label, style: display(18))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Text(r.title, style: display(26, height: 1.15)),
          ),
          CallejeroMap(lines: [MapLine(points: r.points, color: r.mode.color, width: 6)]),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, size: 14, color: CColors.muted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Zona aproximada: ${origin.zone} → ${dest.zone}. Inicio y fin ocultos.',
                    style: const TextStyle(fontSize: 12, color: CColors.muted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ModeAvatar(r.mode, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.author, style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text(
                            'Publicado el ${formatDate(r.createdAt)}${r.minutes != null ? ' · ${formatMinutes(r.minutes!)}' : ''}',
                            style: const TextStyle(fontSize: 12, color: CColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(r.comment, style: const TextStyle(fontSize: 15, height: 1.5)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                state.openPlanner(origin: origin, dest: dest);
              },
              icon: const Icon(Icons.alt_route),
              label: const Text('Comparar alternativas para este trayecto'),
            ),
          ),
        ],
      ),
    );
  }
}
