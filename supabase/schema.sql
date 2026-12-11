-- Founder Wars: scoreboard and saved games.
-- Paste all of this into the Supabase SQL Editor and press Run.
-- Players never talk to Supabase directly. The site's /api addresses on Vercel pass requests along.

create table public.founder_wars_scores (
  id         bigint generated always as identity primary key,
  game       text   not null default 'main' check (game ~ '^[a-z0-9-]{1,40}$'),
  initials   text   not null check (initials ~ '^[A-Z]{3}$'),
  score      bigint not null check (score between 0 and 1000000000),
  founder    text   not null check (founder in ('stan','lat','drop','vibe','com')),
  created_at timestamptz not null default now()
);
create index founder_wars_scores_game on public.founder_wars_scores (game, score desc);

-- A whole game, saved as one row.
create table public.founder_wars_stories (
  slug       text primary key check (slug ~ '^[a-z0-9-]{1,40}$'),
  data       jsonb not null check (jsonb_typeof(data) = 'object'),
  updated_at timestamptz not null default now()
);

alter table public.founder_wars_scores  enable row level security;
alter table public.founder_wars_stories enable row level security;

-- Players can read both tables and add a score. They can't change or delete anything.
revoke all on public.founder_wars_scores, public.founder_wars_stories from anon, authenticated;
grant select (game, initials, score, founder), insert (game, initials, score, founder) on public.founder_wars_scores to anon;
grant select on public.founder_wars_stories to anon;

create policy "anyone can read scores"  on public.founder_wars_scores  for select to anon using (true);
create policy "anyone can add a score"  on public.founder_wars_scores  for insert to anon with check (true);
create policy "anyone can read stories" on public.founder_wars_stories for select to anon using (true);

-- An example game stored as one row.
insert into public.founder_wars_stories (slug, data) values ('demo', '{"title":"Demo Game","tagline":"This whole game is one row in a database.","chapters":[{"name":"Start","steps":[["go","soma","Meet Pat in South Park"],["scene","soma","pat"],["say","pat","This game is one row in a database."],["collect",5,45,"Grab five jobs","Job",{"cash":60,"users":10}],["end","You made it",1000,"You still have a laptop."]]}]}')
on conflict (slug) do nothing;
