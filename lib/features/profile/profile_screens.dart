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
import '../../l10n/strings.dart';
import '../avatar/avatar_model.dart';
import '../avatar/avatar_view.dart';
import '../compare/search_screen.dart';
import '../news/news_screens.dart';
import '../vehicles/tco.dart';

class _T {
  static const title = 'Perfil';
  static const settings = 'Ajustes';
  static const editAvatar = 'Editar personaje';
  static const guest = 'Estás como invitado. Crea tu cuenta para guardar tu progreso en cualquier teléfono.';
  static String level(String n) => 'Nivel: $n';
  static String toNext(String kg) => 'Faltan $kg de CO₂ evitado para el siguiente nivel';
  static const maxLevel = 'Llegaste al nivel más alto. ¡Leyenda!';
  static const week = 'Esta semana';
  static const benefits = 'Tus beneficios';
  static const month = 'Este mes';
  static const year = 'Este año';
  static const money = 'Ahorrado';
  static const co2 = 'CO₂ evitado';
  static const active = 'Min. activos';
  static const recovered = 'Min. recuperados';
  static String fares(int n) => '≈ $n pasajes del sistema';
  static String carKm(int n) => '≈ $n km que un carro no recorrió';
  static String oms(int p) => '$p % de la meta semanal de actividad (OMS)';
  static const collection = 'Colección';
  static const memory = 'Memoria de movilidad';
  static const saved = 'Guardados e historial';
  static const seeAll = 'Ver todo';
  static const memoryEmpty = 'Tu memoria está vacía';
  static const memoryEmptyText = 'Aquí verás tus viajes, sellos de El Andén, retos y aportes.';
  static const backgrounds = 'Fondos de Bogotá';
  static const outfits = 'Prendas';
  static const stamps = 'Sellos de El Andén';
  static const badges = 'Insignias';
  static const locked = 'Bloqueado';
  static const savedRoutes = 'Rutas guardadas';
  static const savedArticles = 'Artículos guardados';
  static const savedCommunity = 'Recorridos de la comunidad';
  static const comparisons = 'Comparaciones de vehículos';
  static const places = 'Lugares';
  static const history = 'Historial de viajes';
  static const nothing = 'Nada por aquí todavía.';
  static const legend = 'Modos usados cada día';
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    final p = state.progress;
    final matrix = p.weekMatrix();
    final nextKg = p.levelIndex < levels.length - 1 ? levels[p.levelIndex + 1].$1 - p.co2Kg : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(_T.title),
        actions: [IconButton(tooltip: _T.settings, icon: const Icon(Icons.settings_rounded), onPressed: () => context.push('/settings'))],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          if (state.user.isGuest) ...[
            NoticeBox(
              text: _T.guest,
              kind: NoticeKind.info,
              trailing: TextButton(
                onPressed: () {
                  state.returnTo = '/profile';
                  context.push('/auth/method');
                },
                child: const Text(S.createAccount),
              ),
            ),
            const SizedBox(height: Sp.m),
          ],
          // Encabezado con nivel
          Center(
            child: Stack(
              children: [
                AvatarView(config: state.avatar ?? AvatarConfig(), size: 150),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                    tooltip: _T.editAvatar,
                    onPressed: () => context.push('/avatar/create'),
                    icon: const Icon(Icons.edit_rounded),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s),
          Center(child: Text(state.displayName, style: context.tt.headlineSmall)),
          if (state.user.locality != null) Center(child: Text(state.user.locality!, style: context.meta)),
          const SizedBox(height: Sp.m),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_T.level(p.levelName), style: context.announce(size: 24)),
                const SizedBox(height: Sp.s),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: p.levelProgress, minHeight: 10, color: c.primario, backgroundColor: c.fondoSeccion),
                ),
                const SizedBox(height: Sp.xs),
                Text(nextKg > 0 ? _T.toNext(formatKg(nextKg * 1000)) : _T.maxLevel, style: context.meta),
              ],
            ),
          ),
          // Matriz semanal
          SectionTitle(_T.week),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Semantics(
                          label: '${weekdayName(i)}: ${matrix[i].isEmpty ? 'sin viajes' : matrix[i].map((m) => m.label).join(', ')}',
                          excludeSemantics: true,
                          child: Column(
                            children: [
                              Text(weekdayInitial(i), style: context.meta),
                              const SizedBox(height: Sp.xs),
                              Container(
                                height: 56,
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: matrix[i].any((m) => m.sustainable) ? c.limaSuave : c.fondoSeccion,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  runAlignment: WrapAlignment.center,
                                  children: [for (final m in matrix[i]) Icon(m.icon, size: 16, color: m.color(c))],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Sp.s),
                Text(_T.legend, style: context.meta),
              ],
            ),
          ),
          SectionTitle(_T.benefits),
          _BenefitsBlock(title: _T.month, b: p.month),
          const SizedBox(height: Sp.m),
          _BenefitsBlock(title: _T.year, b: p.year),
          SectionTitle(_T.collection, action: LinkButton(label: _T.seeAll, onPressed: () => context.go('/profile/collection'))),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
              children: [
                for (final b in backgroundUnlocks)
                  Padding(
                    padding: const EdgeInsets.only(right: Sp.s),
                    child: Opacity(opacity: p.unlockedBackgrounds().contains(b.$1) ? 1 : 0.3, child: BackgroundSwatch(id: b.$1, size: 88)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Sp.m),
          _NavTile(icon: Icons.timeline_rounded, title: _T.memory, onTap: () => context.go('/profile/memory')),
          _NavTile(icon: Icons.bookmarks_rounded, title: _T.saved, onTap: () => context.go('/profile/saved')),
          _NavTile(icon: Icons.settings_rounded, title: _T.settings, onTap: () => context.push('/settings')),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: Sp.margin),
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      );
}

class _BenefitsBlock extends StatelessWidget {
  const _BenefitsBlock({required this.title, required this.b});

  final String title;
  final Benefits b;

  @override
  Widget build(BuildContext context) {
    final cfg = AppScope.of(context).config;
    final fares = (b.moneySavedCOP / cfg.v('tarifaTransporte')).floor();
    final carKm = (b.co2AvoidedG / cfg.v('feCarro')).round();
    final oms = (b.activeMin / cfg.v('metaActividad') * 100).round();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Overline(title),
          const SizedBox(height: Sp.s),
          Row(
            children: [
              Expanded(child: StatFigure(value: formatCopShort(b.moneySavedCOP), label: _T.money, icon: Icons.savings_rounded, size: 20)),
              Expanded(child: StatFigure(value: formatKg(b.co2AvoidedG), label: _T.co2, icon: Icons.eco_rounded, size: 20)),
              Expanded(child: StatFigure(value: '${b.activeMin}', label: _T.active, icon: Icons.favorite_rounded, size: 20)),
            ],
          ),
          const Divider(height: Sp.xl),
          Text(_T.fares(fares), style: context.tt.bodySmall),
          Text(_T.carKm(carKm), style: context.tt.bodySmall),
          if (title == _T.month) Text(_T.oms(oms ~/ 4), style: context.tt.bodySmall),
          Text('${b.timeRecoveredMin} ${_T.recovered.toLowerCase()}', style: context.tt.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Memoria de movilidad
// ---------------------------------------------------------------------------

class MemoryScreen extends StatelessWidget {
  const MemoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = AppScope.of(context).memory;
    final c = context.ct;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.memory)),
      body: items.isEmpty
          ? const EmptyState(icon: Icons.timeline_rounded, title: _T.memoryEmpty, text: _T.memoryEmptyText)
          : ListView.builder(
              padding: const EdgeInsets.all(Sp.margin),
              itemCount: items.length,
              itemBuilder: (_, i) {
                final m = items[i];
                final showDate = i == 0 || formatDate(items[i - 1].at) != formatDate(m.at);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showDate) Padding(padding: const EdgeInsets.only(top: Sp.m, bottom: Sp.s), child: Overline(formatDate(m.at))),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(children: [
                            IconCircle(m.icon, size: 36, background: c.limaSuave, color: c.texto),
                            if (i < items.length - 1) Expanded(child: Container(width: 2, color: c.borde)),
                          ]),
                          const SizedBox(width: Sp.m),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: Sp.l, top: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.title, style: context.tt.bodyLarge),
                                  Text('${formatTime(m.at)} · ${m.detail}', style: context.meta),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Colección
// ---------------------------------------------------------------------------

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = state.progress;
    final bgs = p.unlockedBackgrounds();
    final outfits = p.unlockedOutfits();
    final badges = state.badges;
    final stampKeys = [...AndenZone.values.map((z) => z.name), 'sin-carro'];
    return Scaffold(
      appBar: AppBar(title: const Text(_T.collection)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          SectionTitle(_T.backgrounds),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: Wrap(
              spacing: Sp.m,
              runSpacing: Sp.m,
              children: [
                for (final b in backgroundUnlocks)
                  _Item(
                    unlocked: bgs.contains(b.$1),
                    name: b.$2,
                    rule: '${formatDecimal(b.$3, 0)} kg de CO₂ evitado',
                    child: BackgroundSwatch(id: b.$1, size: 88),
                  ),
              ],
            ),
          ),
          SectionTitle(_T.outfits),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: Wrap(
              spacing: Sp.m,
              runSpacing: Sp.m,
              children: [
                for (final o in outfitUnlocks)
                  _Item(
                    unlocked: outfits.contains(o.$1),
                    name: o.$2,
                    rule: '${o.$3} semanas de racha',
                    child: Icon(Outfit.all.firstWhere((x) => x.id == o.$1).icon, size: 48),
                  ),
              ],
            ),
          ),
          SectionTitle(_T.stamps),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: Wrap(
              spacing: Sp.m,
              runSpacing: Sp.m,
              children: [
                for (final k in stampKeys)
                  _Item(
                    unlocked: state.stamps.containsKey(k),
                    name: k == 'sin-carro' ? 'Llegué sin carro' : AndenZone.values.byName(k).label,
                    rule: k == 'sin-carro' ? 'Llegar a El Andén sin carro' : 'Visitar la zona en el museo',
                    child: Icon(k == 'sin-carro' ? Icons.no_crash_rounded : AndenZone.values.byName(k).icon, size: 44),
                  ),
              ],
            ),
          ),
          SectionTitle(_T.badges),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: Wrap(
              spacing: Sp.m,
              runSpacing: Sp.m,
              children: [
                for (final b in badgeDefs)
                  _Item(unlocked: badges.contains(b.$1), name: b.$2, rule: b.$2, child: const Icon(Icons.workspace_premium_rounded, size: 44)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.unlocked, required this.name, required this.rule, required this.child});

  final bool unlocked;
  final String name;
  final String rule;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      label: unlocked ? name : '$name. ${_T.locked}. Se desbloquea: $rule',
      excludeSemantics: true,
      child: SizedBox(
        width: 96,
        child: Column(
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(color: unlocked ? c.limaSuave : c.fondoSeccion, borderRadius: BorderRadius.circular(Rd.card)),
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(opacity: unlocked ? 1 : 0.3, child: child),
                  if (!unlocked) Icon(Icons.lock_rounded, color: c.texto),
                ],
              ),
            ),
            const SizedBox(height: Sp.xs),
            Text(name, textAlign: TextAlign.center, style: context.tt.labelSmall, maxLines: 2),
            if (!unlocked) Text(rule, textAlign: TextAlign.center, style: context.meta.copyWith(fontSize: 11), maxLines: 2),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Guardados e historial
// ---------------------------------------------------------------------------

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    const labels = [_T.savedRoutes, _T.savedArticles, _T.savedCommunity, _T.comparisons, _T.places, _T.history];
    final counts = [
      state.savedRoutes.length,
      state.savedArticles.length,
      state.savedCommunityRoutes.length,
      state.savedComparisons.length,
      state.savedPlaces.length,
      state.trips.length,
    ];
    final List<Widget> items = switch (_tab) {
      0 => [
          for (final r in state.savedRoutes)
            ListTile(
              leading: Icon(TravelMode.values.byName(r['mode']!).icon),
              title: Text('${r['on']} → ${r['dn']}'),
              subtitle: Text(TravelMode.values.byName(r['mode']!).label),
              onTap: () => planAndShow(context, placeById(r['o']!), placeById(r['d']!)),
            ),
        ],
      1 => [
          for (final id in state.savedArticles)
            if (articleById(id) != null)
              ListTile(leading: Icon(articleById(id)!.icon), title: Text(articleById(id)!.title), onTap: () => context.go('/news/$id')),
        ],
      2 => [
          for (final id in state.savedCommunityRoutes)
            ListTile(leading: const Icon(Icons.route_rounded), title: Text('Recorrido $id'), onTap: () => context.go('/community/post/$id')),
        ],
      3 => [
          for (final ids in state.savedComparisons)
            ListTile(
              leading: const Icon(Icons.compare_rounded),
              title: Text(ids.map((id) => sampleVehicles.firstWhere((v) => v.id == id).model).join(' vs ')),
              subtitle: Text('Costo a 5 años desde ${formatCopShort(ids.map((id) => TcoCalculator(state.config).compute(sampleVehicles.firstWhere((v) => v.id == id), 600).y5.total).reduce((a, b) => a < b ? a : b))}'),
              onTap: () => context.go('/compare/vehicles/compare?ids=${ids.join(',')}'),
            ),
        ],
      4 => [
          for (final e in state.savedPlaces.entries)
            ListTile(
              leading: Icon(e.key == 'Casa' ? Icons.home_rounded : Icons.work_rounded),
              title: Text(e.key),
              subtitle: Text(e.value),
              trailing: IconButton(
                tooltip: 'Quitar',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => state.update(() => state.savedPlaces.remove(e.key)),
              ),
            ),
        ],
      _ => [
          for (final t in state.trips.reversed)
            ListTile(
              leading: Icon(t.mode.icon),
              title: Text('${t.originName} → ${t.destName}'),
              subtitle: Text('${formatDateNumeric(t.startedAt)} · ${t.mode.label} · ${t.countsForStreak ? 'Sumó a la racha' : 'No suma a la racha'}'),
            ),
        ],
    };
    return Scaffold(
      appBar: AppBar(title: const Text(_T.saved)),
      body: Column(
        children: [
          FilterTabs(labels: labels, counts: counts, selected: _tab, onSelect: (i) => setState(() => _tab = i)),
          Expanded(
            child: items.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(Sp.xl), child: Text(_T.nothing, style: context.meta)))
                : ListView(children: items),
          ),
        ],
      ),
    );
  }
}

