# Archive klik

Archivo de obras de fans: cualquiera puede explorar; con una cuenta confirmada se sube y descarga; la administradora aprueba lo que se publica.

## Tecnologías
HTML5, CSS3, JavaScript y Supabase (autenticación, PostgreSQL y almacenamiento). La librería `supabase-js` 2 y las fuentes se cargan desde internet (jsDelivr y Google Fonts).

## Organización
- `Codigo/`: página pública (`index.html`, `css/`, `js/`, `assets/`).
- `Administracion/`: aplicación de la administradora. Usa estilos, configuración y funciones de `Codigo/`.
- `Bases de datos/`: `estructura.sql`, `politicas_seguridad.sql`, `datos_iniciales.sql`.



## Reglas
- Formatos: DOCX, PDF, EPUB, PNG, MP3, MP4, hasta 50 MB (máximo del plan gratuito). Portada opcional PNG/JPG de hasta 2 MB.
- Cada envío queda pendiente. Máximo 10 pendientes por cuenta.
- Sin cuenta se ven portadas y fanart solo de Todo público, Mayor de 13 y Mayor de 16.
- La biblioteca muestra los 200 archivos más recientes.


## Pendiente
- La categoría de edad solo informa: no se verifica la edad de quien descarga.
- Bloquear o eliminar cuentas se hace desde el panel de Supabase.

## Eventos, avisos y etiquetas
La administradora publica, edita y elimina eventos y avisos; se ven en Información. Las etiquetas de cada obra aprobada quedan guardadas como sugerencias y filtro..

## Quejas
Una cuenta confirmada puede presentar una queja sobre una obra publicada. Se revisa en Administración, pestaña Quejas, donde se puede eliminar la obra o marcar la queja como resuelta.

## Última actualización
Textos de Inicio y derechos de autor, campo "Autor original", apartado de quejas y `actualizacion_quejas.sql`. Al reemplazar los archivos, conserva tu `Codigo/js/config.js`.

## Cambios respecto del prototipo
Se reemplazaron los archivos de ejemplo por datos reales; se agregaron cuentas, subida, descarga, filtros por forma y categoría, y la administración.
