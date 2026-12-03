import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/util/geo.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/map_view.dart';
import '../../core/widgets/sheets.dart';
import 'route_planner.dart';

class _T {
  static const title = 'Planear viaje';
  static const from = 'Desde';
  static const to = 'Hasta';
  static const myLocation = 'Mi ubicación';
  static const pickOnMap = 'Elegir en el mapa';
  static const pickTitle = 'Toca el mapa para elegir el punto';
  static const swap = 'Intercambiar origen y destino';
  static const now = 'Salir ahora';
  static const departAt = 'Salir a las…';
  static const arriveBy = 'Llegar a las…';
  static const kids = 'Voy con niños';
  static const reduced = 'Movilidad reducida';
  static const hills = 'Evitar subidas';
  static const compare = 'Comparar opciones';
  static const noResults = 'No encontramos ese lugar en la muestra. Prueba con un lugar de la lista o elige en el mapa.';
  static const filters = 'Ajustes del viaje';
  static String pointNear(String zone) => 'Punto en el mapa · $zone';
  static const sameplace = 'El origen y el destino son el mismo lugar.';
}

/// Calcula las opciones (simulado) y abre los resultados.
void planAndShow(BuildContext context, Place origin, Place destination) {
  final state = AppScope.read(context);
  state.origin = origin;
  state.destination = destination;
  final plan = RoutePlanner().plan(
    origin: origin,
    destination: destination,
    filters: state.filters,
    timeMode: state.timeMode,
    time: state.time,
  );
  state.setPlan(plan);
  context.go('/compare/results');
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late Place _origin = AppScope.read(context).origin ?? AppScope.read(context).here;
  Place? _dest;
  final _query = TextEditingController();
  bool _editingOrigin = false;

  @override
  void initState() {
    super.initState();
    _dest = AppScope.read(context).destination;
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<Place> get _matches {
    final q = normalize(_query.text);
    final state = AppScope.read(context);
    final all = [state.here, ...samplePlaces];
    if (q.isEmpty) return all;
    return all.where((p) => normalize('${p.name} ${p.zone}').contains(q)).toList();
  }

  Future<void> _pickTime(TimeMode mode) async {
    final state = AppScope.read(context);
    if (mode == TimeMode.now) {
      state.update(() {
        state.timeMode = TimeMode.now;
        state.time = null;
      });
      return;
    }
    final t = await showTimePicker(context: context, initialTime: state.time ?? TimeOfDay.now());
    if (t != null) {
      state.update(() {
        state.timeMode = mode;
        state.time = t;
      });
    }
  }

  Future<void> _pickOnMap() async {
    final picked = await showAppSheet<LatLng>(
      context,
      title: _T.pickTitle,
      child: Builder(
        builder: (ctx) => CallejeroMap(
          height: 360,
          margin: EdgeInsets.zero,
          fitTo: [for (final p in samplePlaces) p.point],
          pins: [
            for (final p in samplePlaces)
              MapPin(point: p.point, icon: Icons.place_rounded, color: ctx.ct.info, label: p.name, onTap: () => Navigator.of(ctx).pop(p.point)),
          ],
          onTap: (pt) => Navigator.of(ctx).pop(pt),
        ),
      ),
    );
    if (picked == null) return;
    // Ajusta al lugar de la muestra más cercano o crea un punto aproximado.
    Place best = samplePlaces.first;
    var bestD = double.infinity;
    for (final p in samplePlaces) {
      final d = distanceMeters(p.point, picked);
      if (d < bestD) {
        bestD = d;
        best = p;
      }
    }
    String zone = 'Bogotá';
    var zd = double.infinity;
    for (final e in localidadCentro.entries) {
      final d = distanceMeters(e.value, picked);
      if (d < zd) {
        zd = d;
        zone = e.key;
      }
    }
    final place = bestD < 400 ? best : Place(id: 'pt-${picked.latitude.toStringAsFixed(4)},${picked.longitude.toStringAsFixed(4)}', name: _T.pointNear(zone), zone: zone, point: picked);
    setState(() {
      if (_editingOrigin) {
        _origin = place;
      } else {
        _dest = place;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final f = state.filters;
    final timeLabel = switch (state.timeMode) {
      TimeMode.now => _T.now,
      TimeMode.departAt => 'Salir a las ${state.time!.format(context)}',
      TimeMode.arriveBy => 'Llegar a las ${state.time!.format(context)}',
    };
    final matches = _matches;
    final same = _dest != null && _dest!.id == _origin.id;

    return Scaffold(
      appBar: AppBar(title: const Text(_T.title)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _Field(
                          label: _T.from,
                          value: _origin.name,
                          active: _editingOrigin,
                          icon: Icons.trip_origin_rounded,
                          onTap: () => setState(() {
                            _editingOrigin = true;
                            _query.clear();
                          }),
                        ),
                        const SizedBox(height: Sp.s),
                        _Field(
                          label: _T.to,
                          value: _dest?.name,
                          active: !_editingOrigin,
                          icon: Icons.place_rounded,
                          onTap: () => setState(() {
                            _editingOrigin = false;
                            _query.clear();
                          }),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _T.swap,
                    icon: const Icon(Icons.swap_vert_rounded),
                    onPressed: _dest == null
                        ? null
                        : () => setState(() {
                              final o = _origin;
                              _origin = _dest!;
                              _dest = o;
                            }),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.margin, 0),
              child: TextField(
                controller: _query,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  labelText: _editingOrigin ? _T.from : _T.to,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  ListTile(leading: const Icon(Icons.map_rounded), title: const Text(_T.pickOnMap), onTap: _pickOnMap),
                  if (matches.isEmpty) Padding(padding: const EdgeInsets.all(Sp.margin), child: Text(_T.noResults, style: context.meta)),
                  for (final p in matches)
                    ListTile(
                      leading: Icon(p.id == 'here' ? Icons.my_location_rounded : Icons.place_outlined),
                      title: Text(p.id == 'here' ? _T.myLocation : p.name),
                      subtitle: Text(p.zone),
                      selected: (_editingOrigin ? _origin.id : _dest?.id) == p.id,
                      onTap: () => setState(() {
                        if (_editingOrigin) {
                          _origin = p;
                          _editingOrigin = false;
                        } else {
                          _dest = p;
                        }
                        _query.clear();
                      }),
                    ),
                  const Divider(),
                  Padding(padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, Sp.s), child: Text(_T.filters, style: context.tt.titleSmall)),
                  ChipWrap(
                    children: [
                      AppChip(label: _T.now, icon: Icons.schedule_rounded, selected: state.timeMode == TimeMode.now, onTap: () => _pickTime(TimeMode.now)),
                      AppChip(
                        label: state.timeMode == TimeMode.departAt ? timeLabel : _T.departAt,
                        selected: state.timeMode == TimeMode.departAt,
                        onTap: () => _pickTime(TimeMode.departAt),
                      ),
                      AppChip(
                        label: state.timeMode == TimeMode.arriveBy ? timeLabel : _T.arriveBy,
                        selected: state.timeMode == TimeMode.arriveBy,
                        onTap: () => _pickTime(TimeMode.arriveBy),
                      ),
                      AppChip(
                        label: _T.kids,
                        icon: Icons.child_care_rounded,
                        selected: f.withKids,
                        onTap: () => state.update(() => state.filters = f.copyWith(withKids: !f.withKids)),
                      ),
                      AppChip(
                        label: _T.reduced,
                        icon: Icons.accessible_rounded,
                        selected: f.reducedMobility,
                        onTap: () => state.update(() => state.filters = f.copyWith(reducedMobility: !f.reducedMobility)),
                      ),
                      AppChip(
                        label: _T.hills,
                        icon: Icons.landscape_rounded,
                        selected: f.avoidHills,
                        onTap: () => state.update(() => state.filters = f.copyWith(avoidHills: !f.avoidHills)),
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.l),
                ],
              ),
            ),
            if (same) Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.margin), child: Text(_T.sameplace, style: TextStyle(color: c.error))),
            Padding(
              padding: const EdgeInsets.all(Sp.margin),
              child: PrimaryButton(
                label: _T.compare,
                icon: Icons.compare_arrows_rounded,
                onPressed: _dest == null || same ? null : () => planAndShow(context, _origin, _dest!),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value, required this.active, required this.icon, required this.onTap});

  final String label;
  final String? value;
  final bool active;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      button: true,
      selected: active,
      label: '$label: ${value ?? 'sin elegir'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Rd.field),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: Sp.m, vertical: Sp.s),
          decoration: BoxDecoration(
            color: c.superficie,
            borderRadius: BorderRadius.circular(Rd.field),
            border: Border.all(color: active ? c.primarioSombra : c.bordeCampo, width: active ? 2 : 1),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: c.texto),
              const SizedBox(width: Sp.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: context.meta),
                    Text(value ?? '—', style: context.tt.bodyLarge, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
