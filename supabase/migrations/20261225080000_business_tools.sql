-- CashCow Business tools: review booster, daily checklists, social posts, receipt scanner,
-- plus the private "business" storage bucket for checklist and receipt photos.
alter table public.biz_accounts add column if not exists google_review_url text not null default '';
alter table public.biz_accounts add column if not exists yelp_review_url text not null default '';
alter table public.biz_accounts add column if not exists facebook_review_url text not null default '';
alter table public.biz_accounts add column if not exists auto_review boolean not null default false;

create table if not exists public.biz_reviews (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  customer_id uuid references public.biz_customers(id) on delete set null,
  name text not null default '',
  email text not null default '',
  token text not null unique,
  rating smallint check (rating between 1 and 5),
  feedback text not null default '',
  clicked boolean not null default false,
  sent_at timestamptz not null default now(),
  rated_at timestamptz
);
create index if not exists biz_reviews_owner on public.biz_reviews (owner_id, sent_at desc);

create table if not exists public.biz_checklists (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  items jsonb not null default '[]'::jsonb,
  photo_items jsonb not null default '[]'::jsonb,
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists biz_checklists_owner on public.biz_checklists (owner_id);

create table if not exists public.biz_checklist_runs (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  checklist_id uuid not null references public.biz_checklists(id) on delete cascade,
  run_date date not null,
  done jsonb not null default '{}'::jsonb,
  completed_at timestamptz,
  unique (checklist_id, run_date)
);
create index if not exists biz_checklist_runs_owner_day on public.biz_checklist_runs (owner_id, run_date);

create table if not exists public.biz_posts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  topic text not null default '',
  posts jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists biz_posts_owner on public.biz_posts (owner_id, created_at desc);

create table if not exists public.biz_receipts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  photo text not null,
  vendor text not null default '',
  receipt_date date not null default current_date,
  total integer not null default 0,
  tax integer not null default 0,
  category text not null default 'Other',
  note text not null default '',
  read_ok boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists biz_receipts_owner_date on public.biz_receipts (owner_id, receipt_date desc);

alter table public.biz_reviews enable row level security;
alter table public.biz_checklists enable row level security;
alter table public.biz_checklist_runs enable row level security;
alter table public.biz_posts enable row level security;
alter table public.biz_receipts enable row level security;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('business', 'business', false, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;
