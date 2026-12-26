-- Nurse staffing connector: facility portal, nurse sign-up, and shift alerts.
-- Server-only tables (RLS on, no policies); the API uses the service key.

-- Nurse email (for shift alerts) and a private key for one-tap claim links in those emails.
alter table public.biz_staff add column if not exists email text not null default '';
alter table public.biz_staff add column if not exists alert_key text;

-- Link nurses use to apply to an agency.
alter table public.biz_accounts add column if not exists join_token text;
create unique index if not exists biz_accounts_join_token on public.biz_accounts (join_token) where join_token is not null;

-- Private link each facility uses to request shifts and see who's coming.
alter table public.biz_facilities add column if not exists portal_token text;
create unique index if not exists biz_facilities_portal_token on public.biz_facilities (portal_token) where portal_token is not null;

-- Who asked for a shift, and when nurses were alerted about it.
alter table public.biz_shifts add column if not exists requested_by text not null default '';
alter table public.biz_shifts add column if not exists alerted_at timestamptz;

-- Nurse applications from the join link, waiting for the agency to approve.
create table if not exists public.biz_applicants (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  email text not null default '',
  phone text not null default '',
  role text not null default '',
  docs jsonb not null default '[]'::jsonb,     -- [{kind, number, state, expires_on, photo}]
  note text not null default '',
  status text not null default 'new' check (status in ('new', 'approved', 'declined')),
  staff_id uuid references public.biz_staff(id) on delete set null,
  created_at timestamptz not null default now()
);
create index if not exists biz_applicants_owner on public.biz_applicants (owner_id, status);
alter table public.biz_applicants enable row level security;
