-- Run this once in your Supabase project's SQL Editor.
-- Creates the tables for the budget tracker and secures them so each
-- signed-in user can only see and modify their own rows.

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  group_name text not null check (group_name in ('income','expense','salary')),
  name text not null,
  created_at timestamptz not null default now(),
  unique (user_id, group_name, name)
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  type text not null check (type in ('income','expense')),
  date date not null,
  category text not null,
  payment_method text,
  person text,
  amount numeric not null check (amount > 0),
  note text,
  created_at timestamptz not null default now()
);

alter table public.categories enable row level security;
alter table public.transactions enable row level security;

create policy "categories: owner select" on public.categories for select using (auth.uid() = user_id);
create policy "categories: owner insert" on public.categories for insert with check (auth.uid() = user_id);
create policy "categories: owner update" on public.categories for update using (auth.uid() = user_id);
create policy "categories: owner delete" on public.categories for delete using (auth.uid() = user_id);

create policy "transactions: owner select" on public.transactions for select using (auth.uid() = user_id);
create policy "transactions: owner insert" on public.transactions for insert with check (auth.uid() = user_id);
create policy "transactions: owner update" on public.transactions for update using (auth.uid() = user_id);
create policy "transactions: owner delete" on public.transactions for delete using (auth.uid() = user_id);

create index if not exists transactions_user_date_idx on public.transactions (user_id, date);
