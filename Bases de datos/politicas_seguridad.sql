-- Ejecutar después de estructura.sql.
alter table public.perfiles enable row level security;
alter table public.administradores enable row level security;
alter table public.categorias enable row level security;
alter table public.archivos enable row level security;
alter table public.actividad enable row level security;

revoke all on public.perfiles, public.administradores, public.categorias, public.archivos, public.actividad
  from anon, authenticated;

grant select on public.perfiles, public.categorias, public.archivos to anon, authenticated;
grant update (nombre) on public.perfiles to authenticated;
grant select on public.administradores, public.actividad to authenticated;
grant insert (usuario_id, titulo, descripcion, formato, forma, categoria_id, etiquetas, ruta, portada_ruta)
  on public.archivos to authenticated;
grant update (estado, motivo_rechazo) on public.archivos to authenticated;
grant delete on public.archivos to authenticated;

revoke execute on function public.registrar_descarga(uuid) from public, anon;
grant execute on function public.registrar_descarga(uuid) to authenticated;

create policy perfiles_lectura on public.perfiles for select using (true);
create policy perfiles_edicion on public.perfiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

create policy administradora_propia on public.administradores for select to authenticated
  using (usuario_id = auth.uid());

create policy categorias_lectura on public.categorias for select using (true);

create policy archivos_lectura on public.archivos for select
  using (estado = 'aprobado' or usuario_id = auth.uid() or public.es_administradora());
create policy archivos_subida on public.archivos for insert to authenticated
  with check (usuario_id = auth.uid() and public.correo_confirmado());
create policy archivos_revision on public.archivos for update to authenticated
  using (public.es_administradora()) with check (public.es_administradora());
create policy archivos_eliminacion on public.archivos for delete to authenticated
  using (public.es_administradora() or (usuario_id = auth.uid() and estado <> 'aprobado'));

create policy actividad_lectura on public.actividad for select to authenticated
  using (public.es_administradora());

-- Almacenamiento privado: 50 MB es el máximo del plan gratuito.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('archivos', 'archivos', false, 52428800, array[
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'video/mp4', 'image/png', 'image/jpeg', 'application/pdf', 'audio/mpeg'
]);

create policy klik_subir on storage.objects for insert to authenticated
  with check (
    bucket_id = 'archivos'
    and (storage.foldername(name))[1] = auth.uid()::text
    and public.correo_confirmado()
  );

create policy klik_leer on storage.objects for select to authenticated
  using (
    bucket_id = 'archivos' and (
      public.es_administradora()
      or (storage.foldername(name))[1] = auth.uid()::text
      or (public.correo_confirmado() and exists (
        select 1 from public.archivos a
        where a.estado = 'aprobado' and (a.ruta = objects.name or a.portada_ruta = objects.name)
      ))
    )
  );

-- Sin cuenta solo se ven portadas y fanart aprobados de categorías de vista pública.
create policy klik_vista_publica on storage.objects for select to anon
  using (
    bucket_id = 'archivos' and exists (
      select 1 from public.archivos a
      join public.categorias c on c.id = a.categoria_id
      where a.estado = 'aprobado' and c.vista_publica
        and (a.portada_ruta = objects.name or (a.forma = 'Fanart' and a.formato = 'PNG' and a.ruta = objects.name))
    )
  );

create policy klik_borrar on storage.objects for delete to authenticated
  using (
    bucket_id = 'archivos' and (
      public.es_administradora()
      or ((storage.foldername(name))[1] = auth.uid()::text and not exists (
        select 1 from public.archivos a
        where a.estado = 'aprobado' and (a.ruta = objects.name or a.portada_ruta = objects.name)
      ))
    )
  );
