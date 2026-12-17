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
