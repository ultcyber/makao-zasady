-- Makao rule-choice statistics.
-- Paste all of it into Supabase: SQL Editor → New query → Run.
-- The site can only INSERT rows. It cannot read, update or delete them.

create table if not exists public.rule_choices (
  id             bigint generated always as identity primary key,
  created_at     timestamptz not null default now(),
  base_disabled  text[]      not null default '{}',  -- unchecked base rules (ids)
  variations     jsonb       not null,               -- {"vstart": true, "v23": false, ...}
  settings       jsonb       not null                -- {"cards":"5","decks":"1","end":"first","empty":"shuffle"}
);

alter table public.rule_choices enable row level security;

-- Insert only, with basic junk protection (size and types).
drop policy if exists "anon can insert" on public.rule_choices;
create policy "anon can insert" on public.rule_choices
  for insert to anon
  with check (
    jsonb_typeof(variations) = 'object'
    and jsonb_typeof(settings) = 'object'
    and octet_length(variations::text) < 4000
    and octet_length(settings::text) < 500
    and coalesce(array_length(base_disabled, 1), 0) <= 50
  );

grant insert on public.rule_choices to anon;
revoke select, update, delete on public.rule_choices from anon;
