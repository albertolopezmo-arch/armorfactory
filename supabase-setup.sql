-- ARMOUR FACTORY · CONFIGURACIÓN DE SUPABASE
-- Ejecutar una sola vez en Supabase > SQL Editor.
-- Antes de ejecutar, sustituye ADMIN_EMAIL_AQUI por el correo del administrador.

create schema if not exists private;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  price numeric(10,2) not null default 0 check (price >= 0),
  category text not null check (category in ('casco','armadura','prop')),
  status text not null default 'draft' check (status in ('active','draft')),
  stock integer not null default 0 check (stock >= 0),
  lead_time text not null default 'A consultar',
  description text not null default '',
  image_url text not null default '',
  featured boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists private.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.products enable row level security;
alter table private.admin_users enable row level security;

create or replace function private.is_armour_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from private.admin_users a
    where a.user_id = (select auth.uid())
  );
$$;

revoke all on function private.is_armour_admin() from public;
grant usage on schema private to authenticated;
grant execute on function private.is_armour_admin() to authenticated;
grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;

create policy "Catalogo publico activo"
on public.products for select
to anon
using (status = 'active');

create policy "Administrador lee todo"
on public.products for select
to authenticated
using ((select private.is_armour_admin()));

create policy "Administrador crea productos"
on public.products for insert
to authenticated
with check ((select private.is_armour_admin()));

create policy "Administrador actualiza productos"
on public.products for update
to authenticated
using ((select private.is_armour_admin()))
with check ((select private.is_armour_admin()));

create policy "Administrador elimina productos"
on public.products for delete
to authenticated
using ((select private.is_armour_admin()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images','product-images',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true, file_size_limit=5242880,
allowed_mime_types=array['image/jpeg','image/png','image/webp'];

create policy "Administrador sube imagenes"
on storage.objects for insert to authenticated
with check (bucket_id='product-images' and (select private.is_armour_admin()));

create policy "Administrador elimina imagenes"
on storage.objects for delete to authenticated
using (bucket_id='product-images' and (select private.is_armour_admin()));

-- El usuario debe existir primero en Authentication > Users.
insert into private.admin_users (user_id)
select id from auth.users where email = 'ADMIN_EMAIL_AQUI'
on conflict (user_id) do nothing;

insert into public.products (name,price,category,status,stock,lead_time,description,image_url,featured) values
('Casco Imperial',349,'casco','active',2,'4–6 semanas','Casco artesanal con acabado blanco de alto brillo, interior acolchado y visor oscuro.','/uploads/stormtrooper.webp',true),
('Casco Reconocimiento',329,'casco','active',1,'5–7 semanas','Diseño ligero inspirado en unidades de reconocimiento, pintado y envejecido a mano.','/uploads/scout-trooper.webp',false),
('Casco Shadow Ops',379,'casco','active',0,'6–8 semanas','Acabado negro brillante y visor ahumado para una presencia imponente.','/uploads/shadow-stormtrooper.webp',false),
('Armadura de Patrulla',1490,'armadura','active',1,'10–12 semanas','Conjunto completo con acabado envejecido, hombrera y ajustes personalizados.','/uploads/sandtrooper.webp',true),
('Equipo Piloto Imperial',1190,'armadura','active',1,'8–10 semanas','Traje, casco y equipo de respiración con detalles realizados en el taller.','/uploads/piloto-tie.webp',false),
('Prop Personalizado',0,'prop','active',99,'A consultar','Convertimos tus referencias en una pieza única. Precio según diseño y acabados.','',false);

