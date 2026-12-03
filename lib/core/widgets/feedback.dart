import 'package:flutter/material.dart';

import '../../features/prudencia/led/prudencia_led.dart';
import '../../l10n/strings.dart';
import '../config/app_config.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import '../util/format.dart';
import 'buttons.dart';

/// Barra gris de «sin conexión» (guía 5.9).
class OfflineBar extends StatelessWidget {
  const OfflineBar({super.key, this.pending = 0});

  final int pending;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        color: c.dark ? c.superficieElevada : const Color(0xFF5F6368),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_rounded, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                S.offline(formatDateNumeric(AppConfig.downloadedAt)) + (pending > 0 ? S.offlinePending(pending) : ''),
                style: context.tt.bodySmall!.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Esqueleto del tamaño final mientras carga, con Prudencia pensando.
class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key, this.cards = 4, this.message});

  final int cards;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      label: message ?? S.loading,
      liveRegion: true,
      child: Column(
        children: [
          const SizedBox(height: 16),
          const PrudenciaLed(state: PrudenciaState.piensa, size: 48),
          if (message != null) Padding(padding: const EdgeInsets.all(8), child: Text(message!, style: context.meta)),
          for (var i = 0; i < cards; i++)
            Container(
              height: 112,
              margin: const EdgeInsets.fromLTRB(Sp.margin, 6, Sp.margin, 6),
              decoration: BoxDecoration(color: c.fondoSeccion, borderRadius: BorderRadius.circular(Rd.card)),
            ),
        ],
      ),
    );
  }
}

/// Estado vacío: invitación a la primera acción.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.text, this.actionLabel, this.onAction});

  final IconData icon;
  final String title;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        children: [
          ExcludeSemantics(child: Icon(icon, size: 44, color: c.textoSuave)),
          const SizedBox(height: 8),
          Text(title, textAlign: TextAlign.center, style: context.tt.titleMedium),
          const SizedBox(height: 4),
          Text(text, textAlign: TextAlign.center, style: context.tt.bodySmall),
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            SecondaryButton(label: actionLabel!, onPressed: onAction, expand: false),
          ],
        ],
      ),
    );
  }
}

/// Error: mensaje claro sin códigos técnicos y «Intentar de nuevo».
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.error_outline_rounded, color: context.ct.error, size: 40),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: context.tt.bodyMedium),
            const SizedBox(height: 12),
            SecondaryButton(label: S.retry, onPressed: onRetry, expand: false),
          ],
        ),
      );
}
