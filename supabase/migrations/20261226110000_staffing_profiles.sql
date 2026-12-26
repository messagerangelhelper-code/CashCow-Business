-- Staffing connector for any profession: the agency's staffing type and its own job titles/documents.
alter table public.biz_accounts add column if not exists staffing_profile text not null default 'nursing';
alter table public.biz_accounts add column if not exists custom_roles jsonb not null default '{}'::jsonb;  -- {"Role": ["Doc", ...]}
