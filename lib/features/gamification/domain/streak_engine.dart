import '../../tracker/domain/sport_type.dart';

/// What happened on one calendar day, as far as the streak cares.
class DayActivity {
  const DayActivity({
    required this.trainingDone,
    required this.hydrationRatio,
    required this.recoveryDone,
  });

  final bool trainingDone;
  final double hydrationRatio;
  final bool recoveryDone;
}

/// Dual-core rule: a day counts if you trained, OR you hit 90% of your
/// hydration goal and did some active recovery. Rest days stay possible
/// without losing the streak, which is the point.
bool dayQualifies(DayActivity d) =>
    d.trainingDone || (d.hydrationRatio >= 0.9 && d.recoveryDone);

/// Run or ride for 10+ minutes, or walk for 30+ minutes.
bool isTrainingWorkout(SportType sport, int durationSec) => switch (sport) {
      SportType.run || SportType.ride => durationSec >= 600,
      SportType.walk => durationSec >= 1800,
    };

/// Any workout of 10+ minutes counts as active recovery.
bool isRecoveryWorkout(int durationSec) => durationSec >= 600;

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

// Rounded so a 23- or 25-hour day around a DST switch still counts as one.
int _daysBetween(DateTime from, DateTime to) =>
    (_day(to).difference(_day(from)).inHours / 24).round();

class StreakState {
  const StreakState({
    required this.current,
    required this.longest,
    required this.shields,
    this.lastQualified,
  });

  final int current;
  final int longest;
  final int shields;
  final DateTime? lastQualified;

  StreakState copyWith({int? current, int? longest, int? shields, DateTime? lastQualified}) =>
      StreakState(
        current: current ?? this.current,
        longest: longest ?? this.longest,
        shields: shields ?? this.shields,
        lastQualified: lastQualified ?? this.lastQualified,
      );
}

class StreakUpdate {
  const StreakUpdate(this.state, {this.shieldsUsed = 0, this.wasReset = false, this.changed = true});

  final StreakState state;
  final int shieldsUsed;
  final bool wasReset;
  final bool changed;
}

/// Applies a newly qualified [day]. Mirrors evaluate_streak() in
/// supabase/migrations/0002_rpc_functions.sql; the server is the source of
/// truth, this copy drives previews and is what the unit tests pin down.
StreakUpdate applyQualifiedDay(StreakState s, DateTime day) {
  final last = s.lastQualified;
  if (last != null && !_day(day).isAfter(_day(last))) {
    return StreakUpdate(s, changed: false);
  }
  if (last == null) {
    final next = s.copyWith(current: 1, longest: s.longest < 1 ? 1 : s.longest, lastQualified: _day(day));
    return StreakUpdate(next);
  }
  final gap = _daysBetween(last, day);
  if (gap == 1) {
    final current = s.current + 1;
    return StreakUpdate(s.copyWith(
      current: current,
      longest: current > s.longest ? current : s.longest,
      lastQualified: _day(day),
    ));
  }
  final missed = gap - 1;
  if (s.shields >= missed) {
    final current = s.current + 1;
    return StreakUpdate(
      s.copyWith(
        current: current,
        longest: current > s.longest ? current : s.longest,
        shields: s.shields - missed,
        lastQualified: _day(day),
      ),
      shieldsUsed: missed,
    );
  }
  return StreakUpdate(
    s.copyWith(current: 1, longest: s.longest < 1 ? 1 : s.longest, lastQualified: _day(day)),
    wasReset: true,
  );
}

enum StreakPhase { none, securedToday, atRisk, shielded, broken }

class StreakView {
  const StreakView(this.displayCount, this.phase, {this.shieldsNeeded = 0});

  final int displayCount;
  final StreakPhase phase;
  final int shieldsNeeded;

  String get message => switch (phase) {
        StreakPhase.none => 'Selesaikan olahraga atau target minum + jalan santai untuk menyalakan api pertama.',
        StreakPhase.securedToday => 'Hari ini sudah aman. Sampai jumpa besok.',
        StreakPhase.atRisk => 'Belum aman hari ini. Olahraga, atau minum 90% target + jalan 10 menit.',
        StreakPhase.shielded =>
          'Kemarin terlewat. $shieldsNeeded Streak Shield akan terpakai otomatis saat hari ini aman.',
        StreakPhase.broken => 'Streak terputus. Mulai lagi hari ini, api baru menyala dari 1.',
      };
}

/// What the streak looks like on [today] before anything else happens.
StreakView viewStreak(StreakState s, DateTime today) {
  final last = s.lastQualified;
  if (last == null || s.current == 0) return const StreakView(0, StreakPhase.none);
  final since = _daysBetween(last, today);
  if (since <= 0) return StreakView(s.current, StreakPhase.securedToday);
  if (since == 1) return StreakView(s.current, StreakPhase.atRisk);
  final missed = since - 1;
  if (s.shields >= missed) {
    return StreakView(s.current, StreakPhase.shielded, shieldsNeeded: missed);
  }
  return const StreakView(0, StreakPhase.broken);
}

/// Shared flame between two friends: it grows only on days both qualify.
class DuoState {
  const DuoState({required this.current, this.lastIncrement, this.lastA, this.lastB});

  final int current;
  final DateTime? lastIncrement;
  final DateTime? lastA;
  final DateTime? lastB;
}

DuoState applyDuoQualified(DuoState d, {required bool isA, required DateTime day}) {
  final today = _day(day);
  final lastA = isA ? today : d.lastA;
  final lastB = isA ? d.lastB : today;
  var current = d.current;
  var lastIncrement = d.lastIncrement;
  final bothToday = lastA != null && lastB != null && _day(lastA) == today && _day(lastB) == today;
  if (bothToday && (lastIncrement == null || _day(lastIncrement) != today)) {
    final continues = lastIncrement != null && _daysBetween(lastIncrement, today) == 1;
    current = continues ? current + 1 : 1;
    lastIncrement = today;
  }
  return DuoState(current: current, lastIncrement: lastIncrement, lastA: lastA, lastB: lastB);
}

/// Duo count to display on [today]; 0 once a full day was missed.
int duoDisplayCount(DuoState d, DateTime today) {
  final last = d.lastIncrement;
  if (last == null) return 0;
  return _daysBetween(last, today) <= 1 ? d.current : 0;
}
