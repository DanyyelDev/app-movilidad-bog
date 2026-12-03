import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'tokens.dart';

/// Tipografía de la guía (sección 3.2): Montserrat (títulos y cifras), Work
/// Sans (lectura e interfaz), Barlow Condensed (anuncios) y Baloo 2
/// (celebraciones). Si los archivos están en assets/fonts, google_fonts los
/// usa sin descargarlos.
class Typo {
  Typo._();

  static const tabular = [FontFeature.tabularFigures()];

  static TextTheme textTheme(CT c) {
    TextStyle ws(double size, double line, FontWeight w, {double ls = 0, Color? color}) =>
        GoogleFonts.workSans(fontSize: size, height: line / size, fontWeight: w, letterSpacing: ls, color: color ?? c.texto);
    TextStyle mo(double size, double line, FontWeight w, {double ls = 0, Color? color}) =>
        GoogleFonts.montserrat(fontSize: size, height: line / size, fontWeight: w, letterSpacing: ls, color: color ?? c.titulo);

    return TextTheme(
      displayLarge: GoogleFonts.baloo2(fontSize: 40, height: 48 / 40, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: c.texto),
      displayMedium: mo(32, 40, FontWeight.w700, ls: -0.25, color: c.texto).copyWith(fontFeatures: tabular),
      displaySmall: GoogleFonts.barlowCondensed(fontSize: 30, height: 1.05, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: c.texto),
      headlineMedium: mo(24, 32, FontWeight.w700),
      headlineSmall: mo(20, 28, FontWeight.w600),
      titleLarge: mo(20, 28, FontWeight.w600),
      titleMedium: ws(18, 24, FontWeight.w600),
      titleSmall: ws(16, 22, FontWeight.w500),
      bodyLarge: ws(18, 28, FontWeight.w400),
      bodyMedium: ws(16, 24, FontWeight.w400),
      bodySmall: ws(14, 20, FontWeight.w400, color: c.textoSuave),
      labelLarge: ws(16, 20, FontWeight.w600, ls: 0.25),
      labelMedium: ws(14, 18, FontWeight.w500, ls: 0.25),
      labelSmall: ws(13, 16, FontWeight.w500, ls: 0.25),
    );
  }
}

/// Estilos extra de la guía: metadato, sobretítulo, cifra y anuncio.
extension AppText on BuildContext {
  TextTheme get tt => Theme.of(this).textTheme;

  TextStyle get meta => GoogleFonts.workSans(fontSize: 13, height: 18 / 13, color: ct.textoSuave);

  TextStyle get overline => GoogleFonts.workSans(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
        color: ct.textoSuave,
      );

  /// Cifras (tiempos, costos, CO₂) con números tabulares.
  TextStyle figure(double size, {Color? color, FontWeight weight = FontWeight.w700}) => GoogleFonts.montserrat(
        fontSize: size,
        fontWeight: weight,
        color: color ?? ct.texto,
        fontFeatures: Typo.tabular,
        height: 1.15,
      );

  TextStyle announce({double size = 28, Color? color}) => GoogleFonts.barlowCondensed(
        fontSize: size,
        height: 1.05,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
        color: color ?? ct.texto,
      );

  TextStyle celebration({double size = 40, Color? color}) => GoogleFonts.baloo2(
        fontSize: size,
        height: 1.2,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: color ?? ct.texto,
      );
}
