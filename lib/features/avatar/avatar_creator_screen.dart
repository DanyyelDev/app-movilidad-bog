import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/chips.dart';
import '../../l10n/strings.dart';
import 'avatar_model.dart';
import 'avatar_view.dart';

class _T {
  static const title = 'Crea tu personaje';
  static const tabs = ['Cara', 'Cabello', 'Cuerpo y apoyo', 'Ropa', 'Expresión', 'Fondo'];
  static const random = 'Aleatorio';
  static const quick = 'Elegir uno rápido';
  static const save = 'Guardar personaje';
  static const shape = 'Forma';
  static const skin = 'Tono de piel';
  static const eyes = 'Ojos';
  static const brows = 'Cejas';
  static const nose = 'Nariz';
  static const mouth = 'Boca';
  static const freckles = 'Pecas';
  static const beard = 'Barba';
  static const hair = 'Peinado';
  static const hairColor = 'Color';
  static const build = 'Contextura';
  static const support = 'Apoyo de movilidad';
  static const supportNote = 'Tu personaje te representa como eres. Los apoyos no cambian tus rutas a menos que actives «Movilidad reducida».';
  static const shirt = 'Color de la camiseta';
  static const outfit = 'Accesorios';
  static const locked = 'Bloqueado';
  static String lockedRule(String r) => 'Se desbloquea: $r';
  static const avatarA11y = 'Vista previa de tu personaje';
}

class AvatarCreatorScreen extends StatefulWidget {
  const AvatarCreatorScreen({super.key, this.fromSignup = false});

  final bool fromSignup;

  @override
  State<AvatarCreatorScreen> createState() => _AvatarCreatorScreenState();
}

class _AvatarCreatorScreenState extends State<AvatarCreatorScreen> {
  late AvatarConfig _a = AppScope.read(context).avatar?.copy() ?? AvatarConfig();
  final List<AvatarConfig> _history = [];
  final _rnd = math.Random();

  void _set(VoidCallback fn) {
    _history.add(_a.copy());
    if (_history.length > 30) _history.removeAt(0);
    setState(fn);
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() => _a = _history.removeLast());
  }

  void _save() {
    final state = AppScope.read(context);
    state.update(() => state.avatar = _a.copy());
    if (widget.fromSignup) {
      state.saveSignupStep('/signup/done');
      context.go('/signup/done');
    } else {
      context.pop();
    }
  }

  Future<void> _quick() async {
    final picked = await showModalBottomSheet<AvatarConfig>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Sp.margin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_T.quick, style: ctx.tt.headlineSmall),
              const SizedBox(height: Sp.m),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final p in AvatarConfig.presets())
                    InkWell(
                      borderRadius: BorderRadius.circular(Rd.card),
                      onTap: () => Navigator.of(ctx).pop(p),
                      child: Center(child: AvatarView(config: p, size: 96)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) _set(() => _a = picked..background = _a.background);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final state = AppScope.of(context);
    final unlockedBg = state.progress.unlockedBackgrounds();
    final unlockedOutfits = state.progress.unlockedOutfits();
    return DefaultTabController(
      length: _T.tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_T.title),
          actions: [
            IconButton(tooltip: S.undo, onPressed: _history.isEmpty ? null : _undo, icon: const Icon(Icons.undo_rounded)),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                color: c.fondoSeccion,
                padding: const EdgeInsets.symmetric(vertical: 12),
                width: double.infinity,
                child: Column(
                  children: [
                    AvatarView(config: _a, size: 180, semanticLabel: _T.avatarA11y),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () => _set(() => _a = AvatarConfig.random(_rnd, backgrounds: unlockedBg)),
                          icon: const Icon(Icons.casino_rounded),
                          label: const Text(_T.random),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(onPressed: _quick, icon: const Icon(Icons.bolt_rounded), label: const Text(_T.quick)),
                      ],
                    ),
                  ],
                ),
              ),
              TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [for (final t in _T.tabs) Tab(text: t)]),
              Expanded(
                child: TabBarView(
                  children: [
                    _tab([
                      _options(_T.shape, AvatarConfig.faceLabels, _a.faceShape, (i) => _a.faceShape = i),
                      _colors(_T.skin, AvatarConfig.skinTones, _a.skin, (i) => _a.skin = i),
                      _options(_T.eyes, AvatarConfig.eyeLabels, _a.eyes, (i) => _a.eyes = i),
                      _options(_T.brows, AvatarConfig.browLabels, _a.brows, (i) => _a.brows = i),
                      _options(_T.nose, AvatarConfig.noseLabels, _a.nose, (i) => _a.nose = i),
                      _options(_T.mouth, AvatarConfig.mouthLabels, _a.mouth, (i) => _a.mouth = i),
                      _options(_T.beard, AvatarConfig.beardLabels, _a.beard, (i) => _a.beard = i),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(_T.freckles),
                        value: _a.freckles,
                        onChanged: (v) => _set(() => _a.freckles = v),
                      ),
                    ]),
                    _tab([
                      _options(_T.hair, AvatarConfig.hairLabels, _a.hairStyle, (i) => _a.hairStyle = i),
                      _colors(_T.hairColor, AvatarConfig.hairColors, _a.hairColor, (i) => _a.hairColor = i),
                    ]),
                    _tab([
                      _options(_T.build, AvatarConfig.buildLabels, _a.build, (i) => _a.build = i),
                      _label(_T.support),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final s in Support.values)
                            AppChip(label: s.label, icon: s.icon, selected: _a.support == s, onTap: () => _set(() => _a.support = s)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(_T.supportNote, style: context.meta),
                    ]),
                    _tab([
                      _colors(_T.shirt, AvatarConfig.shirtColors, _a.shirt, (i) => _a.shirt = i),
                      _label(_T.outfit),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final o in Outfit.all)
                            if (!o.collectible || unlockedOutfits.contains(o.id))
                              AppChip(
                                label: o.label,
                                icon: o.icon,
                                selected: _a.outfit.contains(o.id),
                                onTap: () => _set(() => _a.outfit.contains(o.id) ? _a.outfit.remove(o.id) : _a.outfit.add(o.id)),
                              )
                            else
                              Tooltip(
                                message: _T.lockedRule(outfitUnlocks.firstWhere((u) => u.$1 == o.id).$3 == 1 ? '1 semana de racha' : '${outfitUnlocks.firstWhere((u) => u.$1 == o.id).$3} semanas de racha'),
                                child: AppChip(label: '${o.label} · ${_T.locked}', icon: Icons.lock_rounded, selected: false, onTap: null),
                              ),
                        ],
                      ),
                    ]),
                    _tab([
                      _options(_T.tabs[4], AvatarConfig.expressionLabels, _a.expression, (i) => _a.expression = i),
                    ]),
                    _tab([
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final b in backgroundUnlocks)
                            _BgOption(
                              id: b.$1,
                              name: b.$2,
                              rule: '${formatKgSimple(b.$3)} de CO₂ evitado',
                              unlocked: unlockedBg.contains(b.$1),
                              selected: _a.background == b.$1,
                              onTap: () => _set(() => _a.background = b.$1),
                            ),
                        ],
                      ),
                    ]),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Sp.margin),
                child: PrimaryButton(label: _T.save, onPressed: _save),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tab(List<Widget> children) => ListView(padding: const EdgeInsets.all(Sp.margin), children: children);

  Widget _label(String t) => Padding(padding: const EdgeInsets.only(top: 12, bottom: 8), child: Text(t, style: context.tt.titleSmall));

  Widget _options(String title, List<String> labels, int value, void Function(int) set) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(title),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (var i = 0; i < labels.length; i++) AppChip(label: labels[i], selected: value == i, onTap: () => _set(() => set(i)))],
          ),
        ],
      );

  Widget _colors(String title, List<Color> colors, int value, void Function(int) set) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(title),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < colors.length; i++)
                Semantics(
                  button: true,
                  selected: value == i,
                  label: '$title ${i + 1}',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _set(() => set(i)),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors[i],
                        shape: BoxShape.circle,
                        border: Border.all(color: value == i ? context.ct.texto : context.ct.borde, width: value == i ? 3 : 1),
                      ),
                      child: value == i ? Icon(Icons.check_rounded, color: colors[i].computeLuminance() > 0.4 ? Colors.black : Colors.white) : null,
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
}

String formatKgSimple(double kg) => kg == kg.roundToDouble() ? '${kg.round()} kg' : '$kg kg';

class _BgOption extends StatelessWidget {
  const _BgOption({required this.id, required this.name, required this.rule, required this.unlocked, required this.selected, required this.onTap});

  final String id;
  final String name;
  final String rule;
  final bool unlocked;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Semantics(
      button: unlocked,
      selected: selected,
      label: unlocked ? name : '$name. ${_T.locked}. ${_T.lockedRule(rule)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: unlocked ? onTap : () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_T.lockedRule(rule)))),
        borderRadius: BorderRadius.circular(Rd.card),
        child: SizedBox(
          width: 96,
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Rd.card),
                      border: Border.all(color: selected ? c.primarioSombra : Colors.transparent, width: 3),
                    ),
                    child: Opacity(opacity: unlocked ? 1 : 0.35, child: BackgroundSwatch(id: id, size: 88)),
                  ),
                  if (!unlocked) Icon(Icons.lock_rounded, color: c.texto),
                ],
              ),
              const SizedBox(height: 4),
              Text(name, textAlign: TextAlign.center, style: context.tt.labelSmall),
            ],
          ),
        ),
      ),
    );
  }
}
