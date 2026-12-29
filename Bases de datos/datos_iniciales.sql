-- Ejecutar al final.
insert into public.categorias (id, nombre, vista_publica) values
  (1, 'Todo público', true),
  (2, 'Mayor de 13', true),
  (3, 'Mayor de 16', true),
  (4, 'Mayor de 18', false),
  (5, 'Maduro', false),
  (6, 'Explícito', false),
  (7, 'Alerta', false);

-- Después de registrarte en la página y confirmar tu correo, ejecuta esta
-- instrucción con tu correo para convertirte en administradora:
-- insert into public.administradores (usuario_id)
-- select id from auth.users where email = 'tu-correo@gmail.com';
