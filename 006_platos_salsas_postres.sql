-- App familiar: plato + salsa + postre del día
-- Ejecutar una sola vez en Supabase > SQL Editor (después de 001 a 005).
-- Se puede volver a ejecutar sin romper nada.

-- 1) Tipo de receta: plato, salsa o postre
alter table public.recipes
  add column if not exists course text not null default 'plato';
alter table public.recipes drop constraint if exists recipes_course_check;
alter table public.recipes add constraint recipes_course_check check (course in ('plato','salsa','postre'));

-- 2) El menú admite un postre por día además de comida y cena
alter table public.menu_entries drop constraint if exists menu_entries_meal_check;
alter table public.menu_entries add constraint menu_entries_meal_check check (meal in ('comida','cena','postre'));

-- 3) Platos de Foodtopia cuya salsa ahora va aparte (para no comprar dos veces lo mismo).
--    Solo cambia las recetas que siguen exactamente como se cargaron (no toca tus cambios).
update public.recipes set ingredients = '1 kg patatas, 4 cucharadas aceite' where ingredients = '1 kg patatas, 200 g tomate frito, 1 cucharadita pimentón picante, 4 cucharadas mayonesa';
update public.recipes set ingredients = '1 kg patatas pequeñas' where ingredients = '1 kg patatas pequeñas, 4 dientes ajo, 1 cucharadita comino, 1 cucharadita pimentón picante, 4 cucharadas vinagre, 100 ml aceite';
update public.recipes set ingredients = '2 zanahorias, 1 pepino, 2 ramas apio, 1 pimiento rojo' where ingredients = '2 zanahorias, 1 pepino, 2 ramas apio, 1 pimiento rojo, 200 g queso fresco batido, 1 cucharada miel';
update public.recipes set ingredients = '1 lechuga, 150 g quinoa, 2 tomates, 1 bote pimientos asados' where ingredients = '1 lechuga, 150 g quinoa, 2 tomates, 1 bote pimientos asados, 50 g almendras, 2 dientes ajo, 4 cucharadas aceite, 1 cucharada vinagre';
update public.recipes set ingredients = '400 g tallarines, 50 g queso parmesano rallado' where ingredients = '400 g tallarines, 1 tarro pesto, 50 g queso parmesano rallado';
update public.recipes set ingredients = '300 g pajaritas, 150 g queso de cabra, 200 g tomates cherry' where ingredients = '300 g pajaritas, 1 tarro pesto, 150 g queso de cabra, 200 g tomates cherry';
update public.recipes set ingredients = '600 g pechuga pollo, 1 cucharadita curry en polvo, 300 g arroz' where ingredients = '600 g pechuga pollo, 4 cucharadas crema de cacahuete, 200 ml leche de coco, 3 cucharadas salsa de soja, 1 lima, 1 cucharadita curry en polvo, 300 g arroz';
update public.recipes set ingredients = '300 g arroz, 1 bote garbanzos cocidos, 1 pepino, 2 tomates, 100 g queso feta, 100 g aceitunas negras' where ingredients = '300 g arroz, 1 bote garbanzos cocidos, 2 pepinos, 2 tomates, 100 g queso feta, 100 g aceitunas negras, 2 yogures griegos, 1 diente ajo';
