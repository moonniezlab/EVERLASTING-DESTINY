# Imperial Registry

Sitio web de directorio imperial con estética marfil, dorado y azul marino. Todos pueden consultar los perfiles; únicamente las cuentas autorizadas como administradoras pueden iniciar sesión para registrar integrantes, cambiar rangos y gestionar monedas.

## Antes de empezar

Necesitas una cuenta de Supabase y una cuenta de Vercel. Si eres menor de edad, pide a una persona adulta de confianza que supervise la creación de cuentas y la publicación. No publiques datos privados de los integrantes: utiliza nombres de fantasía o apodos acordados por el grupo.

## 1. Crear la base de datos

1. Entra a [supabase.com](https://supabase.com/) y crea un proyecto.
2. Abre **SQL Editor** → **New query**.
3. Copia y ejecuta todo el contenido de `supabase.sql`.
4. En **Authentication → Providers**, deja habilitado Email. Desactiva el registro público si aparece habilitado: las cuentas administrativas se crean desde el panel, no desde la web pública.

## 2. Crear la primera cuenta administradora

1. En Supabase abre **Authentication → Users** y crea/invita el correo de la persona adulta que administrará el sitio.
2. Copia el **User UID** de esa cuenta.
3. En SQL Editor ejecuta esto, sustituyendo el UUID:

```sql
insert into public.user_roles (user_id, role)
values ('PEGA-AQUI-EL-USER-UID', 'admin');
```

La web no permite que alguien se convierta en administrador desde la interfaz.

## 3. Configurar y probar

Instala Node.js LTS. En la carpeta del proyecto:

```bash
npm install
cp .env.example .env
```

Edita `.env` y pega la **Project URL** y la **anon/public key** de Supabase (Project Settings → API). La clave `service_role` nunca debe ir en este proyecto ni en el navegador.

```bash
npm run dev
```

Abre la dirección local que Vite muestre. Inicia sesión con la cuenta administradora para registrar integrantes y gestionar monedas.

## 4. Publicar para que todos puedan entrar

1. Sube esta carpeta a un repositorio privado de GitHub (o usa la integración de GitHub de Vercel).
2. Entra a [vercel.com](https://vercel.com/) e importa el repositorio.
3. En **Environment Variables** agrega `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY` con los mismos valores del archivo `.env`.
4. Pulsa **Deploy**. Vercel te dará una dirección `https://...vercel.app` que puedes compartir.

Si cambias variables de entorno después de publicar, vuelve a desplegar el proyecto.

## Seguridad y alcance

- Los perfiles son públicos para lectura, como se pidió.
- Solo usuarios cuyo UID esté registrado con rol `admin` pueden insertar o modificar integrantes y movimientos.
- Las políticas de seguridad están en `supabase.sql` y se aplican en la base de datos, no solo en la interfaz.
- La clave pública/anon está diseñada para uso en navegador con RLS activo. Nunca uses la clave `service_role` en el frontend.
- La tabla de movimientos guarda el motivo, cantidad y cuenta administradora que registró el movimiento. El saldo se muestra en el perfil.

## Moneda

El sistema usa una sola moneda común, llamada “monedas”. Puedes cambiar el nombre visual en `src/main.jsx` si el grupo tiene un nombre propio para ella.
