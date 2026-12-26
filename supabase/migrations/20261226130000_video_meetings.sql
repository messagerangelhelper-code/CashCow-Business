-- Built-in video calls: each meeting has a private link token. Server-only (RLS on, no policies).
create table if not exists public.biz_meetings (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  token text not null unique,
  title text not null default '',
  guest_name text not null default '',
  guest_email text not null default '',
  provider text not null default 'p2p' check (provider in ('p2p', 'daily')),
  room_url text not null default '',
  expires_at timestamptz not null,
  created_at timestamptz not null default now()
);
create index if not exists biz_meetings_owner on public.biz_meetings (owner_id, created_at desc);
alter table public.biz_meetings enable row level security;
