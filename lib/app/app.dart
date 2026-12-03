import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/data/app_state.dart';
import '../core/theme/theme.dart';
import 'router.dart';

class CallejeroApp extends StatefulWidget {
  const CallejeroApp({super.key, required this.state});

  final AppState state;

  @override
  State<CallejeroApp> createState() => _CallejeroAppState();
}

class _CallejeroAppState extends State<CallejeroApp> {
  late final GoRouter _router = buildRouter(widget.state);

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final s = widget.state.settings;
          final forcedHc = s.highContrast ?? false;
          final reduce = s.reduceMotion ?? false;
          return MaterialApp.router(
            title: 'CALLEJERO',
            debugShowCheckedModeBanner: false,
            routerConfig: _router,
            theme: buildTheme(Brightness.light, highContrast: forcedHc),
            darkTheme: buildTheme(Brightness.dark, highContrast: forcedHc),
            highContrastTheme: buildTheme(Brightness.light, highContrast: s.highContrast ?? true),
            highContrastDarkTheme: buildTheme(Brightness.dark, highContrast: s.highContrast ?? true),
            themeMode: switch (s.theme) {
              ThemePref.system => ThemeMode.system,
              ThemePref.light => ThemeMode.light,
              ThemePref.dark => ThemeMode.dark,
            },
            // Cambio de tema inmediato con fundido de 200 ms.
            themeAnimationDuration: reduce ? Duration.zero : const Duration(milliseconds: 200),
            locale: const Locale('es', 'CO'),
            supportedLocales: const [Locale('es', 'CO'), Locale('es')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            // Tamaño de texto propio que multiplica el del sistema (hasta 200 %).
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              final system = mq.textScaler.scale(100) / 100;
              final factor = (system * s.textScale).clamp(0.8, 2.0).toDouble();
              return MediaQuery(
                data: mq.copyWith(textScaler: TextScaler.linear(factor), disableAnimations: s.reduceMotion ?? mq.disableAnimations),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
