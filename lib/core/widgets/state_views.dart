import 'package:flutter/material.dart';

import '../theme/velo_colors.dart';
import '../theme/velo_theme.dart';

/// Empty state: says why it is empty and offers the one action that fills it.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: VeloSpace.l, vertical: VeloSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 40, color: VeloColors.graphiteSoft),
            const SizedBox(height: VeloSpace.m),
          ],
          Text(title, style: VeloText.subheading, textAlign: TextAlign.center),
          const SizedBox(height: VeloSpace.s),
          Text(
            message,
            style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: VeloSpace.l),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Error state: names what failed and what to try next.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.what,
    required this.error,
    this.onRetry,
  });

  /// What was being loaded, e.g. "feed teman".
  final String what;
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(VeloSpace.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 36, color: VeloColors.signalDeep),
          const SizedBox(height: VeloSpace.m),
          Text('Gagal memuat $what', style: VeloText.subheading, textAlign: TextAlign.center),
          const SizedBox(height: VeloSpace.s),
          Text(
            describeError(error),
            style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: VeloSpace.l),
            OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ],
      ),
    );
  }
}

/// Loading state that says what it is loading.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, required this.what});

  final String what;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(VeloSpace.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: VeloSpace.m),
          Text('Memuat $what...', style: VeloText.caption),
        ],
      ),
    );
  }
}

/// Turns low-level exceptions into a sentence a person can act on.
String describeError(Object error) {
  final text = error.toString();
  if (text.contains('SocketException') ||
      text.contains('Failed host lookup') ||
      text.contains('Connection refused') ||
      text.contains('ClientException')) {
    return 'Server Velo tidak terjangkau. Pastikan Supabase lokal sudah berjalan '
        '(supabase start) dan HP tersambung ke jaringan yang sama.';
  }
  if (text.contains('JWT') || text.contains('401')) {
    return 'Sesi login berakhir. Keluar lalu masuk lagi.';
  }
  if (text.contains('insufficient_coins')) {
    return 'Koin belum cukup. Selesaikan misi untuk menambah koin.';
  }
  return text.length > 160 ? '${text.substring(0, 160)}...' : text;
}
