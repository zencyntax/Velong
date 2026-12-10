import 'package:intl/intl.dart';

/// Formatting helpers shared by tracker, feed and story card.
abstract final class VeloFormat {
  static final _thousands = NumberFormat.decimalPattern('id_ID');

  /// 5230 m -> "5,23"; below 1 km keeps two decimals as well.
  static String km(double meters) {
    final value = meters / 1000;
    return value.toStringAsFixed(2).replaceAll('.', ',');
  }

  /// Seconds -> "1:05:09" or "25:09".
  static String duration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$m:$ss';
  }

  /// Pace in seconds per km -> "5:42". Returns "-:--" when not meaningful.
  static String pace(double? secPerKm) {
    if (secPerKm == null || secPerKm.isNaN || secPerKm.isInfinite || secPerKm <= 0) {
      return '-:--';
    }
    if (secPerKm > 3600) return '-:--';
    final total = secPerKm.round();
    return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
  }

  /// Speed in km/h from pace.
  static String speedKmh(double? secPerKm) {
    if (secPerKm == null || secPerKm <= 0 || secPerKm.isInfinite) return '0,0';
    return (3600 / secPerKm).toStringAsFixed(1).replaceAll('.', ',');
  }

  static String ml(int ml) => '${_thousands.format(ml)} ml';

  static String number(num value) => _thousands.format(value);

  static String relativeTime(DateTime time, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final diff = ref.difference(time);
    if (diff.inMinutes < 1) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return DateFormat('d MMM yyyy', 'id_ID').format(time);
  }

  static String dayKey(DateTime local) => DateFormat('yyyy-MM-dd').format(local);
}

/// Local calendar helpers. "Today" always means the phone's local date,
/// which is what the server RPCs receive as p_day.
abstract final class VeloCalendar {
  static DateTime today([DateTime? now]) {
    final n = now ?? DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Monday of the week containing [day].
  static DateTime weekStart(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return d.subtract(Duration(days: d.weekday - DateTime.monday));
  }

  static DateTime monthStart(DateTime day) => DateTime(day.year, day.month, 1);
}
