# Archive klik

Archivo de obras de fans: cualquiera puede explorar; con una cuenta confirmada se sube y descarga; la administradora aprueba lo que se publica.

## Tecnologías
HTML5, CSS3, JavaScript y Supabase (autenticación, PostgreSQL y almacenamiento). La librería `supabase-js` 2 y las fuentes se cargan desde internet (jsDelivr y Google Fonts).

## Organización
- `Codigo/`: página pública (`index.html`, `css/`, `js/`, `assets/`).
- `Administracion/`: aplicación de la administradora. Usa estilos, configuración y funciones de `Codigo/`, así que ambas carpetas deben ir juntas.
- `Bases de datos/`: `estructura.sql`, `politicas_seguridad.sql`, `datos_iniciales.sql`.

## Configurar Supabase
1. Crea un proyecto en https://supabase.com.
2. En **SQL Editor**, ejecuta en este orden y una sola vez: `estructura.sql`, `politicas_seguridad.sql`, `datos_iniciales.sql`, `actualizacion_quejas.sql`, `actualizacion_avisos_etiquetas.sql`. Las políticas crean también el almacenamiento privado `archivos`.
3. En **Project Settings > API Keys**, copia la URL del proyecto y la clave publicable a `Codigo/js/config.js`. No uses nunca la clave secreta. No hay otras variables de entorno.

## Correo de confirmación
1. En **Authentication**, proveedor **Email**, deja activado **Confirm email** y fija la contraseña mínima en 8.
2. En **Authentication > URL Configuration**, pon **Site URL** `http://localhost:8000/Codigo/index.html` y agrega `http://localhost:8000/**` a **Redirect URLs**. Cuando publiques la página, cambia ambas por tu dirección real.
3. Configura un servidor SMTP propio. Sin él, Supabase solo envía a los correos del equipo del proyecto y 2 por hora. Con Gmail:
   - Activa la verificación en dos pasos en tu cuenta de Google y crea una **contraseña de aplicación**.
   - En **Authentication**, sección **SMTP**: host `smtp.gmail.com`, puerto `465`, usuario tu Gmail, contraseña la de aplicación, remitente el mismo Gmail y nombre `Archive klik`.
   - La contraseña de aplicación va solo en el panel de Supabase, nunca en el código.
   - Gmail sirve para empezar; con muchos usuarios conviene un servicio de correo como Brevo o Resend.
4. Opcional: en las plantillas de correo (**Email Templates**) traduce al español los mensajes de confirmación y recuperación.

## Ejecución
En la carpeta del proyecto: `python -m http.server 8000`
- Página: http://localhost:8000/Codigo/index.html
- Administración: http://localhost:8000/Administracion/index.html

Los enlaces del correo no funcionan si abres los archivos con doble clic. Mientras uses `localhost`, ábrelos en el mismo computador y navegador.

## Convertirte en administradora
Crea tu cuenta en la página, confirma el correo y ejecuta en SQL Editor la instrucción comentada al final de `datos_iniciales.sql`.

## Reglas
- Formatos: DOCX, PDF, EPUB, PNG, MP3, MP4, hasta 50 MB (máximo del plan gratuito). Portada opcional PNG/JPG de hasta 2 MB.
- Cada envío queda pendiente. Máximo 10 pendientes por cuenta.
- Sin cuenta se ven portadas y fanart solo de Todo público, Mayor de 13 y Mayor de 16.
- La biblioteca muestra los 200 archivos más recientes.

## Pruebas
- Scripts SQL y políticas: ejecutados en PostgreSQL 16 local, simulando los esquemas `auth` y `storage`.
- Interfaz: probada en Chrome con un Supabase simulado.
- **Pendiente:** probar en un proyecto Supabase real (registro, correo, subida, descarga y aprobación).

## Pendiente
- La categoría de edad solo informa: no se verifica la edad de quien descarga.
- Bloquear o eliminar cuentas se hace desde el panel de Supabase.

## Eventos, avisos y etiquetas
La administradora publica, edita y elimina eventos y avisos; se ven en Información. Las etiquetas de cada obra aprobada quedan guardadas como sugerencias y filtro.

En ninguna categoría se acepta contenido sexual que involucre a menores de edad, real o ficticio, incluidos textos y dibujos.

## Quejas
Una cuenta confirmada puede presentar una queja sobre una obra publicada. Se revisa en Administración, pestaña Quejas, donde se puede eliminar la obra o marcar la queja como resuelta.

## Última actualización
Textos de Inicio y derechos de autor, campo "Autor original", apartado de quejas y `actualizacion_quejas.sql`. Al reemplazar los archivos, conserva tu `Codigo/js/config.js`.

## Cambios respecto del prototipo
Se reemplazaron los archivos de ejemplo por datos reales; se agregaron cuentas, subida, descarga, filtros por forma y categoría, y la administración.
