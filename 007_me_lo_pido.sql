-- App familiar: "me lo pido" (quién se lleva o piensa comer cada plato del menú)
-- Ejecutar una sola vez en Supabase > SQL Editor. Se puede repetir sin romper nada.

create table if not exists public.pedidos (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  day smallint not null check (day between 0 and 6),
  meal text not null,
  user_id uuid not null default auth.uid(),
  nombre text not null default '',
  created_at timestamptz not null default now(),
  unique (household_id, day, meal, user_id)
);
create index if not exists pedidos_household_idx on public.pedidos (household_id);

alter table public.pedidos enable row level security;

drop policy if exists "pedidos del hogar" on public.pedidos;
create policy "pedidos del hogar" on public.pedidos
  for all to authenticated
  using (public.is_member(household_id))
  with check (public.is_member(household_id));

revoke all on public.pedidos from anon, authenticated;
grant select, insert, update, delete on public.pedidos to authenticated;

do $$ begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='pedidos') then
    alter publication supabase_realtime add table public.pedidos;
  end if;
end $$;
