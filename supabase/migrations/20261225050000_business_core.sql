-- CashCow Business core: each owner's business profile and Stripe Connect account, the shared
-- customer list, and quotes and invoices. Only the CashCow API (service role) touches these;
-- RLS is on with no policies.

create table if not exists public.biz_accounts (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  email text not null default '',
  business_name text not null default '',
  phone text not null default '',
  address text not null default '',
  logo_url text not null default '',
  payment_note text not null default '',
  stripe_account text,
  charges_enabled boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.biz_customers (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null default '',
  email text not null default '',
  phone text not null default '',
  address text not null default '',
  notes text not null default '',
  source text not null default 'owner',
  created_at timestamptz not null default now()
);
create index if not exists biz_customers_owner on public.biz_customers (owner_id, name);

create table if not exists public.biz_documents (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  customer_id uuid references public.biz_customers(id) on delete set null,
  kind text not null check (kind in ('quote', 'invoice')),
  number text not null,
  status text not null default 'draft' check (status in ('draft', 'sent', 'accepted', 'paid', 'void')),
  customer_name text not null default '',
  customer_email text not null default '',
  customer_phone text not null default '',
  customer_address text not null default '',
  items jsonb not null default '[]'::jsonb,
  tax_rate numeric(5, 2) not null default 0,
  subtotal integer not null default 0,
  tax integer not null default 0,
  total integer not null default 0,
  notes text not null default '',
  due_date date,
  public_token text not null unique,
  stripe_session text,
  from_quote uuid references public.biz_documents(id) on delete set null,
  sent_at timestamptz,
  accepted_at timestamptz,
  paid_at timestamptz,
  paid_how text,
  reminders integer not null default 0,
  last_reminder_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists biz_documents_owner on public.biz_documents (owner_id, created_at desc);
create index if not exists biz_documents_overdue on public.biz_documents (due_date) where kind = 'invoice' and status = 'sent';

alter table public.biz_accounts enable row level security;
alter table public.biz_customers enable row level security;
alter table public.biz_documents enable row level security;
