-- Roach Rush online leaderboard.
-- Run this once in your Supabase project: Dashboard → SQL Editor → New query → paste → Run.

create table if not exists public.roach_scores (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name       text     not null check (char_length(name) between 1 and 16 and name !~ '[<>[:cntrl:]]'),
  score      integer  not null check (score between 0 and 5000000),
  wave       smallint not null check (wave between 1 and 500),
  kills      integer  not null default 0 check (kills between 0 and 100000),
  duration   integer  not null default 0 check (duration between 0 and 86400),
  touch      boolean  not null default false,
  -- the best possible kill is a Queen (3000) at the x4 combo: anything above this per kill is fake
  constraint plausible_score check (score <= (kills + 1) * 12000)
);

create index if not exists roach_scores_score_idx on public.roach_scores (score desc);
create index if not exists roach_scores_created_idx on public.roach_scores (created_at desc);

-- Row Level Security: anyone can read the board and add a score, nobody can edit or delete.
alter table public.roach_scores enable row level security;

drop policy if exists "anyone can read scores" on public.roach_scores;
create policy "anyone can read scores" on public.roach_scores for select to anon using (true);

drop policy if exists "anyone can add a score" on public.roach_scores;
create policy "anyone can add a score" on public.roach_scores for insert to anon with check (true);

-- Column-level grants: the browser can't set id or created_at.
revoke all on public.roach_scores from anon;
grant select on public.roach_scores to anon;
grant insert (name, score, wave, kills, duration, touch) on public.roach_scores to anon;
