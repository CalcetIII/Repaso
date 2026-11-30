# Misión CPU — El reto del taller

Juego web interactivo con 35 preguntas para repasar el microprocesador y el montaje de equipos (MME, 1.º SMR). Cada partida selecciona 10 al azar y evita repetir las de la partida anterior. Se juega sin escribir: elige respuestas con el ratón, el teclado o la pantalla táctil.

## Probar el juego

Abre `index.html` en un navegador. Puedes jugar como invitado sin guardar puntuaciones.

## Publicación en GitHub Pages

La página pública es `https://calcetiii.github.io/Repaso/`. El juego funciona como sitio estático; para activar las cuentas, el acceso con Google y la clasificación, hace falta conectar un proyecto de Supabase:

1. Crea un proyecto en Supabase.
2. En **SQL Editor**, ejecuta el contenido de [`supabase-setup.sql`](./supabase-setup.sql). Esto crea perfiles públicos con nombre y mejor puntuación; las políticas impiden cambiar la puntuación de otras cuentas.
3. En **Project Settings → API**, copia la **Project URL** y la clave pública **anon / publishable** en `url` y `anonKey` de [`supabase-config.js`](./supabase-config.js). Esta configuración se entrega al navegador. **No pongas nunca la clave `service_role` aquí.**
4. En **Authentication → URL Configuration**, configura el sitio como `https://calcetiii.github.io/Repaso/` y añade esa misma dirección a las URL de redirección permitidas.
5. Para Google, habilita el proveedor en **Authentication → Sign In / Providers → Google**. Crea las credenciales OAuth en Google Cloud, configura en Google la URL de callback que muestra Supabase y añade el ID y secreto del cliente en Supabase. El secreto de Google se queda en Supabase, nunca en los archivos del juego.
6. Sube el archivo de configuración actualizado a la rama `main`; GitHub Pages publicará los cambios.

El registro por correo puede requerir confirmación según la configuración de Supabase. La clasificación mundial muestra el nombre elegido y la mejor puntuación, pero nunca el correo. Como el juego es público y estático, esta clasificación casual no puede impedir que alguien manipule su propia puntuación desde las herramientas del navegador.