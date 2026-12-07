import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_names.dart';
import '../../../core/theme/velo_colors.dart';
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
      title: 'Mulai gerak bareng Velo',
      subtitle:
          'Pantau hidrasi, langkah harian, dan rute olahraga GPS dalam satu aplikasi yang seru.',
    ),
    (
      title: 'Jaga hidrasi & langkahmu',
      subtitle:
          'Catat asupan air minum, kejar target langkah harian, dan klaim hadiah koin setiap hari.',
    ),
    (
      title: 'Tantangan bareng squad',
      subtitle:
          'Kumpulkan poin mingguan bersama tim dan pertahankan nyala api streak tanpa putus.',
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

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: palette.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.heroLavenderCard,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        right: -12,
                        bottom: -12,
                        child: IgnorePointer(
                          child: SizedBox(
                            width: 220,
                            height: 220,
                            child: CustomPaint(
                              painter: _VeloGeometricEmblemPainter(
                                strokeColor: palette.heroInk,
                                centerFillColor: palette.coinGold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(_slides.length, (i) {
                                final active = _pageIndex == i;
                                return GestureDetector(
                                  onTap: () => _pageController.animateToPage(
                                    i,
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOutCubic,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    margin: const EdgeInsets.only(right: 4),
                                    width: active ? 20 : 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? palette.heroInk
                                          : palette.heroSubtext,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 18),
                            Expanded(
                              child: PageView.builder(
                                controller: _pageController,
                                itemCount: _slides.length,
                                onPageChanged: (index) =>
                                    setState(() => _pageIndex = index),
                                itemBuilder: (context, index) {
                                  final slide = _slides[index];
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        slide.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge
                                            ?.copyWith(color: palette.heroInk),
                                      ),
                                      const SizedBox(height: 12),
                                      ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 280),
                                        child: Text(
                                          slide.subtitle,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: palette.heroSubtext,
                                              ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
                child: Column(
                  children: [
                    FilledButton(
                      onPressed: authState.isLoading
                          ? null
                          : () => context.push(RoutePaths.register),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      child: const Text('Daftar Sekarang'),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 14,
                      children: [
                        InkWell(
                          onTap: authState.isLoading
                              ? null
                              : () => context.push(RoutePaths.login),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Text(
                              'Masuk',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: palette.textPrimary),
                            ),
                          ),
                        ),
                        Text(
                          '·',
                          style: TextStyle(
                            color: palette.borderSubtle,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        InkWell(
                          onTap: authState.isLoading
                              ? null
                              : () => ref
                                  .read(authProvider.notifier)
                                  .continueWithGoogle(isNewAccountHint: false),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.account_circle_outlined,
                                  size: 18,
                                  color: palette.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Lanjutkan Google',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(color: palette.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VeloGeometricEmblemPainter extends CustomPainter {
  const _VeloGeometricEmblemPainter({
    required this.strokeColor,
    required this.centerFillColor,
  });

  final Color strokeColor;
  final Color centerFillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.61, size.height * 0.61);
    final radius = size.width * 0.43;

    final ringPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11;

    final spokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, ringPaint);

    // Horizontal & vertical spokes
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      spokePaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      spokePaint,
    );

    // Diagonal spokes
    final diag = radius * math.cos(math.pi / 4);
    canvas.drawLine(
      Offset(center.dx - diag, center.dy - diag),
      Offset(center.dx + diag, center.dy + diag),
      spokePaint,
    );
    canvas.drawLine(
      Offset(center.dx + diag, center.dy - diag),
      Offset(center.dx - diag, center.dy + diag),
      spokePaint,
    );

    final innerRadius = size.width * 0.11;
    final fillPaint = Paint()
      ..color = centerFillColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, innerRadius, fillPaint);
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.5,
    );
  }

  @override
  bool shouldRepaint(covariant _VeloGeometricEmblemPainter oldDelegate) =>
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.centerFillColor != centerFillColor;
}
