import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/avatar/avatar_model.dart';
import '../../features/gamification/progress.dart';
import '../../features/prudencia/engine.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import 'sample_data.dart';

// ---------------------------------------------------------------------------
// Ajustes (guía 5.8)
// ---------------------------------------------------------------------------

enum ThemePref { system, light, dark }

enum Appearances { always, important, never }

extension AppearancesX on Appearances {
  String get label => switch (this) {
        Appearances.always => 'Siempre',
        Appearances.important => 'Solo importantes',
        Appearances.never => 'Nunca',
      };
}

class Settings {
  ThemePref theme = ThemePref.system;
  double textScale = 1.0;

  /// null = según el sistema.
  bool? highContrast;
  bool? reduceMotion;
  bool sounds = true;
  bool haptics = true;
  Appearances appearances = Appearances.always;
  bool prudenciaVoice = false;
  Set<String> notifications = {'avisos'};
  bool backgroundLocation = false;
  bool visibleOnLiveMap = false;
  bool acceptContacts = false;

  /// Herramienta de la muestra para probar el estado sin conexión.
  bool simulateOffline = false;

  Map<String, dynamic> toJson() => {
        'theme': theme.name,
        'textScale': textScale,
        'highContrast': highContrast,
        'reduceMotion': reduceMotion,
        'sounds': sounds,
        'haptics': haptics,
        'appearances': appearances.name,
        'voice': prudenciaVoice,
        'notifications': notifications.toList(),
        'bgLocation': backgroundLocation,
        'liveMap': visibleOnLiveMap,
        'contacts': acceptContacts,
        'offline': simulateOffline,
      };

  void load(Map<String, dynamic> j) {
    theme = ThemePref.values.byName(j['theme'] as String? ?? 'system');
    textScale = (j['textScale'] as num?)?.toDouble() ?? 1.0;
    highContrast = j['highContrast'] as bool?;
    reduceMotion = j['reduceMotion'] as bool?;
    sounds = j['sounds'] as bool? ?? true;
    haptics = j['haptics'] as bool? ?? true;
    appearances = Appearances.values.byName(j['appearances'] as String? ?? 'always');
    prudenciaVoice = j['voice'] as bool? ?? false;
    notifications = ((j['notifications'] as List?) ?? const ['avisos']).cast<String>().toSet();
    backgroundLocation = j['bgLocation'] as bool? ?? false;
    visibleOnLiveMap = j['liveMap'] as bool? ?? false;
    acceptContacts = j['contacts'] as bool? ?? false;
    simulateOffline = j['offline'] as bool? ?? false;
  }
}

// ---------------------------------------------------------------------------
// Usuario, consentimiento y registro
// ---------------------------------------------------------------------------

class UserProfile {
  String alias = '';
  String? locality;
  Set<TravelMode> frequentModes = {};
  Set<String> archetype = {};
  String authProvider = 'guest';
  String? email;
  DateTime createdAt = DateTime.now();
  bool isGuest = true;

  Map<String, dynamic> toJson() => {
        'alias': alias,
        'locality': locality,
        'modes': [for (final m in frequentModes) m.name],
        'archetype': archetype.toList(),
        'auth': authProvider,
        'email': email,
        'created': createdAt.toIso8601String(),
        'guest': isGuest,
      };

  void load(Map<String, dynamic> j) {
    alias = j['alias'] as String? ?? '';
    locality = j['locality'] as String?;
    frequentModes = {for (final m in (j['modes'] as List? ?? const [])) TravelMode.values.byName(m as String)};
    archetype = ((j['archetype'] as List?) ?? const []).cast<String>().toSet();
    authProvider = j['auth'] as String? ?? 'guest';
    email = j['email'] as String?;
    createdAt = DateTime.tryParse(j['created'] as String? ?? '') ?? DateTime.now();
    isGuest = j['guest'] as bool? ?? true;
  }
}

class Consent {
  Consent({required this.policyVersion, required this.acceptedAt, required this.textHash});

  final String policyVersion;
  final DateTime acceptedAt;
  final String textHash;

  Map<String, dynamic> toJson() => {'v': policyVersion, 'at': acceptedAt.toIso8601String(), 'hash': textHash};

  factory Consent.fromJson(Map<String, dynamic> j) =>
      Consent(policyVersion: j['v'] as String, acceptedAt: DateTime.parse(j['at'] as String), textHash: j['hash'] as String);
}

// ---------------------------------------------------------------------------
// El Andén
// ---------------------------------------------------------------------------

class Contribution {
  Contribution({required this.kind, required this.text, required this.anonymous, required this.at, this.keepIfDeleted = true});

  final String kind;
  final String text;
  final bool anonymous;
  final DateTime at;
  final bool keepIfDeleted;

  Map<String, dynamic> toJson() => {'k': kind, 't': text, 'a': anonymous, 'at': at.toIso8601String(), 'keep': keepIfDeleted};

  factory Contribution.fromJson(Map<String, dynamic> j) => Contribution(
        kind: j['k'] as String,
        text: j['t'] as String,
        anonymous: j['a'] as bool,
        at: DateTime.parse(j['at'] as String),
        keepIfDeleted: j['keep'] as bool? ?? true,
      );
}

class Commitment {
  Commitment({required this.choice, required this.startDate, this.reminder = false});

  final String choice;
  final DateTime startDate;
  bool reminder;

  Map<String, dynamic> toJson() => {'c': choice, 's': startDate.toIso8601String(), 'r': reminder};

  factory Commitment.fromJson(Map<String, dynamic> j) =>
      Commitment(choice: j['c'] as String, startDate: DateTime.parse(j['s'] as String), reminder: j['r'] as bool? ?? false);

  TravelMode? get mode => switch (choice) {
        'Caminar más' => TravelMode.walk,
        'Probar la bici' => TravelMode.bicycle,
        'Usar TransMilenio' => TravelMode.transit,
        'Compartir el carro' => TravelMode.shared,
        _ => null,
      };
}

/// Elemento de la memoria de movilidad (línea de tiempo).
class MemoryItem {
  const MemoryItem(this.at, this.icon, this.title, this.detail);

  final DateTime at;
  final IconData icon;
  final String title;
  final String detail;
}

/// Mensaje del chat con Prudencia (el historial se guarda en el teléfono).
class ChatMessage {
  ChatMessage.user(this.text)
      : fromUser = true,
        reply = null;

  ChatMessage.prudencia(PrudenciaReply this.reply)
      : fromUser = false,
        text = reply.text;

  ChatMessage.stored(this.text, this.fromUser) : reply = null;

  final bool fromUser;
  final String text;
  final PrudenciaReply? reply;
  bool? helpful;
}

/// Resultado de cerrar un viaje (para la pantalla de celebración).
class TripResult {
  const TripResult({required this.trip, required this.celebrate, required this.newCollectibles, required this.streakWeeks, required this.consecutiveDays, required this.dayAdded});

  final Trip trip;
  final bool celebrate;
  final List<String> newCollectibles;
  final int streakWeeks;
  final int consecutiveDays;
  final bool dayAdded;
}

// ---------------------------------------------------------------------------
// Estado de la app
// ---------------------------------------------------------------------------

/// Estado global de la muestra (ChangeNotifier expuesto con [AppScope]). En
/// el producto final, lo marcado como «servidor» va a las API de la guía 8.2.
class AppState extends ChangeNotifier {
  AppState({PrudenciaEngine? prudencia}) : prudencia = prudencia ?? SimulatedPrudencia();

  final PrudenciaEngine prudencia;
  SharedPreferences? _prefs;
  final AppConfig config = AppConfig.instance;

  // --- Sesión y registro ------------------------------------------------------
  bool onboarded = false;
  final UserProfile user = UserProfile();
  Consent? consent;
  bool locationGranted = false;
  bool notificationsGranted = false;
  AvatarConfig? avatar;

  /// Paso del registro en curso (se conserva si la app se cierra).
  String? signupStep;

  /// A dónde volver después de que un invitado crea su cuenta.
  String? returnTo;

  // --- Ajustes ------------------------------------------------------------------
  final Settings settings = Settings();

  // --- Lugares y comparación ------------------------------------------------------
  final Map<String, String> savedPlaces = {}; // 'Casa' -> localidad
  final List<String> recents = [];
  TripPlan? lastPlan;
  TripFilters filters = const TripFilters();
  TimeMode timeMode = TimeMode.now;
  TimeOfDay? time;
  Place? origin;
  Place? destination;
  final List<Map<String, String>> savedRoutes = []; // {o, d, mode}

  // --- Viajes y progreso ---------------------------------------------------------
  final List<Trip> trips = [];
  Trip? currentTrip;
  TripOption? currentOption;

  Progress get progress => Progress(trips);

  // --- Contenido y comunidad -------------------------------------------------------
  final Set<String> savedArticles = {};
  final List<CommunityRoute> myRoutes = [];
  final Set<String> goodRouteReactions = {};
  final Set<String> thanksReactions = {};
  final Map<String, List<int>> myRatings = {};
  final Set<String> savedCommunityRoutes = {};
  final Set<String> joinedGroups = {};
  final Map<String, String> contacts = {}; // userId -> pending | accepted | blocked
  final List<Report> reports = [];
  final List<List<String>> savedComparisons = []; // ids de vehículos

  // --- El Andén ---------------------------------------------------------------------
  bool andenMode = false;
  final Map<String, DateTime> stamps = {}; // zona o 'sin-carro' -> fecha
  final Set<String> visitedExperiences = {};
  final Map<String, int> andenAnswers = {};
  final List<Contribution> contributions = [];
  Commitment? commitment;
  final Set<String> dialogRegistrations = {};

  // --- Prudencia ----------------------------------------------------------------------
  final List<ChatMessage> chat = [];
  bool prudenciaTyping = false;
  final Map<String, String> dismissed = {}; // pantalla -> fecha (AAAA-MM-DD)

  // --- Sin conexión -------------------------------------------------------------------
  final List<String> outbox = [];

  bool get offline => settings.simulateOffline;

  // ===================================================================================
  // Utilidades
  // ===================================================================================

  void update(VoidCallback fn) {
    fn();
    notifyListeners();
    _persist();
  }

  String get displayName => user.alias.isEmpty ? 'invitado' : user.alias;

  Place get here => currentLocationFor(user.locality);

  static String _day(DateTime d) => '${d.year}-${d.month}-${d.day}';

  bool isDismissedToday(String key) => dismissed[key] == _day(DateTime.now());

  void dismissAppearance(String key) => update(() => dismissed[key] = _day(DateTime.now()));

  /// ¿Mostrar una aparición de Prudencia? Respeta el ajuste del usuario.
  bool showAppearance(String key, {bool important = false}) {
    if (isDismissedToday(key)) return false;
    return switch (settings.appearances) {
      Appearances.always => true,
      Appearances.important => important,
      Appearances.never => false,
    };
  }

  // ===================================================================================
  // Registro
  // ===================================================================================

  void enterAsGuest() => update(() {
        user.isGuest = true;
        user.authProvider = 'guest';
        onboarded = true;
        signupStep = null;
      });

  void startSignup(String provider, {String? email}) => update(() {
        user.authProvider = provider;
        user.email = email;
        signupStep = '/signup/alias';
      });

  void saveSignupStep(String route) => update(() => signupStep = route);

  void acceptConsent(String policyVersion, String text) => update(() {
        consent = Consent(policyVersion: policyVersion, acceptedAt: DateTime.now(), textHash: text.hashCode.toRadixString(16));
      });

  void finishSignup() => update(() {
        user.isGuest = false;
        onboarded = true;
        signupStep = null;
        user.createdAt = DateTime.now();
      });

  /// Ruta a la que se vuelve al terminar el registro (y la borra).
  String takeReturnTo() {
    final r = returnTo ?? '/compare';
    returnTo = null;
    return r;
  }

  /// Simula la verificación de alias en el servidor.
  bool aliasAvailable(String alias) {
    final taken = {for (final r in sampleRoutes) r.author.toLowerCase(), 'prudencia', 'admin', 'sdm'};
    return !taken.contains(alias.trim().toLowerCase());
  }

  // ===================================================================================
  // Comparar
  // ===================================================================================

  void setPlan(TripPlan plan) {
    lastPlan = plan;
    if (!recents.contains(plan.destination.id)) {
      recents.insert(0, plan.destination.id);
      if (recents.length > 5) recents.removeLast();
    }
    notifyListeners();
    _persist();
  }

  bool isRouteSaved(TripPlan p, TripOption o) =>
      savedRoutes.any((r) => r['o'] == p.origin.id && r['d'] == p.destination.id && r['mode'] == o.mode.name);

  void toggleSavedRoute(TripPlan p, TripOption o) => update(() {
        final i = savedRoutes.indexWhere((r) => r['o'] == p.origin.id && r['d'] == p.destination.id && r['mode'] == o.mode.name);
        if (i >= 0) {
          savedRoutes.removeAt(i);
        } else {
          savedRoutes.add({'o': p.origin.id, 'd': p.destination.id, 'mode': o.mode.name, 'on': p.origin.name, 'dn': p.destination.name});
        }
      });

  Trip startTrip(TripPlan plan, TripOption option) {
    final trip = Trip(
      tripId: 'trip-${DateTime.now().millisecondsSinceEpoch}',
      mode: option.mode,
      km: option.km,
      startedAt: DateTime.now(),
      originName: plan.origin.name,
      destName: plan.destination.name,
      destId: plan.destination.id,
      benefits: option.benefits,
      co2g: option.co2g,
      costCOP: option.costCOP,
      durationMin: option.durationMin,
    );
    currentTrip = trip;
    currentOption = option;
    notifyListeners();
    return trip;
  }

  /// Cierra el viaje: suma a la racha si es sostenible y no supera el límite
  /// diario (antifraude básico), y calcula desbloqueos.
  TripResult finishTrip() {
    final trip = currentTrip!;
    final before = _collectibleIds();
    trip.endedAt = DateTime.now();
    final today = Progress.dayOf(DateTime.now());
    final todayCount = trips.where((t) => Progress.dayOf(t.startedAt) == today && t.countsForStreak).length;
    final hadDay = progress.activeDaysOfWeek(DateTime.now()).contains(today);
    trip.countsForStreak = trip.mode.sustainable && todayCount < config.v('maxViajesDia');
    trips.add(trip);
    if (trip.destId == 'anden' && trip.mode.sustainable && !stamps.containsKey('sin-carro')) {
      stamps['sin-carro'] = DateTime.now();
    }
    currentTrip = null;
    currentOption = null;
    final after = _collectibleIds();
    final p = progress;
    final result = TripResult(
      trip: trip,
      celebrate: trip.mode.sustainable,
      newCollectibles: [for (final id in after) if (!before.contains(id)) id],
      streakWeeks: p.streakWeeks,
      consecutiveDays: p.consecutiveDays(mode: trip.mode),
      dayAdded: trip.countsForStreak && !hadDay,
    );
    notifyListeners();
    _persist();
    return result;
  }

  void cancelTrip() {
    currentTrip = null;
    currentOption = null;
    notifyListeners();
  }

  Set<String> _collectibleIds() {
    final p = progress;
    return {
      ...p.unlockedBackgrounds().map((e) => 'bg:$e'),
      ...p.unlockedOutfits().map((e) => 'outfit:$e'),
      ...stamps.keys.map((e) => 'stamp:$e'),
      ...badges.map((e) => 'badge:$e'),
    };
  }

  Set<String> get badges => progress.badges(
        reports: reports.length,
        published: myRoutes.length,
        arrivedNoCar: stamps.containsKey('sin-carro'),
      );

  /// Días del compromiso de 7 días cumplidos con viajes en ese modo.
  int get commitmentDays {
    final c = commitment;
    if (c == null) return 0;
    final mode = c.mode;
    final start = Progress.dayOf(c.startDate);
    final end = start.add(const Duration(days: 7));
    return {
      for (final t in trips)
        if (t.countsForStreak && !t.startedAt.isBefore(start) && t.startedAt.isBefore(end) && (mode == null || t.mode == mode || (mode == TravelMode.bicycle && t.mode == TravelMode.combined)))
          Progress.dayOf(t.startedAt),
    }.length;
  }

  // ===================================================================================
  // Comunidad y reportes (con cola sin conexión)
  // ===================================================================================

  void _write(String description, VoidCallback fn) {
    fn();
    if (offline) outbox.add(description);
    notifyListeners();
    _persist();
  }

  void publishRoute(CommunityRoute r) => _write('Publicar recorrido', () => myRoutes.insert(0, r));

  void deleteRoute(String id) => update(() => myRoutes.removeWhere((r) => r.id == id));

  void addReport(Report r) => _write('Enviar reporte', () {
        r.status = offline ? 'En cola (sin conexión)' : 'Recibido';
        reports.insert(0, r);
      });

  void rateRoute(String id, List<int> rating) => _write('Calificar ruta', () => myRatings[id] = rating);

  void toggleReaction(Set<String> set, String id) => _write('Reacción', () => set.contains(id) ? set.remove(id) : set.add(id));

  void requestContact(String userId) {
    _write('Solicitud de contacto', () => contacts[userId] = 'pending');
    // Simulación: la otra persona acepta tras unos segundos.
    Future<void>.delayed(const Duration(seconds: 4), () {
      if (contacts[userId] == 'pending') update(() => contacts[userId] = 'accepted');
    });
  }

  void blockUser(String userId) => update(() => contacts[userId] = 'blocked');

  void syncOutbox() {
    if (offline) return;
    update(() {
      outbox.clear();
      for (final r in reports) {
        if (r.status.startsWith('En cola')) r.status = 'Recibido';
      }
    });
  }

  void setOffline(bool v) {
    update(() => settings.simulateOffline = v);
    if (!v) syncOutbox();
  }

  // ===================================================================================
  // El Andén
  // ===================================================================================

  void enterAnden() => update(() => andenMode = true);

  void exitAnden() => update(() => andenMode = false);

  void visitExperience(AndenExperience e) => _write('Sello de El Andén', () {
        visitedExperiences.add(e.qrId);
        stamps.putIfAbsent(e.zone.name, () => DateTime.now());
      });

  void answerAnden(String qr, int option) => _write('Respuesta del módulo de participación', () => andenAnswers[qr] = option);

  void addContribution(Contribution c) => _write('Aporte al archivo', () => contributions.insert(0, c));

  void setCommitment(String choice, {bool reminder = false}) =>
      update(() => commitment = Commitment(choice: choice, startDate: DateTime.now(), reminder: reminder));

  // ===================================================================================
  // Prudencia
  // ===================================================================================

  Future<void> ask(String question, {String? contextLabel}) async {
    final text = question.trim();
    if (text.isEmpty || prudenciaTyping) return;
    chat.add(ChatMessage.user(text));
    prudenciaTyping = true;
    notifyListeners();
    try {
      final reply = await prudencia.answer(text, state: this, contextLabel: contextLabel);
      chat.add(ChatMessage.prudencia(reply));
    } finally {
      prudenciaTyping = false;
      notifyListeners();
      _persist();
    }
  }

  void clearChat() => update(chat.clear);

  // ===================================================================================
  // Memoria de movilidad
  // ===================================================================================

  List<MemoryItem> get memory {
    final items = <MemoryItem>[
      for (final t in trips)
        MemoryItem(t.startedAt, t.mode.icon, '${t.mode.label}: ${t.originName} → ${t.destName}',
            t.countsForStreak ? 'Sumó a tu racha' : 'Resumen de costo y emisiones'),
      for (final s in stamps.entries)
        MemoryItem(s.value, Icons.verified_rounded, s.key == 'sin-carro' ? 'Sello «Llegué sin carro»' : 'Sello de la zona ${AndenZone.values.byName(s.key).label}', 'El Andén'),
      if (commitment != null) MemoryItem(commitment!.startDate, Icons.flag_rounded, 'Compromiso: ${commitment!.choice}', 'Reto de 7 días'),
      for (final c in contributions) MemoryItem(c.at, Icons.archive_rounded, 'Aporte al archivo colectivo', c.anonymous ? 'Anónimo' : 'Con tu apodo'),
      for (final r in reports) MemoryItem(r.createdAt, r.type.icon, 'Reporte: ${r.type.label}', r.status),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return items;
  }

  // ===================================================================================
  // Mis datos (Ley 1581 de 2012)
  // ===================================================================================

  String exportData() => const JsonEncoder.withIndent('  ').convert(_toJson());

  /// Elimina la cuenta. Los aportes anónimos al archivo de El Andén se
  /// conservan si la persona así lo eligió.
  Future<void> deleteAccount({required bool keepAnonymousContributions}) async {
    final kept = keepAnonymousContributions ? contributions.where((c) => c.anonymous && c.keepIfDeleted).toList() : <Contribution>[];
    await _prefs?.clear();
    _reset();
    contributions.addAll(kept);
    notifyListeners();
    _persist();
  }

  void _reset() {
    onboarded = false;
    user
      ..alias = ''
      ..locality = null
      ..frequentModes = {}
      ..archetype = {}
      ..authProvider = 'guest'
      ..email = null
      ..isGuest = true;
    consent = null;
    avatar = null;
    signupStep = null;
    locationGranted = false;
    notificationsGranted = false;
    settings.load(const {});
    for (final c in [savedArticles, goodRouteReactions, thanksReactions, savedCommunityRoutes, joinedGroups, visitedExperiences, dialogRegistrations]) {
      c.clear();
    }
    for (final m in [savedPlaces, contacts, dismissed]) {
      m.clear();
    }
    stamps.clear();
    andenAnswers.clear();
    myRatings.clear();
    recents.clear();
    savedRoutes.clear();
    trips.clear();
    myRoutes.clear();
    reports.clear();
    savedComparisons.clear();
    contributions.clear();
    chat.clear();
    outbox.clear();
    commitment = null;
    andenMode = false;
    lastPlan = null;
  }

  // ===================================================================================
  // Persistencia local
  // ===================================================================================

  static const _key = 'callejero.v3';

  Map<String, dynamic> _toJson() => {
        'onboarded': onboarded,
        'user': user.toJson(),
        'consent': consent?.toJson(),
        'location': locationGranted,
        'notifications': notificationsGranted,
        'avatar': avatar?.toJson(),
        'signupStep': signupStep,
        'settings': settings.toJson(),
        'places': savedPlaces,
        'recents': recents,
        'savedRoutes': savedRoutes,
        'trips': [for (final t in trips) t.toJson()],
        'articles': savedArticles.toList(),
        'myRoutes': [for (final r in myRoutes) r.toJson()],
        'good': goodRouteReactions.toList(),
        'thanks': thanksReactions.toList(),
        'ratings': myRatings,
        'savedCommunity': savedCommunityRoutes.toList(),
        'groups': joinedGroups.toList(),
        'contacts': contacts,
        'reports': [for (final r in reports) r.toJson()],
        'comparisons': savedComparisons,
        'stamps': {for (final e in stamps.entries) e.key: e.value.toIso8601String()},
        'visited': visitedExperiences.toList(),
        'answers': andenAnswers,
        'contributions': [for (final c in contributions) c.toJson()],
        'commitment': commitment?.toJson(),
        'dialog': dialogRegistrations.toList(),
        'chat': [
          for (final m in chat) {'u': m.fromUser, 't': m.text}
        ],
        'dismissed': dismissed,
        'outbox': outbox,
      };

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString(_key);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      Map<String, dynamic> m(Object? o) => (o as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{};
      List<dynamic> l(Object? o) => (o as List?) ?? const [];
      onboarded = j['onboarded'] as bool? ?? false;
      user.load(m(j['user']));
      if (j['consent'] != null) consent = Consent.fromJson(m(j['consent']));
      locationGranted = j['location'] as bool? ?? false;
      notificationsGranted = j['notifications'] as bool? ?? false;
      if (j['avatar'] != null) avatar = AvatarConfig.fromJson(m(j['avatar']));
      signupStep = j['signupStep'] as String?;
      settings.load(m(j['settings']));
      savedPlaces.addAll(m(j['places']).cast<String, String>());
      recents.addAll(l(j['recents']).cast<String>());
      savedRoutes.addAll([for (final r in l(j['savedRoutes'])) (r as Map).cast<String, String>()]);
      trips.addAll([for (final t in l(j['trips'])) Trip.fromJson(m(t))]);
      savedArticles.addAll(l(j['articles']).cast<String>());
      myRoutes.addAll([for (final r in l(j['myRoutes'])) CommunityRoute.fromJson(m(r))]);
      goodRouteReactions.addAll(l(j['good']).cast<String>());
      thanksReactions.addAll(l(j['thanks']).cast<String>());
      myRatings.addAll({for (final e in m(j['ratings']).entries) e.key: (e.value as List).cast<int>()});
      savedCommunityRoutes.addAll(l(j['savedCommunity']).cast<String>());
      joinedGroups.addAll(l(j['groups']).cast<String>());
      contacts.addAll(m(j['contacts']).cast<String, String>());
      reports.addAll([for (final r in l(j['reports'])) Report.fromJson(m(r))]);
      savedComparisons.addAll([for (final c in l(j['comparisons'])) (c as List).cast<String>()]);
      stamps.addAll({for (final e in m(j['stamps']).entries) e.key: DateTime.parse(e.value as String)});
      visitedExperiences.addAll(l(j['visited']).cast<String>());
      andenAnswers.addAll(m(j['answers']).cast<String, int>());
      contributions.addAll([for (final c in l(j['contributions'])) Contribution.fromJson(m(c))]);
      if (j['commitment'] != null) commitment = Commitment.fromJson(m(j['commitment']));
      dialogRegistrations.addAll(l(j['dialog']).cast<String>());
      chat.addAll([for (final c in l(j['chat'])) ChatMessage.stored(m(c)['t'] as String, m(c)['u'] as bool)]);
      dismissed.addAll(m(j['dismissed']).cast<String, String>());
      outbox.addAll(l(j['outbox']).cast<String>());
    } catch (e) {
      debugPrint('No se pudo cargar el estado guardado: $e');
    }
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_key, jsonEncode(_toJson()));
  }
}

/// Expone [AppState] al árbol de widgets.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState? maybeOf(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()?.notifier;
}
