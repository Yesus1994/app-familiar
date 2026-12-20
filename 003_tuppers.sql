-- App familiar: tuppers del congelador
-- Ejecutar una sola vez en Supabase > SQL Editor (después de 001 y 002).

create table public.tuppers (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  recipe_id uuid references public.recipes(id) on delete set null,
  name text not null,
  portions integer not null default 1 check (portions >= 0),
  frozen_on date not null default current_date,
  created_at timestamptz not null default now()
);
create index on public.tuppers (household_id);

alter table public.tuppers enable row level security;

create policy "tuppers del hogar" on public.tuppers
  for all to authenticated
  using (public.is_member(household_id))
  with check (public.is_member(household_id));

revoke all on public.tuppers from anon, authenticated;
grant select, insert, update, delete on public.tuppers to authenticated;
