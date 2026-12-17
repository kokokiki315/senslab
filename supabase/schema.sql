-- Roach Rush online leaderboard.
-- Run this in your Supabase project: Dashboard → SQL Editor → New query → paste → Run.
-- Safe to run again: it also upgrades a table made by an older version of this file.

create table if not exists public.roach_scores (
  id         bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  name       text     not null,
  score      integer  not null,
  wave       smallint not null,
  kills      integer  not null default 0,
  duration   integer  not null default 0,
  touch      boolean  not null default false
);

-- the player's setup: game (cs2, val, apex... or 'touch'), in-game sensitivity, mouse DPI, cm per 360°
alter table public.roach_scores add column if not exists game  text;
alter table public.roach_scores add column if not exists sens  real;
alter table public.roach_scores add column if not exists dpi   integer;
alter table public.roach_scores add column if not exists cm360 real;

-- sanity checks: throw out junk and impossible scores
alter table public.roach_scores drop constraint if exists roach_scores_valid;
alter table public.roach_scores add constraint roach_scores_valid check (
      char_length(name) between 1 and 16 and name !~ '[<>[:cntrl:]]'
  and score between 0 and 5000000
  and wave between 1 and 500
  and kills between 0 and 100000
  and duration between 0 and 86400
  -- the best possible kill is a Queen (3000) at the x4 combo
  and score <= (kills + 1) * 12000
  and (game is null or game in ('cs2','val','apex','ow2','fn','cod','d2','tf2','qc','mf','touch'))
  and (sens  is null or sens  between 0 and 10000)
  and (dpi   is null or dpi   between 50 and 64000)
  and (cm360 is null or cm360 between 0 and 2000)
);

create index if not exists roach_scores_score_idx   on public.roach_scores (score desc);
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
grant insert (name, score, wave, kills, duration, touch, game, sens, dpi, cm360) on public.roach_scores to anon;

-- ---------------------------------------------------------------------------
-- Progress backups: a player's achievements, best runs and settings saved under
-- a short random code like ROACH-7KF2-QX9D. No accounts and no personal data.
-- The browser can't read or list the table: it can only call the two functions
-- below, so a backup can only be fetched by someone who knows its code.
-- ---------------------------------------------------------------------------
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.roach_backups (
  code       text primary key,
  data       jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.roach_backups enable row level security;
revoke all on public.roach_backups from anon, authenticated;

-- Save progress. Pass the player's existing code to update it, or null for a new code.
create or replace function public.roach_backup(p_code text, p_data jsonb) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare
  abc constant text := '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  c text; b bytea; i int;
begin
  if p_data is null or jsonb_typeof(p_data) <> 'object' or pg_column_size(p_data) > 16000 then
    raise exception 'invalid backup data';
  end if;
  c := upper(p_code);
  if c is not null and exists (select 1 from roach_backups where code = c) then
    update roach_backups set data = p_data, updated_at = now() where code = c;
    return c;
  end if;
  loop
    b := gen_random_bytes(8);
    c := 'ROACH-';
    for i in 0..7 loop
      c := c || substr(abc, 1 + get_byte(b, i) % 32, 1);
      if i = 3 then c := c || '-'; end if;
    end loop;
    exit when not exists (select 1 from roach_backups where code = c);
  end loop;
  insert into roach_backups (code, data) values (c, p_data);
  return c;
end $$;

-- Restore progress from a code. Returns null when the code doesn't exist.
create or replace function public.roach_restore(p_code text) returns jsonb
language sql stable security definer set search_path = public as $$
  select data from roach_backups where code = upper(trim(p_code));
$$;

revoke all on function public.roach_backup(text, jsonb) from public;
revoke all on function public.roach_restore(text) from public;
grant execute on function public.roach_backup(text, jsonb) to anon, authenticated;
grant execute on function public.roach_restore(text) to anon, authenticated;

-- make the new table and functions visible to the website right away
notify pgrst, 'reload schema';
