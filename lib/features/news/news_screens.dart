import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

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
import '../compare/search_screen.dart';
import '../prudencia/prudencia_ui.dart';

class _T {
  static const title = 'Actualidad';
  static const all = 'Todo';
  static const ask = 'Preguntar a Prudencia sobre esto';
  static const readSource = 'Leer en la fuente';
  static const notFound = 'No encontramos este artículo.';
  static const empty = 'Aún no hay artículos en esta sección';
  static const emptyText = 'Vuelve pronto: publicamos novedades cada semana.';
  static const sponsoredNote = 'Contenido patrocinado. No influye en las recomendaciones ni en lo que dice Prudencia.';
  static const register = 'Inscribirme (simulado)';
  static const registered = 'Inscripción registrada';
  static const savedOk = 'Artículo guardado';
  static const unsaved = 'Artículo quitado de guardados';
  static String count(int n) => n == 1 ? '1 artículo' : '$n artículos';
}

List<Article> articlesFor(ArticleCategory? cat) {
  final list = cat == null ? [...sampleArticles] : sampleArticles.where((a) => a.category == cat).toList();
  list.sort((a, b) => (b.featured ? 1 : 0).compareTo(a.featured ? 1 : 0));
  return list;
}

Article? articleById(String id) {
  for (final a in sampleArticles) {
    if (a.id == id) return a;
  }
  return null;
}

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  int _tab = 0;

  static final _cats = [null, ...ArticleCategory.values.where((c) => c != ArticleCategory.featured)];

  @override
  Widget build(BuildContext context) {
    final list = articlesFor(_cats[_tab]);
    return Scaffold(
      appBar: AppBar(title: const Text(_T.title), actions: const [PrudenciaHeaderButton(contextLabel: 'Actualidad')]),
      body: Column(
        children: [
          FilterTabs(
            labels: [for (final c in _cats) c?.label ?? _T.all],
            counts: [for (final c in _cats) articlesFor(c).length],
            selected: _tab,
            onSelect: (i) => setState(() => _tab = i),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(icon: Icons.article_outlined, title: _T.empty, text: _T.emptyText)
                : ListView(
                    padding: const EdgeInsets.only(top: Sp.m, bottom: Sp.section),
                    children: [
                      _BigCard(a: list.first),
                      const SizedBox(height: Sp.m),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
                        child: LayoutBuilder(
                          builder: (_, box) {
                            final twoCols = box.maxWidth > 340 && MediaQuery.textScalerOf(context).scale(1) < 1.3;
                            final rest = list.skip(1).toList();
                            if (!twoCols) {
                              return Column(children: [for (final a in rest) Padding(padding: const EdgeInsets.only(bottom: Sp.m), child: _SmallCard(a: a))]);
                            }
                            final w = (box.maxWidth - Sp.m) / 2;
                            return Wrap(
                              spacing: Sp.m,
                              runSpacing: Sp.m,
                              children: [for (final a in rest) SizedBox(width: w, child: _SmallCard(a: a))],
                            );
                          },
                        ),
                      ),
                      Padding(padding: const EdgeInsets.all(Sp.margin), child: Text(_T.count(list.length), style: context.meta)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _BigCard extends StatelessWidget {
  const _BigCard({required this.a});

  final Article a;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final anden = a.category == ArticleCategory.anden;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.go('/news/${a.id}'),
      semanticLabel: '${a.category.label}. ${a.title}. ${a.summary}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 140,
            width: double.infinity,
            decoration: BoxDecoration(
              color: anden ? c.anden : c.limaSuave,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(Rd.card)),
            ),
            child: Icon(a.icon, size: 64, color: anden ? c.sobreAnden : c.texto),
          ),
          Padding(
            padding: const EdgeInsets.all(Sp.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Overline('${a.category.label} · ${a.type.label}'),
                const SizedBox(height: Sp.xs),
                Text(a.title, style: context.tt.headlineSmall),
                const SizedBox(height: Sp.xs),
                Text(a.summary, style: context.tt.bodyMedium, maxLines: 3, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({required this.a});

  final Article a;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return AppCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(Sp.m),
      onTap: () => context.go('/news/${a.id}'),
      semanticLabel: '${a.category.label}. ${a.title}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconCircle(a.icon, size: 36, background: a.category == ArticleCategory.anden ? c.anden : c.fondoSeccion, color: a.category == ArticleCategory.anden ? c.sobreAnden : c.texto),
              const Spacer(),
              if (a.type == ArticleType.sponsored) TagLabel(a.type.label, background: c.fondoSeccion, foreground: c.textoSuave),
            ],
          ),
          const SizedBox(height: Sp.s),
          Overline(a.category.label),
          const SizedBox(height: 2),
          Text(a.title, style: context.tt.titleSmall, maxLines: 3, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) {
    final a = articleById(articleId);
    if (a == null) return Scaffold(appBar: AppBar(), body: ErrorState(message: _T.notFound, onRetry: () => context.go('/news')));
    final state = AppScope.of(context);
    final c = context.ct;
    final saved = state.savedArticles.contains(a.id);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: saved ? S.saved : S.save,
            icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: () {
              if (!requireAccount(context)) return;
              state.update(() => saved ? state.savedArticles.remove(a.id) : state.savedArticles.add(a.id));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(saved ? _T.unsaved : _T.savedOk)));
            },
          ),
          PrudenciaHeaderButton(contextLabel: a.title),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.s, Sp.margin, Sp.section),
        children: [
          Overline('${a.category.label} · ${a.type.label}', color: a.category == ArticleCategory.anden ? c.andenAcento : null),
          const SizedBox(height: Sp.s),
          Semantics(header: true, child: Text(a.title, style: context.tt.headlineMedium)),
          const SizedBox(height: Sp.s),
          Text(S.updated(formatDateNumeric(a.source.updatedAt)), style: context.meta),
          if (a.type == ArticleType.sponsored) ...[
            const SizedBox(height: Sp.m),
            NoticeBox(text: _T.sponsoredNote, kind: NoticeKind.info, margin: EdgeInsets.zero),
          ],
          const SizedBox(height: Sp.l),
          Text(a.summary, style: context.tt.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: Sp.m),
          for (final p in a.body) Padding(padding: const EdgeInsets.only(bottom: Sp.m), child: Text(p, style: context.tt.bodyLarge)),
          Text(S.sourceLine(a.source.label, formatDateNumeric(a.source.updatedAt)), style: context.meta),
          if (a.source.url != null)
            Align(
              alignment: Alignment.centerLeft,
              child: LinkButton(
                label: _T.readSource,
                icon: Icons.open_in_new_rounded,
                onPressed: () => launchUrl(Uri.parse(a.source.url!), mode: LaunchMode.externalApplication),
              ),
            ),
          const SizedBox(height: Sp.l),
          if (a.action == 'como-llegar') ...[
            PrimaryButton(label: S.howToGet, icon: Icons.directions_rounded, onPressed: () => planAndShow(context, state.here, placeById('anden'))),
            const SizedBox(height: Sp.s),
          ],
          if (a.action == 'agenda') ...[
            PrimaryButton(
              label: state.dialogRegistrations.contains(a.id) ? _T.registered : _T.register,
              icon: Icons.event_available_rounded,
              onPressed: state.dialogRegistrations.contains(a.id)
                  ? null
                  : () {
                      if (!requireAccount(context)) return;
                      state.update(() => state.dialogRegistrations.add(a.id));
                    },
            ),
            const SizedBox(height: Sp.s),
          ],
          SecondaryButton(
            label: _T.ask,
            icon: Icons.chat_bubble_rounded,
            onPressed: () => showPrudenciaSheet(context, contextLabel: a.title, question: a.prudenciaQuestion),
          ),
        ],
      ),
    );
  }
}
