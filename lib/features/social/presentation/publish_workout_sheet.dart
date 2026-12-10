import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import '../../tracker/presentation/workout_tracker_controller.dart';
import 'social_controller.dart';

class PublishWorkoutSheet extends ConsumerStatefulWidget {
  const PublishWorkoutSheet({super.key, required this.summary});

  final CompletedWorkoutSummary summary;

  @override
  ConsumerState<PublishWorkoutSheet> createState() => _PublishWorkoutSheetState();
}

class _PublishWorkoutSheetState extends ConsumerState<PublishWorkoutSheet> {
  final _caption = TextEditingController();
  String _visibility = 'public';
  File? _photo;
  bool _submitting = false;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (x != null && mounted) {
      setState(() => _photo = File(x.path));
    }
  }

  Future<void> _publish() async {
    if (widget.summary.workoutId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Workout tersimpan offline. Sinkronkan dulu untuk mempublikasikan.'),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(socialControllerProvider).publishWorkout(
            workoutId: widget.summary.workoutId!,
            caption: _caption.text,
            visibility: _visibility,
            photoFile: _photo,
          );
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aktivitas berhasil diposting!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        VeloSpace.l,
        VeloSpace.s,
        VeloSpace.l,
        MediaQuery.of(context).viewInsets.bottom + VeloSpace.l,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const TwoToneHeadline(
              accent: 'Bagikan',
              rest: 'hasil latihanmu',
              accentColor: VeloColors.emberOrange,
              style: VeloText.headingSm,
            ),
            const SizedBox(height: VeloSpace.m),
            VeloCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MetricBlock(value: VeloFormat.km(s.distanceMeters), unit: 'km', label: 'Jarak'),
                  MetricBlock(value: VeloFormat.duration(s.durationSec), label: 'Durasi'),
                  MetricBlock(
                    value: '+${s.sweatLossMl}',
                    unit: 'ml',
                    label: 'Sweat Debt',
                  ),
                ],
              ),
            ),
            const SizedBox(height: VeloSpace.m),
            TextField(
              controller: _caption,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Cerita atau catatan singkat',
                hintText: 'Misal: Lari pagi keliling kota, tetap aman hidrasi!',
              ),
            ),
            const SizedBox(height: VeloSpace.m),
            Wrap(
              spacing: VeloSpace.s,
              children: [
                for (final opt in const [
                  ('public', 'Publik'),
                  ('friends', 'Teman Saja'),
                  ('private', 'Privat'),
                ])
                  ChoiceChip(
                    label: Text(opt.$2),
                    selected: _visibility == opt.$1,
                    onSelected: (_) => setState(() => _visibility = opt.$1),
                  ),
              ],
            ),
            const SizedBox(height: VeloSpace.m),
            OutlinedButton.icon(
              onPressed: _pickPhoto,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(_photo == null ? 'Tambah Foto (Opsional)' : 'Ganti Foto Terpilih'),
            ),
            if (_photo != null) ...[
              const SizedBox(height: VeloSpace.s),
              ClipRRect(
                borderRadius: VeloRadius.all,
                child: Image.file(_photo!, height: 140, fit: BoxFit.cover),
              ),
            ],
            const SizedBox(height: VeloSpace.l),
            FilledButton(
              onPressed: _submitting ? null : _publish,
              child: Text(_submitting ? 'Memposting...' : 'Posting Aktivitas'),
            ),
          ],
        ),
      ),
    );
  }
}
