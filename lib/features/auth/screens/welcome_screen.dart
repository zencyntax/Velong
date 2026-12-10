import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/widgets/velo_card.dart';
import '../providers/auth_provider.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _slides = [
    (
      accentWord: 'Bangun kebiasaan',
      restTitle: 'sehat bersama Velo',
      subtitle:
          'Catat asupan air minum, target langkah harian, dan sesi olahraga GPS dalam satu aplikasi.',
      icon: Icons.water_drop_rounded,
      tag: 'Hidrasi & Langkah',
    ),
    (
      accentWord: 'Rekam rute',
      restTitle: 'lari, sepeda, dan jalan',
      subtitle:
          'Pantau jarak, pace, dan kalori secara langsung. Data tetap tersimpan saat koneksi terputus.',
      icon: Icons.route_rounded,
      tag: 'Aktivitas GPS',
    ),
    (
      accentWord: 'Capai target',
      restTitle: 'bareng squad Anda',
      subtitle:
          'Kumpulkan poin mingguan bersama teman satu tim dan jaga streak harian tetap aktif.',
      icon: Icons.groups_rounded,
      tag: 'Komunitas Squad',
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final expired = ref.read(authProvider).sessionExpiredNotice;
      if (expired && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Sesi Anda telah kedaluwarsa. Silakan masuk kembali.',
            ),
          ),
        );
        ref.read(authProvider.notifier).clearExpiredNotice();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToSlide(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: VeloResponsiveContainer(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: palette.brandAccent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.directions_run_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Velo',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius: BorderRadius.circular(VeloTheme.radius),
                      border: Border.all(color: palette.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _slides.length,
                            onPageChanged: (index) =>
                                setState(() => _pageIndex = index),
                            itemBuilder: (context, index) {
                              final slide = _slides[index];
                              return SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.surfaceCard,
                                        borderRadius: BorderRadius.circular(
                                          VeloTheme.radius,
                                        ),
                                        border: Border.all(
                                          color: palette.borderSubtle,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            slide.icon,
                                            size: 18,
                                            color: palette.stepsText,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            slide.tag,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: palette.textPrimary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    Text.rich(
                                      TextSpan(
                                        style: Theme.of(context)
                                            .textTheme
                                            .displaySmall,
                                        children: [
                                          TextSpan(
                                            text: '${slide.accentWord}\n',
                                            style: TextStyle(
                                              color: palette.stepsText,
                                            ),
                                          ),
                                          TextSpan(text: slide.restTitle),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      slide.subtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: palette.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: List.generate(_slides.length, (i) {
                            final active = _pageIndex == i;
                            return Semantics(
                              button: true,
                              selected: active,
                              label: 'Slide ${i + 1} dari ${_slides.length}',
                              child: InkWell(
                                onTap: () => _goToSlide(i),
                                borderRadius:
                                    BorderRadius.circular(VeloTheme.radius),
                                child: SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      width: active ? 24 : 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: active
                                            ? palette.ctaBackground
                                            : palette.borderSubtle,
                                        borderRadius: BorderRadius.circular(
                                          VeloTheme.radius,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: authState.isLoading
                      ? null
                      : () => context.push(RoutePaths.register),
                  child: const Text('Daftar Akun'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: authState.isLoading
                      ? null
                      : () => context.push(RoutePaths.login),
                  child: const Text('Masuk ke Velo'),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: authState.isLoading
                      ? null
                      : () => ref
                          .read(authProvider.notifier)
                          .continueWithGoogle(isNewAccountHint: false),
                  icon: const Icon(Icons.account_circle_outlined, size: 20),
                  label: const Text('Lanjutkan dengan Google'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
