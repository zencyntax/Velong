# Velo — Product Requirements Document (PRD) & Implementation Plan

## 1. Goal Description & Product Vision
**Velo** adalah aplikasi mobile kesehatan dan olahraga lintas platform (**Flutter / Dart**) dengan backend **Supabase lokal (Docker)** (Auth, PostgreSQL/PostGIS, Realtime, Storage) serta cache offline **Drift (SQLite)** agar perekaman GPS tetap aman saat tidak ada sinyal.

Berbeda dari tracker aktivitas standar seperti Strava, Velo menggabungkan olahraga, hidrasi, retensi gamifikasi, dan sosial ke dalam satu ekosistem yang saling terhubung:
1. **GPS Workout Tracking (Strava-style)**: lari, bersepeda, dan jalan kaki dengan metrik pace, jarak, elevasi, durasi, serta **In-Workout Hydration Ping** otomatis setiap 30 menit.
2. **Sweat-Loss Hydration Sync & Dehydration Monitor**: setiap workout selesai otomatis menghitung estimasi cairan/keringat yang hilang (`sweat_debt_ml`) dan menambah target minum harian, dilengkapi tombol quick-log 1-tap (+250 ml, +500 ml, +600 ml elektrolit).
3. **Dual-Core Streak, Streak Shield & Duo Streak (Duolingo/TikTok-style)**: streak harian tetap hidup lewat olahraga *atau* memenuhi target hidrasi + active recovery, dilindungi **Streak Shield**, serta **Duo Streak** bareng teman secara real-time.
4. **Smart Recovery & Body Readiness Meter**: menggabungkan beban workout kemarin dan kepatuhan hidrasi hari ini menjadi skor kesiapan (`0–100`) yang otomatis menyesuaikan misi harian ke mode pemulihan saat tubuh lelah atau dehidrasi.
5. **Daily & Weekly Missions, Consistency League & XP Shop**: liga mingguan (Bronze → Diamond) dinilai dari **Consistency Score** (gabungan olahraga, hidrasi, dan misi), bukan jarak terjauh semata, dengan hadiah XP & Coins untuk belanja di XP Shop.
6. **HydraPet (Living Bio-Companion)**: karakter pendamping virtual ala Tamagotchi yang kondisi, mood, dan evolusinya mencerminkan status hidrasi, olahraga, dan streak user secara real-time (termasuk Home Screen Widget).
7. **Fog of War Map Explorer & Mystery Route Roulette ("Spin the Compass")**: rute GPS membuka area peta yang sebelumnya berkabut; Mystery Route Roulette membuat rute acak menuju area belum dijelajahi dengan titik **Mystery Checkpoint** berhadiah XP/Coins.
8. **Public Social Feed, Comments, Kudos & Friends Ranking**: pasca-olahraga user bisa mempublikasikan aktivitas (`Public`, `Friends`, atau `Private`) lengkap dengan caption dan foto opsional, menerima **Kudos** dan **komentar** real-time ala Strava, serta bersaing di **Friends Ranking** (mingguan/bulanan).
9. **Shareable Story Card Generator**: mengekspor kartu ringkasan estetik rasio 9:16 (peta rute, jarak/pace, api streak, status hidrasi, HydraPet) ke PNG untuk Instagram Story / TikTok.

Visual aplikasi mengikuti [DESIGN.md](file:///d:/FileCoding/velo-mobile/DESIGN.md): tema terang bersih (`#ffffff` Paper White, `#f5f5f5` Fog, `#2f2f2f` Graphite), aksen fungsional (`#ff5406` Ember Orange, `#00a9dd` Sky Blue, `#00b33f` Verdant Green, `#bd4be5` Plum, `#5856de` Iris), sudut membulat seragam `26px`, permukaan datar tanpa bayangan (*flat shadowless*), dan headline dua warna (*two-tone headline*).

---

## 2. User Review Required

> [!IMPORTANT]
> **Keputusan Teknis Terkonfirmasi**
> - **Tech Stack Mobile**: **Flutter (Dart)** + Riverpod + GoRouter + Drift (SQLite offline buffer).
> - **Backend**: **Supabase lokal via Docker** (`127.0.0.1:54321` / Android Emulator `10.0.2.2:54321`). *Catatan:* `docker` dan `supabase` CLI belum terdeteksi pada `PATH` shell saat ini, sehingga Docker Desktop perlu terpasang dan berjalan sebelum menyalakan stack lokal di Phase 1.
> - **Map & Routing**: **OpenStreetMap (`flutter_map`) + OpenRouteService** (free tier tanpa kartu kredit, dengan fallback generator waypoint lokal saat API key belum diisi).
> - **Desain & Kualitas UI**: Token [DESIGN.md](file:///d:/FileCoding/velo-mobile/DESIGN.md) + aturan [antislop.md](file:///d:/FileCoding/velo-mobile/antislop.md) diterapkan dalam mode **during** (`session override`).

> [!NOTE]
> **Izin & Konfigurasi Platform**
> Perekaman GPS berkelanjutan memerlukan izin lokasi foreground/background Android (`ACCESS_FINE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`, `FOREGROUND_SERVICE_LOCATION`) serta mode background location iOS (`NSLocationAlwaysAndWhenInUseUsageDescription`, `UIBackgroundModes: location`).

---

## 3. Product Requirements Matrix

### 3.1 Functional Requirements
| ID | Modul | Kebutuhan Utama | Kriteria Penerimaan (Acceptance Criteria) |
|---|---|---|---|
| FR-01 | Auth & Onboarding | Login/Register email & onboarding profil | User dapat registrasi, mengisi berat badan & target minum dasar, serta memilih HydraPet awal. |
| FR-02 | GPS Tracker | Tracking Run, Ride, Walk + Hydration Ping | GPS merekam jarak, pace, durasi, polyline ke SQLite lokal; notifikasi minum muncul tiap 30 menit aktif. |
| FR-03 | Sweat-Loss & Hydration | Hitung kehilangan cairan & log minum 1-tap | Selesai workout menambah `sweat_debt_ml` ke target harian; tombol +250/+500/+600ml elektrolit memperbarui status (`Optimal` / `Mildly Thirsty` / `Dehydrated`). |
| FR-04 | Readiness | Body Readiness Score & adaptive recovery | Skor `0–100` dari beban workout kemarin + hidrasi hari ini; skor `< 45` memicu misi Active Recovery. |
| FR-05 | Streaks | Dual-Core Streak, Streak Shield, Duo Streak | Streak bertahan jika workout selesai ATAU hidrasi >= 90% + active recovery; Shield otomatis terpakai saat bolos; Duo Streak sinkron real-time. |
| FR-06 | Missions & League | Misi harian/mingguan, Liga Konsistensi, XP Shop | Progress misi bertambah otomatis; klaim hadiah divalidasi server (RPC); XP Shop dapat membeli Shield, gear HydraPet, dan tema Story Card. |
| FR-07 | HydraPet | Companion dinamis + evolusi + widget | Mood pet berubah real-time mengikuti hidrasi & readiness; evolusi di Streak hari ke-1, 7, 30, 100; snapshot tampil di Home Widget. |
| FR-08 | Map Explorer | Fog of War & Mystery Route Roulette | Sel grid ~50m terbuka permanen saat dilalui; Spin the Compass membuat rute loop ke sel berkabut + Mystery Checkpoints berhadiah XP. |
| FR-09 | Social & Ranking | Feed Publik/Teman, Kudos, Komentar, Friends Ranking | User dapat publish aktivitas (`Public`/`Friends`/`Private`) + foto; Kudos & komentar sinkron real-time; Friends Ranking mendukung tab Consistency, Distance, Streak (Weekly/Monthly). |
| FR-10 | Story Card | Export kartu ringkasan 9:16 PNG | Kartu berisi polyline, stats, streak, hidrasi, HydraPet dapat diekspor tajam (`pixelRatio: 3.0`) dan dibagikan via system share sheet. |

### 3.2 Non-Functional Requirements
- **Offline-First GPS Resilience**: titik koordinat disimpan ke Drift SQLite tiap 2–3 detik; jika koneksi terputus, workout masuk `PendingSyncQueue` dan otomatis terkirim saat online.
- **Security (RLS & Atomic RPC)**: seluruh tabel Supabase dilindungi Row-Level Security (RLS) sesuai `user_id` dan visibilitas postingan (`public` / `friends` / `private`); mutasi XP, Coins, Kudos, dan Streak diproses lewat PostgreSQL RPC.
- **Visual Consistency**: seluruh card, button, tag, dan input memakai radius `26px`, elevasi `0` (tanpa drop shadow), serta kontras teks sesuai `DESIGN.md`.

---

## 4. Application Workflows & User Journeys

### 4.1 Navigasi Utama & Alur Onboarding

```mermaid
flowchart TD
    A["Buka Aplikasi Velo"] --> B{"Sudah Login?"}
    B -- "Belum" --> C["Login / Register (Supabase Auth)"]
    C --> D["Onboarding Profil (Berat Badan & Target Minum Dasar)"]
    D --> E["Pilih HydraPet Awal (Egg Stage)"]
    E --> H["Home Dashboard"]
    B -- "Sudah" --> H

    H --> T1["Tab 1: Home (HydraPet, Readiness, Quick Hydration, Streak)"]
    H --> T2["Tab 2: Feed (Public & Friends Posts, Kudos, Comments)"]
    H --> T3["Tab 3: Track (Strava GPS + Mystery Route Roulette)"]
    H --> T4["Tab 4: Quests (Daily/Weekly Missions, XP Shop, Duo Streak)"]
    H --> T5["Tab 5: Rank & Map (Friends Ranking, League, Fog of War)"]
```

### 4.2 Alur Olahraga GPS, Mystery Route & Sweat-Loss Sync

```mermaid
flowchart TD
    Start["Buka Tab Track"] --> Mode{"Pilih Mode Tracking"}
    Mode -- "Normal Tracking" --> Sport["Pilih Olahraga (Run / Ride / Walk)"]
    Mode -- "Mystery Route Roulette" --> Spin["Spin the Compass (Pilih 2km / 5km / 10km)"]
    Spin --> Gen["Generate Loop ke Area Fog of War + Taruh Mystery Checkpoints"]
    Gen --> Sport

    Sport --> Go["Mulai Rekaman GPS"]
    Go --> Loop["Simpan Titik GPS ke Drift SQLite Lokal tiap 2-3 detik"]
    Loop --> Check30{"Aktif >= 30 Menit?"}
    Check30 -- "Ya" --> Ping["Notifikasi Hydration Ping (~150ml)"]
    Loop --> CheckCP{"Masuk Radius Mystery Checkpoint?"}
    CheckCP -- "Ya" --> Chest["Klaim Mystery Chest (+XP & Coins)"]
    
    Go --> Stop["Tekan Finish Workout"]
    Stop --> Calc["Hitung Sweat Loss (sweat_loss_ml) & Update Fog of War"]
    Calc --> Sync{"Ada Internet?"}
    Sync -- "Offline" --> Queue["Masuk PendingSyncQueue (Auto Sync saat Online)"]
    Sync -- "Online" --> Server["RPC record_workout_and_sync_state"]
    Queue --> Server

    Server --> PostFlow["Tampilkan Ringkasan + Sweat Debt Bertambah"]
    PostFlow --> Choice1["Publish ke Public / Friends Feed (+Caption & Foto)"]
    PostFlow --> Choice2["Export Shareable Story Card PNG (IG/TikTok)"]
```

### 4.3 Siklus Harian: Hidrasi, Readiness, Streak & HydraPet

```mermaid
flowchart TD
    DayStart["Hari Baru Dimulai"] --> Read["Hitung Body Readiness Score (Beban Kemarin + Hidrasi Hari Ini)"]
    Read --> Low{"Readiness < 45 (Lelah / Dehidrasi)?"}
    Low -- "Ya" --> RecMode["Tawarkan Active Recovery Mission (Minum + Jalan Santai)"]
    Low -- "Tidak" --> NormMode["Tampilkan Misi Harian Standar"]

    Hydrate["User Tap Quick-Log (+250ml / +500ml / +600ml Elektrolit)"] --> Eval["Hitung Status Dehidrasi & Update Sweat Debt"]
    Eval --> Pet["Update Kondisi HydraPet (Thriving / Active / Thirsty / Exhausted)"]

    EndDay["Evaluasi Streak Harian"] --> Qual{"Workout Selesai ATAU (Minum >= 90% + Recovery)?"}
    Qual -- "Ya" --> Keep["Streak +1 & Update Duo Streak Realtime ke Partner"]
    Qual -- "Tidak" --> Shield{"Punya Streak Shield?"}
    Shield -- "Ya" --> UseShield["Pakai 1 Streak Shield Otomatis (Streak Aman)"]
    Shield -- "Tidak" --> Reset["Streak Reset ke 0"]
```

### 4.4 Alur Sosial: Feed Publik, Komentar & Ranking Pertemanan

```mermaid
sequenceDiagram
    actor UserA as User A (Pelari)
    participant App as Velo App
    participant Supa as Supabase (DB & Realtime)
    actor UserB as User B (Teman / Publik)

    UserA->>App: Selesai workout & pilih Publish (Public / Friends)
    App->>Supa: Simpan activity_posts + upload foto opsional
    Supa-->>UserB: Postingan tampil di Feed (tab Public / Friends)
    UserB->>App: Tap Kudos & tulis komentar semangat
    App->>Supa: RPC toggle_post_kudos & insert post_comments
    Supa-->>UserA: Notifikasi & komentar muncul real-time
    UserB->>App: Buka tab Friends Ranking (Weekly / Monthly)
    App->>Supa: RPC get_friends_ranking (Consistency / Distance / Streak)
    Supa-->>UserB: Tampilkan peringkat antar teman & Liga Mingguan
```

### 4.5 Siklus Misi, XP Shop & Evolusi HydraPet

```mermaid
flowchart LR
    Act["Aktivitas (Workout + Minum + Mystery Chest + Post)"] --> Prog["Progress Daily & Weekly Missions Bertambah"]
    Prog --> Claim["Klaim Hadiah Misi (XP + Coins)"]
    Claim --> Shop["Belanja di XP Shop"]
    Shop --> Item1["Streak Shield (Pelindung Api)"]
    Shop --> Item2["Gear HydraPet (Sepatu, Helm, Botol)"]
    Shop --> Item3["Tema Warna Story Card"]
    Claim --> League["Naik Peringkat Weekly Consistency League (Bronze -> Diamond)"]
    Claim --> Evo["HydraPet Level Up & Evolusi (Day 1 -> 7 -> 30 -> 100)"]
```

---

## 5. System Architecture & Proposed Changes

```mermaid
flowchart TB
    subgraph Mobile["Flutter App (iOS & Android)"]
        UI["UI Screens (DESIGN.md 26px Flat System)"]
        State["Riverpod State & Feature Controllers"]
        Engine["Domain Engines: SweatLoss / Streak / Readiness / HydraPet / RouteRoulette"]
        LocalDB["Drift (SQLite) Offline GPS & Sync Queue"]
        GPS["Geolocator + Local Notifications + HomeWidget"]
    end

    subgraph Cloud["Local Supabase via Docker"]
        Auth["Supabase Auth (Email / Google / Apple)"]
        PG["PostgreSQL + PostGIS"]
        RT["Supabase Realtime (Duo Streak, Comments & League Updates)"]
        Edge["PostgreSQL RPCs & Edge Functions"]
        Storage["Supabase Storage (Avatars, Activity Photos & Story Exports)"]
    end

    ExtMap["OpenStreetMap Tiles & OpenRouteService"]

    UI --> State --> Engine
    Engine --> LocalDB
    GPS --> Engine
    LocalDB <--> PG
    State <--> Auth
    State <--> RT
    Engine --> Edge
    UI --> ExtMap
```

---

### 5.1 Project Bootstrap, Docs & Core Theme (`lib/core/`)

#### [NEW] [prd.md](file:///d:/FileCoding/velo-mobile/prd.md)
Simpan dokumen PRD & rencana implementasi ini ke root repository pada awal Phase 1 sebagai referensi permanen tim/pengembangan.

#### [NEW] [pubspec.yaml](file:///d:/FileCoding/velo-mobile/pubspec.yaml)
Dependensi inti:
- State & routing: `flutter_riverpod`, `riverpod_annotation`, `go_router`
- Backend & local persistence: `supabase_flutter`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `flutter_secure_storage`
- Maps & GPS: `geolocator`, `flutter_map`, `latlong2`, `http`
- UI, media & sharing: `google_fonts` (`Nunito Sans` / `DM Sans` fallback untuk Aquawax Pro), `flutter_svg`, `fl_chart`, `image_picker`, `share_plus`, `flutter_local_notifications`, `home_widget`

#### [NEW] [velo_theme.dart](file:///d:/FileCoding/velo-mobile/lib/core/theme/velo_theme.dart)
Mengimplementasikan seluruh token dari [DESIGN.md](file:///d:/FileCoding/velo-mobile/DESIGN.md):
```dart
abstract final class VeloColors {
  static const paperWhite = Color(0xFFFFFFFF);
  static const fog = Color(0xFFF5F5F5);
  static const graphite = Color(0xFF2F2F2F);
  static const charcoal = Color(0xFF000000);

  static const emberOrange = Color(0xFFFF5406);     // Workout, Streak flame, primary brand button
  static const signalRedOrange = Color(0xFFFF3400); // Active states, dehydration warning
  static const verdantGreen = Color(0xFF00B33F);    // Completed missions, optimal readiness
  static const skyBlue = Color(0xFF00A9DD);         // Hydration, water logs, HydraPet water mood
  static const mistBlue = Color(0xFF72A2C5);        // Secondary chart labels
  static const plum = Color(0xFFBD4BE5);            // XP, weekly missions, leagues
  static const iris = Color(0xFF5856DE);            // Mystery Route & special quests
}

abstract final class VeloRadius {
  static const double standard = 26.0; // Uniform radius across cards, buttons, tags, inputs
}
```
- `CardThemeData` dengan `elevation: 0`, `shadowColor: Colors.transparent`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26))`.
- Shared widget `TwoToneHeadline` untuk pola judul dua warna khas `DESIGN.md`.

---

### 5.2 Local Supabase Database Schema & Server Logic (`supabase/`)

#### [NEW] [0001_initial_schema.sql](file:///d:/FileCoding/velo-mobile/supabase/migrations/0001_initial_schema.sql)
Tabel relasional utama (semuanya dilindungi RLS):
- `profiles`: `id (uuid PK)`, `username`, `display_name`, `avatar_url`, `weight_kg`, `daily_water_base_ml`, `xp_total`, `coins`, `current_streak`, `longest_streak`, `streak_shields`, `active_league_tier`.
- `workouts`: `id`, `user_id`, `activity_type ('run'|'ride'|'walk')`, `started_at`, `ended_at`, `duration_sec`, `distance_m`, `avg_pace_sec_km`, `calories`, `sweat_loss_ml`, `route_geojson`, `is_mystery_route`, `checkpoints_claimed`.
- `hydration_logs`: `id`, `user_id`, `logged_at`, `volume_ml`, `drink_type ('water'|'electrolyte'|'tea')`, `source ('manual'|'post_workout_prompt')`.
- `daily_states`: `(user_id, date PK)`, `water_target_ml`, `water_consumed_ml`, `sweat_debt_ml`, `readiness_score (0..100)`, `dehydration_status ('optimal'|'mildly_thirsty'|'dehydrated')`, `streak_qualified (bool)`, `shield_used (bool)`.
- `duo_streaks`: `id`, `user_a`, `user_b`, `current_duo_streak`, `last_a_qualified_date`, `last_b_qualified_date`, `status ('pending'|'active'|'broken')`.
- `missions` & `user_missions`: template misi harian/mingguan + progress (`progress_value`, `target_value`, `reward_xp`, `reward_coins`, `claimed_at`).
- `hydrapet_states`: `user_id PK`, `pet_name`, `species`, `level`, `xp`, `mood ('thriving'|'active'|'thirsty'|'sleepy'|'exhausted')`, `equipped_gear (jsonb)`.
- `explored_cells`: `(user_id, cell_id text PK)`, `lat_center`, `lng_center`, `first_visited_at`, `visit_count` (grid ~50m untuk Fog of War & Mystery Route).
- `leagues` & `league_members`: grup liga mingguan (Bronze → Diamond) berdasarkan `consistency_score`.
- `xp_shop_items` & `user_inventory`: Streak Shield, outfit HydraPet, tema Story Card.
- `friendships`: `(id, requester_id, addressee_id, status ('pending'|'accepted'|'blocked'), created_at)`.
- `activity_posts`: `(id, user_id, workout_id, caption, photo_urls (jsonb), visibility ('public'|'friends'|'private'), kudos_count, comments_count, created_at)` dengan RLS sesuai visibilitas.
- `post_kudos` (`(post_id, user_id PK)`) & `post_comments` (`id, post_id, user_id, body, created_at`) dengan Supabase Realtime aktif pada `post_comments`.

#### [NEW] [0002_rpc_functions.sql](file:///d:/FileCoding/velo-mobile/supabase/migrations/0002_rpc_functions.sql)
PostgreSQL RPC atomik:
- `record_workout_and_sync_state(...)`: simpan workout, tambah `sweat_loss_ml` ke `daily_states.sweat_debt_ml` & `water_target_ml`, upsert `explored_cells`, tambah progress misi, update `hydrapet_states`, dan perbarui `consistency_score`.
- `log_hydration_and_evaluate(...)`: simpan log minum, hitung ulang `dehydration_status` & `readiness_score`, cek kualifikasi streak harian & notifikasi `duo_streaks`, update mood HydraPet.
- `purchase_shop_item(item_id)` & `claim_mission_reward(user_mission_id)`: validasi saldo Coins & XP di sisi server.
- `toggle_post_kudos(post_id)` & `get_friends_ranking(period ('weekly'|'monthly'), metric ('consistency'|'distance'|'streak'))`: toggle kudos atomik serta hitung peringkat antar teman.

---

### 5.3 Local Offline Buffer & Sync Layer (`lib/core/local_db/`)

#### [NEW] [app_database.dart](file:///d:/FileCoding/velo-mobile/lib/core/local_db/app_database.dart)
- Tabel Drift SQLite `LocalTrackPoints` dan `PendingSyncQueue`.
- Menyimpan titik GPS tiap 2–3 detik secara lokal serta menyinkronkan antrean workout & hidrasi otomatis saat internet kembali tersedia.

---

### 5.4 GPS Workout Tracker & Sweat-Loss Engine (`lib/features/tracker/`)

#### [NEW] [sweat_loss_calculator.dart](file:///d:/FileCoding/velo-mobile/lib/features/tracker/domain/sweat_loss_calculator.dart)
```dart
int calculateSweatLossMl({
  required ActivityType type,
  required int durationSec,
  required double distanceMeters,
  required double weightKg,
  double ambientTempC = 28.0,
}) {
  final hours = durationSec / 3600.0;
  final baseRateMlPerKgHr = switch (type) {
    ActivityType.run => 11.5,
    ActivityType.ride => 9.0,
    ActivityType.walk => 5.5,
  };
  final tempFactor = 1.0 + ((ambientTempC - 24.0).clamp(-5.0, 14.0) * 0.035);
  return (baseRateMlPerKgHr * weightKg * hours * tempFactor).round().clamp(50, 3500);
}
```

#### [NEW] [workout_tracker_controller.dart](file:///d:/FileCoding/velo-mobile/lib/features/tracker/presentation/workout_tracker_controller.dart)
- Stream `geolocator` dengan filter akurasi (`<= 25m`), anti-lonjakan kecepatan, kalkulasi pace/jarak/kalori.
- **In-Workout Hydration Ping** tiap 30 menit aktif via `flutter_local_notifications`.
- Deteksi radius **Mystery Checkpoint** (`<= 35m`) saat menjalankan Mystery Route Roulette.

#### [NEW] [tracker_screen.dart](file:///d:/FileCoding/velo-mobile/lib/features/tracker/presentation/tracker_screen.dart)
- Peta live dengan polyline, overlay Fog of War, pin Mystery Checkpoints, metrik telemetri besar Graphite, dan tombol kontrol radius `26px`.

---

### 5.5 Hydration, Dehydration Status & Readiness (`lib/features/hydration/`, `lib/features/readiness/`)

#### [NEW] [hydration_controller.dart](file:///d:/FileCoding/velo-mobile/lib/features/hydration/presentation/hydration_controller.dart)
- Target harian dinamis: `dailyWaterBaseMl + sweatDebtMl`.
- Status dehidrasi: `Optimal` (`#00b33f`), `Mildly Thirsty` (`#ff5406`), `Dehydrated` (`#ff3400`).
- Quick-log: `+250ml Glass`, `+500ml Bottle`, `+600ml Electrolyte` (efektivitas rehidrasi 1.15x pasca keringat berat).

#### [NEW] [readiness_engine.dart](file:///d:/FileCoding/velo-mobile/lib/features/readiness/domain/readiness_engine.dart)
- Menghitung `readinessScore (0..100)` dari beban workout kemarin + rasio hidrasi hari ini; skor `< 45` memicu rekomendasi **Active Recovery Day**.

---

### 5.6 Dual-Core Streak, Duo Streak, Missions & Leagues (`lib/features/gamification/`)

#### [NEW] [streak_engine.dart](file:///d:/FileCoding/velo-mobile/lib/features/gamification/domain/streak_engine.dart)
- Kualifikasi harian fleksibel: `(completedWorkout == true)` **OR** `(hydrationRatio >= 0.90 && activeRecoveryDone == true)`.
- Pemakaian **Streak Shield** otomatis saat absen 1 hari.
- **Duo Streak** tersinkronisasi real-time lewat Supabase Realtime.

#### [NEW] [missions_and_league_screen.dart](file:///d:/FileCoding/velo-mobile/lib/features/gamification/presentation/missions_and_league_screen.dart)
- Kartu Daily & Weekly Missions (`26px` radius pada `Fog #f5f5f5`), **Weekly Consistency League** (`Consistency = 0.4*workout + 0.35*hydration + 0.25*mission`), dan **XP Shop**.

---

### 5.7 HydraPet Living Bio-Companion (`lib/features/hydrapet/`)

#### [NEW] [hydrapet_engine.dart](file:///d:/FileCoding/velo-mobile/lib/features/hydrapet/domain/hydrapet_engine.dart)
- State machine (`Thriving`, `Active`, `Thirsty`, `Sleepy`, `Exhausted`) mengikuti hidrasi, readiness, dan workout.
- Evolusi di Streak hari ke-1, 7, 30, 100 + render gear dari XP Shop + update Home Screen Widget lewat `home_widget`.

---

### 5.8 Fog of War Explorer & Mystery Route Roulette (`lib/features/map_explorer/`)

#### [NEW] [fog_grid_service.dart](file:///d:/FileCoding/velo-mobile/lib/features/map_explorer/domain/fog_grid_service.dart)
- Kuantisasi koordinat ke sel ~50m (`latIdx = (lat * 2000).floor()`, `lngIdx = (lng * 2000).floor()`), custom Canvas fog overlay, dan persentase area terbuka.

#### [NEW] [mystery_route_service.dart](file:///d:/FileCoding/velo-mobile/lib/features/map_explorer/domain/mystery_route_service.dart)
- **"Spin the Compass"**: memilih arah dengan kepadatan sel Fog of War belum terbuka paling tinggi, membuat loop `2km / 5km / 10km` via OpenRouteService (dengan fallback waypoint lokal), serta menempatkan 2–3 **Mystery Checkpoints**.

---

### 5.9 Shareable Story Card Generator (`lib/features/story_card/`)

#### [NEW] [story_card_sheet.dart](file:///d:/FileCoding/velo-mobile/lib/features/story_card/presentation/story_card_sheet.dart)
- Render kartu vertikal 9:16 menggunakan `RepaintBoundary.toImage(pixelRatio: 3.0)` dan bagikan via `share_plus`.

---

### 5.10 Public Social Feed, Comments & Friends Ranking (`lib/features/social/`)

#### [NEW] [publish_workout_sheet.dart](file:///d:/FileCoding/velo-mobile/lib/features/social/presentation/publish_workout_sheet.dart)
- Sheet publikasi pasca-olahraga: caption, upload foto opsional ke Supabase Storage (`activity-photos`), dan kontrol visibilitas (`Public`, `Friends Only`, `Private`).

#### [NEW] [social_feed_screen.dart](file:///d:/FileCoding/velo-mobile/lib/features/social/presentation/social_feed_screen.dart)
- Feed aktivitas ala Strava dengan tab **Public** & **Friends**, kartu metrik + mini rute, tombol **Kudos** 1-tap, dan badge jumlah komentar.

#### [NEW] [post_detail_screen.dart](file:///d:/FileCoding/velo-mobile/lib/features/social/presentation/post_detail_screen.dart)
- Detail aktivitas lengkap dengan peta interaktif, ringkasan keringat/hidrasi, daftar Kudos, dan thread **Komentar** real-time.

#### [NEW] [friends_ranking_screen.dart](file:///d:/FileCoding/velo-mobile/lib/features/social/presentation/friends_ranking_screen.dart)
- Pencarian teman via `@username`, kelola permintaan pertemanan, serta **Friends Ranking** (Weekly / Monthly) untuk metrik **Consistency Score**, **Total Distance**, dan **Active Streak**.

---

### 5.11 Phased Execution Roadmap

| Phase | Scope | Key Deliverables |
|---|---|---|
| **Phase 1: Foundation & Backend** | Flutter init, simpan `prd.md`, `DESIGN.md` theme, Local Supabase Docker migrations + Auth, Drift local DB | Login/signup jalan, token tema siap, SQL schema & RLS terpasang |
| **Phase 2: Core Health & GPS** | GPS Tracker, Sweat-Loss engine, Hydration quick-log, Dehydration & Readiness meter | Rekam run/ride, auto sweat-debt update, log minum & readiness |
| **Phase 3: Retention, Social Feed & Rankings** | Dual-Core Streak, Streak Shield, Duo Streak, Missions, Consistency League, XP Shop, Public/Friends Feed, Comments, Kudos, Friends Ranking | Realtime Duo Streak & komentar, klaim misi, feed publik, leaderboard teman |
| **Phase 4: Signature Features** | HydraPet + evolusi + widget, Fog of War map, Mystery Route Roulette, Story Card export | Aplikasi Velo utuh siap uji perangkat |

---

## 6. Verification Plan

### Automated Tests
Jalankan di `d:\FileCoding\velo-mobile` setelah setiap phase:
```powershell
flutter analyze
flutter test
```
Target pengujian unit & widget:
- `test/domain/sweat_loss_calculator_test.dart`: validasi rumus keringat terhadap jenis olahraga, berat badan, durasi, dan suhu.
- `test/domain/streak_engine_test.dart`: validasi kualifikasi workout vs hidrasi+recovery, pemakaian otomatis Streak Shield, dan logika Duo Streak.
- `test/domain/readiness_engine_test.dart`: validasi pemicu Active Recovery saat kelelahan + dehidrasi.
- `test/domain/fog_grid_service_test.dart`: validasi kuantisasi grid ~50m dan skor area belum dijelajahi untuk Mystery Route Roulette.
- `test/domain/friend_ranking_test.dart`: validasi urutan dan tie-breaking Friends Ranking (Consistency, Distance, Streak).
- `test/widgets/home_dashboard_test.dart`: validasi two-tone headline `DESIGN.md`, quick-log hidrasi, dan transisi state HydraPet.

### Manual Verification
1. **GPS & Offline Resilience**: Jalankan rute GPX simulasi, aktifkan airplane mode di tengah sesi, selesaikan workout, nyalakan jaringan kembali, dan pastikan Drift menyinkronkan `workouts` + `daily_states.sweat_debt_ml` ke Supabase lokal.
2. **In-Workout Hydration Ping**: Uji notifikasi lokal menyala pada ambang 30 menit (dengan interval dipercepat di debug mode).
3. **Duo Streak Realtime**: Login dua akun uji, penuhi syarat harian di Akun A, pastikan kartu Duo Streak Akun B terbarui real-time.
4. **Public Post, Comments & Friends Ranking**: Publish workout sebagai `Public` dari Akun A, cek muncul di Public Feed Akun B, kirim Kudos + komentar (verifikasi real-time), terima permintaan pertemanan A & B, lalu verifikasi peringkat keduanya di **Friends Ranking**.
5. **Mystery Route Roulette & Fog of War**: Spin rute 3 km, simulasikan melewati Mystery Checkpoint, pastikan kabut peta terbuka dan Mystery Chest XP tercatat.
6. **Story Card Export**: Generate kartu ringkasan dan pastikan hasil PNG tajam lewat system share sheet.
