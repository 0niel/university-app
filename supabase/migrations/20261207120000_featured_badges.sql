set local lock_timeout = '2s';
set local statement_timeout = '15s';

create table user_private.featured_badges (
  user_id uuid primary key,
  badge_id text not null,
  foreign key (user_id, badge_id)
    references core.user_badges (user_id, badge_id) on delete cascade
);

alter table user_private.featured_badges enable row level security;
revoke all on user_private.featured_badges from public, anon, authenticated;

create function app_api_v1.get_featured_badges(p_user_ids uuid[])
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_viewer_id uuid := (select auth.uid());
  v_result jsonb;
begin
  if not exists (
    select 1 from auth.users
    where id = v_viewer_id and not coalesce(is_anonymous, false)
  ) then
    raise exception 'Badge access denied' using errcode = '42501';
  end if;
  if cardinality(p_user_ids) > 100 then
    raise exception 'Badge lookup is limited to 100 users' using errcode = '22023';
  end if;

  select coalesce(jsonb_object_agg(
    featured.user_id,
    jsonb_build_object(
      'id', definition.id,
      'name', definition.name,
      'emoji', definition.emoji,
      'rarity', definition.rarity
    )
  ), '{}'::jsonb) into v_result
  from user_private.featured_badges featured
  join core.user_badges earned
    on earned.user_id = featured.user_id
    and earned.badge_id = featured.badge_id
    and earned.is_earned
  join core.badge_definitions definition on definition.id = featured.badge_id
  left join core.user_academic_profiles candidate
    on candidate.user_id = featured.user_id
  left join auth.users candidate_account on candidate_account.id = featured.user_id
  left join core.user_academic_profiles viewer on viewer.user_id = v_viewer_id
  left join user_private.user_settings settings on settings.user_id = featured.user_id
  where featured.user_id = any(p_user_ids)
    and (
      featured.user_id = v_viewer_id
      or (
        candidate.organization_id = viewer.organization_id
        and not coalesce(candidate_account.is_anonymous, false)
        and (
          coalesce(settings.profile_visibility, 'everyone') = 'everyone'
          or (
            settings.profile_visibility = 'group'
            and candidate.academic_group = viewer.academic_group
          )
        )
      )
    );

  return v_result;
end;
$$;

create function app_api_v1.set_featured_badge(p_badge_id text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_badge jsonb;
begin
  if not exists (
    select 1 from auth.users
    where id = v_user_id and not coalesce(is_anonymous, false)
  ) then
    raise exception 'Badge access denied' using errcode = '42501';
  end if;

  if p_badge_id is null then
    delete from user_private.featured_badges where user_id = v_user_id;
    return null;
  end if;

  select jsonb_build_object(
    'id', definition.id,
    'name', definition.name,
    'emoji', definition.emoji,
    'rarity', definition.rarity
  ) into v_badge
  from core.user_badges earned
  join core.badge_definitions definition on definition.id = earned.badge_id
  where earned.user_id = v_user_id and earned.badge_id = p_badge_id and earned.is_earned
  for share of earned;

  if not found then
    raise exception 'Badge has not been earned' using errcode = '42501';
  end if;

  insert into user_private.featured_badges (user_id, badge_id)
  values (v_user_id, p_badge_id)
  on conflict (user_id) do update set badge_id = excluded.badge_id;

  return v_badge;
end;
$$;

create function public.get_featured_badges(p_user_ids uuid[])
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select app_api_v1.get_featured_badges(p_user_ids);
$$;

create function public.get_featured_badge()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select app_api_v1.get_featured_badges(array[viewer.user_id]) -> viewer.user_id::text
  from (select auth.uid() as user_id) viewer;
$$;

create function public.set_featured_badge(p_badge_id text)
returns jsonb
language sql
security definer
set search_path = ''
as $$
  select app_api_v1.set_featured_badge(p_badge_id);
$$;

revoke all on function
  app_api_v1.get_featured_badges(uuid[]),
  app_api_v1.set_featured_badge(text)
from public, anon, authenticated;

revoke all on function
  public.get_featured_badges(uuid[]),
  public.get_featured_badge(),
  public.set_featured_badge(text)
from public, anon;

grant execute on function
  public.get_featured_badges(uuid[]),
  public.get_featured_badge(),
  public.set_featured_badge(text)
to authenticated;
