import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../util/geo.dart';
import '../widgets/common.dart';

/// Flujo de publicación: elegir trayecto → medio → descripción → revisar qué
/// será visible → publicar (queda en moderación previa).
class PublishRouteScreen extends StatefulWidget {
  const PublishRouteScreen({super.key});

  @override
  State<PublishRouteScreen> createState() => _PublishRouteScreenState();
}

class _PublishRouteScreenState extends State<PublishRouteScreen> {
  static const double _privacyMeters = 400;

  Place? _origin;
  Place? _dest;
  TravelMode _mode = TravelMode.bike;
  final _title = TextEditingController();
  final _comment = TextEditingController();
  final _minutes = TextEditingController();
  late RouteVisibility _visibility = AppScope.read(context).defaultVisibility;
  late bool _privacyZones = AppScope.read(context).privacyZones;
  bool _reviewed = false;

  @override
  void dispose() {
    _title.dispose();
    _comment.dispose();
    _minutes.dispose();
    super.dispose();
  }

  /// Trazado que verán otras personas (vacío si no se puede publicar).
  List<LatLng> _previewPath() {
    final o = _origin;
    final d = _dest;
    if (o == null || d == null || o == d) return const [];
    final full = approximatePath(o.point, d.point, bend: 0.06);
    return _privacyZones ? trimPath(full, _privacyMeters) : full;
  }

  bool get _canPublish =>
      _origin != null &&
      _dest != null &&
      _origin != _dest &&
      _title.text.trim().length >= 4 &&
      _reviewed &&
      _previewPath().isNotEmpty;

  void _publish() {
    final state = AppScope.read(context);
    final route = CommunityRoute(
      id: 'mine-${DateTime.now().millisecondsSinceEpoch}',
      title: _title.text.trim(),
      mode: _mode,
      originId: _origin!.id,
      destId: _dest!.id,
      points: _previewPath(),
      comment: _comment.text.trim(),
      author: state.alias,
      createdAt: DateTime.now(),
      minutes: int.tryParse(_minutes.text.trim()),
      visibility: _visibility,
      status: ModerationStatus.pending,
      isMine: true,
    );
    final messenger = ScaffoldMessenger.of(context);
    state.addRoute(route);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Tu recorrido quedó en revisión. Se publicará cuando lo apruebe la moderación.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = _previewPath();
    final tooShort = _origin != null && _dest != null && _origin != _dest && preview.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Publicar recorrido')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          const SectionTitle('1. Trayecto'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _dropdown('Zona de inicio aproximada', _origin, (p) => setState(() => _origin = p)),
                const SizedBox(height: 8),
                _dropdown('Zona de llegada aproximada', _dest, (p) => setState(() => _dest = p)),
              ],
            ),
          ),
          const SectionTitle('2. Medio de transporte'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final m in [TravelMode.walk, TravelMode.bike, TravelMode.transit, TravelMode.bikeTransit, TravelMode.shared, TravelMode.ev])
                  ChoiceChip(
                    avatar: Icon(m.icon, size: 18, color: m.color),
                    label: Text(m.label),
                    selected: _mode == m,
                    onSelected: (_) => setState(() => _mode = m),
                  ),
              ],
            ),
          ),
          const SectionTitle('3. Cuéntanos tu experiencia'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                TextField(
                  controller: _title,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Título', hintText: 'Ej.: Por la ciclorruta de la 26'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _comment,
                  maxLength: 400,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Comentario (opcional)', hintText: '¿Qué tal la ruta? Consejos, tramos difíciles…'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _minutes,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Duración en minutos (opcional)'),
                ),
              ],
            ),
          ),
          const SectionTitle('4. Revisa qué será visible'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<RouteVisibility>(
              segments: [
                for (final v in RouteVisibility.values) ButtonSegment(value: v, label: Text(v.label)),
              ],
              selected: {_visibility},
              onSelectionChanged: (s) => setState(() => _visibility = s.first),
            ),
          ),
          SwitchListTile(
            title: const Text('Ocultar inicio y fin (recomendado)'),
            subtitle: const Text('Se recortan unos 400 m en cada punta para que no se pueda saber dónde vives o trabajas.'),
            value: _privacyZones,
            onChanged: (v) => setState(() => _privacyZones = v),
          ),
          if (!_privacyZones)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Atención: sin zonas de privacidad, otras personas podrían inferir lugares que frecuentas.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (preview.isNotEmpty) ...[
            const SizedBox(height: 8),
            CallejeroMap(
              height: 220,
              lines: [MapLine(points: preview, color: _mode.color, width: 6)],
              fitTo: [_origin!.point, _dest!.point],
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Text('Así verán otras personas tu recorrido. No se muestra la hora ni si lo repites a diario.'),
            ),
          ],
          if (tooShort)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('El trayecto es demasiado corto para ocultar el inicio y el fin. Elige zonas más distantes.'),
            ),
          CheckboxListTile(
            value: _reviewed,
            onChanged: (v) => setState(() => _reviewed = v ?? false),
            title: const Text('Revisé qué información será visible'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilledButton.icon(
              onPressed: _canPublish ? _publish : null,
              icon: const Icon(Icons.send),
              label: const Text('Enviar a revisión'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Las publicaciones nuevas pasan por moderación antes de ser visibles. Puedes borrarlas desde Mi perfil.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown(String label, Place? value, ValueChanged<Place?> onChanged) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Place>(
          isExpanded: true,
          isDense: true,
          value: value,
          hint: const Text('Elegir zona'),
          items: [
            for (final p in samplePlaces) DropdownMenuItem(value: p, child: Text('${p.name} · ${p.zone}', overflow: TextOverflow.ellipsis)),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
