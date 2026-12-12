begin;

do $$
declare
  v_owner uuid := extensions.gen_random_uuid();
  v_groupmate uuid := extensions.gen_random_uuid();
  v_schoolmate uuid := extensions.gen_random_uuid();
  v_outsider uuid := extensions.gen_random_uuid();
  v_guest uuid := extensions.gen_random_uuid();
  v_badges jsonb;
begin
  if has_table_privilege('authenticated', 'user_private.featured_badges', 'SELECT')
    or has_table_privilege('authenticated', 'user_private.featured_badges', 'INSERT')
    or has_function_privilege('authenticated', 'app_api_v1.get_featured_badges(uuid[])', 'EXECUTE')
    or has_function_privilege('anon', 'public.get_featured_badges(uuid[])', 'EXECUTE')
    or has_function_privilege('anon', 'public.set_featured_badge(text)', 'EXECUTE')
  then
    raise exception 'Badge endpoints expose private storage or anonymous access';
  end if;

  insert into core.organizations (id, name)
  values ('badge-test-a', 'Badge Test A'), ('badge-test-b', 'Badge Test B');
  insert into auth.users (id, is_anonymous) values
    (v_owner, false), (v_groupmate, false), (v_schoolmate, false),
    (v_outsider, false), (v_guest, true);
  insert into core.user_academic_profiles (user_id, organization_id, academic_group)
  values
    (v_owner, 'badge-test-a', 'ONE'),
    (v_groupmate, 'badge-test-a', 'ONE'),
    (v_schoolmate, 'badge-test-a', 'TWO'),
    (v_outsider, 'badge-test-b', 'ONE'),
    (v_guest, 'badge-test-a', 'ONE');
  insert into core.user_badges (user_id, badge_id, progress, is_earned)
  values
    (v_owner, 'streak_3', 1, true),
    (v_owner, 'streak_7', 0.5, false),
    (v_groupmate, 'streak_30', 1, true);

  perform set_config('request.jwt.claim.role', 'authenticated', true);
  perform set_config('request.jwt.claim.sub', v_owner::text, true);
  execute 'set local role authenticated';
  if public.get_featured_badge() is not null then
    raise exception 'A new user starts with a badge selected';
  end if;
  if public.set_featured_badge('streak_3')->>'id' is distinct from 'streak_3' then
    raise exception 'Owner could not select an earned badge';
  end if;
  begin
    perform public.set_featured_badge('streak_7');
    raise exception 'A locked badge was selected';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.set_featured_badge('streak_30');
    raise exception 'Another user earned badge was selected';
  exception when insufficient_privilege then null;
  end;
  if public.get_featured_badge()->>'id' is distinct from 'streak_3' then
    raise exception 'Failed equip changed the active badge';
  end if;
  execute 'reset role';

  perform set_config('request.jwt.claim.sub', v_schoolmate::text, true);
  execute 'set local role authenticated';
  select public.get_featured_badges(array[v_owner, v_owner, v_groupmate])
  into v_badges;
  if v_badges <> jsonb_build_object(v_owner, v_badges->v_owner::text)
    or v_badges->v_owner::text->>'id' is distinct from 'streak_3'
    or (v_badges->v_owner::text) ?| array['progress', 'earnedAt', 'xpReward']
  then
    raise exception 'Public lookup did not return only the selected badge summary';
  end if;
  execute 'reset role';

  perform set_config('request.jwt.claim.sub', v_outsider::text, true);
  execute 'set local role authenticated';
  if public.get_featured_badges(array[v_owner]) <> '{}'::jsonb then
    raise exception 'Badge crossed the organization boundary';
  end if;
  execute 'reset role';

  perform set_config('request.jwt.claim.sub', v_guest::text, true);
  execute 'set local role authenticated';
  begin
    perform public.get_featured_badges(array[v_owner]);
    raise exception 'Guest reached the badge lookup';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';

  insert into user_private.user_settings (user_id, profile_visibility)
  values (v_owner, 'group')
  on conflict (user_id) do update set profile_visibility = excluded.profile_visibility;

  perform set_config('request.jwt.claim.sub', v_schoolmate::text, true);
  execute 'set local role authenticated';
  if public.get_featured_badges(array[v_owner]) <> '{}'::jsonb then
    raise exception 'Group-only badge crossed the group boundary';
  end if;
  perform set_config('request.jwt.claim.sub', v_groupmate::text, true);
  if public.get_featured_badges(array[v_owner])->v_owner::text->>'id'
    is distinct from 'streak_3' then
    raise exception 'Groupmate could not see a group-only badge';
  end if;
  execute 'reset role';

  update user_private.user_settings set profile_visibility = 'nobody'
  where user_id = v_owner;
  execute 'set local role authenticated';
  if public.get_featured_badges(array[v_owner]) <> '{}'::jsonb then
    raise exception 'A private badge was exposed';
  end if;
  perform set_config('request.jwt.claim.sub', v_owner::text, true);
  if public.get_featured_badge()->>'id' is distinct from 'streak_3' then
    raise exception 'Private visibility hid the badge from its owner';
  end if;
  perform public.set_featured_badge(null);
  if public.get_featured_badge() is not null then
    raise exception 'Clearing the badge did not persist';
  end if;
  execute 'reset role';
end;
$$;

rollback;
