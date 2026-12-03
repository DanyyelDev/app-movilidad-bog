import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'community/community_screen.dart';
import 'compare/compare_screen.dart';
import 'home/home_screen.dart';
import 'news/news_screen.dart';
import 'prudencia/prudencia_screen.dart';
import 'widgets/common.dart';

/// Navegación principal: cuatro secciones y Prudencia en el centro de la
/// barra. Mi perfil se abre desde el avatar de cada encabezado.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: state.tabIndex,
          children: const [
            HomeScreen(),
            CompareScreen(),
            NewsScreen(),
            CommunityScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        index: state.tabIndex,
        onSelect: state.goToTab,
        onPrudencia: () => openPrudencia(context),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onSelect, required this.onPrudencia});

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onPrudencia;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CColors.bg,
        border: Border(top: BorderSide(color: CColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Inicio', selected: index == Tabs.home, onTap: () => onSelect(Tabs.home)),
              _NavItem(icon: Icons.alt_route_outlined, activeIcon: Icons.alt_route, label: 'Comparar', selected: index == Tabs.compare, onTap: () => onSelect(Tabs.compare)),
              _PrudenciaItem(onTap: onPrudencia),
              _NavItem(icon: Icons.newspaper_outlined, activeIcon: Icons.newspaper, label: 'Actualidad', selected: index == Tabs.news, onTap: () => onSelect(Tabs.news)),
              _NavItem(icon: Icons.groups_outlined, activeIcon: Icons.groups, label: 'Comunidad', selected: index == Tabs.community, onTap: () => onSelect(Tabs.community)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? CColors.lime : CColors.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 36, child: Icon(selected ? activeIcon : icon, color: color, size: 24)),
                const SizedBox(height: 2),
                Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrudenciaItem extends StatelessWidget {
  const _PrudenciaItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: 'Prudencia, asistente de movilidad',
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 44,
                  decoration: BoxDecoration(color: CColors.lime, borderRadius: BorderRadius.circular(22)),
                  child: const Center(child: PrudenciaMark(size: 32, color: CColors.onLime)),
                ),
                const SizedBox(height: 2),
                const Text('Prudencia', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: CColors.text)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Abre Prudencia a pantalla completa, opcionalmente con una pregunta.
Future<void> openPrudencia(BuildContext context, {String? question}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => PrudenciaScreen(initialQuestion: question),
    ),
  );
}
