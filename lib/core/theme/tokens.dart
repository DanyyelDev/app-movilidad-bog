import 'package:flutter/material.dart';

/// Tokens de color de la guía de CALLEJERO (sección 3.1). Ningún widget usa
/// colores escritos a mano: todo sale de aquí con `context.ct`.
@immutable
class CT extends ThemeExtension<CT> {
  const CT({
    required this.dark,
    required this.fondo,
    required this.superficie,
    required this.superficieElevada,
    required this.fondoSeccion,
    required this.fondoNatural,
    required this.borde,
    required this.bordeCampo,
    required this.texto,
    required this.textoSuave,
    required this.titulo,
    required this.tituloMarca,
    required this.enlace,
    required this.primario,
    required this.sobrePrimario,
    required this.primarioSombra,
    required this.limaSuave,
    required this.amarillo,
    required this.sobreAmarillo,
    required this.amarilloSuave,
    required this.amarilloTexto,
    required this.rojo,
    required this.sobreRojo,
    required this.rojoTexto,
    required this.rojoSuave,
    required this.error,
    required this.info,
    required this.verdeProfundo,
    required this.caminar,
    required this.bicicleta,
    required this.transporte,
    required this.compartido,
    required this.carro,
    required this.sombra,
    required this.anden,
    required this.sobreAnden,
    required this.andenAcento,
  });

  final bool dark;
  final Color fondo;
  final Color superficie;
  final Color superficieElevada;
  final Color fondoSeccion;
  final Color fondoNatural;
  final Color borde;
  final Color bordeCampo;
  final Color texto;
  final Color textoSuave;
  final Color titulo;

  /// Títulos de marca: oliva en claro, lima en oscuro.
  final Color tituloMarca;
  final Color enlace;
  final Color primario;
  final Color sobrePrimario;
  final Color primarioSombra;
  final Color limaSuave;
  final Color amarillo;
  final Color sobreAmarillo;
  final Color amarilloSuave;
  final Color amarilloTexto;
  final Color rojo;
  final Color sobreRojo;
  final Color rojoTexto;
  final Color rojoSuave;
  final Color error;
  final Color info;
  final Color verdeProfundo;
  final Color caminar;
  final Color bicicleta;
  final Color transporte;
  final Color compartido;
  final Color carro;

  /// Sombra única en claro (0 2 8, negro 8 %); en oscuro no hay sombras.
  final List<BoxShadow> sombra;

  /// Fondo propio del Modo Andén (identidad del museo).
  final Color anden;
  final Color sobreAnden;
  final Color andenAcento;

  static Color _a(Color c, double opacity) => c.withAlpha((opacity * 255).round());

  static CT light({bool highContrast = false}) => CT(
        dark: false,
        fondo: const Color(0xFFFFFFFF),
        superficie: const Color(0xFFFFFFFF),
        superficieElevada: const Color(0xFFFFFFFF),
        fondoSeccion: const Color(0xFFEDEFF0),
        fondoNatural: const Color(0xFFF4F8D9),
        borde: highContrast ? const Color(0xFF5F6368) : const Color(0xFFB9C9EA),
        bordeCampo: highContrast ? const Color(0xFF5F6368) : const Color(0xFFD8D8D8),
        texto: highContrast ? const Color(0xFF000000) : const Color(0xFF161616),
        textoSuave: highContrast ? const Color(0xFF161616) : const Color(0xFF363636),
        titulo: const Color(0xFF4C531E),
        tituloMarca: const Color(0xFF4C531E),
        enlace: const Color(0xFF515900),
        primario: const Color(0xFFBED000),
        sobrePrimario: const Color(0xFF4C531E),
        primarioSombra: const Color(0xFF869224),
        limaSuave: const Color(0xFFE7EEAA),
        amarillo: const Color(0xFFFAB625),
        sobreAmarillo: const Color(0xFF161616),
        amarilloSuave: const Color(0xFFFFF4D6),
        amarilloTexto: const Color(0xFF7A4F00),
        rojo: const Color(0xFFE4032E),
        sobreRojo: const Color(0xFFFFFFFF),
        rojoTexto: const Color(0xFFE4032E),
        rojoSuave: const Color(0xFFFDE7EA),
        error: const Color(0xFFB3261E),
        info: const Color(0xFF0943B5),
        verdeProfundo: const Color(0xFF3B6E22),
        caminar: const Color(0xFF3B6E22),
        bicicleta: const Color(0xFF00727D),
        transporte: const Color(0xFFC62828),
        compartido: const Color(0xFF6A4C93),
        carro: const Color(0xFF5F6368),
        sombra: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 2), blurRadius: 8)],
        anden: const Color(0xFF2A1740),
        sobreAnden: const Color(0xFFF2F5F7),
        andenAcento: const Color(0xFFFF6B7A),
      );

  static CT darkTokens({bool highContrast = false}) => CT(
        dark: true,
        fondo: const Color(0xFF121A21),
        superficie: const Color(0xFF1B2731),
        superficieElevada: const Color(0xFF24333F),
        fondoSeccion: const Color(0xFF1B2731),
        fondoNatural: const Color(0xFF1B2731),
        borde: highContrast ? const Color(0xFFA9B8C3) : const Color(0xFF34495A),
        bordeCampo: highContrast ? const Color(0xFFA9B8C3) : const Color(0xFF34495A),
        texto: highContrast ? const Color(0xFFFFFFFF) : const Color(0xFFF2F5F7),
        textoSuave: highContrast ? const Color(0xFFF2F5F7) : const Color(0xFFA9B8C3),
        titulo: const Color(0xFFF2F5F7),
        tituloMarca: const Color(0xFFBED000),
        enlace: const Color(0xFFD4E34D),
        primario: const Color(0xFFBED000),
        sobrePrimario: const Color(0xFF121A21),
        primarioSombra: const Color(0xFF869224),
        limaSuave: _a(const Color(0xFFBED000), 0.16),
        amarillo: const Color(0xFFFAB625),
        sobreAmarillo: const Color(0xFF161616),
        amarilloSuave: _a(const Color(0xFFFAB625), 0.14),
        amarilloTexto: const Color(0xFFFAB625),
        rojo: const Color(0xFFE4032E),
        sobreRojo: const Color(0xFFFFFFFF),
        rojoTexto: const Color(0xFFFF6B7A),
        rojoSuave: _a(const Color(0xFFE4032E), 0.18),
        error: const Color(0xFFFF6B7A),
        info: const Color(0xFF8DB0FF),
        verdeProfundo: const Color(0xFF7BC24F),
        caminar: const Color(0xFF7BC24F),
        bicicleta: const Color(0xFF4FC3CE),
        transporte: const Color(0xFFFF6B7A),
        compartido: const Color(0xFFB79BE0),
        carro: const Color(0xFFB4BAC0),
        sombra: const [],
        anden: const Color(0xFF2A1740),
        sobreAnden: const Color(0xFFF2F5F7),
        andenAcento: const Color(0xFFFF6B7A),
      );

  /// Color de opacidad parcial sin depender de APIs nuevas de Flutter.
  static Color alpha(Color c, double opacity) => _a(c, opacity);

  @override
  CT copyWith() => this;

  @override
  CT lerp(ThemeExtension<CT>? other, double t) {
    if (other is! CT) return this;
    return t < 0.5 ? this : other;
  }
}

extension CTContext on BuildContext {
  CT get ct => Theme.of(this).extension<CT>()!;
}

/// Espaciado y forma (sección 3.3).
class Sp {
  Sp._();
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double section = 32;
  static const double margin = 16;
}

class Rd {
  Rd._();
  static const double card = 16;
  static const double field = 8;
  static const double button = 16;
  static const double sheet = 24;
}
