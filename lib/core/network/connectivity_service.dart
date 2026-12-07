import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks simulated/live online state so users and QA can test Offline Mode & Auto-Sync.
class ConnectivityNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void setOnline(bool online) {
    state = online;
  }

  void toggle() {
    state = !state;
  }
}

final connectivityProvider =
    NotifierProvider<ConnectivityNotifier, bool>(ConnectivityNotifier.new);
