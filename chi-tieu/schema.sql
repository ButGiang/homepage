-- Tạo database cho app Chi tiêu.
-- Chạy 1 lần trong Supabase: SQL Editor → New query → dán toàn bộ file này → Run.

create table if not exists public.expenses (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  amount     bigint not null check (amount > 0),
  category   text not null,
  note       text not null default '',
  spent_on   date not null default current_date,
  created_at timestamptz not null default now()
);
create index if not exists expenses_user_date_idx on public.expenses (user_id, spent_on desc);

create table if not exists public.settings (
  user_id        uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  monthly_budget bigint not null default 0 check (monthly_budget >= 0),
  updated_at     timestamptz not null default now()
);

-- Chỉ người đã đăng nhập mới truy cập được, và chỉ thấy dữ liệu của chính mình
alter table public.expenses enable row level security;
alter table public.settings enable row level security;

drop policy if exists "own expenses" on public.expenses;
create policy "own expenses" on public.expenses
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "own settings" on public.settings;
create policy "own settings" on public.settings
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.expenses, public.settings to authenticated;
revoke all on public.expenses, public.settings from anon;
