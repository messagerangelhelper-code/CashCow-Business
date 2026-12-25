-- Home care (non-medical) module: clients with care tasks and family contact, visits (shifts with a client),
-- and visit logs from check-in/check-out at the client's home. Not for Medicare/Medicaid agencies;
-- no diagnoses or medical records are stored.
create table if not exists public.biz_care_clients (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  address text not null default '',
  phone text not null default '',
  family_name text not null default '',
  family_email text not null default '',
  family_phone text not null default '',
  tasks jsonb not null default '[]'::jsonb,
  notes text not null default '',
  hourly_rate integer not null default 0,
  preferred_staff_id uuid references public.biz_staff(id) on delete set null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists biz_care_clients_owner on public.biz_care_clients (owner_id);

alter table public.biz_shifts add column if not exists client_id uuid references public.biz_care_clients(id) on delete cascade;

create table if not exists public.biz_visits (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  shift_id uuid not null unique references public.biz_shifts(id) on delete cascade,
  client_id uuid not null references public.biz_care_clients(id) on delete cascade,
  staff_id uuid not null references public.biz_staff(id) on delete cascade,
  in_at timestamptz not null,
  out_at timestamptz,
  in_lat double precision, in_lng double precision,
  out_lat double precision, out_lng double precision,
  tasks_done jsonb not null default '[]'::jsonb,
  note text not null default '',
  family_notified boolean not null default false,
  billed boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists biz_visits_owner_in on public.biz_visits (owner_id, in_at desc);
create index if not exists biz_visits_client on public.biz_visits (client_id, in_at desc);

alter table public.biz_care_clients enable row level security;
alter table public.biz_visits enable row level security;
alter table public.biz_accounts add column if not exists timezone text not null default 'America/Chicago';
