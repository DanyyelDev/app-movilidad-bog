import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Apoyos de movilidad del avatar (guía 5.2).
enum Support { none, wheelchair, cane, crutches, prosthesis, guideDog, stroller }

extension SupportX on Support {
  String get label => switch (this) {
        Support.none => 'Ninguno',
        Support.wheelchair => 'Silla de ruedas',
        Support.cane => 'Bastón',
        Support.crutches => 'Muletas',
        Support.prosthesis => 'Prótesis',
        Support.guideDog => 'Perro guía',
        Support.stroller => 'Coche de bebé',
      };

  IconData get icon => switch (this) {
        Support.none => Icons.block_rounded,
        Support.wheelchair => Icons.accessible_rounded,
        Support.cane => Icons.elderly_rounded,
        Support.crutches => Icons.personal_injury_rounded,
        Support.prosthesis => Icons.directions_run_rounded,
        Support.guideDog => Icons.pets_rounded,
        Support.stroller => Icons.child_friendly_rounded,
      };
}

/// Prendas: básicas, por modo y coleccionables.
class Outfit {
  const Outfit(this.id, this.label, this.icon, {this.collectible = false});

  final String id;
  final String label;
  final IconData icon;
  final bool collectible;

  static const all = [
    Outfit('reflectivo', 'Chaleco reflectivo', Icons.safety_divider_rounded),
    Outfit('casco', 'Casco de bici', Icons.sports_motorsports_rounded),
    Outfit('impermeable', 'Impermeable', Icons.umbrella_rounded),
    Outfit('tenis', 'Tenis', Icons.directions_run_rounded),
    Outfit('tullave', 'Tarjeta TuLlave', Icons.credit_card_rounded),
    Outfit('morral', 'Morral', Icons.backpack_rounded),
    Outfit('pin', 'Pin eléctrico', Icons.bolt_rounded),
    Outfit('ruana', 'Ruana reflectiva', Icons.checkroom_rounded, collectible: true),
    Outfit('casco-verde', 'Casco del Corredor Verde', Icons.sports_motorsports_rounded, collectible: true),
    Outfit('tenis-ciclovia', 'Tenis de la Ciclovía', Icons.directions_run_rounded, collectible: true),
  ];
}

/// Configuración del avatar: se guarda como JSON, no como imagen.
class AvatarConfig {
  AvatarConfig({
    this.faceShape = 0,
    this.skin = 3,
    this.eyes = 0,
    this.brows = 0,
    this.nose = 0,
    this.mouth = 0,
    this.freckles = false,
    this.beard = 0,
    this.hairStyle = 1,
    this.hairColor = 0,
    this.build = 1,
    this.support = Support.none,
    Set<String>? outfit,
    this.shirt = 0,
    this.expression = 0,
    this.background = 'basico',
  }) : outfit = outfit ?? {};

  int faceShape;
  int skin;
  int eyes;
  int brows;
  int nose;
  int mouth;
  bool freckles;
  int beard;
  int hairStyle;
  int hairColor;
  int build;
  Support support;
  Set<String> outfit;
  int shirt;
  int expression;
  String background;

  static const skinTones = [
    Color(0xFFFBE3CF), Color(0xFFF3CBA5), Color(0xFFE5B48A), Color(0xFFCF9871),
    Color(0xFFB27A52), Color(0xFF8E5B3A), Color(0xFF6B4129), Color(0xFF4A2C1D),
  ];

  static const hairColors = [
    Color(0xFF1E1A17), Color(0xFF3B2A20), Color(0xFF5C3A21), Color(0xFF8A5A2E), Color(0xFFC08A4A),
    Color(0xFFE2C27A), Color(0xFF9B9B9B), Color(0xFFEDEDED), Color(0xFFB2342C), Color(0xFF3E5BA9),
  ];

  static const shirtColors = [
    Color(0xFF4C531E), Color(0xFF00727D), Color(0xFF6A4C93), Color(0xFFC62828), Color(0xFF0943B5), Color(0xFF363636),
  ];

  static const faceLabels = ['Redonda', 'Ovalada', 'Cuadrada'];
  static const eyeLabels = ['Punto', 'Almendra', 'Sonrientes', 'Con gafas'];
  static const browLabels = ['Suaves', 'Gruesas', 'Arqueadas'];
  static const noseLabels = ['Pequeña', 'Media', 'Ancha'];
  static const mouthLabels = ['Sonrisa', 'Neutra', 'Abierta', 'Media sonrisa'];
  static const beardLabels = ['Sin barba', 'Corta', 'Completa'];
  static const hairLabels = ['Rapado', 'Corto', 'Crespo', 'Largo', 'Moño', 'Trenzas'];
  static const buildLabels = ['Delgada', 'Media', 'Robusta'];
  static const expressionLabels = ['Alegre', 'Tranquila', 'Decidida', 'Sorprendida'];

  AvatarConfig copy() => AvatarConfig.fromJson(toJson());

  Map<String, dynamic> toJson() => {
        'face': {
          'shape': faceShape,
          'skinTone': skin,
          'eyes': eyes,
          'brows': brows,
          'nose': nose,
          'mouth': mouth,
          'freckles': freckles,
          'beard': beard,
        },
        'hair': {'style': hairStyle, 'color': hairColor},
        'body': {'build': build, 'support': support.name},
        'outfit': outfit.toList(),
        'shirt': shirt,
        'expression': expression,
        'activeBackground': background,
      };

  factory AvatarConfig.fromJson(Map<String, dynamic> j) {
    final f = (j['face'] as Map).cast<String, dynamic>();
    final h = (j['hair'] as Map).cast<String, dynamic>();
    final b = (j['body'] as Map).cast<String, dynamic>();
    return AvatarConfig(
      faceShape: f['shape'] as int,
      skin: f['skinTone'] as int,
      eyes: f['eyes'] as int,
      brows: f['brows'] as int,
      nose: f['nose'] as int,
      mouth: f['mouth'] as int,
      freckles: f['freckles'] as bool,
      beard: f['beard'] as int,
      hairStyle: h['style'] as int,
      hairColor: h['color'] as int,
      build: b['build'] as int,
      support: Support.values.byName(b['support'] as String),
      outfit: (j['outfit'] as List).cast<String>().toSet(),
      shirt: j['shirt'] as int? ?? 0,
      expression: j['expression'] as int? ?? 0,
      background: j['activeBackground'] as String? ?? 'basico',
    );
  }

  /// Avatar aleatorio (solo con prendas básicas y fondos desbloqueados).
  factory AvatarConfig.random(math.Random r, {Set<String> backgrounds = const {'basico'}}) => AvatarConfig(
        faceShape: r.nextInt(3),
        skin: r.nextInt(skinTones.length),
        eyes: r.nextInt(4),
        brows: r.nextInt(3),
        nose: r.nextInt(3),
        mouth: r.nextInt(4),
        freckles: r.nextBool(),
        beard: r.nextInt(5) == 0 ? 1 + r.nextInt(2) : 0,
        hairStyle: r.nextInt(6),
        hairColor: r.nextInt(hairColors.length),
        build: r.nextInt(3),
        shirt: r.nextInt(shirtColors.length),
        expression: r.nextInt(4),
        outfit: {if (r.nextBool()) 'morral', if (r.nextInt(3) == 0) 'casco'},
        background: backgrounds.elementAt(r.nextInt(backgrounds.length)),
      );

  /// Presets para «Elegir uno rápido».
  static List<AvatarConfig> presets() => [
        AvatarConfig(skin: 1, hairStyle: 3, hairColor: 1, eyes: 1, mouth: 0, shirt: 1, outfit: {'morral'}),
        AvatarConfig(skin: 5, hairStyle: 2, hairColor: 0, faceShape: 0, mouth: 3, shirt: 2, outfit: {'casco', 'reflectivo'}),
        AvatarConfig(skin: 3, hairStyle: 1, hairColor: 2, beard: 1, faceShape: 2, shirt: 0, outfit: {'tullave'}),
        AvatarConfig(skin: 6, hairStyle: 5, hairColor: 0, eyes: 2, shirt: 3, outfit: {'impermeable'}),
        AvatarConfig(skin: 2, hairStyle: 4, hairColor: 6, eyes: 3, faceShape: 1, shirt: 4, support: Support.cane),
        AvatarConfig(skin: 4, hairStyle: 0, hairColor: 0, beard: 2, build: 2, shirt: 5, support: Support.wheelchair),
      ];
}
