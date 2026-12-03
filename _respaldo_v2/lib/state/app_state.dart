import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_data.dart';
import '../models/models.dart';
import '../services/cost_calculator.dart';
import '../services/prudencia_engine.dart';

/// Pestañas principales del shell. Prudencia (botón central) y Mi perfil
/// (avatar arriba a la derecha) se abren como pantallas aparte.
class Tabs {
  static const home = 0;
  static const compare = 1;
  static const news = 2;
  static const community = 3;
}

/// Subpestañas de Comparar.
class CompareTabs {
  static const planner = 0;
  static const calculator = 1;
  static const vehicles = 2;
  static const map = 3;
}

/// Estado global del prototipo. Sencillo a propósito: un ChangeNotifier
/// expuesto con [AppScope]. Solo guarda en el teléfono lo mínimo necesario
/// (preferencias, guardados y publicaciones propias). El chat con Prudencia
/// NO se guarda: privacidad por defecto.
class AppState extends ChangeNotifier {
  AppState({PrudenciaEngine? prudencia}) : prudencia = prudencia ?? const SimulatedPrudencia();

  final PrudenciaEngine prudencia;
  SharedPreferences? _prefs;

  // --- Navegación entre módulos -------------------------------------------
  int tabIndex = Tabs.home;
  int compareSubTab = CompareTabs.planner;
  Place? plannerOrigin;
  Place? plannerDest;
  final Set<InfraType> mapLayers = {...InfraType.values};

  void goToTab(int index) {
    tabIndex = index;
    notifyListeners();
  }

  void openPlanner({Place? origin, Place? dest}) {
    if (origin != null) plannerOrigin = origin;
    if (dest != null) plannerDest = dest;
    tabIndex = Tabs.compare;
    compareSubTab = CompareTabs.planner;
    notifyListeners();
  }

  void setPlannerPlaces(Place? origin, Place? dest) {
    plannerOrigin = origin;
    plannerDest = dest;
    notifyListeners();
  }

  void openCompareSub(int sub) {
    tabIndex = Tabs.compare;
    compareSubTab = sub;
    notifyListeners();
  }

  void openMap({InfraType? only}) {
    if (only != null) {
      mapLayers
        ..clear()
        ..add(only);
    }
    openCompareSub(CompareTabs.map);
  }

  void toggleMapLayer(InfraType type) {
    if (!mapLayers.remove(type)) mapLayers.add(type);
    notifyListeners();
  }

  // --- Perfil y preferencias ------------------------------------------------
  String alias = 'Invitado';
  Weights weights = Weights();
  final Set<TravelMode> preferredModes = {};
  bool lowDataMode = false;
  bool privacyZones = true;
  RouteVisibility defaultVisibility = RouteVisibility.public;
  final Set<String> notificationTopics = {};
  final Set<String> savedArticleIds = {};
  final Set<String> savedRouteIds = {};
  final Set<String> likedRouteIds = {};
  final Set<String> joinedGroupIds = {};
  final List<SavedTrip> savedTrips = [];
  final List<CommunityRoute> myRoutes = [];
  final Map<String, int> pollVotes = {};

  // No se persisten (memoria de la sesión).
  final CostParams costParams = CostParams();
  final List<ChatMessage> chat = [];
  bool prudenciaTyping = false;

  void update(VoidCallback change) {
    change();
    notifyListeners();
    _persist();
  }

  void setAlias(String value) => update(() => alias = value.trim().isEmpty ? 'Invitado' : value.trim());

  void setWeights(Weights w) => update(() => weights = w);

  void togglePreferredMode(TravelMode m) =>
      update(() => preferredModes.contains(m) ? preferredModes.remove(m) : preferredModes.add(m));

  void toggleSavedArticle(String id) =>
      update(() => savedArticleIds.contains(id) ? savedArticleIds.remove(id) : savedArticleIds.add(id));

  void toggleSavedRoute(String id) =>
      update(() => savedRouteIds.contains(id) ? savedRouteIds.remove(id) : savedRouteIds.add(id));

  void toggleLike(String id) =>
      update(() => likedRouteIds.contains(id) ? likedRouteIds.remove(id) : likedRouteIds.add(id));

  void toggleGroup(String id) =>
      update(() => joinedGroupIds.contains(id) ? joinedGroupIds.remove(id) : joinedGroupIds.add(id));

  void toggleTopic(String topic) =>
      update(() => notificationTopics.contains(topic) ? notificationTopics.remove(topic) : notificationTopics.add(topic));

  bool isTripSaved(Place o, Place d) => savedTrips.any((t) => t.originId == o.id && t.destId == d.id);

  void toggleSavedTrip(Place o, Place d) => update(() {
        final i = savedTrips.indexWhere((t) => t.originId == o.id && t.destId == d.id);
        if (i >= 0) {
          savedTrips.removeAt(i);
        } else {
          savedTrips.add(SavedTrip(originId: o.id, destId: d.id));
        }
      });

  void votePoll(String pollId, int option) => update(() => pollVotes[pollId] = option);

  /// Las publicaciones propias quedan "en revisión" (moderación previa).
  void addRoute(CommunityRoute route) => update(() => myRoutes.insert(0, route));

  void deleteRoute(String id) => update(() => myRoutes.removeWhere((r) => r.id == id));

  List<CommunityRoute> get visibleRoutes => [
        ...myRoutes.where((r) => r.status == ModerationStatus.approved),
        ...sampleRoutes,
      ];

  CommunityRoute? routeById(String id) {
    for (final r in [...myRoutes, ...sampleRoutes]) {
      if (r.id == id) return r;
    }
    return null;
  }

  // --- Prudencia ---------------------------------------------------------------
  Future<void> ask(String question) async {
    final text = question.trim();
    if (text.isEmpty || prudenciaTyping) return;
    chat.add(ChatMessage.user(text));
    prudenciaTyping = true;
    notifyListeners();
    try {
      final reply = await prudencia.answer(text, weights: weights, costParams: costParams);
      chat.add(ChatMessage.prudencia(reply));
    } finally {
      prudenciaTyping = false;
      notifyListeners();
    }
  }

  void rateMessage(ChatMessage m, bool helpful) {
    m.helpful = helpful;
    notifyListeners();
  }

  void clearChat() {
    chat.clear();
    notifyListeners();
  }

  // --- Persistencia ----------------------------------------------------------
  static const _key = 'callejero.state.v1';

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString(_key);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      alias = json['alias'] as String? ?? alias;
      weights = Weights.fromJson((json['weights'] as Map?)?.cast<String, dynamic>() ?? const {});
      lowDataMode = json['lowData'] as bool? ?? false;
      privacyZones = json['privacyZones'] as bool? ?? true;
      defaultVisibility = RouteVisibility.values.byName(json['visibility'] as String? ?? 'public');
      preferredModes.addAll([for (final m in (json['modes'] as List? ?? const [])) TravelMode.values.byName(m as String)]);
      notificationTopics.addAll((json['topics'] as List? ?? const []).cast<String>());
      savedArticleIds.addAll((json['articles'] as List? ?? const []).cast<String>());
      savedRouteIds.addAll((json['routes'] as List? ?? const []).cast<String>());
      likedRouteIds.addAll((json['likes'] as List? ?? const []).cast<String>());
      joinedGroupIds.addAll((json['groups'] as List? ?? const []).cast<String>());
      savedTrips.addAll([
        for (final t in (json['trips'] as List? ?? const [])) SavedTrip.fromJson((t as Map).cast<String, dynamic>()),
      ]);
      myRoutes.addAll([
        for (final r in (json['myRoutes'] as List? ?? const [])) CommunityRoute.fromJson((r as Map).cast<String, dynamic>()),
      ]);
      pollVotes.addAll(((json['polls'] as Map?) ?? const {}).cast<String, int>());
    } catch (e) {
      // Datos corruptos o versión anterior: se empieza de cero sin bloquear la app.
      debugPrint('No se pudo cargar el estado: $e');
    }
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final json = {
      'alias': alias,
      'weights': weights.toJson(),
      'lowData': lowDataMode,
      'privacyZones': privacyZones,
      'visibility': defaultVisibility.name,
      'modes': [for (final m in preferredModes) m.name],
      'topics': notificationTopics.toList(),
      'articles': savedArticleIds.toList(),
      'routes': savedRouteIds.toList(),
      'likes': likedRouteIds.toList(),
      'groups': joinedGroupIds.toList(),
      'trips': [for (final t in savedTrips) t.toJson()],
      'myRoutes': [for (final r in myRoutes) r.toJson()],
      'polls': pollVotes,
    };
    await prefs.setString(_key, jsonEncode(json));
  }

  /// Borra todos los datos guardados en el teléfono (derecho de supresión).
  Future<void> clearAll() async {
    alias = 'Invitado';
    weights = Weights();
    lowDataMode = false;
    privacyZones = true;
    defaultVisibility = RouteVisibility.public;
    for (final s in [preferredModes, notificationTopics, savedArticleIds, savedRouteIds, likedRouteIds, joinedGroupIds]) {
      s.clear();
    }
    savedTrips.clear();
    myRoutes.clear();
    pollVotes.clear();
    chat.clear();
    await _prefs?.remove(_key);
    notifyListeners();
  }
}

/// Expone [AppState] al árbol de widgets y reconstruye a quien lo lea con
/// [AppScope.of] cuando cambia.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Lee sin suscribirse (para callbacks).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
