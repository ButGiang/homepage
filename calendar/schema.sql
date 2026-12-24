-- Tạo database cho app Ngày quan trọng (dùng chung project Supabase với Chi tiêu).
-- Chạy 1 lần trong Supabase: SQL Editor → New query → dán toàn bộ file này → Run.

create table if not exists public.events (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title      text not null check (char_length(title) between 1 and 100),
  kind       text not null default 'khac',
  calendar   text not null default 'solar' check (calendar in ('solar', 'lunar')),
  day        smallint not null check (day between 1 and 31),
  month      smallint not null check (month between 1 and 12),
  year       smallint check (year between 1900 and 2100),
  note       text not null default '',
  created_at timestamptz not null default now(),
  check (calendar = 'solar' or day <= 30)
);
create index if not exists events_user_idx on public.events (user_id);

alter table public.events enable row level security;

drop policy if exists "own events" on public.events;
create policy "own events" on public.events
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.events to authenticated;
revoke all on public.events from anon;
