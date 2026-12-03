import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta «Noche bogotana»: fondo tinta, superficies en dos niveles y un solo
/// acento lima. Textos con contraste AA sobre todas las superficies.
class CColors {
  CColors._();

  static const bg = Color(0xFF0D1015);
  static const surface = Color(0xFF161B23);
  static const surface2 = Color(0xFF1F2630);
  static const line = Color(0xFF2A323E);
  static const text = Color(0xFFEEF1F5);
  static const muted = Color(0xFF9AA4B2);
  static const lime = Color(0xFFB8F26A);
  static const onLime = Color(0xFF0D1015);
  static const warn = Color(0xFFFFB86B);
  static const danger = Color(0xFFFF9C9C);
  static const cyan = Color(0xFF6FD3FF);
  static const violet = Color(0xFFC7A6FF);
}

/// Radios del sistema.
class CRadius {
  CRadius._();

  static const card = 22.0;
  static const tile = 14.0;
  static const pill = 999.0;
}

/// Títulos con Space Grotesk; el resto en Inter.
TextStyle display(double size, {FontWeight weight = FontWeight.w600, Color color = CColors.text, double? height}) =>
    GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: weight, color: color, height: height);

ThemeData buildTheme() {
  const scheme = ColorScheme.dark(
    primary: CColors.lime,
    onPrimary: CColors.onLime,
    primaryContainer: CColors.surface2,
    onPrimaryContainer: CColors.text,
    secondary: CColors.lime,
    onSecondary: CColors.onLime,
    secondaryContainer: CColors.surface2,
    onSecondaryContainer: CColors.text,
    tertiary: CColors.warn,
    onTertiary: CColors.onLime,
    tertiaryContainer: Color(0xFF33281A),
    onTertiaryContainer: CColors.warn,
    error: CColors.danger,
    onError: CColors.onLime,
    errorContainer: Color(0xFF3A1E22),
    onErrorContainer: CColors.danger,
    surface: CColors.bg,
    onSurface: CColors.text,
    onSurfaceVariant: CColors.muted,
    surfaceContainerLowest: CColors.bg,
    surfaceContainerLow: CColors.surface,
    surfaceContainer: CColors.surface,
    surfaceContainerHigh: CColors.surface2,
    surfaceContainerHighest: CColors.surface2,
    outline: CColors.line,
    outlineVariant: CColors.line,
    surfaceTint: Colors.transparent,
  );

  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true).textTheme;
  final inter = GoogleFonts.interTextTheme(base).apply(bodyColor: CColors.text, displayColor: CColors.text);
  TextStyle? sg(TextStyle? s) => s == null ? null : GoogleFonts.spaceGrotesk(textStyle: s, fontWeight: FontWeight.w600);
  final textTheme = inter.copyWith(
    displayLarge: sg(inter.displayLarge),
    displayMedium: sg(inter.displayMedium),
    displaySmall: sg(inter.displaySmall),
    headlineLarge: sg(inter.headlineLarge),
    headlineMedium: sg(inter.headlineMedium),
    headlineSmall: sg(inter.headlineSmall),
    titleLarge: sg(inter.titleLarge),
    titleMedium: inter.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: inter.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    bodySmall: inter.bodySmall?.copyWith(color: CColors.muted),
  );

  final pillShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(CRadius.tile));

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: CColors.bg,
    canvasColor: CColors.bg,
    textTheme: textTheme,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    dividerColor: CColors.line,
    dividerTheme: const DividerThemeData(color: CColors.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: CColors.bg,
      foregroundColor: CColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: display(24),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: CColors.lime,
        foregroundColor: CColors.onLime,
        minimumSize: const Size(48, 50),
        shape: pillShape,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: CColors.text,
        minimumSize: const Size(48, 48),
        side: const BorderSide(color: CColors.line),
        shape: pillShape,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: CColors.lime, textStyle: const TextStyle(fontWeight: FontWeight.w600)),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: CColors.text)),
    chipTheme: ChipThemeData(
      backgroundColor: CColors.surface,
      selectedColor: CColors.lime,
      disabledColor: CColors.surface,
      side: const BorderSide(color: CColors.line),
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(color: CColors.text, fontWeight: FontWeight.w600, fontSize: 13),
      secondaryLabelStyle: const TextStyle(color: CColors.onLime, fontWeight: FontWeight.w600, fontSize: 13),
      checkmarkColor: CColors.onLime,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: CColors.surface,
      isDense: false,
      labelStyle: const TextStyle(color: CColors.muted),
      hintStyle: const TextStyle(color: CColors.muted),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(CRadius.tile), borderSide: const BorderSide(color: CColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(CRadius.tile), borderSide: const BorderSide(color: CColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(CRadius.tile), borderSide: const BorderSide(color: CColors.lime, width: 1.5)),
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: CColors.lime,
      inactiveTrackColor: CColors.surface2,
      thumbColor: CColors.text,
      overlayColor: Color(0x29B8F26A),
      trackHeight: 4,
      valueIndicatorColor: CColors.surface2,
      valueIndicatorTextStyle: TextStyle(color: CColors.text),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? CColors.onLime : CColors.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? CColors.lime : CColors.surface2),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? CColors.lime : Colors.transparent),
      checkColor: WidgetStateProperty.all(CColors.onLime),
      side: const BorderSide(color: CColors.muted, width: 1.5),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: CColors.lime, linearTrackColor: CColors.surface2),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: CColors.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: CColors.line,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: CColors.text,
      contentTextStyle: TextStyle(color: CColors.bg, fontWeight: FontWeight.w500),
      behavior: SnackBarBehavior.floating,
    ),
    listTileTheme: const ListTileThemeData(iconColor: CColors.muted, textColor: CColors.text),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: CColors.text,
      collapsedIconColor: CColors.muted,
      textColor: CColors.text,
      collapsedTextColor: CColors.text,
    ),
  );
}
