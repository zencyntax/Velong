-- Seed default missions and XP Shop items

insert into public.missions (id, cadence, metric, title, description, target_value, reward_xp, reward_coins) values
  ('daily_hydrate_2000', 'daily', 'hydration_ml', 'Target Minum Harian', 'Catat minimal 2.000 ml cairan hari ini.', 2000, 30, 15),
  ('daily_move_3km', 'daily', 'distance_m', 'Bergerak 3 km', 'Selesaikan lari, sepeda, atau jalan sejauh 3 km.', 3000, 50, 25),
  ('daily_workout_1', 'daily', 'workouts', '1 Sesi Aktivitas', 'Rekam 1 sesi olahraga hari ini.', 1, 40, 20),
  ('recovery_hydrate_2500', 'recovery', 'hydration_ml', 'Pemulihan Cairan', 'Readiness rendah: penuhi 2.500 ml cairan hari ini.', 2500, 45, 25),
  ('weekly_distance_15k', 'weekly', 'distance_m', 'Jelajah 15 km', 'Kumpulkan total 15 km dalam minggu ini.', 15000, 150, 75),
  ('weekly_mystery_3', 'weekly', 'mystery_checkpoints', 'Pemburu Checkpoint', 'Klaim 3 Mystery Checkpoint dari Mystery Route.', 3, 120, 60)
on conflict (id) do nothing;

insert into public.xp_shop_items (id, category, name, description, price_coins, metadata) values
  ('streak_shield_1', 'shield', 'Streak Shield', 'Melindungi streak otomatis saat kamu absen 1 hari.', 60, '{"shields":1}'::jsonb),
  ('gear_shoes_ember', 'pet_gear', 'Sepatu Ember', 'Sepatu lari oranye untuk HydraPet kamu.', 80, '{"slot":"feet","color":"#ff5406"}'::jsonb),
  ('gear_helmet_sky', 'pet_gear', 'Helm Aero Sky', 'Helm sepeda biru untuk menemani gowes.', 90, '{"slot":"head","color":"#00a9dd"}'::jsonb),
  ('gear_flask_green', 'pet_gear', 'Botol Hydro Verdant', 'Botol minum spesial untuk HydraPet.', 70, '{"slot":"hand","color":"#00b33f"}'::jsonb),
  ('theme_ember_card', 'story_theme', 'Tema Story Ember', 'Palet oranye hangat untuk Story Card 9:16.', 50, '{"accent":"#ff5406"}'::jsonb),
  ('theme_iris_card', 'story_theme', 'Tema Story Iris', 'Palet ungu explorer untuk Story Card 9:16.', 50, '{"accent":"#5856de"}'::jsonb)
on conflict (id) do nothing;
