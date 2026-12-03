import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/a11y/motion.dart';
import '../../core/data/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/util/format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/sheets.dart';
import '../../l10n/strings.dart';
import '../onboarding/onboarding_screens.dart';
import '../prudencia/led/prudencia_led.dart';

class _T {
  static const title = 'Ajustes';
  static const appearance = 'Apariencia y accesibilidad';
  static const appearanceSub = 'Tema, tamaño del texto, contraste y movimiento';
  static const prudencia = 'Prudencia';
  static const notifications = 'Notificaciones';
  static const notificationsSub = 'Máximo una al día';
  static const privacy = 'Privacidad';
  static const privacySub = 'Ubicación, mapa en vivo y contactos';
  static const data = 'Mis datos';
  static const dataSub = 'Descargar o borrar tus datos (Ley 1581)';
  static const tools = 'Herramientas de la muestra';
  static const offline = 'Simular sin conexión';
  static const offlineSub = 'Muestra la barra sin conexión y guarda acciones en cola';
  static const replayOnboarding = 'Ver de nuevo la bienvenida';
  static const policy = 'Política de tratamiento de datos';
  static const version = 'CALLEJERO 0.3 · muestra';
  static const logout = 'Cerrar sesión';
  static const logoutQ = '¿Cerrar sesión? Tu progreso queda guardado en este teléfono.';
  // Apariencia
  static const theme = 'Tema';
  static const system = 'Según mi teléfono';
  static const light = 'Claro';
  static const dark = 'Oscuro';
  static const textSize = 'Tamaño del texto';
  static const contrast = 'Alto contraste';
  static const contrastSub = 'Bordes y textos más marcados';
  static const motionT = 'Reducir movimiento';
  static const motionSub = 'Sin animaciones ni confeti; Prudencia queda quieta';
  static const preview = 'Vista previa';
  static const previewText = 'Así se ven tus tarjetas y textos.';
  static const appearancesSub = 'Cuándo aparece en las pantallas';
  static const voice = 'Respuestas en voz alta';
  static const voiceSub = 'Simulado en la muestra';
  static const sounds = 'Sonidos';
  static const haptics = 'Vibración';
  // Notificaciones
  static const notifIntro = 'Te enviamos como máximo una notificación al día. Elige de qué quieres enterarte.';
  static const notifCats = {
    'avisos': ('Avisos de tu zona', 'Pico y placa, calidad del aire y cierres'),
    'racha': ('Tu racha', 'Cuando te falta un día para cumplir la meta'),
    'comunidad': ('Comunidad', 'Respuestas y solicitudes de contacto'),
    'anden': ('El Andén', 'Agenda de Diálogo y tu reto de 7 días'),
  };
  static const permOff = 'Las notificaciones están desactivadas en el teléfono.';
  static const enable = 'Activar';
  // Privacidad
  static const locWhileUsing = 'Ubicación mientras usas la app';
  static const locBg = 'Ubicación en segundo plano';
  static const locBgSub = 'Solo para registrar viajes automáticamente. Apagado por defecto.';
  static const liveMap = 'Aparecer en el mapa en vivo';
  static const liveMapSub = 'Tus recorridos publicados, con inicio y final ocultos';
  static const contacts = 'Aceptar solicitudes de contacto';
  static const contactsSub = 'Para coincidir con personas de recorridos parecidos. Siempre con aceptación mutua.';
  static const consent = 'Tu autorización';
  static String consentLine(String v, String d, String h) => 'Versión $v · aceptada el $d · huella $h';
  static const noConsent = 'Aún no has aceptado la política (modo invitado).';
  // Datos
  static const download = 'Descargar mis datos';
  static const downloadSub = 'Archivo JSON con tu perfil, viajes y aportes';
  static const copied = 'Copiamos tus datos. Pégalos en un archivo para guardarlos.';
  static const copy = 'Copiar';
  static const deleteChat = 'Borrar historial con Prudencia';
  static const chatDeleted = 'Historial borrado';
  static const deleteAccount = 'Eliminar mi cuenta';
  static const deleteAccountSub = 'Borra tu perfil, viajes y progreso. No se puede deshacer.';
  static const deleteTitle = 'Eliminar cuenta';
  static const deleteWord = 'ELIMINAR';
  static const deleteInstr = 'Para confirmar, escribe ELIMINAR.';
  static const keepAnon = 'Conservar mis aportes anónimos al archivo de El Andén';
  static const deleteBtn = 'Eliminar definitivamente';
  static const deleted = 'Tu cuenta fue eliminada.';
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text(_T.title)),
      body: ListView(
        children: [
          _tile(context, Icons.palette_rounded, _T.appearance, _T.appearanceSub, '/settings/appearance'),
          _tile(context, Icons.notifications_rounded, _T.notifications, _T.notificationsSub, '/settings/notifications'),
          _tile(context, Icons.lock_rounded, _T.privacy, _T.privacySub, '/settings/privacy'),
          _tile(context, Icons.folder_shared_rounded, _T.data, _T.dataSub, '/settings/data'),
          ListTile(leading: const Icon(Icons.policy_rounded), title: const Text(_T.policy), onTap: () => showPolicy(context)),
          const Divider(),
          Padding(padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.margin, 0), child: Overline(_T.tools)),
          SwitchListTile(
            secondary: const Icon(Icons.wifi_off_rounded),
            title: const Text(_T.offline),
            subtitle: const Text(_T.offlineSub),
            value: state.offline,
            onChanged: state.setOffline,
          ),
          ListTile(
            leading: const Icon(Icons.replay_rounded),
            title: const Text(_T.replayOnboarding),
            onTap: () => context.go('/welcome'),
          ),
          if (!state.user.isGuest)
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text(_T.logout),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    content: const Text(_T.logoutQ),
                    actions: [
                      TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text(S.cancel)),
                      TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text(_T.logout)),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  state.update(() {
                    state.user.isGuest = true;
                    state.onboarded = false;
                  });
                  context.go('/welcome');
                }
              },
            ),
          Padding(padding: const EdgeInsets.all(Sp.margin), child: Text(_T.version, style: context.meta)),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, String sub, String route) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(sub),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push(route),
      );
}

// ---------------------------------------------------------------------------
// Apariencia, accesibilidad y Prudencia
// ---------------------------------------------------------------------------

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    final c = context.ct;
    final mq = MediaQuery.of(context);
    const scales = [0.9, 1.0, 1.2, 1.4];
    return Scaffold(
      appBar: AppBar(title: const Text(_T.appearance)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          // Vista previa en vivo
          SectionTitle(_T.preview, padding: const EdgeInsets.fromLTRB(Sp.margin, Sp.m, Sp.margin, Sp.s)),
          AppCard(
            stripe: c.bicicleta,
            child: Row(
              children: [
                PrudenciaLed(state: PrudenciaState.saluda, size: 48),
                const SizedBox(width: Sp.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bicicleta · 22 min', style: context.tt.titleMedium),
                      Text(_T.previewText, style: context.tt.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SectionTitle(_T.theme),
          for (final (v, label) in [(ThemePref.system, _T.system), (ThemePref.light, _T.light), (ThemePref.dark, _T.dark)])
            RadioListTile<ThemePref>(value: v, groupValue: s.theme, title: Text(label), onChanged: (x) => state.update(() => s.theme = x!)),
          SectionTitle(_T.textSize),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: SegmentedButton<double>(
              segments: [for (final x in scales) ButtonSegment(value: x, label: Text('${(x * 100).round()} %'))],
              selected: {scales.reduce((a, b) => (a - s.textScale).abs() < (b - s.textScale).abs() ? a : b)},
              onSelectionChanged: (v) => state.update(() => s.textScale = v.first),
            ),
          ),
          const SizedBox(height: Sp.m),
          SwitchListTile(
            title: const Text(_T.contrast),
            subtitle: const Text(_T.contrastSub),
            value: s.highContrast ?? mq.highContrast,
            onChanged: (v) => state.update(() => s.highContrast = v),
          ),
          SwitchListTile(
            title: const Text(_T.motionT),
            subtitle: const Text(_T.motionSub),
            value: reduceMotion(context),
            onChanged: (v) => state.update(() => s.reduceMotion = v),
          ),
          SectionTitle(_T.prudencia),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.margin), child: Text(_T.appearancesSub, style: context.meta)),
          for (final a in Appearances.values)
            RadioListTile<Appearances>(value: a, groupValue: s.appearances, title: Text(a.label), onChanged: (x) => state.update(() => s.appearances = x!)),
          SwitchListTile(title: const Text(_T.voice), subtitle: const Text(_T.voiceSub), value: s.prudenciaVoice, onChanged: (v) => state.update(() => s.prudenciaVoice = v)),
          const Divider(),
          SwitchListTile(title: const Text(_T.sounds), value: s.sounds, onChanged: (v) => state.update(() => s.sounds = v)),
          SwitchListTile(title: const Text(_T.haptics), value: s.haptics, onChanged: (v) => state.update(() => s.haptics = v)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Notificaciones
// ---------------------------------------------------------------------------

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.notifications)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          Padding(padding: const EdgeInsets.all(Sp.margin), child: Text(_T.notifIntro, style: context.tt.bodyMedium)),
          if (!state.notificationsGranted)
            NoticeBox(
              text: _T.permOff,
              kind: NoticeKind.yellow,
              trailing: TextButton(onPressed: () => state.update(() => state.notificationsGranted = true), child: const Text(_T.enable)),
            ),
          for (final e in _T.notifCats.entries)
            SwitchListTile(
              title: Text(e.value.$1),
              subtitle: Text(e.value.$2),
              value: s.notifications.contains(e.key),
              onChanged: (v) => state.update(() => v ? s.notifications.add(e.key) : s.notifications.remove(e.key)),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Privacidad
// ---------------------------------------------------------------------------

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.settings;
    final consent = state.consent;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.privacy)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Sp.section),
        children: [
          SwitchListTile(
            title: const Text(_T.locWhileUsing),
            subtitle: Text(state.locationGranted ? S.permissionGranted : S.permissionDenied),
            value: state.locationGranted,
            onChanged: (v) => state.update(() => state.locationGranted = v),
          ),
          SwitchListTile(title: const Text(_T.locBg), subtitle: const Text(_T.locBgSub), value: s.backgroundLocation, onChanged: (v) => state.update(() => s.backgroundLocation = v)),
          SwitchListTile(title: const Text(_T.liveMap), subtitle: const Text(_T.liveMapSub), value: s.visibleOnLiveMap, onChanged: (v) => state.update(() => s.visibleOnLiveMap = v)),
          SwitchListTile(title: const Text(_T.contacts), subtitle: const Text(_T.contactsSub), value: s.acceptContacts, onChanged: (v) => state.update(() => s.acceptContacts = v)),
          SectionTitle(_T.consent),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
            child: Text(
              consent == null ? _T.noConsent : _T.consentLine(consent.policyVersion, formatDateNumeric(consent.acceptedAt), consent.textHash),
              style: context.tt.bodyMedium,
            ),
          ),
          Padding(padding: const EdgeInsets.symmetric(horizontal: Sp.margin), child: LinkButton(label: _T.policy, onPressed: () => showPolicy(context))),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Mis datos
// ---------------------------------------------------------------------------

class DataSettingsScreen extends StatelessWidget {
  const DataSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    return Scaffold(
      appBar: AppBar(title: const Text(_T.data)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.download_rounded),
            title: const Text(_T.download),
            subtitle: const Text(_T.downloadSub),
            onTap: () {
              final json = state.exportData();
              showAppSheet<void>(
                context,
                title: _T.download,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      constraints: const BoxConstraints(maxHeight: 320),
                      padding: const EdgeInsets.all(Sp.s),
                      decoration: BoxDecoration(color: c.fondoSeccion, borderRadius: BorderRadius.circular(Rd.field)),
                      child: SingleChildScrollView(child: SelectableText(json, style: const TextStyle(fontFamily: 'monospace', fontSize: 12))),
                    ),
                    const SizedBox(height: Sp.m),
                    PrimaryButton(
                      label: _T.copy,
                      icon: Icons.copy_rounded,
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: json));
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.copied)));
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_sweep_rounded),
            title: const Text(_T.deleteChat),
            onTap: () {
              state.clearChat();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text(_T.chatDeleted)));
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.person_remove_rounded, color: c.error),
            title: Text(_T.deleteAccount, style: TextStyle(color: c.error)),
            subtitle: const Text(_T.deleteAccountSub),
            onTap: () => showAppSheet<void>(context, title: _T.deleteTitle, child: const _DeleteAccount()),
          ),
        ],
      ),
    );
  }
}

class _DeleteAccount extends StatefulWidget {
  const _DeleteAccount();

  @override
  State<_DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<_DeleteAccount> {
  final _ctrl = TextEditingController();
  bool _keep = true;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ok = _ctrl.text.trim().toUpperCase() == _T.deleteWord;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_T.deleteAccountSub, style: context.tt.bodyMedium),
        const SizedBox(height: Sp.m),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _keep,
          onChanged: (v) => setState(() => _keep = v ?? false),
          title: const Text(_T.keepAnon),
        ),
        TextField(controller: _ctrl, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: _T.deleteInstr)),
        const SizedBox(height: Sp.l),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: context.ct.rojo, foregroundColor: context.ct.sobreRojo, minimumSize: const Size.fromHeight(52)),
          onPressed: !ok
              ? null
              : () async {
                  final router = GoRouter.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  final app = AppScope.read(context);
                  Navigator.of(context).pop();
                  await app.deleteAccount(keepAnonymousContributions: _keep);
                  messenger.showSnackBar(const SnackBar(content: Text(_T.deleted)));
                  router.go('/welcome');
                },
          child: const Text(_T.deleteBtn),
        ),
      ],
    );
  }
}
