import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: darwin);
    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Safe no-op in widget tests or unsupported desktop hosts.
    }
  }

  Future<void> showHydrationPing({required int minutesActive}) async {
    if (!_initialized) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'velo_hydration_ping',
        'Hydration Ping',
        channelDescription: 'Pengingat minum saat berolahraga',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      id: 3001,
      title: 'Saatnya minum (~150 ml)',
      body: 'Kamu sudah aktif $minutesActive menit. Jaga hidrasi agar performa stabil.',
      notificationDetails: details,
    );
  }
}
