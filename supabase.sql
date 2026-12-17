-- Sounding leaderboard: run this once in your Supabase project (SQL Editor > New query > paste > Run).
-- One row per player. Every visitor can read the board; each browser (signed in anonymously) can only
-- create or change its own row. You can delete rows yourself in the Table Editor.

create table if not exists public.players (
  id uuid primary key references auth.users (id) on delete cascade,
  name text not null check (char_length(name) between 2 and 20),
  endless jsonb,            -- best normal endless dive: {d: metres, n: prompts, z: zone}
  calm jsonb,               -- best calm-breathing endless dive, same shape
  daily jsonb not null default '{}'::jsonb,   -- {"2026-12-17": {pts, emo}}: first daily dive of each day
  at bigint,
  updated_at timestamptz not null default now(),
  -- sanity limits so a tampered request can't post absurd scores
  constraint endless_depth check (endless is null or ((endless->>'d')::numeric between 0 and 20000)),
  constraint calm_depth check (calm is null or ((calm->>'d')::numeric between 0 and 20000)),
  constraint daily_points check (not jsonb_path_exists(daily, '$.* ? (@.pts < 0 || @.pts > 700)')),
  constraint daily_size check (pg_column_size(daily) < 6000)
);

alter table public.players enable row level security;

drop policy if exists "anyone can read the board" on public.players;
create policy "anyone can read the board" on public.players
  for select to anon, authenticated using (true);

drop policy if exists "players add their own row" on public.players;
create policy "players add their own row" on public.players
  for insert to authenticated with check (auth.uid() = id);

drop policy if exists "players update their own row" on public.players;
create policy "players update their own row" on public.players
  for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

-- keep updated_at current
create or replace function public.players_touch() returns trigger language plpgsql as $$
begin new.updated_at := now(); return new; end $$;
drop trigger if exists players_touch on public.players;
create trigger players_touch before update on public.players for each row execute function public.players_touch();
