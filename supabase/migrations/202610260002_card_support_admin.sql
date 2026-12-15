alter table public.card_support_reports
  add column review_note text check (review_note is null or char_length(review_note) <= 2000),
  add column reviewed_at timestamptz,
  add column updated_at timestamptz not null default now();

create table public.card_support_review_logs (
  id uuid primary key default gen_random_uuid(),
  report_id uuid not null references public.card_support_reports(id) on delete cascade,
  previous_status text not null,
  next_status text not null,
  previous_note text,
  next_note text,
  reviewer_user_id uuid not null,
  created_at timestamptz not null default now()
);
alter table public.card_support_review_logs enable row level security;
revoke all on table public.card_support_review_logs from public, anon, authenticated;
grant select, insert, delete on table public.card_support_review_logs to service_role;

create function public.admin_list_card_support_reports(
  p_limit integer default 200,
  p_review_status text default null,
  p_category text default null
) returns jsonb language plpgsql security definer
set search_path = public, pg_temp as $$
begin
  if p_review_status is not null and p_review_status not in ('RECEIVED','REVIEWING','RESOLVED') then
    raise exception 'invalid status' using errcode = '22023';
  end if;
  if p_category is not null and p_category not in ('UNREADABLE','BRAND_UNKNOWN') then
    raise exception 'invalid category' using errcode = '22023';
  end if;
  return (
    with filtered as (
      select id, created_at, category, report_payload, review_status,
        review_note, reviewed_at, resolved_at, updated_at
      from public.card_support_reports
      where (p_review_status is null or review_status = p_review_status)
        and (p_category is null or category = p_category)
    ), limited as (
      select * from filtered order by created_at desc, id desc
      limit greatest(1, least(coalesce(p_limit, 200), 200))
    ) select jsonb_build_object(
      'reports', coalesce((select jsonb_agg(to_jsonb(limited) order by created_at desc, id desc) from limited), '[]'::jsonb),
      'count', (select count(*) from filtered)
    )
  );
end;
$$;

create function public.admin_update_card_support_review(
  p_report_id uuid,
  p_review_status text,
  p_review_note text,
  p_reviewer_user_id uuid
) returns jsonb language plpgsql security definer
set search_path = public, pg_temp as $$
declare previous public.card_support_reports%rowtype;
  updated public.card_support_reports%rowtype;
  normalized_note text := nullif(trim(p_review_note), '');
begin
  if p_review_status is null or p_review_status not in ('RECEIVED','REVIEWING','RESOLVED')
    or p_reviewer_user_id is null or char_length(normalized_note) > 2000 then
    raise exception 'invalid support review' using errcode = '22023';
  end if;
  select * into previous from public.card_support_reports
    where id = p_report_id for update;
  if not found then raise exception 'REPORT_NOT_FOUND' using errcode = 'P0002'; end if;

  update public.card_support_reports set
    review_status = p_review_status, review_note = normalized_note,
    reviewed_at = now(), updated_at = now(),
    resolved_at = case when p_review_status <> 'RESOLVED' then null
      when previous.review_status = 'RESOLVED' then previous.resolved_at else now() end
    where id = p_report_id returning * into updated;
  insert into public.card_support_review_logs
    (report_id, previous_status, next_status, previous_note, next_note, reviewer_user_id)
    values (p_report_id, previous.review_status, p_review_status,
      previous.review_note, normalized_note, p_reviewer_user_id);
  -- Never include the reporter authentication UUID in an RPC response.
  return jsonb_build_object('id', updated.id, 'category', updated.category,
    'created_at', updated.created_at, 'updated_at', updated.updated_at,
    'review_status', updated.review_status, 'review_note', updated.review_note,
    'reviewed_at', updated.reviewed_at, 'resolved_at', updated.resolved_at,
    'report_payload', updated.report_payload);
end;
$$;

revoke all on function public.admin_list_card_support_reports(integer, text, text) from public;
revoke all on function public.admin_update_card_support_review(uuid, text, text, uuid) from public;
grant execute on function public.admin_list_card_support_reports(integer, text, text) to service_role;
grant execute on function public.admin_update_card_support_review(uuid, text, text, uuid) to service_role;
