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
import '../../core/widgets/cards.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/feedback.dart';
import '../../core/widgets/map_view.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../avatar/avatar_model.dart';
import '../avatar/avatar_view.dart';
import '../compare/search_screen.dart';
import '../prudencia/prudencia_ui.dart';

class _T {
  static const title = 'Comunidad';
  static const tabs = ['Recorridos', 'Recomendadas', 'Mis rutas'];
  static const live = 'Mapa en vivo';
  static const liveNote = 'Solo muestra recorridos publicados, con inicio y final ocultos.';
  static const publish = 'Publicar recorrido';
  static const groups = 'Grupos';
  static const goodRoute = 'Buena ruta';
  static const thanks = 'Gracias por el dato';
  static const safety = 'Seguridad';
  static const lighting = 'Iluminación';
  static const road = 'Estado de la vía';
  static const rate = 'Calificar esta ruta';
  static const rated = 'Gracias por calificar';
  static const saveRoute = 'Guardar ruta';
  static const savedRoute = 'Ruta guardada';
  static const reportUser = 'Reportar contenido';
  static const block = 'Bloquear a esta persona';
  static const blocked = 'Bloqueaste a esta persona. No verás su contenido.';
  static const reported = 'Recibimos tu reporte. Lo revisaremos.';
  static const summaryOnly = 'Recorrido corto: solo publicamos el resumen para proteger tu privacidad.';
  static const notFound = 'Este recorrido ya no está disponible.';
  static const emptyMine = 'Aún no has publicado recorridos';
  static const emptyMineText = 'Al terminar un viaje sostenible puedes compartirlo con la comunidad.';
  static const delete = 'Eliminar';
  static const recommendedNote = 'Ordenadas por seguridad e iluminación calificadas por la comunidad.';
  // Publicar
  static const pubTitle = 'Publicar recorrido';
  static const from = 'Desde';
  static const to = 'Hasta';
  static const mode = 'Modo';
  static const comment = 'Cuéntale a la comunidad (opcional)';
  static const commentHint = 'Ej.: buena ciclorruta, ojo en el cruce de la 26';
  static const visibility = '¿Quién puede verlo?';
  static const preview = 'Así se verá';
  static const maskNote = 'Ocultamos 400 m al inicio y al final, y mostramos la hora como franja (mañana, tarde o noche).';
  static const photos = 'Agregar foto (simulado)';
  static String photosN(int n) => '$n foto(s) agregada(s)';
  static const published = 'Publicaste tu recorrido. ¡Gracias por compartir!';
  // Grupos
  static const groupsTitle = 'Grupos y compañía de viaje';
  static const join = 'Unirme';
  static const leave = 'Salir';
  static String members(int n) => '$n integrantes';
  static const matches = 'Personas con recorridos parecidos';
  static const matchesNote = 'El contacto solo se abre si ambas personas aceptan. Puedes bloquear en cualquier momento.';
  static const matchesOff = 'Activa «Aceptar solicitudes de contacto» en Ajustes > Privacidad para ver coincidencias.';
  static const goPrivacy = 'Ir a privacidad';
  static const request = 'Proponer ir juntos';
  static const pending = 'Esperando respuesta…';
  static const accepted = 'Aceptó · Contacto abierto';
  static const isBlocked = 'Bloqueado';
  static const safetyTips = 'Consejos: encuéntrense en lugares públicos y concurridos, y cuéntale a alguien de confianza tu plan.';
}

List<CommunityRoute> visibleRoutes(AppState s) => [
      ...s.myRoutes,
      ...sampleRoutes.where((r) => s.contacts[r.author] != 'blocked'),
    ];

CommunityRoute? routeById(AppState s, String id) {
  for (final r in visibleRoutes(s)) {
    if (r.id == id) return r;
  }
  return null;
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final all = visibleRoutes(state);
    final feed = all.where((r) => !r.mine).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final recommended = [...feed]..sort((a, b) => b.score.compareTo(a.score));
    final mine = state.myRoutes;
    final list = switch (_tab) { 0 => feed, 1 => recommended, _ => mine };

    return Scaffold(
      appBar: AppBar(
        title: const Text(_T.title),
        actions: [
          IconButton(tooltip: _T.groups, icon: const Icon(Icons.groups_rounded), onPressed: () => context.go('/community/groups')),
          const PrudenciaHeaderButton(contextLabel: 'Comunidad'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (!requireAccount(context)) return;
          context.go('/community/new');
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text(_T.publish),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          SectionTitle(_T.live, padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.s, Sp.s)),
          CallejeroMap(
            height: 200,
            lines: [for (final r in all) if (r.maskedPath.length > 1) MapLine(points: r.maskedPath, color: r.mode.color(c), width: 4)],
            pins: [
              for (final r in all)
                if (r.maskedPath.isNotEmpty)
                  MapPin(point: r.maskedPath[r.maskedPath.length ~/ 2], icon: r.mode.icon, color: r.mode.color(c), label: 'Ruta de ${r.author}', onTap: () => context.go('/community/post/${r.id}')),
            ],
          ),
          Padding(padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.xs, Sp.margin, 0), child: Text(_T.liveNote, style: context.meta)),
          const SizedBox(height: Sp.m),
          FilterTabs(labels: _T.tabs, counts: [feed.length, recommended.length, mine.length], selected: _tab, onSelect: (i) => setState(() => _tab = i)),
          if (_tab == 1) Padding(padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, 0), child: Text(_T.recommendedNote, style: context.meta)),
          const SizedBox(height: Sp.m),
          if (list.isEmpty)
            EmptyState(icon: Icons.route_rounded, title: _T.emptyMine, text: _T.emptyMineText),
          for (final r in list) RouteCard(r: r),
        ],
      ),
    );
  }
}

class RouteCard extends StatelessWidget {
  const RouteCard({super.key, required this.r});

  final CommunityRoute r;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final good = state.goodRouteReactions.contains(r.id);
    final thx = state.thanksReactions.contains(r.id);
    return AppCard(
      margin: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.m),
      stripe: r.mode.color(c),
      onTap: () => context.go('/community/post/${r.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AvatarView(config: _seedAvatar(r.avatarSeed), size: 40, showBackground: false),
              const SizedBox(width: Sp.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.mine ? '${r.author} (tú)' : r.author, style: context.tt.titleSmall),
                    Text('${r.mode.label} · ${formatKm(r.km)} · ${r.timeBand.label} · ${formatDateNumeric(r.createdAt)}', style: context.meta),
                  ],
                ),
              ),
              Icon(r.mode.icon, color: r.mode.color(c)),
            ],
          ),
          const SizedBox(height: Sp.s),
          if (r.comment.isNotEmpty) Text('«${r.comment}»', style: context.tt.bodyMedium),
          const SizedBox(height: Sp.s),
          Row(
            children: [
              _Stars(label: _T.safety, value: r.avgSafety),
              const SizedBox(width: Sp.m),
              _Stars(label: _T.lighting, value: r.avgLighting),
            ],
          ),
          const SizedBox(height: Sp.xs),
          Wrap(
            spacing: Sp.s,
            children: [
              FilterChip(
                avatar: const Icon(Icons.thumb_up_alt_rounded, size: 18),
                label: Text('${_T.goodRoute} · ${r.goodRoute + (good ? 1 : 0)}'),
                selected: good,
                showCheckmark: false,
                onSelected: (_) {
                  if (!requireAccount(context)) return;
                  state.toggleReaction(state.goodRouteReactions, r.id);
                },
              ),
              FilterChip(
                avatar: const Icon(Icons.volunteer_activism_rounded, size: 18),
                label: Text('${_T.thanks} · ${r.thanks + (thx ? 1 : 0)}'),
                selected: thx,
                showCheckmark: false,
                onSelected: (_) {
                  if (!requireAccount(context)) return;
                  state.toggleReaction(state.thanksReactions, r.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

AvatarConfig _seedAvatar(int seed) {
  final p = AvatarConfig.presets();
  return p[seed % p.length];
}

class _Stars extends StatelessWidget {
  const _Stars({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      label: '$label ${formatDecimal(value)} de 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label ', style: context.meta),
          Icon(Icons.star_rounded, size: 16, color: c.dark ? c.amarillo : c.amarilloTexto),
          Text(formatDecimal(value), style: context.figure(13)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Detalle de un recorrido
// ---------------------------------------------------------------------------

class CommunityPostScreen extends StatefulWidget {
  const CommunityPostScreen({super.key, required this.id});

  final String id;

  @override
  State<CommunityPostScreen> createState() => _CommunityPostScreenState();
}

class _CommunityPostScreenState extends State<CommunityPostScreen> {
  late List<int> _rating = AppScope.read(context).myRatings[widget.id] ?? [0, 0, 0];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final r = routeById(state, widget.id);
    final c = context.ct;
    if (r == null) return Scaffold(appBar: AppBar(), body: ErrorState(message: _T.notFound, onRetry: () => context.go('/community')));
    final saved = state.savedCommunityRoutes.contains(r.id);
    final alreadyRated = state.myRatings.containsKey(r.id);
    return Scaffold(
      appBar: AppBar(
        title: Text('${r.mode.label} · ${formatKm(r.km)}'),
        actions: [
          if (!r.mine)
            PopupMenuButton<String>(
              tooltip: 'Más opciones',
              onSelected: (v) {
                if (v == 'report') {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.reported)));
                } else {
                  state.blockUser(r.author);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.blocked)));
                  context.go('/community');
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'report', child: Text(_T.reportUser)),
                PopupMenuItem(value: 'block', child: Text(_T.block)),
              ],
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          if (r.maskedPath.length > 1)
            CallejeroMap(
              height: 220,
              margin: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, 0),
              lines: [MapLine(points: r.maskedPath, color: r.mode.color(c), width: 6)],
            )
          else
            NoticeBox(text: _T.summaryOnly, kind: NoticeKind.info),
          const SizedBox(height: Sp.m),
          RouteCard(r: r),
          if (!r.mine) ...[
            SectionTitle(_T.rate),
            AppCard(
              child: Column(
                children: [
                  _RateRow(label: _T.safety, value: _rating[0], onChanged: (v) => setState(() => _rating = [v, _rating[1], _rating[2]])),
                  _RateRow(label: _T.lighting, value: _rating[1], onChanged: (v) => setState(() => _rating = [_rating[0], v, _rating[2]])),
                  _RateRow(label: _T.road, value: _rating[2], onChanged: (v) => setState(() => _rating = [_rating[0], _rating[1], v])),
                  const SizedBox(height: Sp.s),
                  PrimaryButton(
                    label: alreadyRated ? 'Actualizar calificación' : _T.rate,
                    onPressed: _rating.contains(0)
                        ? null
                        : () {
                            if (!requireAccount(context)) return;
                            state.rateRoute(r.id, _rating);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.rated)));
                          },
                  ),
                ],
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.l, Sp.margin, 0),
            child: Column(
              children: [
                SecondaryButton(
                  label: S.howToGet,
                  icon: Icons.directions_rounded,
                  onPressed: () => planAndShow(context, placeById(r.originId), placeById(r.destId)),
                ),
                const SizedBox(height: Sp.s),
                if (!r.mine)
                  SecondaryButton(
                    label: saved ? _T.savedRoute : _T.saveRoute,
                    icon: saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    onPressed: () {
                      if (!requireAccount(context)) return;
                      state.update(() => saved ? state.savedCommunityRoutes.remove(r.id) : state.savedCommunityRoutes.add(r.id));
                    },
                  )
                else
                  SecondaryButton(
                    label: _T.delete,
                    icon: Icons.delete_outline_rounded,
                    onPressed: () {
                      state.deleteRoute(r.id);
                      context.go('/community');
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  const _RateRow({required this.label, required this.value, required this.onChanged});

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Row(
      children: [
        Expanded(child: Text(label, style: context.tt.bodyMedium)),
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: '$label: $i de 5',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            padding: EdgeInsets.zero,
            icon: Icon(i <= value ? Icons.star_rounded : Icons.star_border_rounded, color: c.dark ? c.amarillo : c.amarilloTexto),
            onPressed: () => onChanged(i),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Publicar recorrido (con máscara de privacidad)
// ---------------------------------------------------------------------------

class PublishScreen extends StatefulWidget {
  const PublishScreen({super.key, this.fromTrip});

  final String? fromTrip;

  @override
  State<PublishScreen> createState() => _PublishScreenState();
}

class _PublishScreenState extends State<PublishScreen> {
  late Place _from;
  late Place _to;
  late TravelMode _mode;
  int _safety = 0;
  int _lighting = 0;
  int _photos = 0;
  Visibility3 _vis = Visibility3.all;
  final _comment = TextEditingController();
  TimeBand _band = TimeBandX.of(DateTime.now());

  @override
  void initState() {
    super.initState();
    final s = AppScope.read(context);
    Trip? trip;
    for (final t in s.trips) {
      if (t.tripId == widget.fromTrip) trip = t;
    }
    if (trip != null) {
      _to = placeById(trip.destId);
      _from = samplePlaces.firstWhere((p) => p.name == trip!.originName, orElse: () => s.here);
      _mode = trip.mode;
      _band = TimeBandX.of(trip.startedAt);
    } else {
      _from = placeById('unal');
      _to = placeById('anden');
      _mode = TravelMode.bicycle;
    }
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  List<LatLng> get _rawPath => approximatePath(_from.point, _to.point, bend: 0.07);

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final cfg = state.config;
    final raw = _rawPath;
    final masked = maskPath(raw, cfg.v('mascaraMetros'), cfg.v('minKmTrazado'));
    final km = pathLengthMeters(raw) / 1000;
    const modes = [TravelMode.walk, TravelMode.bicycle, TravelMode.transit, TravelMode.combined, TravelMode.shared];

    return Scaffold(
      appBar: AppBar(title: const Text(_T.pubTitle)),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          Row(
            children: [
              Expanded(child: _placeDrop(_T.from, _from, (p) => setState(() => _from = p))),
              const SizedBox(width: Sp.s),
              Expanded(child: _placeDrop(_T.to, _to, (p) => setState(() => _to = p))),
            ],
          ),
          const SizedBox(height: Sp.m),
          Text(_T.mode, style: context.tt.titleSmall),
          const SizedBox(height: Sp.s),
          Wrap(spacing: Sp.s, runSpacing: Sp.s, children: [for (final m in modes) AppChip(label: m.label, icon: m.icon, selected: _mode == m, onTap: () => setState(() => _mode = m))]),
          const SizedBox(height: Sp.m),
          _RateRow(label: _T.safety, value: _safety, onChanged: (v) => setState(() => _safety = v)),
          _RateRow(label: _T.lighting, value: _lighting, onChanged: (v) => setState(() => _lighting = v)),
          const SizedBox(height: Sp.s),
          TextField(controller: _comment, maxLines: 3, maxLength: 280, decoration: const InputDecoration(labelText: _T.comment, hintText: _T.commentHint)),
          OutlinedButton.icon(
            onPressed: () => setState(() => _photos = (_photos + 1) % 4),
            icon: const Icon(Icons.add_a_photo_rounded),
            label: Text(_photos == 0 ? _T.photos : _T.photosN(_photos)),
          ),
          const SizedBox(height: Sp.m),
          Text(_T.visibility, style: context.tt.titleSmall),
          for (final v in Visibility3.values)
            RadioListTile<Visibility3>(contentPadding: EdgeInsets.zero, value: v, groupValue: _vis, title: Text(v.label), onChanged: (x) => setState(() => _vis = x!)),
          SectionTitle(_T.preview, padding: const EdgeInsets.only(top: Sp.m, bottom: Sp.s)),
          if (masked.length > 1)
            CallejeroMap(
              height: 200,
              margin: EdgeInsets.zero,
              fitTo: raw,
              lines: [
                MapLine(points: raw, color: CT.alpha(c.textoSuave, 0.35), width: 3),
                MapLine(points: masked, color: _mode.color(c), width: 6),
              ],
            )
          else
            NoticeBox(text: _T.summaryOnly, kind: NoticeKind.info, margin: EdgeInsets.zero),
          const SizedBox(height: Sp.s),
          Text('${_T.maskNote} ${formatKm(km)} · ${_band.label}.', style: context.meta),
          const SizedBox(height: Sp.xl),
          PrimaryButton(
            label: _T.publish,
            icon: Icons.public_rounded,
            onPressed: _safety == 0 || _lighting == 0 || _from.id == _to.id
                ? null
                : () {
                    state.publishRoute(CommunityRoute(
                      id: 'mine-${DateTime.now().millisecondsSinceEpoch}',
                      author: state.displayName,
                      avatarSeed: 0,
                      mode: _mode,
                      km: double.parse(km.toStringAsFixed(1)),
                      maskedPath: masked,
                      safety: _safety,
                      lighting: _lighting,
                      comment: _comment.text.trim(),
                      timeBand: _band,
                      createdAt: DateTime.now(),
                      originId: _from.id,
                      destId: _to.id,
                      visibility: _vis,
                      mine: true,
                      photos: _photos,
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.published)));
                    context.go('/community');
                  },
          ),
        ],
      ),
    );
  }

  Widget _placeDrop(String label, Place value, ValueChanged<Place> on) => DropdownButtonFormField<String>(
        value: samplePlaces.any((p) => p.id == value.id) ? value.id : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [for (final p in samplePlaces) DropdownMenuItem(value: p.id, child: Text(p.name, overflow: TextOverflow.ellipsis))],
        onChanged: (id) => on(placeById(id!)),
      );
}

// ---------------------------------------------------------------------------
// Grupos y coincidencias (aceptación mutua)
// ---------------------------------------------------------------------------

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.groupsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          for (final g in sampleGroups)
            AppCard(
              margin: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.margin, 0),
              child: Row(
                children: [
                  IconCircle(g.icon, background: c.limaSuave, color: c.texto),
                  const SizedBox(width: Sp.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.name, style: context.tt.titleSmall),
                        Text(g.theme, style: context.meta),
                        Text(_T.members(g.members + (state.joinedGroups.contains(g.id) ? 1 : 0)), style: context.meta),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (!requireAccount(context)) return;
                      state.update(() => state.joinedGroups.contains(g.id) ? state.joinedGroups.remove(g.id) : state.joinedGroups.add(g.id));
                    },
                    child: Text(state.joinedGroups.contains(g.id) ? _T.leave : _T.join),
                  ),
                ],
              ),
            ),
          SectionTitle(_T.matches),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.margin), child: Text(_T.matchesNote, style: context.meta)),
          const SizedBox(height: Sp.s),
          if (!state.settings.acceptContacts)
            NoticeBox(
              text: _T.matchesOff,
              kind: NoticeKind.info,
              trailing: TextButton(onPressed: () => context.push('/settings/privacy'), child: const Text(_T.goPrivacy)),
            )
          else ...[
            for (final m in sampleMatches)
              if (state.joinedGroups.contains(m.groupId) && state.contacts[m.alias] != 'blocked')
                AppCard(
                  margin: const EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.m),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AvatarView(config: _seedAvatar(m.seed), size: 40, showBackground: false),
                          const SizedBox(width: Sp.s),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [Text(m.alias, style: context.tt.titleSmall), Text(m.description, style: context.meta)],
                            ),
                          ),
                          IconButton(
                            tooltip: _T.block,
                            icon: const Icon(Icons.block_rounded),
                            onPressed: () {
                              state.blockUser(m.alias);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.blocked)));
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: Sp.s),
                      switch (state.contacts[m.alias]) {
                        'pending' => Text(_T.pending, style: context.meta),
                        'accepted' => TagLabel(_T.accepted),
                        'blocked' => Text(_T.isBlocked, style: context.meta),
                        _ => SecondaryButton(label: _T.request, icon: Icons.handshake_rounded, onPressed: () => state.requestContact(m.alias)),
                      },
                    ],
                  ),
                ),
            if (!sampleMatches.any((m) => state.joinedGroups.contains(m.groupId)))
              Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.margin), child: Text('Únete a un grupo para ver personas con recorridos parecidos.', style: context.meta)),
            const SizedBox(height: Sp.s),
            NoticeBox(text: _T.safetyTips, kind: NoticeKind.yellow, icon: Icons.shield_rounded),
          ],
        ],
      ),
    );
  }
}
