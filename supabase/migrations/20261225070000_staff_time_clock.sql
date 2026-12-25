-- CashCow Business staff scheduler and time clock: staff (with a clock-in PIN), shifts, and clock punches.
alter table public.biz_accounts add column if not exists clock_token text not null default replace(gen_random_uuid()::text, '-', '');

create table if not exists public.biz_staff (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  phone text not null default '',
  role text not null default '',
  pin_hash text not null,
  hourly_rate integer not null default 0,      -- cents
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists biz_staff_owner on public.biz_staff (owner_id);

create table if not exists public.biz_shifts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  staff_id uuid not null references public.biz_staff(id) on delete cascade,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  note text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists biz_shifts_owner_start on public.biz_shifts (owner_id, starts_at);

create table if not exists public.biz_punches (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  staff_id uuid not null references public.biz_staff(id) on delete cascade,
  in_at timestamptz not null,
  out_at timestamptz,
  in_lat double precision, in_lng double precision,
  out_lat double precision, out_lng double precision,
  edited boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists biz_punches_owner_in on public.biz_punches (owner_id, in_at desc);
create index if not exists biz_punches_open on public.biz_punches (staff_id) where out_at is null;

alter table public.biz_staff enable row level security;
alter table public.biz_shifts enable row level security;
alter table public.biz_punches enable row level security;
