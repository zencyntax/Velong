# Velo Backend API (Node.js + Express + TypeScript + PostgreSQL)

Backend REST API untuk aplikasi mobile **Velo** menggunakan Express 5, TypeScript, Prisma ORM, dan PostgreSQL.

## Fitur Utama
- **Auth & Session (`/api/auth`, `/api/users`)**: Register, Login (Email/Password), Google OAuth flow, Lupa Kata Sandi, pengaturan target harian, dan deteksi sesi kedaluwarsa (`401 SESSION_EXPIRED`).
- **Habits, Misi & Streak (`/api/habits`)**: Catat hidrasi & langkah harian, klaim koin misi, serta evaluasi harian **Streak & Streak Freeze** (`POST /api/habits/rollover`).
- **Activities & Offline Sync (`/api/activities`)**: Simpan aktivitas GPS, filter kategori (`run`, `bike`, `walk`), detail sesi, dan sinkronisasi batch idempoten (`POST /api/activities/sync`) dari antrean offline SQLite di Flutter.
- **Squad (`/api/squads`)**: Buat squad dengan kode undangan unik, gabung via kode (`VELO-2026`, `PAGI-901`), keluar squad, papan peringkat mingguan, dan linimasa aktivitas tim.

## Setup Lokal

1. Salin environment config:
   ```bash
   cp .env.example .env
   ```
2. Jalankan PostgreSQL (bisa via Docker Compose):
   ```bash
   docker compose up -d
   ```
3. Generate Prisma Client, jalankan migrasi, dan isi seed data:
   ```bash
   npm run prisma:generate
   npm run prisma:migrate
   npm run prisma:seed
   ```
4. Jalankan server development:
   ```bash
   npm run dev
   ```
   > **Catatan tanpa PostgreSQL:** Jika ingin menjalankan server cepat sebelum PostgreSQL siap, set `USE_MEMORY_STORE=true` di `.env`.

## Pengujian & Build
```bash
npm run build
npm test
```
