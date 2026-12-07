import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/velo_colors.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(authProvider.notifier).initializeSession());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    return Scaffold(
      backgroundColor: palette.bgPrimary,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: palette.brandPrimary,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  Icons.bolt_rounded,
                  size: 48,
                  color: palette.onBrandPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'VELO',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      letterSpacing: 3,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kebiasaan sehat, langkah aktif, bareng squad.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Spacer(),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.8,
                  color: palette.brandPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Memeriksa sesi...',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
