-- App familiar: mejoras (cantidades, despensa, batch cooking y tiempo real)
-- Ejecutar una sola vez en Supabase > SQL Editor (después de 001, 002 y 003).
-- Se puede volver a ejecutar sin romper nada.

-- 1) Recetas: raciones y minutos de cocina (para batch cooking)
alter table public.recipes
  add column if not exists servings integer not null default 4,
  add column if not exists minutes integer;

-- 2) Lista de la compra: cantidad y unidad
alter table public.shopping_items
  add column if not exists amount numeric,
  add column if not exists unit text;

-- 3) Despensa
create table if not exists public.pantry_items (
  id uuid primary key default gen_random_uuid(),
  household_id uuid not null references public.households(id) on delete cascade,
  name text not null,
  amount numeric,
  unit text,
  created_at timestamptz not null default now()
);
create index if not exists pantry_items_household_idx on public.pantry_items (household_id);

alter table public.pantry_items enable row level security;

drop policy if exists "despensa del hogar" on public.pantry_items;
create policy "despensa del hogar" on public.pantry_items
  for all to authenticated
  using (public.is_member(household_id))
  with check (public.is_member(household_id));

revoke all on public.pantry_items from anon, authenticated;
grant select, insert, update, delete on public.pantry_items to authenticated;

-- 4) Cantidades para las 8 recetas de ejemplo
--    Solo cambia las que siguen exactamente como se cargaron (no toca tus cambios).
update public.recipes set minutes = 60, ingredients = '300 g lentejas, 1 cebolla, 1 zanahoria, 1 pimiento verde, 2 dientes ajo, 1 cucharadita pimentón, 1 hoja laurel, 2 cucharadas aceite'
 where name = 'Lentejas estofadas' and ingredients = 'lentejas, cebolla, zanahoria, pimiento, ajo, pimentón, laurel, aceite';
update public.recipes set minutes = 40, ingredients = '2 botes garbanzos cocidos, 300 g espinacas, 1 cebolla, 2 dientes ajo, 1 cucharadita pimentón, 1 cucharadita comino, 2 huevos'
 where name = 'Potaje de garbanzos con espinacas' and ingredients = 'garbanzos, espinacas, cebolla, ajo, pimentón, comino, huevo duro';
update public.recipes set minutes = 90, ingredients = '400 g alubias blancas, 1 puerro, 1 zanahoria, 2 patatas, 1 pimiento verde, 2 dientes ajo, 1 hoja laurel'
 where name = 'Alubias blancas con verduras' and ingredients = 'alubias blancas, puerro, zanahoria, patata, pimiento, ajo, laurel';
update public.recipes set minutes = 150, ingredients = '400 g garbanzos, 2 muslos pollo, 300 g ternera para caldo, 1 chorizo, 3 patatas, 2 zanahorias, 0.5 repollo, 100 g fideos'
 where name = 'Cocido madrileño (versión suave)' and ingredients = 'garbanzos, pollo, ternera para caldo, chorizo, patata, zanahoria, repollo, fideos';
update public.recipes set minutes = 45, ingredients = '4 patatas, 400 g bacalao desalado, 1 cebolla, 1 pimiento verde, 2 dientes ajo, 1 cucharadita pimentón, 1 hoja laurel'
 where name = 'Guiso de patatas con bacalao' and ingredients = 'patatas, bacalao desalado, cebolla, pimiento, ajo, pimentón, laurel';
update public.recipes set minutes = 40, ingredients = '1 kg calabaza, 1 puerro, 1 patata, 1 zanahoria, 750 ml caldo de verduras, 2 cucharadas aceite'
 where name = 'Crema de calabaza' and ingredients = 'calabaza, puerro, patata, zanahoria, caldo de verduras, aceite';
update public.recipes set minutes = 45, ingredients = '8 muslos pollo, 6 dientes ajo, 150 ml vino blanco, 320 g arroz, 1 manojo perejil'
 where name = 'Pollo al ajillo con arroz' and ingredients = 'muslos de pollo, ajo, vino blanco, arroz, perejil';
update public.recipes set minutes = 30, ingredients = '400 g macarrones, 800 g tomate triturado, 1 cebolla, 4 huevos'
 where name = 'Macarrones con tomate y huevo' and ingredients = 'macarrones, tomate triturado, cebolla, huevos';

-- 5) Tiempo real: avisar a la app cuando el otro cambia algo
do $$
declare t text;
begin
  foreach t in array array['recipes','menu_entries','shopping_items','tuppers','pantry_items'] loop
    begin
      execute format('alter publication supabase_realtime add table public.%I', t);
    exception when duplicate_object then null;
    end;
  end loop;
end $$;
