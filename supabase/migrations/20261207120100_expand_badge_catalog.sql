set local lock_timeout = '2s';
set local statement_timeout = '15s';

alter table core.badge_definitions
  add column progress_metric text,
  add column progress_target integer,
  add constraint badge_progress_rule_valid check (
    (progress_metric is null and progress_target is null)
    or (
      progress_metric is not null
      and progress_metric in (
        'streak', 'quests_done', 'materials', 'reviews', 'deadlines_done',
        'friends', 'poll_votes', 'polls_created', 'rsvps', 'lost_found',
        'listings', 'mentor_sessions'
      )
      and progress_target is not null
      and progress_target > 0
    )
  );

update core.badge_definitions as badge
set progress_metric = rule.metric, progress_target = rule.target
from (values
  ('streak_3',    'streak',          3),
  ('streak_7',    'streak',          7),
  ('streak_30',   'streak',         30),
  ('quests_10',   'quests_done',    10),
  ('material_1',  'materials',       1),
  ('material_5',  'materials',       5),
  ('material_25', 'materials',      25),
  ('review_1',    'reviews',         1),
  ('reviews_3',   'reviews',         3),
  ('reviews_10',  'reviews',        10),
  ('reviews_25',  'reviews',        25),
  ('deadline_10', 'deadlines_done', 10),
  ('friend_1',    'friends',         1),
  ('friends_5',   'friends',         5),
  ('polls_5',     'poll_votes',       5),
  ('poll_create', 'polls_created',   1),
  ('rsvp_3',      'rsvps',           3),
  ('lostfound_1', 'lost_found',      1),
  ('market_1',    'listings',        1),
  ('mentor',      'mentor_sessions', 1)
) as rule(id, metric, target)
where badge.id = rule.id;

insert into core.badge_definitions (
  id, category, name, description, emoji, rarity, xp_reward, shuriken_reward,
  sort_order, progress_metric, progress_target
) values
  ('streak_100', 'Активность', 'Красная комета', 'Сохраняй серию активности 100 дней подряд',
    '🔴', 'legendary', 250, 150, 35, 'streak', 100),
  ('quests_50', 'Активность', 'Квест-пилигрим', 'Заверши 50 квестов',
    '🧭', 'epic', 100, 50, 45, 'quests_done', 50),
  ('material_50', 'Учёба', 'Живая библиотека', 'Опубликуй 50 материалов в Банке знаний',
    '📚', 'legendary', 250, 150, 35, 'materials', 50),
  ('reviews_50', 'Учёба', 'Летописец курса', 'Оставь 50 отзывов о парах или преподавателях',
    '🪶', 'legendary', 250, 150, 46, 'reviews', 50),
  ('deadline_25', 'Учёба', 'Дедлайн ноль', 'Закрой 25 дедлайнов',
    '⏳', 'epic', 100, 50, 55, 'deadlines_done', 25),
  ('friends_15', 'Сообщество', 'Человек кампуса', 'Найди 15 друзей в приложении',
    '✦', 'epic', 100, 50, 25, 'friends', 15),
  ('polls_20', 'Сообщество', 'Пульс кампуса', 'Проголосуй в 20 разных опросах',
    '🗳️', 'rare', 50, 25, 35, 'poll_votes', 20),
  ('rsvp_15', 'Сообщество', 'На орбите', 'Отметься на 15 событиях',
    '🎟️', 'rare', 50, 25, 55, 'rsvps', 15),
  ('lostfound_5', 'Сообщество', 'Хранитель находок', 'Опубликуй 5 объявлений в Бюро находок',
    '🔎', 'rare', 50, 25, 65, 'lost_found', 5),
  ('mentor_5', 'Сообщество', 'Проводник', 'Проведи 5 менторских сессий',
    '🏮', 'epic', 100, 50, 85, 'mentor_sessions', 5);

create or replace function core.evaluate_achievements(p_user_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_streak integer;
  v_metrics jsonb;
  v_badge record;
  v_value numeric;
  v_progress numeric(4, 3);
  v_was_earned boolean;
  v_is_earned boolean;
  v_newly jsonb := '[]'::jsonb;
begin
  select greatest(coalesce(longest_streak, 0), coalesce(streak_days, 0))
  into v_streak
  from core.user_gamification_profiles
  where user_id = p_user_id;

  v_metrics := jsonb_build_object(
    'streak', coalesce(v_streak, 0),
    'quests_done', (
      select count(*) from core.user_quest_progress
      where user_id = p_user_id and is_completed
    ),
    'materials', (
      select count(*) from core.lesson_materials
      where user_id = p_user_id and is_public
    ),
    'reviews', (
      select (
        select count(*) from core.teacher_reviews where user_id = p_user_id
      ) + (
        select count(*) from core.lesson_reviews where user_id = p_user_id
      )
    ),
    'deadlines_done', (
      select count(*) from core.user_deadlines
      where user_id = p_user_id and done_at is not null
    ),
    'friends', (
      select count(*) from core.friendships
      where status = 'accepted'
        and (requester_id = p_user_id or addressee_id = p_user_id)
    ),
    'poll_votes', (
      select count(distinct poll_id) from core.poll_participations
      where user_id = p_user_id
    ),
    'polls_created', (
      select count(*) from core.polls where author_id = p_user_id
    ),
    'rsvps', (
      select count(*) from core.event_rsvps where user_id = p_user_id
    ),
    'lost_found', (
      select count(*) from core.lost_found_items where author_id = p_user_id
    ),
    'listings', (
      select count(*) from core.marketplace_listings where seller_id = p_user_id
    ),
    'mentor_sessions', (
      select count(*) from core.mentor_requests
      where mentor_user_id = p_user_id and status = 'completed'
    )
  );

  for v_badge in
    select id, name, emoji, category, description, rarity,
      xp_reward, shuriken_reward, progress_metric, progress_target
    from core.badge_definitions
    where progress_metric is not null
    order by category, sort_order, id
  loop
    v_value := coalesce((v_metrics ->> v_badge.progress_metric)::numeric, 0);
    v_progress := least(v_value / v_badge.progress_target, 1)::numeric(4, 3);
    v_is_earned := v_value >= v_badge.progress_target;

    select is_earned into v_was_earned
    from core.user_badges
    where user_id = p_user_id and badge_id = v_badge.id;

    insert into core.user_badges (user_id, badge_id, progress, is_earned)
    values (p_user_id, v_badge.id, v_progress, v_is_earned)
    on conflict (user_id, badge_id) do update set
      progress = excluded.progress,
      is_earned = core.user_badges.is_earned or excluded.is_earned,
      earned_at = case
        when core.user_badges.is_earned then core.user_badges.earned_at
        else now()
      end;

    if v_is_earned and coalesce(v_was_earned, false) = false then
      update core.user_gamification_profiles
      set xp = xp + v_badge.xp_reward
      where user_id = p_user_id;
      if v_badge.shuriken_reward > 0 then
        perform core.apply_shuriken_delta(
          p_user_id, v_badge.emoji, 'Значок · ' || v_badge.name,
          v_badge.shuriken_reward
        );
      end if;
      perform internal.notify_app_push_gated(
        p_user_id, 'achievement',
        v_badge.emoji || ' Новый значок!',
        v_badge.name,
        '/profile'
      );
      v_newly := v_newly || jsonb_build_object(
        'id', v_badge.id, 'name', v_badge.name, 'emoji', v_badge.emoji,
        'category', v_badge.category, 'description', v_badge.description,
        'rarity', v_badge.rarity, 'isEarned', true, 'progress', 1,
        'xpReward', v_badge.xp_reward,
        'shurikenReward', v_badge.shuriken_reward
      );
    end if;
  end loop;

  return v_newly;
end;
$$;
