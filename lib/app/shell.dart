import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/data/app_state.dart';
import '../core/theme/tokens.dart';
import '../core/widgets/feedback.dart';
import '../l10n/strings.dart';

/// Cinco pestañas fijas abajo (guía 4). Cada una conserva su pila. En la
/// raíz de una pestaña, Atrás va a Comparar antes de salir.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(child: shell),
            if (state.offline) OfflineBar(pending: state.outbox.length),
            if (state.andenMode)
              Material(
                color: c.anden,
                child: InkWell(
                  onTap: () => context.push('/anden'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.museum_rounded, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(S.andenActive, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.alt_route_outlined), selectedIcon: const Icon(Icons.alt_route_rounded), label: S.tabCompare),
            NavigationDestination(icon: const Icon(Icons.newspaper_outlined), selectedIcon: const Icon(Icons.newspaper_rounded), label: S.tabNews),
            NavigationDestination(icon: const Icon(Icons.groups_outlined), selectedIcon: const Icon(Icons.groups_rounded), label: S.tabCommunity),
            NavigationDestination(
              // Silueta sólida de Prudencia (se lee mejor a 24–28 dp que la matriz LED).
              icon: const ImageIcon(AssetImage('assets/brand/prudencia.png'), size: 28),
              selectedIcon: const ImageIcon(AssetImage('assets/brand/prudencia.png'), size: 28),
              label: S.tabPrudencia,
            ),
            NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: S.tabProfile),
          ],
        ),
      ),
    );
  }
}
