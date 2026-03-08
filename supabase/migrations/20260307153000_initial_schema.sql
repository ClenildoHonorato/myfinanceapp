-- Initial schema for MyFinanceApp
-- Created at: 2026-03-07

create extension if not exists pgcrypto;

create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null unique,
  created_at timestamptz not null default now()
);

create table if not exists public.accounts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  name text not null,
  balance numeric(12,2) not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  type text not null check (type in ('income', 'expense')),
  created_at timestamptz not null default now(),
  unique(name, type)
);

create table if not exists public.recurring_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  category_id uuid not null references public.categories (id),
  amount numeric(12,2) not null check (amount > 0),
  description text not null,
  day_of_month int not null check (day_of_month between 1 and 31),
  start_date date not null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  category_id uuid not null references public.categories (id),
  account_id uuid not null references public.accounts (id),
  recurring_transaction_id uuid references public.recurring_transactions (id) on delete set null,
  amount numeric(12,2) not null check (amount > 0),
  type text not null check (type in ('income', 'expense')),
  description text not null,
  date date not null,
  is_paid boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_accounts_user_id on public.accounts(user_id);
create index if not exists idx_transactions_user_id on public.transactions(user_id);
create index if not exists idx_transactions_date on public.transactions(date);
create index if not exists idx_transactions_recurring_id on public.transactions(recurring_transaction_id);
create index if not exists idx_recurring_transactions_user_id on public.recurring_transactions(user_id);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, email)
  values (new.id, coalesce(new.email, ''))
  on conflict (id) do nothing;

  insert into public.accounts (user_id, name, balance)
  values (new.id, 'Conta principal', 0)
  on conflict do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

insert into public.categories (name, type)
values
  ('Salario', 'income'),
  ('Freelance', 'income'),
  ('Investimentos', 'income'),
  ('Cartao de credito', 'expense'),
  ('Assinaturas', 'expense'),
  ('Moradia', 'expense'),
  ('Transporte', 'expense'),
  ('Alimentacao', 'expense'),
  ('Saude', 'expense'),
  ('Lazer', 'expense')
on conflict (name, type) do nothing;

alter table public.users enable row level security;
alter table public.accounts enable row level security;
alter table public.categories enable row level security;
alter table public.transactions enable row level security;
alter table public.recurring_transactions enable row level security;

drop policy if exists users_select_own on public.users;
create policy users_select_own
on public.users
for select
using ((select auth.uid()) = id);

drop policy if exists users_update_own on public.users;
create policy users_update_own
on public.users
for update
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

drop policy if exists accounts_all_own on public.accounts;
create policy accounts_all_own
on public.accounts
for all
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists transactions_all_own on public.transactions;
create policy transactions_all_own
on public.transactions
for all
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists recurring_all_own on public.recurring_transactions;
create policy recurring_all_own
on public.recurring_transactions
for all
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

drop policy if exists categories_read_all on public.categories;
create policy categories_read_all
on public.categories
for select
using (auth.role() = 'authenticated');

