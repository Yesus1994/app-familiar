-- App familiar: lista de la compra compartida
-- Ejecutar una sola vez en Supabase > SQL Editor (después de 001_schema.sql).

create table public.shopping_items (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  store text not null default 'Mercadona' check (store in ('Mercadona','Lidl','Otro')),
  checked boolean not null default false,
  created_at timestamptz not null default now()
);
create index on public.shopping_items (household_id);

alter table public.shopping_items enable row level security;

create policy "compra del hogar" on public.shopping_items
  for all to authenticated
  using (public.is_member(household_id))
  with check (public.is_member(household_id));

revoke all on public.shopping_items from anon, authenticated;
grant select, insert, update, delete on public.shopping_items to authenticated;
