import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:velo/app.dart';
import 'package:velo/core/network/api_client.dart';
import 'package:velo/core/providers/app_providers.dart';
import 'package:velo/core/storage/local_database.dart';
import 'package:velo/core/storage/local_prefs.dart';
import 'package:velo/data/models/activity_session_model.dart';
import 'package:velo/features/profile/screens/profile_screen.dart';

class _InMemoryTestDatabase implements LocalDatabase {
  final List<ActivitySession> _items = [];

  @override
  String? get customDbPath => null;

  @override
  DatabaseFactory? get factory => null;

  @override
  Future<Database> get database => throw UnimplementedError();

  @override
  Future<void> upsertActivity(ActivitySession session) async {
    _items.removeWhere((e) => e.id == session.id);
    _items.insert(0, session);
  }

  @override
  Future<List<ActivitySession>> getAllActivities() async {
    final copy = [..._items];
    copy.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return copy;
  }

  @override
  Future<ActivitySession?> getActivityById(String id) async {
    return _items.where((e) => e.id == id).firstOrNull;
  }

  @override
  Future<int> markAllPendingSynced() async {
    var count = 0;
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].syncStatus == SyncStatus.pendingSync) {
        _items[i] = _items[i].copyWith(syncStatus: SyncStatus.synced);
        count++;
      }
    }
    return count;
  }

  @override
  Future<void> close() async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<ProviderContainer> pumpVeloApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final localPrefs = LocalPrefs(prefs);
    final db = _InMemoryTestDatabase();

    final container = ProviderContainer(
      overrides: [
        localPrefsProvider.overrideWithValue(localPrefs),
        localDatabaseProvider.overrideWithValue(db),
        apiClientProvider.overrideWithValue(
          ApiClient(prefs: localPrefs, enabled: false),
        ),
      ],
    );
    addTearDown(() async {
      await db.close();
      container.dispose();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const VeloApp(
          showMapTiles: false,
          useGoogleFonts: false,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets(
      'Stitch full flow: Welcome -> Login -> Beranda -> Streak -> Aktivitas -> Squad -> Profil -> Detail -> Session Expiry',
      (WidgetTester tester) async {
    await pumpVeloApp(tester);

    // 1. Stitch Welcome Screen
    expect(find.text('Mulai gerak bareng Velo'), findsOneWidget);
    expect(find.text('Daftar Sekarang'), findsOneWidget);

    // 2. Login + Forgot Password flow
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang kembali'), findsOneWidget);

    await tester.tap(find.text('Lupa kata sandi?'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'raka.pratama@velo.id');
    await tester.tap(find.text('Kirim Tautan Reset'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Tautan terkirim!'), findsOneWidget);

    await tester.tap(find.text('Kembali ke Masuk'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Isi Akun Demo'));
    await tester.pump();
    await tester.tap(find.text('Masuk ke Velo'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // 3. Stitch Beranda Bento + Skor Harian + Streak Evolution Modal
    expect(find.text('Skor Harian'), findsOneWidget);
    expect(find.text('/ 2.000 ml'), findsOneWidget);
    expect(find.text('Misi Harian'), findsOneWidget);

    await tester.tap(find.text('+250'));
    await tester.pumpAndSettle();
    expect(find.text('250'), findsOneWidget);

    // Open Streak Evolution Pop-up
    await tester.tap(find.text('7'));
    await tester.pumpAndSettle();
    expect(find.text('Evolusi Api Streak'), findsOneWidget);
    await tester.tap(find.text('Keren, Lanjutkan'));
    await tester.pumpAndSettle();

    // 4. Aktivitas Prep -> Live Tracking -> Summary -> Save
    await tester.tap(find.text('Aktivitas'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Jenis Olahraga'), findsOneWidget);

    await tester.tap(find.text('Mulai Lari'));
    await tester.pumpAndSettle();
    expect(find.text('Merekam · Lari'), findsOneWidget);
    expect(find.text('DURASI AKTIF'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Jeda'));
    await tester.pumpAndSettle();
    expect(find.text('Dijeda · Lari'), findsOneWidget);

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(find.text('Sesi Selesai!'), findsOneWidget);

    await tester.tap(find.text('Simpan Aktivitas'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Jenis Olahraga'), findsOneWidget);

    // 5. Squad tab (Podium + Feed)
    await tester.tap(find.text('Squad'));
    await tester.pumpAndSettle();
    expect(find.text('Velo Runners JKT'), findsOneWidget);
    expect(find.text('Target Kolektif Tim'), findsOneWidget);

    await tester.tap(find.text('Linimasa'));
    await tester.pumpAndSettle();

    // 6. Profil tab -> Activity Detail -> Back -> Session Expiry
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Kegiatan'), findsOneWidget);

    final profileScrollable = find
        .descendant(
          of: find.byType(ProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Lari Pagi GBK'),
      150,
      scrollable: profileScrollable,
    );
    await tester.ensureVisible(find.text('Lari Pagi GBK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lari Pagi GBK'));
    await tester.pumpAndSettle();
    expect(find.text('Jarak Total'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Catatan Aktivitas'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Catatan Aktivitas'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Simulasikan Sesi Kedaluwarsa'),
      250,
      scrollable: profileScrollable,
    );
    await tester.ensureVisible(find.text('Simulasikan Sesi Kedaluwarsa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulasikan Sesi Kedaluwarsa'));
    await tester.pumpAndSettle();

    expect(find.text('Mulai gerak bareng Velo'), findsOneWidget);
  });

  testWidgets('Stitch Register -> Initial Goals ("Langkah 2 dari 2") -> Beranda',
      (WidgetTester tester) async {
    await pumpVeloApp(tester);

    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun Velo'), findsOneWidget);
    expect(find.text('Langkah 1 dari 2'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sinta Wijaya');
    await tester.enterText(fields.at(1), 'sinta@velo.id');
    await tester.enterText(fields.at(2), 'Password123');

    await tester.ensureVisible(find.text('Daftar & Atur Target'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar & Atur Target'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Langkah 2 dari 2'), findsOneWidget);
    expect(find.text('Atur target harian Anda'), findsOneWidget);

    await tester.tap(find.text('Simpan & Mulai'));
    await tester.pumpAndSettle();
    expect(find.text('Skor Harian'), findsOneWidget);
  });
}
