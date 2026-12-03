import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../util/format.dart';
import '../widgets/common.dart';
import 'article_screen.dart';

/// Módulo Actualidad: el futuro de la movilidad.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  ArticleCategory? _category;

  static String _short(ArticleCategory c) => switch (c) {
        ArticleCategory.bogota => 'Bogotá',
        ArticleCategory.future => 'El futuro se mueve',
        ArticleCategory.unseen => 'Lo que no vemos',
        ArticleCategory.stories => 'Historias',
      };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final featured = sampleArticles.firstWhere((a) => a.featured);
    final list = sampleArticles
        .where((a) => !a.featured && (_category == null || a.category == _category))
        .toList()
      ..sort((a, b) => b.published.compareTo(a.published));

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const ScreenHeader(title: 'Actualidad', subtitle: 'El futuro de la movilidad'),
          ChipRow(
            children: [
              SelectChip(label: 'Todo', selected: _category == null, onTap: () => setState(() => _category = null)),
              for (final c in ArticleCategory.values)
                SelectChip(label: _short(c), selected: _category == c, onTap: () => setState(() => _category = c)),
            ],
          ),
          const SizedBox(height: 8),
          if (_category == null || _category == featured.category) _FeaturedCard(article: featured),
          const SizedBox(height: 4),
          for (final a in list)
            _ArticleRow(
              article: a,
              saved: state.savedArticleIds.contains(a.id),
              onSave: () => state.toggleSavedArticle(a.id),
            ),
          if (list.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('Aún no hay más contenidos en esta categoría.', textAlign: TextAlign.center, style: TextStyle(color: CColors.muted)),
            ),
          const SectionTitle('Participa y opina'),
          const _PollCard(),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Text(
              'Los comentarios se habilitarán con moderación previa. Distinguimos noticia, análisis, opinión y contenido patrocinado.',
              style: TextStyle(fontSize: 12, color: CColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => openArticle(context, article.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              const RouteSketch(height: 150, seed: 1),
              const Positioned(left: 14, top: 14, child: Pill('Destacada', filled: true)),
              Positioned(right: 14, bottom: 14, child: IconTile(article.icon, color: CColors.lime, size: 44)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    KindBadge(article.kind),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${article.source.label} · ${formatDate(article.published)}',
                        style: const TextStyle(fontSize: 12, color: CColors.muted),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(article.title, style: display(22, height: 1.2)),
                const SizedBox(height: 8),
                Text(article.summary, style: const TextStyle(color: CColors.muted, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({required this.article, required this.saved, required this.onSave});

  final Article article;
  final bool saved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final a = article;
    return InkWell(
      onTap: () => openArticle(context, a.id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(a.icon, color: a.kind == ContentKind.sponsored ? CColors.warn : CColors.lime, size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      KindBadge(a.kind),
                      Text(a.category.label, style: const TextStyle(fontSize: 12, color: CColors.muted)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(a.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.3)),
                  const SizedBox(height: 4),
                  Text(
                    '${a.source.label} · ${formatDate(a.published)}',
                    style: const TextStyle(fontSize: 12, color: CColors.muted),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: saved ? 'Quitar de guardados' : 'Guardar',
              icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: saved ? CColors.lime : CColors.muted),
              onPressed: onSave,
            ),
          ],
        ),
      ),
    );
  }
}

class _PollCard extends StatelessWidget {
  const _PollCard();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = samplePoll;
    final voted = state.pollVotes[p.id];
    final votes = [
      for (var i = 0; i < p.options.length; i++) p.sampleVotes[i] + (voted == i ? 1 : 0),
    ];
    final total = votes.fold<int>(0, (s, v) => s + v);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.question, style: display(18, height: 1.25)),
          const SizedBox(height: 12),
          for (var i = 0; i < p.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: voted == null
                  ? OutlinedButton(
                      style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft, padding: const EdgeInsets.symmetric(horizontal: 14)),
                      onPressed: () => state.votePoll(p.id, i),
                      child: Text(p.options[i]),
                    )
                  : Semantics(
                      label: '${p.options[i]}: ${(votes[i] * 100 / total).round()} por ciento${voted == i ? ', tu voto' : ''}',
                      child: ExcludeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (voted == i) ...[
                                  const Icon(Icons.check_circle_rounded, size: 16, color: CColors.lime),
                                  const SizedBox(width: 6),
                                ],
                                Expanded(child: Text(p.options[i])),
                                Text('${(votes[i] * 100 / total).round()} %', style: const TextStyle(fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ThinBar(value: votes[i] / total, color: voted == i ? CColors.lime : CColors.muted),
                          ],
                        ),
                      ),
                    ),
            ),
          if (voted != null)
            Text('Resultados de ejemplo · $total participaciones', style: const TextStyle(fontSize: 12, color: CColors.muted)),
        ],
      ),
    );
  }
}
