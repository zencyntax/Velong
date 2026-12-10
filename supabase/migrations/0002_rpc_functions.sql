-- Atomic RPC functions for Velo

-- 1. Evaluate & apply streak qualification for (p_user_id, p_day)
create or replace function public.evaluate_streak_for_day(p_user_id uuid, p_day date)
returns void language plpgsql security definer as $$
declare
  v_ds public.daily_states%rowtype;
  v_prof public.profiles%rowtype;
  v_qualifies boolean;
  v_gap int;
  v_missed int;
  v_duo record;
begin
  select * into v_ds from public.daily_states where user_id = p_user_id and day = p_day;
  if not found or v_ds.streak_qualified then
    return;
  end if;

  v_qualifies := v_ds.training_done or
    (v_ds.water_target_ml > 0 and v_ds.water_consumed_ml >= (v_ds.water_target_ml * 0.9) and v_ds.recovery_done);

  if not v_qualifies then
    return;
  end if;

  update public.daily_states set streak_qualified = true where user_id = p_user_id and day = p_day;
  select * into v_prof from public.profiles where id = p_user_id for update;

  if v_prof.last_qualified_date is null then
    update public.profiles
      set current_streak = 1,
          longest_streak = greatest(longest_streak, 1),
          last_qualified_date = p_day
      where id = p_user_id;
  elsif p_day > v_prof.last_qualified_date then
    v_gap := p_day - v_prof.last_qualified_date;
    if v_gap = 1 then
      update public.profiles
        set current_streak = current_streak + 1,
            longest_streak = greatest(longest_streak, current_streak + 1),
            last_qualified_date = p_day
        where id = p_user_id;
    else
      v_missed := v_gap - 1;
      if v_prof.streak_shields >= v_missed then
        update public.profiles
          set current_streak = current_streak + 1,
              longest_streak = greatest(longest_streak, current_streak + 1),
              streak_shields = streak_shields - v_missed,
              last_qualified_date = p_day
          where id = p_user_id;
        update public.daily_states set shield_used = true where user_id = p_user_id and day = p_day;
      else
        update public.profiles
          set current_streak = 1,
              longest_streak = greatest(longest_streak, 1),
              last_qualified_date = p_day
          where id = p_user_id;
      end if;
    end if;
  end if;

  -- Update active Duo Streaks
  for v_duo in
    select * from public.duo_streaks
    where status = 'active' and (user_a = p_user_id or user_b = p_user_id)
    for update
  loop
    if v_duo.user_a = p_user_id then
      update public.duo_streaks set last_a_qualified_date = p_day where id = v_duo.id;
      v_duo.last_a_qualified_date := p_day;
    else
      update public.duo_streaks set last_b_qualified_date = p_day where id = v_duo.id;
      v_duo.last_b_qualified_date := p_day;
    end if;

    if v_duo.last_a_qualified_date = p_day and v_duo.last_b_qualified_date = p_day
       and (v_duo.last_increment_date is null or v_duo.last_increment_date <> p_day) then
      update public.duo_streaks
        set current_duo_streak = case
              when v_duo.last_increment_date = p_day - 1 then current_duo_streak + 1
              else 1
            end,
            last_increment_date = p_day
        where id = v_duo.id;
    end if;
  end loop;
end;
$$;

-- 2. Record workout + sweat debt + Fog of War cells + missions + consistency
create or replace function public.record_workout_and_sync_state(
  p_day date,
  p_activity_type text,
  p_started_at timestamptz,
  p_ended_at timestamptz,
  p_duration_sec int,
  p_distance_m numeric,
  p_avg_pace_sec_km numeric,
  p_elevation_gain_m numeric,
  p_calories int,
  p_sweat_loss_ml int,
  p_route_geojson jsonb,
  p_is_mystery_route boolean,
  p_checkpoints_claimed int,
  p_cell_ids text[]
)
returns uuid language plpgsql security definer as $$
declare
  v_uid uuid := auth.uid();
  v_workout_id uuid;
  v_base_ml int;
  v_training boolean;
  v_recovery boolean;
  v_load numeric;
  v_cell text;
  v_lat_idx int;
  v_lng_idx int;
  v_week_start date := date_trunc('week', p_day)::date;
  v_tier text;
  v_league_id uuid;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;

  insert into public.workouts (
    user_id, activity_type, started_at, ended_at, duration_sec, distance_m,
    avg_pace_sec_km, elevation_gain_m, calories, sweat_loss_ml, route_geojson,
    is_mystery_route, checkpoints_claimed
  ) values (
    v_uid, p_activity_type, p_started_at, p_ended_at, p_duration_sec, p_distance_m,
    p_avg_pace_sec_km, p_elevation_gain_m, p_calories, p_sweat_loss_ml, p_route_geojson,
    p_is_mystery_route, p_checkpoints_claimed
  ) returning id into v_workout_id;

  select daily_water_base_ml, active_league_tier into v_base_ml, v_tier
  from public.profiles where id = v_uid;

  v_training := (p_activity_type in ('run','ride') and p_duration_sec >= 600)
                or (p_activity_type = 'walk' and p_duration_sec >= 1800);
  v_recovery := p_duration_sec >= 600;
  v_load := (p_duration_sec / 60.0) * case p_activity_type
    when 'run' then 1.0 when 'ride' then 0.75 else 0.35 end;

  insert into public.daily_states (
    user_id, day, water_target_ml, sweat_debt_ml, workout_load, training_done, recovery_done
  ) values (
    v_uid, p_day, coalesce(v_base_ml, 2000) + p_sweat_loss_ml, p_sweat_loss_ml, v_load, v_training, v_recovery
  )
  on conflict (user_id, day) do update set
    sweat_debt_ml = public.daily_states.sweat_debt_ml + excluded.sweat_debt_ml,
    water_target_ml = public.daily_states.water_target_ml + excluded.sweat_debt_ml,
    workout_load = public.daily_states.workout_load + excluded.workout_load,
    training_done = public.daily_states.training_done or excluded.training_done,
    recovery_done = public.daily_states.recovery_done or excluded.recovery_done;

  -- Upsert Fog of War cells
  if p_cell_ids is not null then
    foreach v_cell in array p_cell_ids loop
      v_lat_idx := split_part(v_cell, ':', 1)::int;
      v_lng_idx := split_part(v_cell, ':', 2)::int;
      insert into public.explored_cells (user_id, cell_id, lat_center, lng_center)
      values (v_uid, v_cell, (v_lat_idx + 0.5) / 2000.0, (v_lng_idx + 0.5) / 2000.0)
      on conflict (user_id, cell_id) do update set visit_count = public.explored_cells.visit_count + 1;
    end loop;
  end if;

  -- Mystery checkpoint rewards (+25 XP, +10 coins per checkpoint)
  if p_checkpoints_claimed > 0 then
    update public.profiles
      set xp_total = xp_total + (p_checkpoints_claimed * 25),
          coins = coins + (p_checkpoints_claimed * 10)
      where id = v_uid;
  end if;

  -- Update mission progress (distance_m, workouts, mystery_checkpoints)
  update public.user_missions um
  set progress_value = least(um.target_value, um.progress_value + case m.metric
        when 'distance_m' then p_distance_m::int
        when 'workouts' then 1
        when 'mystery_checkpoints' then p_checkpoints_claimed
        else 0 end),
      completed_at = case
        when um.completed_at is null and (um.progress_value + case m.metric
          when 'distance_m' then p_distance_m::int
          when 'workouts' then 1
          when 'mystery_checkpoints' then p_checkpoints_claimed
          else 0 end) >= um.target_value then now()
        else um.completed_at end
  from public.missions m
  where um.mission_id = m.id
    and um.user_id = v_uid
    and ((m.cadence in ('daily','recovery') and um.period_start = p_day)
      or (m.cadence = 'weekly' and um.period_start = v_week_start));

  -- Ensure weekly league membership
  insert into public.leagues (week_start, tier) values (v_week_start, coalesce(v_tier, 'bronze'))
  on conflict (week_start, tier) do nothing;
  select id into v_league_id from public.leagues where week_start = v_week_start and tier = coalesce(v_tier, 'bronze');
  insert into public.league_members (league_id, user_id, consistency_score)
  values (v_league_id, v_uid, 40)
  on conflict (league_id, user_id) do update set consistency_score = public.league_members.consistency_score + 40;

  perform public.evaluate_streak_for_day(v_uid, p_day);
  return v_workout_id;
end;
$$;

-- 3. Log hydration + evaluate dehydration status & streak
create or replace function public.log_hydration_and_evaluate(
  p_day date,
  p_volume_ml int,
  p_drink_type text,
  p_source text default 'manual',
  p_effective_ml int default null
)
returns jsonb language plpgsql security definer as $$
declare
  v_uid uuid := auth.uid();
  v_eff int;
  v_base_ml int;
  v_ds public.daily_states%rowtype;
  v_week_start date := date_trunc('week', p_day)::date;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select daily_water_base_ml into v_base_ml from public.profiles where id = v_uid;

  insert into public.daily_states (user_id, day, water_target_ml)
  values (v_uid, p_day, coalesce(v_base_ml, 2000))
  on conflict (user_id, day) do nothing;

  select * into v_ds from public.daily_states where user_id = v_uid and day = p_day;
  v_eff := coalesce(p_effective_ml,
    case when p_drink_type = 'electrolyte' and v_ds.sweat_debt_ml >= 500
         then round(p_volume_ml * 1.15)::int else p_volume_ml end);

  insert into public.hydration_logs (user_id, day, volume_ml, effective_ml, drink_type, source)
  values (v_uid, p_day, p_volume_ml, v_eff, p_drink_type, p_source);

  update public.daily_states
    set water_consumed_ml = water_consumed_ml + v_eff,
        dehydration_status = case
          when (water_consumed_ml + v_eff) >= water_target_ml * 0.85 then 'optimal'
          when (water_consumed_ml + v_eff) >= water_target_ml * 0.55 then 'mildly_thirsty'
          else 'dehydrated' end
    where user_id = v_uid and day = p_day
    returning * into v_ds;

  -- Update hydration mission progress
  update public.user_missions um
  set progress_value = least(um.target_value, um.progress_value + v_eff),
      completed_at = case
        when um.completed_at is null and (um.progress_value + v_eff) >= um.target_value then now()
        else um.completed_at end
  from public.missions m
  where um.mission_id = m.id
    and um.user_id = v_uid
    and m.metric = 'hydration_ml'
    and ((m.cadence in ('daily','recovery') and um.period_start = p_day)
      or (m.cadence = 'weekly' and um.period_start = v_week_start));

  perform public.evaluate_streak_for_day(v_uid, p_day);

  return jsonb_build_object(
    'water_consumed_ml', v_ds.water_consumed_ml,
    'water_target_ml', v_ds.water_target_ml,
    'dehydration_status', v_ds.dehydration_status
  );
end;
$$;

-- 4. Claim mission reward
create or replace function public.claim_mission_reward(p_user_mission_id uuid)
returns jsonb language plpgsql security definer as $$
declare
  v_uid uuid := auth.uid();
  v_um public.user_missions%rowtype;
  v_m public.missions%rowtype;
begin
  select * into v_um from public.user_missions where id = p_user_mission_id and user_id = v_uid for update;
  if not found then raise exception 'mission_not_found'; end if;
  if v_um.completed_at is null then raise exception 'mission_incomplete'; end if;
  if v_um.claimed_at is not null then raise exception 'already_claimed'; end if;

  select * into v_m from public.missions where id = v_um.mission_id;
  update public.user_missions set claimed_at = now() where id = p_user_mission_id;
  update public.profiles
    set xp_total = xp_total + v_m.reward_xp,
        coins = coins + v_m.reward_coins
    where id = v_uid;

  return jsonb_build_object('reward_xp', v_m.reward_xp, 'reward_coins', v_m.reward_coins);
end;
$$;

-- 5. Purchase XP Shop item
create or replace function public.purchase_shop_item(p_item_id text)
returns jsonb language plpgsql security definer as $$
declare
  v_uid uuid := auth.uid();
  v_item public.xp_shop_items%rowtype;
  v_coins int;
begin
  select * into v_item from public.xp_shop_items where id = p_item_id;
  if not found then raise exception 'item_not_found'; end if;

  select coins into v_coins from public.profiles where id = v_uid for update;
  if v_coins < v_item.price_coins then raise exception 'insufficient_coins'; end if;

  update public.profiles set coins = coins - v_item.price_coins where id = v_uid;

  if v_item.category = 'shield' then
    update public.profiles set streak_shields = streak_shields + 1 where id = v_uid;
  else
    insert into public.user_inventory (user_id, item_id, quantity)
    values (v_uid, p_item_id, 1)
    on conflict (user_id, item_id) do update set quantity = public.user_inventory.quantity + 1;
  end if;

  return jsonb_build_object('remaining_coins', v_coins - v_item.price_coins);
end;
$$;

-- 6. Toggle post kudos atomically
create or replace function public.toggle_post_kudos(p_post_id uuid)
returns jsonb language plpgsql security definer as $$
declare
  v_uid uuid := auth.uid();
  v_existed boolean;
  v_count int;
begin
  if v_uid is null then raise exception 'unauthorized'; end if;
  select exists(select 1 from public.post_kudos where post_id = p_post_id and user_id = v_uid) into v_existed;

  if v_existed then
    delete from public.post_kudos where post_id = p_post_id and user_id = v_uid;
    update public.activity_posts set kudos_count = greatest(0, kudos_count - 1)
    where id = p_post_id returning kudos_count into v_count;
  else
    insert into public.post_kudos (post_id, user_id) values (p_post_id, v_uid);
    update public.activity_posts set kudos_count = kudos_count + 1
    where id = p_post_id returning kudos_count into v_count;
  end if;

  return jsonb_build_object('liked', not v_existed, 'kudos_count', v_count);
end;
$$;

-- Maintain comments_count automatically
create or replace function public.bump_comments_count()
returns trigger language plpgsql security definer as $$
begin
  update public.activity_posts set comments_count = comments_count + 1 where id = new.post_id;
  return new;
end;
$$;

drop trigger if exists trg_bump_comments on public.post_comments;
create trigger trg_bump_comments after insert on public.post_comments
for each row execute function public.bump_comments_count();

-- 7. Friends Ranking RPC
create or replace function public.get_friends_ranking(
  p_period text default 'weekly',
  p_metric text default 'consistency'
)
returns table (
  user_id uuid,
  username text,
  display_name text,
  avatar_url text,
  consistency_points bigint,
  distance_meters numeric,
  current_streak int
) language sql stable security definer as $$
  with friend_ids as (
    select auth.uid() as id
    union
    select case when requester_id = auth.uid() then addressee_id else requester_id end as id
    from public.friendships
    where status = 'accepted' and (requester_id = auth.uid() or addressee_id = auth.uid())
  ),
  cutoff as (
    select case when p_period = 'monthly'
      then date_trunc('month', current_date)::date
      else date_trunc('week', current_date)::date end as d
  ),
  w_agg as (
    select w.user_id, coalesce(sum(w.distance_m), 0) as dist
    from public.workouts w, cutoff c
    where w.started_at::date >= c.d
    group by w.user_id
  ),
  d_agg as (
    select ds.user_id,
      coalesce(sum(
        (case when ds.training_done then 40 else 0 end)
        + least(35, round(35.0 * ds.water_consumed_ml / greatest(1, ds.water_target_ml)))::int
        + (case when ds.streak_qualified then 25 else 0 end)
      ), 0) as pts
    from public.daily_states ds, cutoff c
    where ds.day >= c.d
    group by ds.user_id
  )
  select
    p.id as user_id,
    p.username,
    p.display_name,
    p.avatar_url,
    coalesce(d.pts, 0) as consistency_points,
    coalesce(w.dist, 0) as distance_meters,
    p.current_streak
  from friend_ids f
  join public.profiles p on p.id = f.id
  left join w_agg w on w.user_id = p.id
  left join d_agg d on d.user_id = p.id
  order by
    case when p_metric = 'distance' then coalesce(w.dist, 0) else 0 end desc,
    case when p_metric = 'streak' then p.current_streak else 0 end desc,
    coalesce(d.pts, 0) desc,
    p.username asc;
$$;
