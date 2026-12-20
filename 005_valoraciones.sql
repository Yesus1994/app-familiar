-- App familiar: valoración de recetas (👍 / 👎)
-- Ejecutar una sola vez en Supabase > SQL Editor (después de 001 a 004).
-- Se puede volver a ejecutar sin romper nada.
-- 1 = os gusta (sale más en el menú propuesto), 0 = normal, -1 = no gusta (no sale en el menú propuesto).
alter table public.recipes
  add column if not exists rating smallint not null default 0 check (rating between -1 and 1);
