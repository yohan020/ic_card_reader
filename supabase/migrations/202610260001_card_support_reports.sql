-- Dedicated metadata-only support queue; deliberately separate from history reports.
create table public.card_support_reports (
  id uuid primary key,
  created_at timestamptz not null default now(),
  category text not null check (category in ('UNREADABLE', 'BRAND_UNKNOWN')),
  report_payload jsonb not null check (
    jsonb_typeof(report_payload) = 'object' and
    octet_length(report_payload::text) <= 6000
  ),
  reporter_auth_user_id uuid not null,
  review_status text not null default 'RECEIVED'
    check (review_status in ('RECEIVED', 'REVIEWING', 'RESOLVED')),
  resolved_at timestamptz,
  check ((review_status = 'RESOLVED') = (resolved_at is not null))
);
alter table public.card_support_reports enable row level security;
revoke all on table public.card_support_reports from public, anon, authenticated;
grant select, insert, update, delete on table public.card_support_reports to service_role;
create index card_support_reports_queue_idx on public.card_support_reports(review_status, created_at desc);
comment on table public.card_support_reports is
  'Consent-based, metadata-only card recognition support. No IDm, raw card dump, balance or history. Admin/service access only.';

-- Reuse the existing monthly retention job and keep pending inquiries intact.
create or replace function public.run_issue_report_maintenance()
returns table (deleted_reports bigint)
language plpgsql security definer set search_path = public, pg_temp as $$
declare report_count bigint; support_count bigint;
begin
  delete from public.issue_reports
    where review_status in ('APPLIED', 'REJECTED')
      and resolved_at < now() - interval '1 year';
  get diagnostics report_count = row_count;
  delete from public.card_support_reports
    where review_status = 'RESOLVED' and resolved_at < now() - interval '1 year';
  get diagnostics support_count = row_count;
  return query select report_count + support_count;
end;
$$;
revoke all on function public.run_issue_report_maintenance() from public;
