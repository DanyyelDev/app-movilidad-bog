import 'dart:math' as math;

import '../../core/config/app_config.dart';
import '../../core/data/sample_data.dart';
import '../../core/models/models.dart';

/// Racha, niveles y coleccionables (guía 7.6). En el producto final los
/// desbloqueos se evalúan en el servidor al cerrar cada viaje; en la muestra
/// se calculan en el teléfono con las mismas reglas.
class Progress {
  Progress(this.trips, {DateTime? now, AppConfig? config})
      : now = now ?? DateTime.now(),
        cfg = config ?? AppConfig.instance;

  final List<Trip> trips;
  final DateTime now;
  final AppConfig cfg;

  static DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

  /// Lunes de la semana de [t].
  static DateTime weekStart(DateTime t) {
    final d = dayOf(t);
    return d.subtract(Duration(days: d.weekday - 1));
  }

  Iterable<Trip> get sustainable => trips.where((t) => t.countsForStreak);

  /// Días activos (con al menos un viaje sostenible) de la semana de [t].
  Set<DateTime> activeDaysOfWeek(DateTime t) {
    final ws = weekStart(t);
    final we = ws.add(const Duration(days: 7));
    return {
      for (final trip in sustainable)
        if (!trip.startedAt.isBefore(ws) && trip.startedAt.isBefore(we)) dayOf(trip.startedAt),
    };
  }

  /// Matriz semanal: por día (0 = lunes) los modos usados.
  List<Set<TravelMode>> weekMatrix() {
    final ws = weekStart(now);
    final m = List<Set<TravelMode>>.generate(7, (_) => <TravelMode>{});
    for (final t in trips) {
      final diff = dayOf(t.startedAt).difference(ws).inDays;
      if (diff >= 0 && diff < 7) m[diff].add(t.mode);
    }
    return m;
  }

  int get daysTarget => cfg.v('diasRacha').round();

  /// Semanas consecutivas que cumplen la meta. La semana actual cuenta si ya
  /// la cumplió; si no, no rompe la racha todavía.
  int get streakWeeks {
    var count = 0;
    var ws = weekStart(now);
    if (activeDaysOfWeek(ws).length >= daysTarget) count++;
    ws = ws.subtract(const Duration(days: 7));
    while (activeDaysOfWeek(ws).length >= daysTarget) {
      count++;
      ws = ws.subtract(const Duration(days: 7));
    }
    return count;
  }

  /// Días seguidos (hasta hoy o ayer) con viaje sostenible en un modo.
  int consecutiveDays({TravelMode? mode}) {
    final days = {
      for (final t in sustainable)
        if (mode == null || t.mode == mode) dayOf(t.startedAt),
    };
    var d = dayOf(now);
    if (!days.contains(d)) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (days.contains(d)) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// La racha se perdió: la semana pasada no llegó a la meta y había racha antes.
  bool get streakLost {
    final last = weekStart(now).subtract(const Duration(days: 7));
    final before = last.subtract(const Duration(days: 7));
    return activeDaysOfWeek(last).length < daysTarget && activeDaysOfWeek(before).length >= daysTarget;
  }

  Benefits _sum(Iterable<Trip> ts) => Benefits(
        moneySavedCOP: ts.fold(0, (s, t) => s + t.benefits.moneySavedCOP),
        co2AvoidedG: ts.fold(0, (s, t) => s + t.benefits.co2AvoidedG),
        activeMin: ts.fold(0, (s, t) => s + t.benefits.activeMin),
        timeRecoveredMin: ts.fold(0, (s, t) => s + t.benefits.timeRecoveredMin),
      );

  Benefits get week {
    final ws = weekStart(now);
    return _sum(trips.where((t) => !t.startedAt.isBefore(ws)));
  }

  Benefits get month => _sum(trips.where((t) => t.startedAt.year == now.year && t.startedAt.month == now.month));
  Benefits get year => _sum(trips.where((t) => t.startedAt.year == now.year));
  Benefits get total => _sum(trips);

  double get co2Kg => total.co2AvoidedG / 1000;

  int get carsNotTaken => sustainable.length;

  int get levelIndex {
    var i = 0;
    for (var k = 0; k < levels.length; k++) {
      if (co2Kg >= levels[k].$1) i = k;
    }
    return i;
  }

  String get levelName => levels[levelIndex].$2;

  /// Progreso (0–1) hacia el siguiente nivel.
  double get levelProgress {
    final i = levelIndex;
    if (i == levels.length - 1) return 1;
    final a = levels[i].$1;
    final b = levels[i + 1].$1;
    return ((co2Kg - a) / (b - a)).clamp(0.0, 1.0).toDouble();
  }

  Set<String> unlockedBackgrounds() => {
        for (final b in backgroundUnlocks)
          if (co2Kg >= b.$3) b.$1,
      };

  Set<String> unlockedOutfits() {
    // La mejor racha histórica cuenta para las prendas.
    final best = math.max(streakWeeks, _bestStreakWeeks());
    return {
      for (final o in outfitUnlocks)
        if (best >= o.$3) o.$1,
    };
  }

  int _bestStreakWeeks() {
    if (trips.isEmpty) return 0;
    final first = weekStart(trips.map((t) => t.startedAt).reduce((a, b) => a.isBefore(b) ? a : b));
    var ws = first;
    var best = 0, cur = 0;
    final end = weekStart(now);
    while (!ws.isAfter(end)) {
      if (activeDaysOfWeek(ws).length >= daysTarget) {
        cur++;
        best = math.max(best, cur);
      } else {
        cur = 0;
      }
      ws = ws.add(const Duration(days: 7));
    }
    return best;
  }

  Set<String> badges({required int reports, required int published, required bool arrivedNoCar}) => {
        if (sustainable.isNotEmpty) 'primer-viaje',
        if (consecutiveDays(mode: TravelMode.bicycle) >= 4) 'cuatro-bici',
        if (week.activeMin >= cfg.v('metaActividad')) 'meta-oms',
        if (reports > 0) 'primer-reporte',
        if (published > 0) 'primera-ruta',
        if (arrivedNoCar) 'sin-carro',
      };
}
