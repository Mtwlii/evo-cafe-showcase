-- Simplified, illustrative excerpt written for the public showcase.
-- It sketches the shape of the production data model; it is not production DDL.

create table menu_categories (
  id          bigint generated always as identity primary key,
  name_ar     text not null,
  sort_order  int  not null default 0,
  is_hidden   boolean not null default false
);

create table menu_items (
  id           bigint generated always as identity primary key,
  category_id  bigint not null references menu_categories(id),
  name_ar      text not null,
  description  text,
  price        numeric(10,2) not null check (price >= 0),
  is_available boolean not null default true,
  is_featured  boolean not null default false
);

-- A PlayStation room session is billed per time segment, so switching
-- single/duo or VIP mid-session never reprices time already played.
create table room_sessions (
  id          bigint generated always as identity primary key,
  room_id     bigint not null,
  started_at  timestamptz not null default now(),
  closed_at   timestamptz,
  status      text not null default 'open'
              check (status in ('open', 'paused', 'closed'))
);

create table session_segments (
  id            bigint generated always as identity primary key,
  session_id    bigint not null references room_sessions(id),
  rate_per_min  numeric(10,4) not null,
  started_at    timestamptz not null default now(),
  ended_at      timestamptz
);

-- Voided items stay on the bill, struck through, with a required reason.
create table session_items (
  id           bigint generated always as identity primary key,
  session_id   bigint not null references room_sessions(id),
  item_id      bigint references menu_items(id),
  qty          int not null check (qty > 0),
  unit_price   numeric(10,2) not null,
  voided_at    timestamptz,
  void_reason  text,
  check (voided_at is null or void_reason is not null)
);

-- Row-level security: the menu is public-read; writes are staff-only.
alter table menu_items enable row level security;

create policy "menu is public read"
  on menu_items for select
  using (true);

create policy "staff can write menu"
  on menu_items for all
  using (exists (
    select 1 from staff_roles
    where staff_roles.email = auth.jwt() ->> 'email'
  ));
