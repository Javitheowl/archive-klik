-- Ejecutar primero.
create table public.perfiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nombre text not null check (char_length(nombre) between 1 and 40),
  creado_en timestamptz not null default now()
);

create table public.administradores (
  usuario_id uuid primary key references auth.users (id) on delete cascade
);

create table public.categorias (
  id smallint primary key,
  nombre text not null unique,
  vista_publica boolean not null default false
);

create table public.archivos (
  id uuid primary key default gen_random_uuid(),
  usuario_id uuid not null references public.perfiles (id) on delete cascade,
  titulo text not null check (char_length(btrim(titulo)) between 1 and 120),
  descripcion text not null check (char_length(btrim(descripcion)) between 1 and 500),
  formato text not null check (formato in ('DOCX', 'MP4', 'PNG', 'PDF', 'MP3')),
  forma text not null check (forma in ('Video', 'Fanart', 'Fanfic', 'Libro', 'Audio')),
  categoria_id smallint not null references public.categorias (id),
  etiquetas text[] not null default '{}' check (cardinality(etiquetas) <= 10),
  ruta text not null unique,
  portada_ruta text unique,
  tamano bigint not null default 0,
  estado text not null default 'pendiente' check (estado in ('pendiente', 'aprobado', 'rechazado')),
  motivo_rechazo text check (char_length(motivo_rechazo) <= 300),
  creado_en timestamptz not null default now(),
  revisado_en timestamptz,
  check (ruta like usuario_id::text || '/%' and lower(ruta) like '%.' || lower(formato)),
  check (portada_ruta is null or portada_ruta like usuario_id::text || '/%')
);

create index archivos_estado_fecha on public.archivos (estado, creado_en desc);
create index archivos_usuario on public.archivos (usuario_id);
create index archivos_categoria on public.archivos (categoria_id);

-- Sin claves foráneas: el historial se conserva aunque se borre el archivo o la cuenta.
create table public.actividad (
  id bigint generated always as identity primary key,
  accion text not null check (accion in ('registro', 'subida', 'aprobacion', 'rechazo', 'eliminacion', 'descarga')),
  usuario_id uuid,
  archivo_id uuid,
  detalle text,
  creado_en timestamptz not null default now()
);

create index actividad_fecha on public.actividad (creado_en desc);

create function public.es_administradora() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.administradores where usuario_id = auth.uid());
$$;

create function public.correo_confirmado() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from auth.users where id = auth.uid() and email_confirmed_at is not null);
$$;

create function public.crear_perfil() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.perfiles (id, nombre)
  values (new.id, coalesce(nullif(left(btrim(new.raw_user_meta_data ->> 'nombre'), 40), ''), 'Usuario'));
  insert into public.actividad (accion, usuario_id) values ('registro', new.id);
  return new;
end;
$$;

create trigger al_crear_usuario after insert on auth.users
for each row execute function public.crear_perfil();

create function public.preparar_archivo() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.archivos where usuario_id = new.usuario_id and estado = 'pendiente') >= 10 then
    raise exception 'Tienes 10 archivos esperando revisión.';
  end if;
  select (metadata ->> 'size')::bigint into new.tamano
  from storage.objects where bucket_id = 'archivos' and name = new.ruta;
  if not found then
    raise exception 'El archivo no se encuentra en el almacenamiento.';
  end if;
  new.tamano := coalesce(new.tamano, 0);
  return new;
end;
$$;

create trigger antes_de_subir before insert on public.archivos
for each row execute function public.preparar_archivo();

create function public.marcar_revision() returns trigger
language plpgsql set search_path = '' as $$
begin
  if new.estado is distinct from old.estado then
    new.revisado_en := now();
  end if;
  return new;
end;
$$;

create trigger antes_de_revisar before update on public.archivos
for each row execute function public.marcar_revision();

create function public.anotar_actividad() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    insert into public.actividad (accion, usuario_id, archivo_id, detalle)
    values ('subida', new.usuario_id, new.id, new.titulo);
  elsif tg_op = 'DELETE' then
    insert into public.actividad (accion, usuario_id, archivo_id, detalle)
    values ('eliminacion', auth.uid(), old.id, old.titulo);
    return old;
  elsif new.estado is distinct from old.estado and new.estado <> 'pendiente' then
    insert into public.actividad (accion, usuario_id, archivo_id, detalle)
    values (case new.estado when 'aprobado' then 'aprobacion' else 'rechazo' end, auth.uid(), new.id, new.titulo);
  end if;
  return new;
end;
$$;

create trigger despues_de_cambiar after insert or update or delete on public.archivos
for each row execute function public.anotar_actividad();

create function public.registrar_descarga(id_archivo uuid) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not public.correo_confirmado() then
    raise exception 'Debes confirmar tu correo.';
  end if;
  insert into public.actividad (accion, usuario_id, archivo_id, detalle)
  select 'descarga', auth.uid(), id, titulo from public.archivos
  where id = id_archivo and estado = 'aprobado';
end;
$$;
