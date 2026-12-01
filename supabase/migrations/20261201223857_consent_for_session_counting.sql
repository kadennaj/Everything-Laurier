alter table private.account_consents
  add column session_counting_enabled boolean not null default false;

create or replace function private.record_app_session() returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  if not private.account_session_active() then
    return false;
  end if;
  -- Serialize counting against a change to the account's permission.
  perform 1 from private.account_consents
  where user_id = auth.uid() and age_16_confirmed and terms_version = '2026-10-17'
    and session_counting_enabled
  for share;
  if not found then
    return false;
  end if;

  insert into private.app_session_activity (session_id, user_id)
  values ((auth.jwt()->>'session_id')::uuid, auth.uid())
  on conflict (session_id) do nothing;
  return true;
end;
$$;

-- Extend the existing account controls and their existing rate limits.
do $$
declare body text;
begin
  select pg_get_functiondef('private.validate_portal_request(text,text,jsonb)'::regprocedure) into body;
  if position($find$when 'accept' then allowed:=array['terms_version','age_16_confirmed'];$find$ in body) = 0
    or position($find$if k in ('consent','age_16_confirmed') then$find$ in body) = 0 then
    raise exception 'Review the account-privacy payload validator before changing it';
  end if;
  body := replace(body,
    $find$when 'accept' then allowed:=array['terms_version','age_16_confirmed'];$find$,
    $new$when 'accept' then allowed:=array['terms_version','age_16_confirmed','session_counting_enabled'];
   when 'set_session_counting' then allowed:=array['session_counting_enabled'];$new$);
  execute replace(body, $find$if k in ('consent','age_16_confirmed') then$find$,
    $new$if k in ('consent','age_16_confirmed','session_counting_enabled') then$new$);

  select pg_get_functiondef('private.account_privacy(text,jsonb)'::regprocedure) into body;
  if position($find$elsif p_action not in ('summary','export') then$find$ in body) = 0
    or position($find$if p_action='export' then$find$ in body) = 0 then
    raise exception 'Review the account-privacy endpoint before changing it';
  end if;
  body := replace(body, $find$elsif p_action not in ('summary','export') then$find$,
    $new$elsif p_action not in ('summary','export','set_session_counting') then$new$);
  execute replace(body, $find$if p_action='export' then$find$, $new$
 if p_action='set_session_counting' or (p_action='accept' and p_payload ? 'session_counting_enabled') then
  if jsonb_typeof(p_payload->'session_counting_enabled') is distinct from 'boolean' then
   raise exception 'Choose whether to allow session counting' using errcode='22023';
  end if;
  perform private.require_account_consent();
  update private.account_consents
  set session_counting_enabled=(p_payload->>'session_counting_enabled')::boolean
  where user_id=v_user;
  if (p_payload->>'session_counting_enabled')::boolean then
   perform private.record_app_session();
  end if;
 end if;
 if p_action='export' then$new$);
end;
$$;
