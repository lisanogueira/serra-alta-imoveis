-- Serra Alta Imperial Imóveis: catálogo, ofertas, fotos e acesso administrativo.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  created_by text not null default 'manual bootstrap'
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists(select 1 from public.admin_users a where a.user_id = (select auth.uid()));
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

create table if not exists public.property_types (
  id uuid primary key default gen_random_uuid(),
  segment text not null check (segment in ('residential','commercial','rural')),
  name text not null,
  active boolean not null default true,
  unique(segment,name)
);
insert into public.property_types(segment,name) values
 ('residential','Casa'),('residential','Apartamento'),('residential','Cobertura'),('residential','Terreno'),
 ('commercial','Sala'),('commercial','Loja'),('commercial','Galpão'),('commercial','Prédio'),
 ('rural','Fazenda'),('rural','Sítio'),('rural','Área rural'),('rural','Instalação agroindustrial')
on conflict do nothing;

create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  code bigint unique,
  slug text not null unique,
  title text not null check (length(title) between 3 and 160),
  description text not null default '',
  country text not null default 'Brasil',
  region text,
  city text not null,
  neighborhood text,
  public_address text,
  segment text not null check (segment in ('residential','commercial','rural')),
  property_type text not null,
  area numeric(16,2) check (area is null or area >= 0),
  area_unit text check (area_unit is null or area_unit in ('m²','ha')),
  bedrooms integer check (bedrooms is null or bedrooms >= 0),
  bathrooms integer check (bathrooms is null or bathrooms >= 0),
  parking_spaces integer check (parking_spaces is null or parking_spaces >= 0),
  status text not null default 'draft' check (status in ('draft','published','archived')),
  availability text not null default 'available' check (availability in ('available','reserved','sold','rented')),
  featured boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (segment='residential' or bedrooms is null)
);
create sequence if not exists public.property_code_seq start 100001;
alter table public.properties alter column code set default nextval('public.property_code_seq');
select setval('public.property_code_seq',greatest(coalesce((select max(code) from public.properties),100000),100000));
create index if not exists properties_public_idx on public.properties(status,created_at desc);
create index if not exists properties_search_idx on public.properties using gin(to_tsvector('simple',coalesce(title,'')||' '||coalesce(city,'')||' '||coalesce(region,'')||' '||coalesce(code::text,'')));

create table if not exists public.property_private (
  property_id uuid primary key references public.properties(id) on delete cascade,
  street_address text,
  postal_code text,
  latitude numeric(10,7),
  longitude numeric(10,7),
  internal_notes text
);
create table if not exists public.property_offers (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties(id) on delete cascade,
  purpose text not null check (purpose in ('sale','long_rent','season','lease')),
  price numeric(18,2) check (price is null or price >= 0),
  currency char(3) not null default 'BRL',
  price_on_request boolean not null default false,
  billing_period text,
  contract_months integer check (contract_months is null or contract_months > 0),
  conditions text,
  created_at timestamptz not null default now(),
  unique(property_id,purpose),
  check ((purpose='long_rent') or contract_months is null),
  check (not price_on_request or price is null)
);
create index if not exists offers_search_idx on public.property_offers(purpose,currency,price);
create table if not exists public.property_photos (
  id uuid primary key default gen_random_uuid(),
  property_id uuid not null references public.properties(id) on delete cascade,
  storage_path text not null unique,
  alt text not null check (length(alt) between 1 and 250),
  sort_order integer not null default 0,
  is_cover boolean not null default false,
  created_at timestamptz not null default now()
);
create unique index if not exists one_cover_per_property on public.property_photos(property_id) where is_cover;
create index if not exists photos_order_idx on public.property_photos(property_id,sort_order);
create table if not exists public.tags (
  id uuid primary key default gen_random_uuid(),
  label text not null unique check (length(label) between 1 and 50),
  active boolean not null default true
);
create table if not exists public.property_tags (
  property_id uuid not null references public.properties(id) on delete cascade,
  tag_id uuid not null references public.tags(id) on delete cascade,
  primary key(property_id,tag_id)
);
create table if not exists public.public_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
insert into public.public_settings(key,value) values ('site',jsonb_build_object('brand','Serra Alta Imperial Imóveis','whatsapp','','email','','city','','about','')) on conflict do nothing;

alter table public.admin_users enable row level security;
alter table public.property_types enable row level security;
alter table public.properties enable row level security;
alter table public.property_private enable row level security;
alter table public.property_offers enable row level security;
alter table public.property_photos enable row level security;
alter table public.tags enable row level security;
alter table public.property_tags enable row level security;
alter table public.public_settings enable row level security;

create policy "admins read admin roster" on public.admin_users for select to authenticated using (public.is_admin());
create policy "admins manage property types" on public.property_types for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "public reads active property types" on public.property_types for select to anon,authenticated using (active);
create policy "public reads published properties" on public.properties for select to anon,authenticated using (status='published');
create policy "admins manage properties" on public.properties for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admins manage private property details" on public.property_private for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "public reads offers for published properties" on public.property_offers for select to anon,authenticated using (exists(select 1 from public.properties p where p.id=property_id and p.status='published'));
create policy "admins manage offers" on public.property_offers for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "public reads photos for published properties" on public.property_photos for select to anon,authenticated using (exists(select 1 from public.properties p where p.id=property_id and p.status='published'));
create policy "admins manage photos" on public.property_photos for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "public reads active tags" on public.tags for select to anon,authenticated using (active);
create policy "admins manage tags" on public.tags for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "public reads published property tags" on public.property_tags for select to anon,authenticated using (exists(select 1 from public.properties p where p.id=property_id and p.status='published'));
create policy "admins manage property tags" on public.property_tags for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "public reads site settings" on public.public_settings for select to anon,authenticated using (key='site');
create policy "admins manage public settings" on public.public_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- RLS policies and SQL grants are separate controls. Start by removing broad
-- defaults, then grant only public reads and authenticated admin operations.
revoke all on table public.admin_users,public.property_types,public.properties,public.property_private,
  public.property_offers,public.property_photos,public.tags,public.property_tags,public.public_settings
  from anon,authenticated;
grant select on table public.property_types,public.properties,public.property_offers,public.property_photos,
  public.tags,public.property_tags,public.public_settings to anon;
grant select,insert,update,delete on table public.admin_users,public.property_types,public.properties,
  public.property_private,public.property_offers,public.property_photos,public.tags,public.property_tags,
  public.public_settings to authenticated;

-- Private bucket: even signed URL creation is checked against Storage RLS. Object names
-- begin with the property UUID; only admin users can upload or delete.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('property-photos','property-photos',false,12582912,array['image/jpeg','image/png','image/webp'])
on conflict(id) do update set public=false,file_size_limit=12582912,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
create policy "public can read photos of published properties" on storage.objects for select to anon,authenticated
 using(bucket_id='property-photos' and exists(select 1 from public.properties p where p.id::text=(storage.foldername(name))[1] and p.status='published'));
create policy "admins upload property photos" on storage.objects for insert to authenticated
 with check(bucket_id='property-photos' and public.is_admin() and exists(select 1 from public.properties p where p.id::text=(storage.foldername(name))[1]));
create policy "admins update property photos" on storage.objects for update to authenticated
 using(bucket_id='property-photos' and public.is_admin()) with check(bucket_id='property-photos' and public.is_admin());
create policy "admins delete property photos" on storage.objects for delete to authenticated
 using(bucket_id='property-photos' and public.is_admin());

-- Save base fields and replace all modalities atomically. The function executes
-- with the caller's rights, so RLS and the explicit admin allowlist still apply.
create or replace function public.admin_save_property(p_id uuid, p_payload jsonb, p_offers jsonb)
returns public.properties language plpgsql security definer set search_path = '' as $$
declare saved public.properties;
begin
  if not public.is_admin() then raise exception 'administrator access required' using errcode='42501'; end if;
  if p_id is null then
    insert into public.properties(slug,title,description,country,region,city,neighborhood,public_address,segment,property_type,area,area_unit,bedrooms,bathrooms,parking_spaces,status,availability,featured)
    values(p_payload->>'slug',p_payload->>'title',coalesce(p_payload->>'description',''),coalesce(p_payload->>'country','Brasil'),nullif(p_payload->>'region',''),p_payload->>'city',nullif(p_payload->>'neighborhood',''),nullif(p_payload->>'public_address',''),p_payload->>'segment',p_payload->>'property_type',nullif(p_payload->>'area','')::numeric,nullif(p_payload->>'area_unit',''),nullif(p_payload->>'bedrooms','')::int,nullif(p_payload->>'bathrooms','')::int,nullif(p_payload->>'parking_spaces','')::int,coalesce(p_payload->>'status','draft'),coalesce(p_payload->>'availability','available'),coalesce((p_payload->>'featured')::boolean,false)) returning * into saved;
  else
    update public.properties set slug=p_payload->>'slug',title=p_payload->>'title',description=coalesce(p_payload->>'description',''),country=coalesce(p_payload->>'country','Brasil'),region=nullif(p_payload->>'region',''),city=p_payload->>'city',neighborhood=nullif(p_payload->>'neighborhood',''),public_address=nullif(p_payload->>'public_address',''),segment=p_payload->>'segment',property_type=p_payload->>'property_type',area=nullif(p_payload->>'area','')::numeric,area_unit=nullif(p_payload->>'area_unit',''),bedrooms=nullif(p_payload->>'bedrooms','')::int,bathrooms=nullif(p_payload->>'bathrooms','')::int,parking_spaces=nullif(p_payload->>'parking_spaces','')::int,status=coalesce(p_payload->>'status','draft'),availability=coalesce(p_payload->>'availability','available'),featured=coalesce((p_payload->>'featured')::boolean,false),updated_at=now() where id=p_id returning * into saved;
    if saved.id is null then raise exception 'property not found'; end if;
  end if;
  delete from public.property_offers where property_id=saved.id;
  insert into public.property_offers(property_id,purpose,price,currency,price_on_request,billing_period,contract_months,conditions)
  select saved.id,x.purpose,nullif(x.price,'')::numeric,coalesce(x.currency,'BRL'),coalesce(x.price_on_request,false),nullif(x.billing_period,''),nullif(x.contract_months,'')::int,nullif(x.conditions,'')
  from jsonb_to_recordset(coalesce(p_offers,'[]'::jsonb)) as x(purpose text,price text,currency text,price_on_request boolean,billing_period text,contract_months text,conditions text);
  return saved;
end; $$;
revoke all on function public.admin_save_property(uuid,jsonb,jsonb) from public;
grant execute on function public.admin_save_property(uuid,jsonb,jsonb) to authenticated;

-- Do not add admins in a frontend workflow. Create the Auth user in Supabase,
-- then manually insert its auth.users UUID into public.admin_users in SQL Editor.
