import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/sheets.dart';

class _T {
  static const title = 'Reportar en la vía';
  static const what = '¿Qué pasó?';
  static const where = 'Ubicación aproximada';
  static const whereNote = 'Solo enviamos la zona, no tu ubicación exacta.';
  static const change = 'Cambiar';
  static const photo = 'Agregar foto (opcional)';
  static const photoAdded = 'Foto agregada (simulada)';
  static const comment = 'Comentario (opcional)';
  static const send = 'Enviar reporte';
  static const sent = 'Recibimos tu reporte. Gracias por cuidar la vía.';
  static const queued = 'Sin conexión: tu reporte se enviará al volver.';
  static const emergency = 'Si hay heridos o peligro inmediato, llama al 123.';
  static const harassment = 'Si te sientes en peligro, busca un lugar concurrido y llama al 123. Tu reporte es anónimo.';
  static const mine = 'Tus reportes';
}

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportType? _type;
  late String _zone = AppScope.read(context).here.zone;
  bool _photo = false;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.title)),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          NoticeBox(text: _T.emergency, kind: NoticeKind.red, icon: Icons.emergency_rounded, margin: EdgeInsets.zero),
          const SizedBox(height: Sp.l),
          Text(_T.what, style: context.tt.titleMedium),
          const SizedBox(height: Sp.s),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: Sp.s,
            crossAxisSpacing: Sp.s,
            childAspectRatio: 0.95,
            children: [
              for (final t in ReportType.values)
                Semantics(
                  button: true,
                  selected: _type == t,
                  label: t.label,
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(Rd.card),
                    onTap: () => setState(() => _type = t),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _type == t ? c.limaSuave : c.superficie,
                        borderRadius: BorderRadius.circular(Rd.card),
                        border: Border.all(color: _type == t ? c.primarioSombra : c.borde, width: _type == t ? 2 : 1),
                      ),
                      padding: const EdgeInsets.all(Sp.s),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(t.icon, size: 32, color: c.texto),
                          const SizedBox(height: Sp.xs),
                          Text(t.label, textAlign: TextAlign.center, style: context.tt.labelMedium),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_type == ReportType.harassment) ...[
            const SizedBox(height: Sp.m),
            NoticeBox(text: _T.harassment, kind: NoticeKind.info, margin: EdgeInsets.zero),
          ],
          const SizedBox(height: Sp.l),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_on_rounded),
            title: Text(_zone),
            subtitle: const Text(_T.whereNote),
            trailing: TextButton(
              onPressed: () async {
                final z = await showAppSheet<String>(
                  context,
                  title: _T.where,
                  child: Column(children: [for (final l in localidades) ListTile(title: Text(l), onTap: () => Navigator.of(context).pop(l))]),
                );
                if (z != null) setState(() => _zone = z);
              },
              child: const Text(_T.change),
            ),
          ),
          const SizedBox(height: Sp.s),
          OutlinedButton.icon(
            onPressed: () => setState(() => _photo = !_photo),
            icon: Icon(_photo ? Icons.check_circle_rounded : Icons.photo_camera_rounded),
            label: Text(_photo ? _T.photoAdded : _T.photo),
          ),
          const SizedBox(height: Sp.l),
          TextField(controller: _comment, maxLines: 3, maxLength: 280, decoration: const InputDecoration(labelText: _T.comment)),
          const SizedBox(height: Sp.l),
          PrimaryButton(
            label: _T.send,
            icon: Icons.send_rounded,
            onPressed: _type == null
                ? null
                : () {
                    final offline = state.offline;
                    state.addReport(Report(
                      id: 'rep-${DateTime.now().millisecondsSinceEpoch}',
                      type: _type!,
                      zone: _zone,
                      comment: _comment.text.trim(),
                      createdAt: DateTime.now(),
                      photo: _photo,
                    ));
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(offline ? _T.queued : _T.sent)));
                    context.pop();
                  },
          ),
          if (state.reports.isNotEmpty) ...[
            const SizedBox(height: Sp.xl),
            Text(_T.mine, style: context.tt.titleMedium),
            for (final r in state.reports.take(5))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(r.type.icon),
                title: Text('${r.type.label} · ${r.zone}'),
                subtitle: Text('${formatDateNumeric(r.createdAt)} · ${r.status}'),
              ),
          ],
        ],
      ),
    );
  }
}
