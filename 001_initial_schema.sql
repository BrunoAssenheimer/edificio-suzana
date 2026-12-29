create extension if not exists pgcrypto;

create type public.member_role as enum ('admin', 'council', 'resident');
create type public.entry_kind as enum ('income', 'expense');
create type public.statement_status as enum ('draft', 'published');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  apartment text not null,
  phone_e164 text,
  role public.member_role not null default 'resident',
  whatsapp_opt_in boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.statements (
  id uuid primary key default gen_random_uuid(),
  reference_month date not null unique,
  opening_balance numeric(14,2) not null default 0,
  status public.statement_status not null default 'draft',
  published_at timestamptz,
  published_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.entries (
  id uuid primary key default gen_random_uuid(),
  statement_id uuid not null references public.statements(id) on delete cascade,
  kind public.entry_kind not null,
  entry_date date not null,
  category text not null,
  description text not null,
  amount numeric(14,2) not null check (amount > 0),
  created_by uuid references public.profiles(id),
  updated_at timestamptz not null default now()
);

create table public.receipts (
  id uuid primary key default gen_random_uuid(),
  entry_id uuid not null references public.entries(id) on delete cascade,
  storage_path text not null unique,
  original_name text not null,
  mime_type text not null,
  size_bytes bigint not null check (size_bytes > 0),
  uploaded_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table public.audit_log (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles(id),
  action text not null,
  table_name text not null,
  record_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.notification_log (
  id uuid primary key default gen_random_uuid(),
  statement_id uuid references public.statements(id) on delete set null,
  profile_id uuid references public.profiles(id) on delete set null,
  channel text not null default 'whatsapp',
  status text not null,
  provider_message_id text,
  error_message text,
  created_at timestamptz not null default now()
);

create or replace function public.current_role()
returns public.member_role language sql stable security definer
set search_path = public
as $$ select role from public.profiles where id = auth.uid() and active = true $$;

create or replace function public.is_active_member()
returns boolean language sql stable security definer
set search_path = public
as $$ select exists(select 1 from public.profiles where id = auth.uid() and active = true) $$;

alter table public.profiles enable row level security;
alter table public.statements enable row level security;
alter table public.entries enable row level security;
alter table public.receipts enable row level security;
alter table public.audit_log enable row level security;
alter table public.notification_log enable row level security;

-- Cada usuário vê seu próprio cadastro; admin gerencia todos os perfis.
create policy profiles_self_read on public.profiles for select to authenticated using (id = auth.uid() or public.current_role() = 'admin');
create policy profiles_admin_all on public.profiles for all to authenticated using (public.current_role() = 'admin') with check (public.current_role() = 'admin');

-- Membros ativos consultam somente demonstrativos publicados. Admin também vê rascunhos.
create policy statements_read on public.statements for select to authenticated
using (public.is_active_member() and (status = 'published' or public.current_role() = 'admin'));
create policy statements_admin_write on public.statements for all to authenticated
using (public.current_role() = 'admin') with check (public.current_role() = 'admin');

-- Lançamentos seguem a visibilidade do demonstrativo correspondente.
create policy entries_read on public.entries for select to authenticated using (
  public.is_active_member() and exists (
    select 1 from public.statements s where s.id = statement_id
    and (s.status = 'published' or public.current_role() = 'admin')
  )
);
create policy entries_admin_write on public.entries for all to authenticated
using (public.current_role() = 'admin') with check (public.current_role() = 'admin');

-- Metadados dos comprovantes: mesma regra de visibilidade dos lançamentos.
create policy receipts_read on public.receipts for select to authenticated using (
  public.is_active_member() and exists (
    select 1 from public.entries e join public.statements s on s.id = e.statement_id
    where e.id = entry_id and (s.status = 'published' or public.current_role() = 'admin')
  )
);
create policy receipts_admin_write on public.receipts for all to authenticated
using (public.current_role() = 'admin') with check (public.current_role() = 'admin');

create policy audit_admin_read on public.audit_log for select to authenticated using (public.current_role() = 'admin');
create policy notification_admin_read on public.notification_log for select to authenticated using (public.current_role() = 'admin');

-- Bucket privado; políticas sobre objetos serão aplicadas pelo caminho receipt/{entry_id}/...
insert into storage.buckets (id, name, public) values ('receipts', 'receipts', false)
on conflict (id) do nothing;

create policy receipt_objects_read on storage.objects for select to authenticated using (
  bucket_id = 'receipts' and public.is_active_member() and exists (
    select 1 from public.receipts r
    join public.entries e on e.id = r.entry_id
    join public.statements s on s.id = e.statement_id
    where r.storage_path = name and (s.status = 'published' or public.current_role() = 'admin')
  )
);
create policy receipt_objects_admin_insert on storage.objects for insert to authenticated
with check (bucket_id = 'receipts' and public.current_role() = 'admin');
create policy receipt_objects_admin_delete on storage.objects for delete to authenticated
using (bucket_id = 'receipts' and public.current_role() = 'admin');

-- Valores de referência do demonstrativo inicial (novembro/2026).
insert into public.statements(reference_month, opening_balance, status, published_at)
values ('2026-11-01', 78916.95, 'draft', null)
on conflict (reference_month) do nothing;
