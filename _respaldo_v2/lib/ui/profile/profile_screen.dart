import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../community/community_screen.dart';
import '../news/article_screen.dart';
import '../widgets/common.dart';

Future<void> openProfile(BuildContext context) {
  return Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()));
}

/// Mi perfil: preferencias, guardados, publicaciones, privacidad y datos.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _topics = ['Transporte público', 'Bicicleta', 'Movilidad eléctrica', 'Calidad del aire', 'Comunidad'];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final savedArticles = sampleArticles.where((a) => state.savedArticleIds.contains(a.id)).toList();
    final savedRoutes = [
      for (final id in state.savedRouteIds)
        if (state.routeById(id) != null) state.routeById(id)!,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 16),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: CColors.lime, shape: BoxShape.circle),
                  child: Text(
                    state.alias.characters.first.toUpperCase(),
                    style: display(26, weight: FontWeight.w700, color: CColors.onLime),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.alias, style: display(22)),
                      const SizedBox(height: 2),
                      const Text('Tus datos se guardan solo en este teléfono', style: TextStyle(fontSize: 13, color: CColors.muted)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Cambiar nombre visible',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editAlias(context, state),
                ),
              ],
            ),
          ),

          // --- Prioridades ---
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel('Mis prioridades al comparar'),
                SizedBox(height: 10),
                WeightsEditor(),
              ],
            ),
          ),
          const SectionTitle('Cómo prefiero moverme'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in TravelMode.values)
                  SelectChip(
                    icon: m.icon,
                    iconColor: m.color,
                    label: m.label,
                    selected: state.preferredModes.contains(m),
                    onTap: () => state.togglePreferredMode(m),
                  ),
              ],
            ),
          ),

          // --- Guardados ---
          const SectionTitle('Guardados'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              children: [
                _GroupHeader(icon: Icons.alt_route, label: 'Comparaciones', count: state.savedTrips.length),
                if (state.savedTrips.isEmpty)
                  const _Empty('Guarda una comparación desde Comparar.')
                else
                  for (final t in state.savedTrips)
                    _ItemTile(
                      title: '${placeById(t.originId).name} → ${placeById(t.destId).name}',
                      onTap: () {
                        Navigator.of(context).pop();
                        state.openPlanner(origin: placeById(t.originId), dest: placeById(t.destId));
                      },
                    ),
                const Divider(),
                _GroupHeader(icon: Icons.newspaper_outlined, label: 'Artículos', count: savedArticles.length),
                if (savedArticles.isEmpty)
                  const _Empty('Guarda contenidos de Actualidad para leerlos después.')
                else
                  for (final a in savedArticles) _ItemTile(title: a.title, onTap: () => openArticle(context, a.id)),
                const Divider(),
                _GroupHeader(icon: Icons.route_outlined, label: 'Rutas', count: savedRoutes.length),
                if (savedRoutes.isEmpty)
                  const _Empty('Guarda rutas de la comunidad para tenerlas a mano.')
                else
                  for (final r in savedRoutes) _ItemTile(title: r.title, onTap: () => openRouteDetail(context, r)),
              ],
            ),
          ),
          const SectionTitle('Mis publicaciones'),
          if (state.myRoutes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text('Aún no has publicado recorridos.', style: TextStyle(color: CColors.muted)),
            )
          else
            for (final r in state.myRoutes)
              AppCard(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
                child: Row(
                  children: [
                    ModeAvatar(r.mode, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              r.status == ModerationStatus.pending
                                  ? const Pill('En revisión', color: CColors.warn)
                                  : const Pill('Publicada'),
                              const SizedBox(width: 8),
                              Text(r.visibility.label, style: const TextStyle(fontSize: 12, color: CColors.muted)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Borrar publicación',
                      icon: const Icon(Icons.delete_outline_rounded, color: CColors.muted),
                      onPressed: () => state.deleteRoute(r.id),
                    ),
                  ],
                ),
              ),

          // --- Privacidad y datos ---
          const SectionTitle('Privacidad y datos'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Visibilidad de mis recorridos'),
                  subtitle: Text(state.defaultVisibility.label, style: const TextStyle(color: CColors.muted)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickVisibility(context, state),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Ocultar inicio y fin'),
                  subtitle: const Text('Recorta ~400 m en cada punta. Recomendado.', style: TextStyle(color: CColors.muted)),
                  value: state.privacyZones,
                  onChanged: (v) => state.update(() => state.privacyZones = v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Bajo consumo de datos'),
                  subtitle: const Text('No descarga mapas. Útil con planes prepago.', style: TextStyle(color: CColors.muted)),
                  value: state.lowDataMode,
                  onChanged: (v) => state.update(() => state.lowDataMode = v),
                ),
                const Divider(),
                const SwitchListTile(
                  title: Text('Solicitudes de contacto'),
                  subtitle: Text('Versión 2: solo dentro de comunidades y con aceptación mutua.', style: TextStyle(color: CColors.muted)),
                  value: false,
                  onChanged: null,
                ),
                const Divider(),
                const ListTile(
                  title: Text('Ubicación'),
                  subtitle: Text(
                    'Este prototipo no usa tu ubicación. En el MVP se pedirá solo mientras usas la app.',
                    style: TextStyle(color: CColors.muted),
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle('Temas que me interesan'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in _topics)
                  SelectChip(label: t, selected: state.notificationTopics.contains(t), onTap: () => state.toggleTopic(t)),
              ],
            ),
          ),
          const SectionTitle('Acerca de'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.policy_outlined),
                  title: const Text('Tratamiento de datos personales'),
                  subtitle: const Text('Resumen (Ley 1581 de 2012)', style: TextStyle(color: CColors.muted)),
                  onTap: () => _showPolicy(context),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.text_increase_rounded),
                  title: Text('Accesibilidad'),
                  subtitle: Text('Respeta el tamaño de letra y TalkBack de tu teléfono.', style: TextStyle(color: CColors.muted)),
                ),
                const Divider(),
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text('Callejero · prototipo 0.2'),
                  subtitle: Text('Proyecto de El Andén. Datos de ejemplo, no oficiales.', style: TextStyle(color: CColors.muted)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: CColors.danger,
                side: const BorderSide(color: Color(0xFF5A2A2E)),
              ),
              onPressed: () => _confirmDelete(context, state),
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Borrar todos mis datos'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editAlias(BuildContext context, AppState state) async {
    final controller = TextEditingController(text: state.alias == 'Invitado' ? '' : state.alias);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CColors.surface,
        title: Text('Nombre visible', style: display(20)),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 30,
          decoration: const InputDecoration(hintText: 'Un apodo; no uses tu nombre completo'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Guardar')),
        ],
      ),
    );
    controller.dispose();
    if (value != null) state.setAlias(value);
  }

  Future<void> _pickVisibility(BuildContext context, AppState state) async {
    final v = await showModalBottomSheet<RouteVisibility>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('¿Quién ve mis recorridos?', style: display(20)),
            ),
            for (final option in RouteVisibility.values)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: Icon(
                  option == state.defaultVisibility ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: option == state.defaultVisibility ? CColors.lime : CColors.muted,
                ),
                title: Text(option.label),
                onTap: () => Navigator.pop(context, option),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (v != null) state.update(() => state.defaultVisibility = v);
  }

  void _showPolicy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CColors.surface,
        title: Text('Tus datos', style: display(20)),
        content: const SingleChildScrollView(
          child: Text(
            'Borrador para revisión jurídica.\n\n'
            '· Qué guardamos: nombre visible, preferencias, guardados y publicaciones que decidas hacer.\n'
            '· Qué no guardamos: tu ubicación en segundo plano ni tus conversaciones con Prudencia.\n'
            '· Para qué: personalizar comparaciones y mostrar tus contenidos.\n'
            '· Tus derechos: conocer, actualizar, rectificar y suprimir tus datos, y revocar la autorización.\n'
            '· En este prototipo todo se guarda solo en tu teléfono y puedes borrarlo con un toque.',
            style: TextStyle(height: 1.5),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar'))],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, AppState state) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: CColors.surface,
        title: Text('¿Borrar todos tus datos?', style: display(20)),
        content: const Text('Se eliminarán tus preferencias, guardados y publicaciones de este teléfono. No se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: CColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await state.clearAll();
      if (context.mounted) showSnack(context, 'Tus datos fueron borrados.');
    }
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.icon, required this.label, required this.count});

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: CColors.lime),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('$count', style: const TextStyle(color: CColors.muted)),
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.only(left: 40, right: 12),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 0, 12, 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: const TextStyle(fontSize: 12.5, color: CColors.muted)),
      ),
    );
  }
}
