import 'package:flutter/material.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_typography.dart';
import '../../../data/models/user_model.dart';

/// Pop-up overlay matching Stitch AI `code (5).html`: Evolusi Api Streak.
class StreakEvolutionDialog extends StatefulWidget {
  const StreakEvolutionDialog({
    super.key,
    required this.user,
  });

  final UserProfile user;

  @override
  State<StreakEvolutionDialog> createState() => _StreakEvolutionDialogState();
}

class _StreakEvolutionDialogState extends State<StreakEvolutionDialog> {
  static const _milestones = <int, _MilestoneInfo>{
    3: _MilestoneInfo(
      badge: 'MILESTONE HARI KE-3',
      tierTransition: 'Ember → Spark (Level 1)',
      coins: '+50 Koin',
      outer: Color(0xFFF2C14E),
      inner: Color(0xFFFFDF9D),
      desc: 'Awal yang kuat! Api streak Anda menyala untuk pertama kalinya.',
    ),
    10: _MilestoneInfo(
      badge: 'MILESTONE HARI KE-10',
      tierTransition: 'Spark → Blaze (Level 2)',
      coins: '+100 Koin',
      outer: Color(0xFFF59E0B),
      inner: Color(0xFFF2C14E),
      desc:
          'Konsistensi 10 hari beruntun! Warna api streak Anda meningkat lebih terang.',
    ),
    50: _MilestoneInfo(
      badge: 'MILESTONE HARI KE-50',
      tierTransition: 'Blaze → Inferno (Level 3)',
      coins: '+200 Koin',
      outer: Color(0xFFEC4899),
      inner: Color(0xFFF59E0B),
      desc: 'Luar biasa! Api magenta-emas menyala untuk 50 hari tanpa putus.',
    ),
    100: _MilestoneInfo(
      badge: 'MILESTONE HARI KE-100',
      tierTransition: 'Inferno → Nova (Level 4)',
      coins: '+350 Koin',
      outer: Color(0xFFB5A5C6),
      inner: Color(0xFFEC4899),
      desc: '100 hari beruntun! Api ungu kosmik menandai dedikasi level elite.',
    ),
    200: _MilestoneInfo(
      badge: 'MILESTONE HARI KE-200',
      tierTransition: 'Nova → Zenith (Level 5)',
      coins: '+500 Koin',
      outer: Color(0xFF38BDF8),
      inner: Color(0xFFB5A5C6),
      desc: '200 hari! Api biru-ungu berenergi tinggi kini menjadi identitas Anda.',
    ),
    300: _MilestoneInfo(
      badge: 'MILESTONE HARI KE-300',
      tierTransition: 'Zenith → Velo Legend (Max)',
      coins: '+1.000 Koin',
      outer: Color(0xFF34D399),
      inner: Color(0xFFF2C14E),
      desc:
          '300 hari konsisten! Anda resmi mencapai kasta tertinggi Velo Legend.',
    ),
  };

  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final days = widget.user.streakDays;
    if (days >= 300) {
      _selectedDay = 300;
    } else if (days >= 200) {
      _selectedDay = 200;
    } else if (days >= 100) {
      _selectedDay = 100;
    } else if (days >= 50) {
      _selectedDay = 50;
    } else if (days >= 10) {
      _selectedDay = 10;
    } else {
      _selectedDay = 3;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.veloColors;
    final info = _milestones[_selectedDay]!;

    return Dialog(
      backgroundColor: palette.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: palette.borderSubtle),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: palette.brandContainer,
                shape: BoxShape.circle,
                border: Border.all(color: palette.coinGold),
              ),
              alignment: Alignment.center,
              child: CustomPaint(
                size: const Size(56, 56),
                painter: _FlamePainter(
                  outerColor: info.outer,
                  innerColor: info.inner,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: palette.coinGold,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                info.badge,
                style: VeloTypography.tabularMetric(
                  Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: palette.onBrandPrimary),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Evolusi Api Streak',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: palette.dustyPurpleSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                info.tierTransition,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: palette.heroLavenderCard,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              info.desc,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: palette.freezeIce.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.ac_unit_rounded,
                    size: 15,
                    color: palette.freezeIce,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Stok Streak Freeze: ${widget.user.streakFreezeCount}',
                    style: Theme.of(context)
                        .textTheme
                        .labelMedium
                        ?.copyWith(color: palette.freezeIce),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: palette.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Jalur Evolusi Api',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      Text(
                        info.coins,
                        style: VeloTypography.tabularMetric(
                          Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: palette.coinGold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _milestones.keys.map((day) {
                      final active = _selectedDay == day;
                      final reached = widget.user.streakDays >= day;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: day == 300 ? 0 : 4,
                          ),
                          child: InkWell(
                            onTap: () => setState(() => _selectedDay = day),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? palette.coinGold
                                    : (reached
                                        ? palette.brandContainer
                                        : palette.surfaceCard),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '$day',
                                style: VeloTypography.tabularMetric(
                                  Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: active
                                            ? palette.onBrandPrimary
                                            : (reached
                                                ? palette.coinGold
                                                : palette.textSecondary),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Keren, Lanjutkan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MilestoneInfo {
  const _MilestoneInfo({
    required this.badge,
    required this.tierTransition,
    required this.coins,
    required this.outer,
    required this.inner,
    required this.desc,
  });

  final String badge;
  final String tierTransition;
  final String coins;
  final Color outer;
  final Color inner;
  final String desc;
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter({
    required this.outerColor,
    required this.innerColor,
  });

  final Color outerColor;
  final Color innerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    final outerPath = Path()
      ..moveTo(33.5 * s, 6 * s)
      ..cubicTo(35 * s, 15 * s, 26 * s, 20 * s, 26 * s, 29 * s)
      ..cubicTo(26 * s, 34.5 * s, 29.5 * s, 38 * s, 32 * s, 39.5 * s)
      ..cubicTo(30.5 * s, 35.5 * s, 32 * s, 31 * s, 35.5 * s, 27.5 * s)
      ..cubicTo(36.5 * s, 34.5 * s, 42 * s, 38.5 * s, 42 * s, 45 * s)
      ..cubicTo(42 * s, 52.5 * s, 36.5 * s, 58 * s, 29.5 * s, 58 * s)
      ..cubicTo(20.5 * s, 58 * s, 14 * s, 50.5 * s, 14 * s, 41 * s)
      ..cubicTo(14 * s, 27 * s, 25 * s, 18 * s, 33.5 * s, 6 * s)
      ..close();
    canvas.drawPath(outerPath, Paint()..color = outerColor);

    final innerPath = Path()
      ..moveTo(32 * s, 22 * s)
      ..cubicTo(32 * s, 28.5 * s, 26.5 * s, 33 * s, 26.5 * s, 40 * s)
      ..cubicTo(26.5 * s, 46 * s, 30.5 * s, 50.5 * s, 35.5 * s, 50.5 * s)
      ..cubicTo(40.5 * s, 50.5 * s, 44 * s, 46.5 * s, 44 * s, 41.5 * s)
      ..cubicTo(44 * s, 34 * s, 37.5 * s, 29.5 * s, 32 * s, 22 * s)
      ..close();
    canvas.drawPath(innerPath, Paint()..color = innerColor);

    canvas.drawCircle(
      Offset(33 * s, 43 * s),
      5 * s,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _FlamePainter oldDelegate) =>
      oldDelegate.outerColor != outerColor ||
      oldDelegate.innerColor != innerColor;
}
