create table private.app_session_activity (
  session_id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  first_seen_at timestamptz not null default now()
);

create index app_session_activity_user_idx on private.app_session_activity (user_id);
create index app_session_activity_first_seen_idx on private.app_session_activity (first_seen_at);
alter table private.app_session_activity enable row level security;
revoke all on private.app_session_activity from public, anon, authenticated;

create function private.record_app_session() returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  if not private.account_session_active() then
    return false;
  end if;
  if not exists (
    select 1 from private.account_consents
    where user_id = auth.uid() and age_16_confirmed and terms_version = '2026-10-17'
  ) then
    return false;
  end if;

  insert into private.app_session_activity (session_id, user_id)
  values ((auth.jwt()->>'session_id')::uuid, auth.uid())
  on conflict (session_id) do nothing;
  return true;
end;
$$;

create function public.record_app_session() returns boolean
language sql security invoker set search_path = '' as $$
  select private.record_app_session();
$$;

revoke all on function private.record_app_session(), public.record_app_session() from public, anon, authenticated;
grant execute on function private.record_app_session(), public.record_app_session() to authenticated;

create view private.daily_app_sessions with (security_invoker = true) as
select (first_seen_at at time zone 'America/Toronto')::date as day, count(*) as sessions
from private.app_session_activity
group by 1;
revoke all on private.daily_app_sessions from public, anon, authenticated;

select cron.schedule('expire-app-session-activity', '15 6 * * *', $job$
  delete from private.app_session_activity where first_seen_at < now() - interval '90 days';
$job$);

create function public.student_programs()
returns table (program_key text, label text, count bigint)
language sql stable security invoker set search_path = '' as $$
  select lower(btrim(regexp_replace(p.program, '[[:space:]]+', ' ', 'g'))),
    min(btrim(regexp_replace(p.program, '[[:space:]]+', ' ', 'g'))), count(*)
  from public.student_profiles p
  where p.is_discoverable and p.moderation_status = 'approved'
  group by 1
  order by 1;
$$;

create function public.students_in_program(p_program text, p_page integer default 0)
returns table (id uuid, display_name text, program text, year_label text, bio text)
language sql stable security invoker set search_path = '' as $$
  select p.id, p.display_name, p.program, p.year_label, p.bio
  from public.student_profiles p
  where p.is_discoverable and p.moderation_status = 'approved'
    and lower(btrim(regexp_replace(p.program, '[[:space:]]+', ' ', 'g'))) = p_program
  order by p.display_name, p.id
  limit 24 offset greatest(p_page, 0)::bigint * 24;
$$;

revoke all on function public.student_programs(), public.students_in_program(text, integer) from public, anon, authenticated;
grant execute on function public.student_programs(), public.students_in_program(text, integer) to authenticated;

drop policy "Anyone can read anonymous line estimates" on public.venue_line_status;
revoke select on public.venue_line_status from public, anon;
create policy "Signed-in accounts can read anonymous line estimates"
  on public.venue_line_status for select to authenticated
  using ((select private.account_session_active()));

do $$
declare body text;
begin
  select pg_get_functiondef('public.check_api_request()'::regprocedure) into body;
  if position('''rpc/submit_venue_line_report''' in body) = 0 then
    raise exception 'Review the API write guard before adding the session endpoint';
  end if;
  execute replace(body, '''rpc/submit_venue_line_report''',
    '''rpc/submit_venue_line_report'',''rpc/record_app_session''');

  select pg_get_functiondef('private.account_privacy(text,jsonb)'::regprocedure) into body;
  if position('''exported_at'',now(),' in body) = 0 then
    raise exception 'Review the account export before adding the session timestamps';
  end if;
  execute replace(body, '''exported_at'',now(),',
    '''exported_at'',now(),''app_sessions'',coalesce((select jsonb_agg(first_seen_at order by first_seen_at) from private.app_session_activity where user_id=v_user),''[]''::jsonb),');
  select pg_get_functiondef('private.security_usage()'::regprocedure) into body;
  if position('return jsonb_build_object(' in body) = 0 then
    raise exception 'Review the owner usage response before adding session totals';
  end if;
  execute replace(body, 'return jsonb_build_object(',
    'return jsonb_build_object(''sessions_today'',coalesce((select sessions from private.daily_app_sessions where day=(now() at time zone ''America/Toronto'')::date),0),''sessions_last_7_days'',coalesce((select sum(sessions) from private.daily_app_sessions where day>=(now() at time zone ''America/Toronto'')::date-6),0),');
end;
$$;
