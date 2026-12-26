-- Match workers to shifts by distance: ZIP codes (with their map point) for workers, applicants and clients.
alter table public.biz_staff add column if not exists zip text not null default '';
alter table public.biz_staff add column if not exists lat double precision;
alter table public.biz_staff add column if not exists lng double precision;
alter table public.biz_staff add column if not exists travel_miles integer not null default 25;
alter table public.biz_applicants add column if not exists zip text not null default '';
alter table public.biz_applicants add column if not exists travel_miles integer not null default 25;
alter table public.biz_facilities add column if not exists zip text not null default '';
alter table public.biz_facilities add column if not exists lat double precision;
alter table public.biz_facilities add column if not exists lng double precision;
