-- Nurse staffing module: business type, nurse credentials (with expiry alerts), facility clients with
-- bill rates, and open shifts that nurses claim from the time clock page.
alter table public.biz_accounts add column if not exists industry text not null default '';

create table if not exists public.biz_credentials (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  staff_id uuid not null references public.biz_staff(id) on delete cascade,
  kind text not null,
  number text not null default '',
  state text not null default '',
  expires_on date,
  verified_on date,
  verified_how text not null default '',
  photo text,
  last_alert_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists biz_credentials_owner on public.biz_credentials (owner_id, expires_on);
create index if not exists biz_credentials_staff on public.biz_credentials (staff_id);

create table if not exists public.biz_facilities (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  address text not null default '',
  contact_name text not null default '',
  email text not null default '',
  phone text not null default '',
  rates jsonb not null default '{}'::jsonb,      -- {"RN": 6500, "LPN": 4800, "CNA": 3200} cents per hour
  notes text not null default '',
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists biz_facilities_owner on public.biz_facilities (owner_id);

alter table public.biz_shifts alter column staff_id drop not null;
alter table public.biz_shifts add column if not exists facility_id uuid references public.biz_facilities(id) on delete set null;
alter table public.biz_shifts add column if not exists role text not null default '';
alter table public.biz_shifts add column if not exists status text not null default 'filled' check (status in ('open', 'filled', 'cancelled'));
alter table public.biz_shifts add column if not exists claimed_at timestamptz;
alter table public.biz_shifts add column if not exists billed boolean not null default false;
create index if not exists biz_shifts_open on public.biz_shifts (owner_id, starts_at) where status = 'open';

alter table public.biz_credentials enable row level security;
alter table public.biz_facilities enable row level security;
