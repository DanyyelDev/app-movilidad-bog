import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/typography.dart';

/// Chip (guía 3.4): alto 32, píldora, borde 1,5 px; seleccionado en limaSuave.
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, required this.selected, required this.onTap, this.icon, this.large = false});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Chips grandes del registro.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final style = (large ? context.tt.labelLarge : context.tt.labelSmall)!.copyWith(color: c.texto);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.limaSuave : c.superficie,
        shape: StadiumBorder(side: BorderSide(color: selected ? (c.dark ? c.primario : c.titulo) : c.borde, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: large ? 48 : 32, minWidth: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: large ? 16 : 12, vertical: large ? 10 : 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[Icon(Icons.check_rounded, size: large ? 20 : 16, color: c.texto), const SizedBox(width: 4)],
                  if (icon != null && !selected) ...[Icon(icon, size: large ? 22 : 16, color: c.texto), const SizedBox(width: 6)],
                  Flexible(child: Text(label, style: style)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila de chips con salto de línea (no corta texto grande).
class ChipWrap extends StatelessWidget {
  const ChipWrap({super.key, required this.children, this.padding = const EdgeInsets.symmetric(horizontal: Sp.margin)});

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Wrap(spacing: 8, runSpacing: 8, children: children),
      );
}

/// Pestañas de filtro: texto + conteo; activa subrayada en primario.
class FilterTabs extends StatelessWidget {
  const FilterTabs({super.key, required this.labels, required this.counts, required this.selected, required this.onSelect});

  final List<String> labels;
  final List<int?> counts;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Sp.s),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Semantics(
              selected: i == selected,
              button: true,
              child: InkWell(
                onTap: () => onSelect(i),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: i == selected ? c.primario : Colors.transparent, width: 3)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    counts[i] == null ? labels[i] : '${labels[i]} (${counts[i]})',
                    style: context.tt.labelMedium!.copyWith(
                      color: i == selected ? c.texto : c.textoSuave,
                      fontWeight: i == selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
