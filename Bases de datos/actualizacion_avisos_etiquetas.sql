-- Ejecutar una sola vez, después de actualizacion_quejas.sql.
alter table public.archivos
  drop constraint archivos_formato_check,
  add constraint archivos_formato_check check (formato in ('DOCX', 'PDF', 'EPUB', 'PNG', 'MP3', 'MP4'));

update storage.buckets
set allowed_mime_types = array_append(allowed_mime_types, 'application/epub+zip')
where id = 'archivos';

alter table public.quejas
  drop constraint quejas_motivo_check,
  add constraint quejas_motivo_check check (motivo in
    ('No es el autor original', 'El autor no dio permiso', 'Categoría incorrecta', 'Contenido prohibido', 'Otro'));

create table public.avisos (
  id uuid primary key default gen_random_uuid(),
  tipo text not null check (tipo in ('Evento', 'Aviso')),
  titulo text not null check (char_length(btrim(titulo)) between 1 and 120),
  contenido text not null check (char_length(btrim(contenido)) between 1 and 1000),
  fecha date,
  creado_en timestamptz not null default now()
);

create index avisos_fecha on public.avisos (creado_en desc);

create table public.etiquetas (
  nombre text primary key check (char_length(nombre) between 1 and 24)
);

-- Una etiqueta queda disponible para todos cuando se aprueba una obra que la usa.
create function public.guardar_etiquetas() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.etiquetas (nombre)
  select distinct lower(btrim(valor)) from unnest(new.etiquetas) as valor
  where char_length(btrim(valor)) between 1 and 24
  on conflict do nothing;
  return new;
end;
$$;

create trigger al_aprobar_guardar_etiquetas after update of estado on public.archivos
for each row when (new.estado = 'aprobado') execute function public.guardar_etiquetas();

insert into public.etiquetas (nombre)
select distinct lower(btrim(valor)) from public.archivos, unnest(etiquetas) as valor
where estado = 'aprobado' and char_length(btrim(valor)) between 1 and 24
on conflict do nothing;

alter table public.avisos enable row level security;
alter table public.etiquetas enable row level security;
revoke all on public.avisos, public.etiquetas from anon, authenticated;
grant select on public.avisos, public.etiquetas to anon, authenticated;
grant insert (tipo, titulo, contenido, fecha), update (tipo, titulo, contenido, fecha), delete
  on public.avisos to authenticated;

create policy avisos_lectura on public.avisos for select using (true);
create policy avisos_gestion on public.avisos for all to authenticated
  using (public.es_administradora()) with check (public.es_administradora());
create policy etiquetas_lectura on public.etiquetas for select using (true);
