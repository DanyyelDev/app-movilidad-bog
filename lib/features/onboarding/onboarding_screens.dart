import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/a11y/motion.dart';
import '../../core/data/app_state.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/benefit_icons.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/cards.dart';
import '../../core/widgets/chips.dart';
import '../../core/widgets/sheets.dart';
import '../../core/util/format.dart';
import '../../l10n/strings.dart';
import '../avatar/avatar_model.dart';
import '../avatar/avatar_view.dart';
import '../compare/route_planner.dart';
import '../prudencia/led/prudencia_led.dart';

// ---------------------------------------------------------------------------
// 0. Arranque: los LEDs de Prudencia se encienden uno a uno (máx. 2 s)
// ---------------------------------------------------------------------------

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (reduceMotion(context)) {
        _c.value = 1;
      } else {
        _c.forward();
      }
      _timer = Timer(const Duration(milliseconds: 1900), _next);
    });
  }

  void _next() {
    if (!mounted) return;
    final s = AppScope.read(context);
    if (s.onboarded) {
      context.go('/compare');
    } else if (s.signupStep != null) {
      context.go(s.signupStep!);
    } else {
      context.go('/welcome');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        backgroundColor: const Color(0xFF121A21),
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              AnimatedBuilder(
                animation: _c,
                builder: (_, __) => PrudenciaLed(state: PrudenciaState.saluda, size: 200, reveal: _c.value, semanticLabel: S.splashA11y),
              ),
              const SizedBox(height: 24),
              Text('CALLEJERO', style: context.announce(size: 40, color: const Color(0xFFBED000))),
              const Spacer(),
              const _InstitutionalStrip(onDark: true),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Franja institucional: escudo, Secretaría de Movilidad y marca Bogotá
/// separados por líneas verticales. En la muestra se usan textos; los logos
/// oficiales requieren aprobación de la Consejería Distrital de Comunicaciones.
class _InstitutionalStrip extends StatelessWidget {
  const _InstitutionalStrip({this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? const Color(0xFFF2F5F7) : context.ct.texto;
    final style = context.tt.labelSmall!.copyWith(color: color, fontWeight: FontWeight.w600);
    Widget sep() => Container(width: 1, height: 22, color: color, margin: const EdgeInsets.symmetric(horizontal: 10));
    return Semantics(
      label: S.institutionalA11y,
      excludeSemantics: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_rounded, color: color, size: 22),
          sep(),
          Text(S.sdmShort, style: style, textAlign: TextAlign.center),
          sep(),
          Text(S.bogota, style: style),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1–3. Bienvenida
// ---------------------------------------------------------------------------

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _go(int i) => _page.animateToPage(i, duration: motion(context, 300), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final state = AppScope.of(context);
    return Scaffold(
      backgroundColor: c.fondoNatural,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: _index < 2 ? LinkButton(label: S.skip, onPressed: () => _go(2)) : const SizedBox(height: 48),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                onPageChanged: (i) => setState(() => _index = i),
                children: const [_WelcomeCollage(), _WelcomeOptions(), _WelcomeAvatar()],
              ),
            ),
            Semantics(
              label: S.pageOf(_index + 1, 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    AnimatedContainer(
                      duration: motion(context, 200),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: i == _index ? c.primarioSombra : c.borde, borderRadius: BorderRadius.circular(4)),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.margin, 12, Sp.margin, 8),
              child: _index < 2
                  ? PrimaryButton(label: S.next, onPressed: () => _go(_index + 1))
                  : Column(
                      children: [
                        PrimaryButton(label: S.createAccount, onPressed: () => context.push('/auth/method')),
                        const SizedBox(height: 10),
                        SecondaryButton(
                          label: S.enterAsGuest,
                          onPressed: () {
                            state.enterAsGuest();
                            context.go('/compare');
                          },
                        ),
                        LinkButton(label: S.haveAccount, onPressed: () => context.push('/auth/method?login=1')),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeCollage extends StatelessWidget {
  const _WelcomeCollage();

  @override
  Widget build(BuildContext context) {
    const ids = ['ciclovia', 'corredor', 'cable', 'monserrate', 'metro', 'bolivar'];
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
      children: [
        ExcludeSemantics(
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [for (final id in ids) BackgroundSwatch(id: id, size: 200)],
          ),
        ),
        const SizedBox(height: 24),
        Text(S.welcome1Title, style: context.celebration(size: 36, color: context.ct.titulo)),
        const SizedBox(height: 8),
        Text(S.welcome1Text, style: context.tt.bodyLarge),
      ],
    );
  }
}

class _WelcomeOptions extends StatelessWidget {
  const _WelcomeOptions();

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final plan = RoutePlanner().plan(origin: placeById('unal'), destination: placeById('anden'));
    final top = plan.options.take(3).toList();
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
      children: [
        for (final o in top)
          AppCard(
            margin: const EdgeInsets.only(bottom: 10),
            stripe: o.mode.color(c),
            child: Row(
              children: [
                Icon(o.mode.icon, color: o.mode.color(c), size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(o.mode.label, style: context.tt.titleMedium),
                      Text('${formatMinutes(o.durationMin)} · ${o.costCOP == 0 ? S.free : formatCop(o.costCOP)}', style: context.meta),
                      const SizedBox(height: 4),
                      BenefitIcons(benefits: o.benefits),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Text(S.welcome2Title, style: context.celebration(size: 34, color: c.titulo)),
        const SizedBox(height: 8),
        Text(S.welcome2Text, style: context.tt.bodyLarge),
      ],
    );
  }
}

class _WelcomeAvatar extends StatelessWidget {
  const _WelcomeAvatar();

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    final a = AvatarConfig.presets()[1]..background = 'ciclovia';
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
      children: [
        Center(child: AvatarView(config: a, size: 180)),
        const SizedBox(height: 12),
        Center(child: TagLabel(S.levelUpExample)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: 0.7, minHeight: 10, color: c.primario, backgroundColor: c.fondoSeccion),
        ),
        const SizedBox(height: 24),
        Text(S.welcome3Title, style: context.celebration(size: 34, color: c.titulo)),
        const SizedBox(height: 8),
        Text(S.welcome3Text, style: context.tt.bodyLarge),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4–5. Método, correo y contraseña (inicio de sesión SIMULADO)
// ---------------------------------------------------------------------------

class AuthMethodScreen extends StatelessWidget {
  const AuthMethodScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final login = GoRouterState.of(context).uri.queryParameters['login'] == '1';
    final state = AppScope.read(context);
    void social(String provider) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.simulatedLogin(provider))));
      if (login) {
        state.finishSignup();
        context.go(state.takeReturnTo());
      } else {
        state.startSignup(provider);
        context.go('/signup/alias');
      }
    }

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          Text(login ? S.loginTitle : S.methodTitle, style: context.tt.headlineMedium),
          const SizedBox(height: 8),
          Text(S.methodText, style: context.tt.bodyMedium),
          const SizedBox(height: 24),
          SecondaryButton(label: S.withGoogle, icon: Icons.g_mobiledata_rounded, onPressed: () => social('Google')),
          const SizedBox(height: 10),
          SecondaryButton(label: S.withApple, icon: Icons.apple_rounded, onPressed: () => social('Apple')),
          const SizedBox(height: 10),
          SecondaryButton(label: S.withMicrosoft, icon: Icons.window_rounded, onPressed: () => social('Microsoft')),
          const SizedBox(height: 10),
          PrimaryButton(label: S.withEmail, icon: Icons.mail_rounded, onPressed: () => context.push('/auth/email${login ? '?login=1' : ''}')),
          const SizedBox(height: 16),
          NoticeBox(text: S.authSimulated, kind: NoticeKind.info, margin: EdgeInsets.zero),
        ],
      ),
    );
  }
}

class AuthEmailScreen extends StatefulWidget {
  const AuthEmailScreen({super.key});

  @override
  State<AuthEmailScreen> createState() => _AuthEmailScreenState();
}

class _AuthEmailScreenState extends State<AuthEmailScreen> {
  late final _ctrl = TextEditingController(text: AppScope.read(context).user.email ?? '');

  static final _re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final login = GoRouterState.of(context).uri.queryParameters['login'] == '1';
    final text = _ctrl.text.trim();
    final valid = _re.hasMatch(text);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          Text(S.emailTitle, style: context.tt.headlineMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: S.email, errorText: text.isNotEmpty && !valid ? S.emailInvalid : null),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: S.next,
            onPressed: valid
                ? () {
                    AppScope.read(context).update(() => AppScope.read(context).user.email = text);
                    context.push('/auth/password${login ? '?login=1' : ''}');
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class AuthPasswordScreen extends StatefulWidget {
  const AuthPasswordScreen({super.key});

  @override
  State<AuthPasswordScreen> createState() => _AuthPasswordScreenState();
}

class _AuthPasswordScreenState extends State<AuthPasswordScreen> {
  final _ctrl = TextEditingController();
  bool _show = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final login = GoRouterState.of(context).uri.queryParameters['login'] == '1';
    final p = _ctrl.text;
    final longEnough = p.length >= 8;
    final hasNumber = p.contains(RegExp(r'\d'));
    final valid = longEnough && hasNumber;
    final state = AppScope.read(context);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(Sp.margin),
        children: [
          Text(login ? S.passwordLoginTitle : S.passwordTitle, style: context.tt.headlineMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            autofocus: true,
            obscureText: !_show,
            autofillHints: [login ? AutofillHints.password : AutofillHints.newPassword],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: S.password,
              suffixIcon: IconButton(
                tooltip: _show ? S.hidePassword : S.showPassword,
                icon: Icon(_show ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                onPressed: () => setState(() => _show = !_show),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (!login) ...[
            _Rule(ok: longEnough, text: S.ruleLength),
            _Rule(ok: hasNumber, text: S.ruleNumber),
          ],
          LinkButton(
            label: S.forgotPassword,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.forgotSimulated))),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: login ? S.enter : S.next,
            onPressed: (login ? p.isNotEmpty : valid)
                ? () {
                    if (login) {
                      state.finishSignup();
                      context.go(state.takeReturnTo());
                    } else {
                      state.startSignup('email', email: state.user.email);
                      context.go('/signup/alias');
                    }
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.ok, required this.text});

  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: ok ? c.verdeProfundo : c.textoSuave),
          const SizedBox(width: 6),
          Text(text, style: context.tt.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6–11. Datos mínimos: una pregunta por pantalla, con barra de progreso
// ---------------------------------------------------------------------------

class SignupScaffold extends StatelessWidget {
  const SignupScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.child,
    required this.onNext,
    this.prudencia,
    this.onSkip,
    this.nextLabel,
  });

  final int step;
  final String title;
  final Widget child;
  final VoidCallback? onNext;
  final String? prudencia;
  final VoidCallback? onSkip;
  final String? nextLabel;

  static const total = 7;

  @override
  Widget build(BuildContext context) {
    final c = context.ct;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.canPop() ? context.pop() : context.go('/welcome')),
        actions: [if (onSkip != null) LinkButton(label: S.skipStep, onPressed: onSkip)],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(8),
          child: Semantics(
            label: S.stepOf(step, total),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.margin),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: step / total, minHeight: 6, color: c.primario, backgroundColor: c.fondoSeccion),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Sp.margin),
                children: [
                  Text(title, style: context.tt.headlineMedium),
                  if (prudencia != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const PrudenciaLed(state: PrudenciaState.saluda, size: 48),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: c.limaSuave, borderRadius: BorderRadius.circular(Rd.card)),
                            child: Text(prudencia!, style: context.tt.bodySmall!.copyWith(color: c.texto)),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  child,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Sp.margin),
              child: PrimaryButton(label: nextLabel ?? S.next, onPressed: onNext),
            ),
          ],
        ),
      ),
    );
  }
}

class SignupAliasScreen extends StatefulWidget {
  const SignupAliasScreen({super.key});

  @override
  State<SignupAliasScreen> createState() => _SignupAliasScreenState();
}

class _SignupAliasScreenState extends State<SignupAliasScreen> {
  late final _ctrl = TextEditingController(text: AppScope.read(context).user.alias);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    final alias = _ctrl.text.trim();
    final available = alias.isEmpty || state.aliasAvailable(alias);
    return SignupScaffold(
      step: 1,
      title: S.aliasTitle,
      prudencia: S.aliasPrudencia,
      onNext: alias.length >= 2 && available
          ? () {
              state.update(() => state.user.alias = alias);
              state.saveSignupStep('/signup/locality');
              context.push('/signup/locality');
            }
          : null,
      child: TextField(
        controller: _ctrl,
        autofocus: true,
        maxLength: 30,
        onChanged: (v) {
          state.user.alias = v.trim();
          setState(() {});
        },
        decoration: InputDecoration(labelText: S.alias, errorText: available ? null : S.aliasTaken),
      ),
    );
  }
}

class SignupLocalityScreen extends StatefulWidget {
  const SignupLocalityScreen({super.key});

  @override
  State<SignupLocalityScreen> createState() => _SignupLocalityScreenState();
}

class _SignupLocalityScreenState extends State<SignupLocalityScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final selected = state.user.locality;
    final noSay = state.signupStep == '/signup/modes' && selected == null;
    final list = localidades.where((l) => normalize(l).contains(normalize(_q))).toList();
    return SignupScaffold(
      step: 2,
      title: S.localityTitle,
      prudencia: S.localityPrudencia,
      onNext: () {
        state.saveSignupStep('/signup/modes');
        context.push('/signup/modes');
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            onChanged: (v) => setState(() => _q = v),
            decoration: InputDecoration(labelText: S.searchLocality, prefixIcon: const Icon(Icons.search_rounded)),
          ),
          const SizedBox(height: 8),
          for (final l in list)
            RadioListTile<String?>(
              value: l,
              groupValue: selected,
              title: Text(l),
              onChanged: (v) => state.update(() => state.user.locality = v),
            ),
          RadioListTile<String?>(
            value: null,
            groupValue: selected,
            title: Text(S.preferNotSay),
            selected: noSay,
            onChanged: (_) => state.update(() => state.user.locality = null),
          ),
        ],
      ),
    );
  }
}

class SignupModesScreen extends StatelessWidget {
  const SignupModesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    const modes = [TravelMode.walk, TravelMode.bicycle, TravelMode.transit, TravelMode.shared, TravelMode.moto, TravelMode.car];
    return SignupScaffold(
      step: 3,
      title: S.modesTitle,
      prudencia: S.modesPrudencia,
      onNext: state.user.frequentModes.isEmpty
          ? null
          : () {
              state.saveSignupStep('/signup/archetype');
              context.push('/signup/archetype');
            },
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final m in modes)
            AppChip(
              large: true,
              icon: m.icon,
              label: m.label,
              selected: state.user.frequentModes.contains(m),
              onTap: () => state.update(() => state.user.frequentModes.contains(m) ? state.user.frequentModes.remove(m) : state.user.frequentModes.add(m)),
            ),
        ],
      ),
    );
  }
}

class SignupArchetypeScreen extends StatelessWidget {
  const SignupArchetypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    void next() {
      state.saveSignupStep('/signup/consent');
      context.push('/signup/consent');
    }

    return SignupScaffold(
      step: 4,
      title: S.archetypeTitle,
      prudencia: S.archetypePrudencia,
      onSkip: () {
        state.update(() => state.user.archetype.clear());
        next();
      },
      onNext: next,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final a in S.archetypes)
            AppChip(
              large: true,
              label: a,
              selected: state.user.archetype.contains(a),
              onTap: () => state.update(() => state.user.archetype.contains(a) ? state.user.archetype.remove(a) : state.user.archetype.add(a)),
            ),
        ],
      ),
    );
  }
}

class SignupConsentScreen extends StatefulWidget {
  const SignupConsentScreen({super.key});

  @override
  State<SignupConsentScreen> createState() => _SignupConsentScreenState();
}

class _SignupConsentScreenState extends State<SignupConsentScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.read(context);
    return SignupScaffold(
      step: 5,
      title: S.consentTitle,
      prudencia: S.consentPrudencia,
      nextLabel: S.acceptAndContinue,
      onNext: _accepted
          ? () {
              state.acceptConsent(S.policyVersion, S.consentSummary.join('\n'));
              state.saveSignupStep('/signup/permissions');
              context.push('/signup/permissions');
            }
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final l in S.consentSummary)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded, size: 20, color: context.ct.verdeProfundo),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l, style: context.tt.bodyMedium)),
                ],
              ),
            ),
          LinkButton(label: S.readPolicy, onPressed: () => showPolicy(context)),
          CheckboxListTile(
            value: _accepted,
            onChanged: (v) => setState(() => _accepted = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: Text(S.consentCheck, style: context.tt.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Política de tratamiento de datos (borrador hasta que la redacte la
/// oficina jurídica de la SDM).
Future<void> showPolicy(BuildContext context) => showAppSheet<void>(
      context,
      title: S.policyTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NoticeBox(text: S.policyDraft, kind: NoticeKind.info, margin: EdgeInsets.zero),
          const SizedBox(height: 12),
          for (final p in S.policyBody)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(p, style: context.tt.bodyMedium)),
        ],
      ),
    );

class SignupPermissionsScreen extends StatelessWidget {
  const SignupPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    Widget perm(IconData icon, String title, String why, bool granted, VoidCallback onAllow) => AppCard(
          margin: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [Icon(icon, size: 28, color: context.ct.texto), const SizedBox(width: 10), Expanded(child: Text(title, style: context.tt.titleMedium))]),
              const SizedBox(height: 6),
              Text(why, style: context.tt.bodyMedium),
              const SizedBox(height: 10),
              granted
                  ? TagLabel(S.permissionGranted)
                  : Row(
                      children: [
                        Expanded(child: SecondaryButton(label: S.notNow, onPressed: () {})),
                        const SizedBox(width: 8),
                        Expanded(child: PrimaryButton(label: S.allow, onPressed: onAllow)),
                      ],
                    ),
            ],
          ),
        );
    return SignupScaffold(
      step: 6,
      title: S.permissionsTitle,
      prudencia: S.permissionsPrudencia,
      onNext: () {
        state.saveSignupStep('/avatar/create?signup=1');
        context.push('/avatar/create?signup=1');
      },
      child: Column(
        children: [
          perm(Icons.my_location_rounded, S.permLocation, S.permLocationWhy, state.locationGranted, () => state.update(() => state.locationGranted = true)),
          perm(Icons.notifications_rounded, S.permNotifications, S.permNotificationsWhy, state.notificationsGranted, () => state.update(() => state.notificationsGranted = true)),
          Text(S.permissionsLater, style: context.meta),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 13. Listo
// ---------------------------------------------------------------------------

class SignupDoneScreen extends StatelessWidget {
  const SignupDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final c = context.ct;
    return Scaffold(
      backgroundColor: c.fondoNatural,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Sp.margin),
          child: Column(
            children: [
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (state.avatar != null) AvatarView(config: state.avatar!, size: 150),
                  const SizedBox(width: 12),
                  PrudenciaLed(state: PrudenciaState.celebra, size: 140, semanticLabel: S.doneA11y),
                ],
              ),
              const SizedBox(height: 24),
              Text(S.doneTitle(state.displayName), textAlign: TextAlign.center, style: context.celebration(size: 36, color: c.titulo)),
              const SizedBox(height: 8),
              Text(S.doneText, textAlign: TextAlign.center, style: context.tt.bodyLarge),
              const Spacer(),
              PrimaryButton(
                label: S.letsGo,
                onPressed: () {
                  state.finishSignup();
                  context.go(state.takeReturnTo());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
