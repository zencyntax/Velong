import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/velo_colors.dart';
import '../../../core/theme/velo_theme.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/widgets/two_tone_headline.dart';
import '../../../core/widgets/velo_card.dart';
import '../../hydrapet/domain/hydrapet_engine.dart';
import 'auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  final _displayName = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    _displayName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final ctrl = ref.read(authControllerProvider);
      if (_isRegister) {
        await ctrl.signUp(
          email: _email.text,
          password: _password.text,
          username: _username.text,
          displayName: _displayName.text.isEmpty ? _username.text : _displayName.text,
        );
      } else {
        await ctrl.signIn(email: _email.text, password: _password.text);
      }
      ref.invalidate(profileProvider);
    } catch (e) {
      setState(() => _error = describeError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(VeloSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: VeloSpace.l),
              TwoToneHeadline(
                accent: _isRegister ? 'Mulai' : 'Lanjutkan',
                rest: 'perjalanan sehatmu di Velo',
                accentColor: VeloColors.emberOrange,
              ),
              const SizedBox(height: VeloSpace.s),
              Text(
                'Olahraga terukur, hidrasi terjaga, dan HydraPet yang tumbuh bersama konsistensimu.',
                style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
              ),
              const SizedBox(height: VeloSpace.xl),
              if (_error != null) ...[
                VeloCard(
                  color: VeloColors.fog,
                  child: Text(
                    _error!,
                    style: VeloText.bodySm.copyWith(color: VeloColors.signalDeep),
                  ),
                ),
                const SizedBox(height: VeloSpace.m),
              ],
              if (_isRegister) ...[
                TextField(
                  controller: _username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'contoh: pelari_pagi',
                  ),
                ),
                const SizedBox(height: VeloSpace.m),
                TextField(
                  controller: _displayName,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tampilan',
                    hintText: 'Nama kamu',
                  ),
                ),
                const SizedBox(height: VeloSpace.m),
              ],
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'email@example.com',
                ),
              ),
              const SizedBox(height: VeloSpace.m),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Kata Sandi',
                  hintText: 'Minimal 6 karakter',
                ),
              ),
              const SizedBox(height: VeloSpace.l),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: Text(_loading
                    ? 'Memproses...'
                    : (_isRegister ? 'Buat Akun' : 'Masuk')),
              ),
              const SizedBox(height: VeloSpace.m),
              TextButton(
                onPressed: _loading
                    ? null
                    : () => setState(() {
                          _isRegister = !_isRegister;
                          _error = null;
                        }),
                child: Text(_isRegister
                    ? 'Sudah punya akun? Masuk'
                    : 'Belum punya akun? Daftar gratis'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _weight = TextEditingController(text: '65');
  final _waterTarget = TextEditingController(text: '2000');
  final _petName = TextEditingController(text: 'Tirta');
  PetSpecies _species = PetSpecies.tirta;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _weight.dispose();
    _waterTarget.dispose();
    _petName.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final weightKg = double.tryParse(_weight.text) ?? 65.0;
      final baseMl = int.tryParse(_waterTarget.text) ?? 2000;
      await ref.read(authControllerProvider).completeOnboarding(
            weightKg: weightKg.clamp(30, 200),
            dailyWaterBaseMl: baseMl.clamp(1000, 5000),
            petName: _petName.text,
            petSpecies: _species.code,
          );
      ref.invalidate(profileProvider);
    } catch (e) {
      setState(() => _error = describeError(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(VeloSpace.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TwoToneHeadline(
                accent: 'Kenali',
                rest: 'tubuh & HydraPet kamu',
                accentColor: VeloColors.electricBlue,
              ),
              const SizedBox(height: VeloSpace.s),
              Text(
                'Berat badan dipakai untuk menghitung keringat yang hilang setelah olahraga.',
                style: VeloText.bodySm.copyWith(color: VeloColors.graphiteSoft),
              ),
              const SizedBox(height: VeloSpace.l),
              if (_error != null) ...[
                Text(_error!, style: VeloText.bodySm.copyWith(color: VeloColors.signalDeep)),
                const SizedBox(height: VeloSpace.m),
              ],
              TextField(
                controller: _weight,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Berat Badan (kg)'),
              ),
              const SizedBox(height: VeloSpace.m),
              TextField(
                controller: _waterTarget,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Target Minum Dasar (ml / hari)'),
              ),
              const SizedBox(height: VeloSpace.l),
              const SectionTitle('Pilih HydraPet Awal'),
              for (final sp in PetSpecies.values) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: VeloSpace.s),
                  child: VeloCard(
                    color: _species == sp ? VeloColors.graphite : VeloColors.fog,
                    onTap: () => setState(() => _species = sp),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: VeloRadius.all,
                          child: Container(
                            width: 48,
                            height: 48,
                            color: VeloColors.paperWhite,
                            child: Image.asset(
                              petAssetPath(sp, PetStage.baby),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Image.asset(
                                petAssetFallbackPath(sp, PetStage.baby),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  sp == PetSpecies.tirta
                                      ? Icons.water_drop_rounded
                                      : sp == PetSpecies.lumo
                                          ? Icons.eco_rounded
                                          : Icons.directions_bike_rounded,
                                  color: VeloColors.skyBlue,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: VeloSpace.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sp.label,
                                style: VeloText.label.copyWith(
                                  color: _species == sp
                                      ? VeloColors.paperWhite
                                      : VeloColors.graphite,
                                ),
                              ),
                              Text(
                                sp.blurb,
                                style: VeloText.caption.copyWith(
                                  color: _species == sp
                                      ? VeloColors.fog
                                      : VeloColors.graphiteSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: VeloSpace.m),
              TextField(
                controller: _petName,
                decoration: const InputDecoration(labelText: 'Nama HydraPet'),
              ),
              const SizedBox(height: VeloSpace.l),
              FilledButton(
                onPressed: _saving ? null : _finish,
                child: Text(_saving ? 'Menyimpan...' : 'Mulai Pakai Velo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
