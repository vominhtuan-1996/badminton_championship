-- ─────────────────────────────────────────────────────────────────────────────
-- Open Smash Championship — Initial Schema
-- System Diagram v1.0  (TBL-01 → TBL-08)
-- ─────────────────────────────────────────────────────────────────────────────

-- ── Enums ────────────────────────────────────────────────────────────────────
create type user_provider  as enum ('email', 'apple', 'google', 'microsoft');
create type user_role      as enum ('fan', 'admin', 'broadcast');
create type handedness     as enum ('L', 'R');
create type discipline     as enum ('MS', 'WS', 'MD', 'WD', 'XD');
create type match_round    as enum ('R128','R64','R32','R16','QF','SF','F','BF');
create type match_status   as enum ('scheduled', 'live', 'completed', 'postponed', 'cancelled');
create type ticket_tier    as enum ('A','B','C','D','E');
create type official_role  as enum ('umpire', 'service_judge', 'tech_support');
create type notif_kind     as enum ('match_reminder', 'result_update', 'schedule_change');

-- ── TBL-01: User ─────────────────────────────────────────────────────────────
create table if not exists "user" (
  id           uuid primary key default gen_random_uuid(),
  email        text not null unique,
  display_name text not null,
  provider     user_provider not null default 'email',
  role         user_role     not null default 'fan',
  created_at   timestamptz   not null default now()
);

-- ── TBL-02: Player ───────────────────────────────────────────────────────────
create table if not exists player (
  id           uuid primary key default gen_random_uuid(),
  full_name    text    not null,
  country      char(3) not null,  -- ISO-3
  seed         integer not null,
  world_rank   integer not null,
  handedness   handedness not null default 'R',
  age          integer not null
);

-- ── TBL-04: Court (defined before Match for FK) ──────────────────────────────
create table if not exists court (
  id         uuid primary key default gen_random_uuid(),
  name       text    not null unique,
  capacity   integer not null,
  is_centre  boolean not null default false
);

-- ── TBL-06: Official ─────────────────────────────────────────────────────────
create table if not exists official (
  id            uuid primary key default gen_random_uuid(),
  full_name     text          not null,
  role          official_role not null,
  certification text          not null
);

-- ── TBL-03: Match ────────────────────────────────────────────────────────────
create table if not exists match (
  id            uuid primary key default gen_random_uuid(),
  player_a_id   uuid         not null references player(id),
  player_b_id   uuid         not null references player(id),
  discipline    discipline   not null,
  round         match_round  not null,
  court_id      uuid         not null references court(id),
  scheduled_at  timestamptz  not null,
  best_of       integer      not null default 3 check (best_of in (3,5)),
  status        match_status not null default 'scheduled',
  official_id   uuid         references official(id),
  constraint different_players check (player_a_id <> player_b_id)
);

-- ── TBL-05: Ticket ───────────────────────────────────────────────────────────
create table if not exists ticket (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid        not null references "user"(id),
  tier        ticket_tier not null,
  valid_dates date[]      not null,
  court_id    uuid        references court(id),
  seat        text        not null,
  price_usd   numeric(10,2) not null,
  qr_code     text        not null unique
);

-- ── TBL-07: Notification ─────────────────────────────────────────────────────
create table if not exists notification (
  id        uuid primary key default gen_random_uuid(),
  user_id   uuid       not null references "user"(id),
  match_id  uuid       not null references match(id),
  kind      notif_kind not null,
  sent_at   timestamptz not null default now()
);

-- ── TBL-08: Follow (composite PK) ────────────────────────────────────────────
create table if not exists follow (
  user_id    uuid not null references "user"(id),
  player_id  uuid not null references player(id),
  created_at timestamptz not null default now(),
  primary key (user_id, player_id)
);

-- ── Indexes ──────────────────────────────────────────────────────────────────
create index on match(scheduled_at);
create index on match(status);
create index on match(court_id, scheduled_at);
create index on notification(user_id);
create index on follow(player_id);
create index on ticket(user_id);
