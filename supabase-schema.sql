-- Execute no Supabase > SQL Editor.
create table if not exists public.products (
 id uuid primary key default gen_random_uuid(),
 name text not null, brand text, barcode text, category text not null,
 subcategory text, price numeric(10,2) not null check(price>=0),
 old_price numeric(10,2), stock integer not null default 0,
 image_url text, active boolean not null default true,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.products enable row level security;
drop policy if exists "Produtos publicados visíveis publicamente" on public.products;
create policy "Produtos publicados visíveis publicamente" on public.products
for select to anon, authenticated using(active=true);
drop policy if exists "Usuários autenticados gerenciam produtos" on public.products;
create policy "Usuários autenticados gerenciam produtos" on public.products
for all to authenticated using(true) with check(true);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('product-images','product-images',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict(id) do update set public=true;
drop policy if exists "Fotos públicas" on storage.objects;
create policy "Fotos públicas" on storage.objects for select to anon,authenticated using(bucket_id='product-images');
drop policy if exists "Upload autenticado" on storage.objects;
create policy "Upload autenticado" on storage.objects for insert to authenticated with check(bucket_id='product-images');
drop policy if exists "Atualização autenticada" on storage.objects;
create policy "Atualização autenticada" on storage.objects for update to authenticated using(bucket_id='product-images') with check(bucket_id='product-images');
drop policy if exists "Exclusão autenticada" on storage.objects;
create policy "Exclusão autenticada" on storage.objects for delete to authenticated using(bucket_id='product-images');
