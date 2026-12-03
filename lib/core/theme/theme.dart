import 'package:flutter/material.dart';

import 'tokens.dart';
import 'typography.dart';

/// ThemeData claro u oscuro construido solo con tokens.
ThemeData buildTheme(Brightness brightness, {bool highContrast = false}) {
  final c = brightness == Brightness.dark ? CT.darkTokens(highContrast: highContrast) : CT.light(highContrast: highContrast);
  final text = Typo.textTheme(c);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primario,
    onPrimary: c.sobrePrimario,
    primaryContainer: c.limaSuave,
    onPrimaryContainer: c.texto,
    secondary: c.amarillo,
    onSecondary: c.sobreAmarillo,
    secondaryContainer: c.amarilloSuave,
    onSecondaryContainer: c.amarilloTexto,
    tertiary: c.info,
    onTertiary: c.fondo,
    error: c.error,
    onError: c.fondo,
    errorContainer: c.rojoSuave,
    onErrorContainer: c.rojoTexto,
    surface: c.fondo,
    onSurface: c.texto,
    onSurfaceVariant: c.textoSuave,
    surfaceContainerLowest: c.fondo,
    surfaceContainerLow: c.superficie,
    surfaceContainer: c.superficie,
    surfaceContainerHigh: c.superficieElevada,
    surfaceContainerHighest: c.fondoSeccion,
    outline: c.borde,
    outlineVariant: c.bordeCampo,
    shadow: Colors.black,
    surfaceTint: Colors.transparent,
  );

  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Rd.field),
    borderSide: BorderSide(color: c.bordeCampo),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [c],
    scaffoldBackgroundColor: c.fondo,
    canvasColor: c.fondo,
    textTheme: text,
    dividerTheme: DividerThemeData(color: c.borde, thickness: 1, space: 1),
    // Foco visible: contorno de 2 px color info.
    focusColor: CT.alpha(c.info, 0.24),
    appBarTheme: AppBarTheme(
      backgroundColor: c.fondo,
      foregroundColor: c.texto,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineMedium,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.fondoSeccion,
      indicatorColor: c.primario,
      surfaceTintColor: Colors.transparent,
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.sobrePrimario : c.textoSuave, size: 24),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelSmall!.copyWith(
          color: s.contains(WidgetState.selected) ? c.texto : c.textoSuave,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.superficie,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.info, width: 2)),
      errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.error, width: 1.5)),
      labelStyle: text.bodyMedium!.copyWith(color: c.textoSuave),
      hintStyle: text.bodyMedium!.copyWith(color: c.textoSuave),
      errorStyle: text.bodySmall!.copyWith(color: c.error),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primario,
        foregroundColor: c.sobrePrimario,
        minimumSize: const Size(48, 52),
        textStyle: text.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.button)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.texto,
        backgroundColor: c.fondoSeccion,
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge,
        side: BorderSide(color: c.dark ? c.textoSuave : c.titulo, width: 2),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.enlace,
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge!.copyWith(decoration: TextDecoration.underline),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: c.texto, minimumSize: const Size(44, 44))),
    chipTheme: ChipThemeData(
      backgroundColor: c.superficie,
      selectedColor: c.limaSuave,
      side: BorderSide(color: c.borde, width: 1.5),
      shape: const StadiumBorder(),
      labelStyle: text.labelSmall,
      checkmarkColor: c.texto,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: c.primario,
      inactiveTrackColor: c.fondoSeccion,
      thumbColor: c.dark ? c.primario : c.titulo,
      overlayColor: CT.alpha(c.primario, 0.2),
      valueIndicatorColor: c.superficieElevada,
      valueIndicatorTextStyle: text.labelMedium,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primarioSombra : c.textoSuave),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.primario : Colors.transparent),
      checkColor: WidgetStateProperty.all(c.sobrePrimario),
      side: BorderSide(color: c.textoSuave, width: 2),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? (c.dark ? c.primario : c.titulo) : c.textoSuave),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primario, linearTrackColor: c.fondoSeccion),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.superficieElevada,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: c.borde,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.sheet))),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.dark ? c.superficieElevada : const Color(0xFF161616),
      contentTextStyle: text.bodyMedium!.copyWith(color: const Color(0xFFF2F5F7)),
      behavior: SnackBarBehavior.floating,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.textoSuave,
      textColor: c.texto,
      titleTextStyle: text.titleSmall,
      subtitleTextStyle: text.bodySmall,
    ),
    tabBarTheme: TabBarTheme(
      labelColor: c.texto,
      unselectedLabelColor: c.textoSuave,
      indicatorColor: c.primario,
      dividerColor: c.borde,
      labelStyle: text.labelMedium!.copyWith(fontWeight: FontWeight.w600),
      unselectedLabelStyle: text.labelMedium,
    ),
  );
}
