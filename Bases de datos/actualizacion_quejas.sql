-- Ejecutar una sola vez, después de estructura.sql, politicas_seguridad.sql y datos_iniciales.sql.
alter table public.archivos add column autor_original text;
update public.archivos set autor_original = 'Autor no indicado';
alter table public.archivos
  alter column autor_original set not null,
  add constraint archivos_autor_original_largo check (char_length(btrim(autor_original)) between 1 and 80);
grant insert (autor_original) on public.archivos to authenticated;

create table public.quejas (
  id uuid primary key default gen_random_uuid(),
  archivo_id uuid references public.archivos (id) on delete set null,
  archivo_titulo text not null default '',
  usuario_id uuid not null references public.perfiles (id) on delete cascade,
  motivo text not null check (motivo in ('No es el autor original', 'El autor no dio permiso', 'Categoría incorrecta', 'Otro')),
  detalle text not null check (char_length(btrim(detalle)) between 10 and 1000),
  estado text not null default 'abierta' check (estado in ('abierta', 'resuelta')),
  creado_en timestamptz not null default now()
);

create unique index quejas_una_abierta on public.quejas (usuario_id, archivo_id) where estado = 'abierta';
create index quejas_estado_fecha on public.quejas (estado, creado_en);
create index quejas_archivo on public.quejas (archivo_id);

create function public.preparar_queja() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  select titulo into new.archivo_titulo from public.archivos
  where id = new.archivo_id and estado = 'aprobado';
  if not found then
    raise exception 'La obra no está publicada.';
  end if;
  return new;
end;
$$;

create trigger antes_de_quejarse before insert on public.quejas
for each row execute function public.preparar_queja();

alter table public.quejas enable row level security;
revoke all on public.quejas from anon, authenticated;
grant select on public.quejas to authenticated;
grant insert (archivo_id, usuario_id, motivo, detalle) on public.quejas to authenticated;
grant update (estado) on public.quejas to authenticated;

create policy quejas_lectura on public.quejas for select to authenticated
  using (usuario_id = auth.uid() or public.es_administradora());
create policy quejas_envio on public.quejas for insert to authenticated
  with check (usuario_id = auth.uid() and public.correo_confirmado());
create policy quejas_revision on public.quejas for update to authenticated
  using (public.es_administradora()) with check (public.es_administradora());
