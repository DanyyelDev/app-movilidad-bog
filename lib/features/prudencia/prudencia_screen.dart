import 'package:flutter/material.dart';

import '../../core/data/app_state.dart';
import '../../l10n/strings.dart';
import 'chat_view.dart';

class _T {
  static const clear = 'Borrar conversación';
  static const clearQ = '¿Borrar el historial con Prudencia? Se guarda solo en este teléfono.';
  static const cleared = 'Conversación borrada';
}

/// Pestaña de Prudencia: chat completo. El historial vive en el teléfono.
class PrudenciaScreen extends StatelessWidget {
  const PrudenciaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(S.prudencia),
        actions: [
          IconButton(
            tooltip: _T.clear,
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: state.chat.isEmpty
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        content: const Text(_T.clearQ),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text(S.cancel)),
                          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text(_T.clear)),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      state.clearChat();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.cleared)));
                    }
                  },
          ),
        ],
      ),
      body: const SafeArea(top: false, child: PrudenciaChat()),
    );
  }
}
