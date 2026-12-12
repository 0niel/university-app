begin;

do $$
declare
  v_user_id uuid := extensions.gen_random_uuid();
  v_newly jsonb;
begin
  if (
    select count(*) from core.badge_definitions
    where id in (
      'streak_100', 'quests_50', 'material_50', 'reviews_50', 'deadline_25',
      'friends_15', 'polls_20', 'rsvp_15', 'lostfound_5', 'mentor_5'
    )
    and progress_metric is not null
    and progress_target > 1
  ) <> 10 then
    raise exception 'A new badge is missing its unlock rule';
  end if;

  insert into core.organizations (id, name) values ('badge-catalog-test', 'Badge Catalog Test');
  insert into auth.users (id) values (v_user_id);
  insert into core.user_gamification_profiles (user_id, organization_id, longest_streak)
  values (v_user_id, 'badge-catalog-test', 99);
  insert into user_private.user_settings (user_id, achievement_alerts)
  values (v_user_id, false)
  on conflict (user_id) do update set achievement_alerts = excluded.achievement_alerts;
  insert into core.user_badges (user_id, badge_id, progress, is_earned, earned_at)
  values
    (v_user_id, 'streak_3', 1, true, '2026-01-01T00:00:00Z'),
    (v_user_id, 'streak_7', 1, true, '2026-01-01T00:00:00Z'),
    (v_user_id, 'streak_30', 1, true, '2026-01-01T00:00:00Z');

  if core.evaluate_achievements(v_user_id) <> '[]'::jsonb then
    raise exception 'A badge unlocked before the target, or an old reward was paid twice';
  end if;
  if not exists (
    select 1 from core.user_badges where user_id = v_user_id
      and badge_id = 'streak_100' and progress = 0.99 and not is_earned
  ) then
    raise exception 'Progress toward a new badge was not evaluated';
  end if;

  update core.user_gamification_profiles set longest_streak = 100
  where user_id = v_user_id;
  select core.evaluate_achievements(v_user_id) into v_newly;
  if jsonb_array_length(v_newly) <> 1
    or v_newly->0->>'id' is distinct from 'streak_100'
    or v_newly->0->>'rarity' is distinct from 'legendary'
    or not exists (
      select 1 from core.user_badges where user_id = v_user_id
        and badge_id = 'streak_100' and progress = 1 and is_earned
    )
  then
    raise exception 'A new legendary badge did not unlock at its threshold';
  end if;

  if core.evaluate_achievements(v_user_id) <> '[]'::jsonb
    or not exists (
      select 1 from core.user_gamification_profiles
      where user_id = v_user_id and xp = 250 and shurikens = 150
    )
    or (
      select count(*) from core.user_badges
      where user_id = v_user_id and badge_id in ('streak_3', 'streak_7', 'streak_30')
        and is_earned and earned_at = '2026-01-01T00:00:00Z'
    ) <> 3
  then
    raise exception 'Badge reevaluation changed previous awards or duplicated rewards';
  end if;
end;
$$;

rollback;
