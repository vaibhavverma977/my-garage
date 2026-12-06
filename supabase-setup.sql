-- My Garage: run this once in Supabase > SQL Editor > New query > Run

-- 1. Tables (each record is stored as JSON in the "data" column)
create table if not exists public.vehicles (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create table if not exists public.services (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);
create table if not exists public.docs (
  id text primary key,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

-- 2. Security: every user can only see and change their own records
alter table public.vehicles enable row level security;
alter table public.services enable row level security;
alter table public.docs     enable row level security;

drop policy if exists "own vehicles" on public.vehicles;
drop policy if exists "own services" on public.services;
drop policy if exists "own docs"     on public.docs;
create policy "own vehicles" on public.vehicles for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own services" on public.services for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own docs"     on public.docs     for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

grant select, insert, update, delete on public.vehicles, public.services, public.docs to authenticated;

-- 3. Private storage bucket for invoices. Files are saved as <user id>/<file id>
insert into storage.buckets (id, name, public) values ('invoices', 'invoices', false)
on conflict (id) do nothing;

drop policy if exists "own invoices select" on storage.objects;
drop policy if exists "own invoices insert" on storage.objects;
drop policy if exists "own invoices update" on storage.objects;
drop policy if exists "own invoices delete" on storage.objects;
create policy "own invoices select" on storage.objects for select to authenticated
  using (bucket_id = 'invoices' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own invoices insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'invoices' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own invoices update" on storage.objects for update to authenticated
  using (bucket_id = 'invoices' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own invoices delete" on storage.objects for delete to authenticated
  using (bucket_id = 'invoices' and (storage.foldername(name))[1] = auth.uid()::text);
