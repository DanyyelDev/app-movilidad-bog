import 'package:flutter/material.dart';

import '../data/app_state.dart';

/// ¿Reducir movimiento? El ajuste propio manda; si es «según el sistema»,
/// se usa la preferencia del teléfono.
bool reduceMotion(BuildContext context) {
  final own = AppScope.maybeOf(context)?.settings.reduceMotion;
  return own ?? MediaQuery.of(context).disableAnimations;
}

/// Duración de transición respetando «reducir movimiento».
Duration motion(BuildContext context, [int ms = 250]) => reduceMotion(context) ? Duration.zero : Duration(milliseconds: ms);
