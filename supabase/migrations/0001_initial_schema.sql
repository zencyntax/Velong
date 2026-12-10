-- Velo initial schema: profiles, workouts, hydration, readiness, streaks,
-- missions, HydraPet, Fog of War cells, leagues, XP shop, friendships,
-- and Strava-style public/friends activity posts + kudos + comments.

create extension if not exists "pgcrypto";

-- 1. Profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  display_name text not null,
  avatar_url text,
  weight_kg numeric(5,2) not null default 65.0,
  daily_water_base_ml int not null default 2000,
  xp_total int not null default 0,
  coins int not null default 100,
  current_streak int not null default 0,
  longest_streak int not null default 0,
  last_qualified_date date,
  streak_shields int not null default 1,
  active_league_tier text not null default 'bronze'
    check (active_league_tier in ('bronze','silver','gold','platinum','diamond')),
  onboarding_done boolean not null default false,
  created_at timestamptz not null default now()
);

-- 2. Workouts
create table if not exists public.workouts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  activity_type text not null check (activity_type in ('run','ride','walk')),
  started_at timestamptz not null,
  ended_at timestamptz not null,
  duration_sec int not null check (duration_sec >= 0),
  distance_m numeric(10,2) not null default 0,
  avg_pace_sec_km numeric(8,2),
  elevation_gain_m numeric(8,2) not null default 0,
  calories int not null default 0,
  sweat_loss_ml int not null default 0,
  route_geojson jsonb not null default '[]'::jsonb,
  is_mystery_route boolean not null default false,
  checkpoints_claimed int not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists idx_workouts_user_started on public.workouts(user_id, started_at desc);

-- 3. Hydration Logs
create table if not exists public.hydration_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  logged_at timestamptz not null default now(),
  day date not null default current_date,
  volume_ml int not null check (volume_ml > 0 and volume_ml <= 3000),
  effective_ml int not null check (effective_ml > 0),
  drink_type text not null check (drink_type in ('water','electrolyte','tea')),
  source text not null default 'manual' check (source in ('manual','post_workout_prompt'))
);

create index if not exists idx_hydration_user_day on public.hydration_logs(user_id, day desc);

-- 4. Daily States (sweat debt, readiness, streak qualification)
create table if not exists public.daily_states (
  user_id uuid not null references public.profiles(id) on delete cascade,
  day date not null,
  water_target_ml int not null default 2000,
  water_consumed_ml int not null default 0,
  sweat_debt_ml int not null default 0,
  workout_load numeric(8,2) not null default 0,
  training_done boolean not null default false,
  recovery_done boolean not null default false,
  readiness_score int not null default 100 check (readiness_score between 0 and 100),
  dehydration_status text not null default 'optimal'
    check (dehydration_status in ('optimal','mildly_thirsty','dehydrated')),
  streak_qualified boolean not null default false,
  shield_used boolean not null default false,
  consistency_points int not null default 0,
  primary key (user_id, day)
);

-- 5. Duo Streaks
create table if not exists public.duo_streaks (
  id uuid primary key default gen_random_uuid(),
  user_a uuid not null references public.profiles(id) on delete cascade,
  user_b uuid not null references public.profiles(id) on delete cascade,
  current_duo_streak int not null default 0,
  last_increment_date date,
  last_a_qualified_date date,
  last_b_qualified_date date,
  status text not null default 'pending' check (status in ('pending','active','broken')),
  created_at timestamptz not null default now(),
  constraint duo_distinct_users check (user_a <> user_b)
);

-- 6. Missions & User Missions
create table if not exists public.missions (
  id text primary key,
  cadence text not null check (cadence in ('daily','weekly','recovery')),
  metric text not null check (metric in ('distance_m','workouts','hydration_ml','mystery_checkpoints','posts')),
  title text not null,
  description text not null,
  target_value int not null,
  reward_xp int not null,
  reward_coins int not null
);

create table if not exists public.user_missions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  mission_id text not null references public.missions(id) on delete cascade,
  period_start date not null,
  progress_value int not null default 0,
  target_value int not null,
  completed_at timestamptz,
  claimed_at timestamptz,
  unique (user_id, mission_id, period_start)
);

-- 7. HydraPet States
create table if not exists public.hydrapet_states (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  pet_name text not null default 'Tirta',
  species text not null default 'tirta' check (species in ('tirta','lumo','koral')),
  level int not null default 1,
  xp int not null default 0,
  mood text not null default 'active'
    check (mood in ('thriving','active','thirsty','sleepy','exhausted')),
  equipped_gear jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- 8. Explored Cells (Fog of War)
create table if not exists public.explored_cells (
  user_id uuid not null references public.profiles(id) on delete cascade,
  cell_id text not null,
  lat_center numeric(9,6) not null,
  lng_center numeric(9,6) not null,
  first_visited_at timestamptz not null default now(),
  visit_count int not null default 1,
  primary key (user_id, cell_id)
);

-- 9. Weekly Consistency Leagues
create table if not exists public.leagues (
  id uuid primary key default gen_random_uuid(),
  week_start date not null,
  tier text not null check (tier in ('bronze','silver','gold','platinum','diamond')),
  unique (week_start, tier)
);

create table if not exists public.league_members (
  league_id uuid not null references public.leagues(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  consistency_score int not null default 0,
  primary key (league_id, user_id)
);

-- 10. XP Shop & Inventory
create table if not exists public.xp_shop_items (
  id text primary key,
  category text not null check (category in ('shield','pet_gear','story_theme')),
  name text not null,
  description text not null,
  price_coins int not null check (price_coins > 0),
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.user_inventory (
  user_id uuid not null references public.profiles(id) on delete cascade,
  item_id text not null references public.xp_shop_items(id) on delete cascade,
  quantity int not null default 1,
  equipped boolean not null default false,
  acquired_at timestamptz not null default now(),
  primary key (user_id, item_id)
);

-- 11. Friendships
create table if not exists public.friendships (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  addressee_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','accepted','blocked')),
  created_at timestamptz not null default now(),
  unique (requester_id, addressee_id),
  constraint friendship_distinct check (requester_id <> addressee_id)
);

-- 12. Strava-style Public/Friends Activity Posts, Kudos & Comments
create table if not exists public.activity_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  workout_id uuid not null references public.workouts(id) on delete cascade,
  caption text not null default '',
  photo_urls jsonb not null default '[]'::jsonb,
  visibility text not null default 'public' check (visibility in ('public','friends','private')),
  kudos_count int not null default 0,
  comments_count int not null default 0,
  created_at timestamptz not null default now()
);

create index if not exists idx_posts_created on public.activity_posts(created_at desc);

create table if not exists public.post_kudos (
  post_id uuid not null references public.activity_posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists public.post_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.activity_posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(trim(body)) between 1 and 500),
  created_at timestamptz not null default now()
);

create index if not exists idx_comments_post on public.post_comments(post_id, created_at asc);

-- Helper: check accepted friendship
create or replace function public.are_friends(a uuid, b uuid)
returns boolean language sql stable security definer as $$
  select exists (
    select 1 from public.friendships f
    where f.status = 'accepted'
      and ((f.requester_id = a and f.addressee_id = b)
        or (f.requester_id = b and f.addressee_id = a))
  );
$$;

-- Enable RLS across all tables
alter table public.profiles enable row level security;
alter table public.workouts enable row level security;
alter table public.hydration_logs enable row level security;
alter table public.daily_states enable row level security;
alter table public.duo_streaks enable row level security;
alter table public.missions enable row level security;
alter table public.user_missions enable row level security;
alter table public.hydrapet_states enable row level security;
alter table public.explored_cells enable row level security;
alter table public.leagues enable row level security;
alter table public.league_members enable row level security;
alter table public.xp_shop_items enable row level security;
alter table public.user_inventory enable row level security;
alter table public.friendships enable row level security;
alter table public.activity_posts enable row level security;
alter table public.post_kudos enable row level security;
alter table public.post_comments enable row level security;

-- Profiles: public read for search/feed/rankings, self write
create policy "profiles_select_all" on public.profiles for select to authenticated using (true);
create policy "profiles_insert_self" on public.profiles for insert to authenticated with check (auth.uid() = id);
create policy "profiles_update_self" on public.profiles for update to authenticated using (auth.uid() = id);

-- Workouts: owner or visible via non-private activity_post
create policy "workouts_select" on public.workouts for select to authenticated using (
  user_id = auth.uid()
  or exists (
    select 1 from public.activity_posts p
    where p.workout_id = workouts.id
      and (p.visibility = 'public' or (p.visibility = 'friends' and public.are_friends(auth.uid(), p.user_id)))
  )
);
create policy "workouts_insert_self" on public.workouts for insert to authenticated with check (user_id = auth.uid());

-- Personal health & exploration tables: owner only
create policy "hydration_self" on public.hydration_logs for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "daily_states_self" on public.daily_states for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "user_missions_self" on public.user_missions for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "hydrapet_self" on public.hydrapet_states for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "explored_cells_self" on public.explored_cells for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "inventory_self" on public.user_inventory for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Catalogs & Leagues: readable by all authenticated
create policy "missions_read" on public.missions for select to authenticated using (true);
create policy "shop_read" on public.xp_shop_items for select to authenticated using (true);
create policy "leagues_read" on public.leagues for select to authenticated using (true);
create policy "league_members_read" on public.league_members for select to authenticated using (true);

-- Duo streaks: participants only
create policy "duo_participants" on public.duo_streaks for all to authenticated
  using (auth.uid() = user_a or auth.uid() = user_b)
  with check (auth.uid() = user_a or auth.uid() = user_b);

-- Friendships: requester or addressee
create policy "friendships_select" on public.friendships for select to authenticated
  using (auth.uid() = requester_id or auth.uid() = addressee_id);
create policy "friendships_insert" on public.friendships for insert to authenticated
  with check (auth.uid() = requester_id);
create policy "friendships_update" on public.friendships for update to authenticated
  using (auth.uid() = addressee_id or auth.uid() = requester_id);

-- Activity posts, kudos, comments
create policy "posts_select" on public.activity_posts for select to authenticated using (
  user_id = auth.uid()
  or visibility = 'public'
  or (visibility = 'friends' and public.are_friends(auth.uid(), user_id))
);
create policy "posts_insert_self" on public.activity_posts for insert to authenticated with check (user_id = auth.uid());
create policy "posts_update_self" on public.activity_posts for update to authenticated using (user_id = auth.uid());
create policy "posts_delete_self" on public.activity_posts for delete to authenticated using (user_id = auth.uid());

create policy "kudos_select" on public.post_kudos for select to authenticated using (true);
create policy "kudos_insert_self" on public.post_kudos for insert to authenticated with check (user_id = auth.uid());
create policy "kudos_delete_self" on public.post_kudos for delete to authenticated using (user_id = auth.uid());

create policy "comments_select" on public.post_comments for select to authenticated using (
  exists (
    select 1 from public.activity_posts p
    where p.id = post_comments.post_id
      and (p.user_id = auth.uid() or p.visibility = 'public' or (p.visibility = 'friends' and public.are_friends(auth.uid(), p.user_id)))
  )
);
create policy "comments_insert_self" on public.post_comments for insert to authenticated with check (user_id = auth.uid());

-- Storage bucket for optional activity photos
insert into storage.buckets (id, name, public) values ('activity-photos', 'activity-photos', true)
on conflict (id) do nothing;

create policy "activity_photos_read" on storage.objects for select to authenticated
  using (bucket_id = 'activity-photos');
create policy "activity_photos_upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'activity-photos' and auth.uid()::text = (storage.foldername(name))[1]);

-- Realtime publications for Duo Streak and Post Comments
alter publication supabase_realtime add table public.duo_streaks;
alter publication supabase_realtime add table public.post_comments;
