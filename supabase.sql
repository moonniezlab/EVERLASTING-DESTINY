-- IMPERIAL REGISTRY | Ejecutar completo en Supabase > SQL Editor > New query
create extension if not exists pgcrypto;

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('admin','member'))
);

create table if not exists public.members (
  id uuid primary key default gen_random_uuid(),
  display_name text not null,
  title text not null default '',
  rank text not null default 'Plebeyo' check (rank in ('Siervo','Plebeyo','Nobleza','Realeza')),
  balance bigint not null default 0 check (balance >= 0),
  status text not null default 'Activo' check (status in ('Activo','Inactivo')),
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  member_id uuid not null references public.members(id) on delete cascade,
  amount bigint not null check (amount <> 0),
  note text not null default '',
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create or replace function public.is_registry_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.user_roles where user_id = auth.uid() and role = 'admin'); $$;

alter table public.user_roles enable row level security;
alter table public.members enable row level security;
alter table public.transactions enable row level security;

drop policy if exists "Users can read own role" on public.user_roles;
create policy "Users can read own role" on public.user_roles for select to authenticated using (user_id = auth.uid());
drop policy if exists "Everyone can view members" on public.members;
create policy "Everyone can view members" on public.members for select to anon, authenticated using (true);
drop policy if exists "Admins insert members" on public.members;
create policy "Admins insert members" on public.members for insert to authenticated with check (public.is_registry_admin());
drop policy if exists "Admins update members" on public.members;
create policy "Admins update members" on public.members for update to authenticated using (public.is_registry_admin()) with check (public.is_registry_admin());
drop policy if exists "Admins delete members" on public.members;
create policy "Admins delete members" on public.members for delete to authenticated using (public.is_registry_admin());
drop policy if exists "Everyone can read transactions" on public.transactions;
create policy "Everyone can read transactions" on public.transactions for select to anon, authenticated using (true);
drop policy if exists "Admins insert transactions" on public.transactions;
create policy "Admins insert transactions" on public.transactions for insert to authenticated with check (public.is_registry_admin());
