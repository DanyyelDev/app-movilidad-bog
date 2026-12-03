import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../util/format.dart';
import '../shell.dart';
import '../widgets/common.dart';

Future<void> openArticle(BuildContext context, String id) {
  final article = sampleArticles.firstWhere((a) => a.id == id);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => ArticleScreen(article: article)),
  );
}

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final a = article;
    final saved = state.savedArticleIds.contains(a.id);
    final url = a.source.url;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: saved ? 'Quitar de guardados' : 'Guardar',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => state.toggleSavedArticle(a.id),
          ),
          IconButton(
            tooltip: 'Copiar enlace para compartir',
            icon: const Icon(Icons.share),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: url ?? 'Callejero · ${a.title}'));
              if (context.mounted) showSnack(context, 'Enlace copiado.');
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              KindBadge(a.kind),
              Text(a.category.label, style: theme.textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 12),
          Text(a.title, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('${a.source.label} · ${formatDate(a.published)}', style: theme.textTheme.bodySmall),
          if (a.kind == ContentKind.sponsored)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                'Contenido patrocinado. No influye en el orden de las recomendaciones ni en las respuestas de Prudencia.',
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (a.kind == ContentKind.opinion)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text('Columna de opinión: refleja la posición de su autor o autora.'),
            ),
          const SizedBox(height: 16),
          Text(a.summary, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final p in a.body)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(p, style: theme.textTheme.bodyLarge),
            ),
          const Divider(),
          SourceLine(a.source),
          if (url != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: () => openExternal(context, url),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Ver la fuente original'),
              ),
            ),
          if (a.prudenciaQuestion != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: FilledButton.tonalIcon(
                onPressed: () => openPrudencia(context, question: a.prudenciaQuestion),
                icon: const PrudenciaMark(),
                label: const Text('¿Qué significa esto para mí? Pregúntale a Prudencia'),
              ),
            ),
        ],
      ),
    );
  }
}
