import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/strings.dart';
import '../data/app_state.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'buttons.dart';

/// Hoja inferior con título (superficieElevada, radio 24, asa de arrastre).
Future<T?> showAppSheet<T>(BuildContext context, {required String title, required Widget child}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(Sp.margin, 0, Sp.margin, Sp.margin + MediaQuery.of(ctx).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(header: true, child: Text(title, style: ctx.tt.headlineSmall)),
              const SizedBox(height: Sp.m),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

/// Un invitado que intenta una acción de cuenta ve esta hoja; al registrarse
/// vuelve exactamente a donde estaba. Devuelve true si ya tiene cuenta.
bool requireAccount(BuildContext context) {
  final state = AppScope.read(context);
  if (!state.user.isGuest) return true;
  final here = GoRouterState.of(context).uri.toString();
  showAppSheet<void>(
    context,
    title: S.guestTitle,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.guestText, style: context.tt.bodyMedium),
        const SizedBox(height: Sp.l),
        PrimaryButton(
          label: S.createAccount,
          onPressed: () {
            Navigator.of(context).pop();
            state.returnTo = here;
            context.push('/auth/method');
          },
        ),
        const SizedBox(height: Sp.s),
        SecondaryButton(label: S.notNow, onPressed: () => Navigator.of(context).pop()),
      ],
    ),
  );
  return false;
}
