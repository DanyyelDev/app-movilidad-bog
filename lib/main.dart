import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app/app.dart';
import 'core/data/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // La guía pide las fuentes incluidas en la app: si están en assets/fonts se
  // usan esas; si aún no se descargaron, google_fonts las obtiene en línea.
  GoogleFonts.config.allowRuntimeFetching = true;
  final state = AppState();
  await state.load();
  runApp(CallejeroApp(state: state));
}
