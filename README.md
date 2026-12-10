# Armour Factory — GitHub Pages + Supabase

Catálogo comercial sin carrito ni pasarela de pago. GitHub Pages sirve la web y Supabase guarda los productos, las imágenes y el acceso del administrador. Cada producto dirige la consulta a WhatsApp.

## Configuración de Supabase

1. En Supabase abre `Authentication > Users` y crea el usuario administrador.
2. Abre `supabase-setup.sql`, sustituye `ADMIN_EMAIL_AQUI` por ese correo y ejecútalo en `SQL Editor`.
3. La URL y la clave pública ya están configuradas en `supabase-config.js`. El SQL crea los seis productos e incluye sus imágenes originales. Si ya ejecutaste una versión anterior del SQL, actualiza `image_url` en los productos desde el panel admin o vuelve a ejecutar solo el bloque de inserción ajustándolo para no duplicar productos.

No pongas nunca una clave `service_role` o secreta en este repositorio.

## Publicación en GitHub Pages

Sube el contenido de esta carpeta a la rama `main`. Después abre `Settings > Pages` en GitHub y selecciona `GitHub Actions` como fuente. El workflow incluido publicará la web automáticamente.

## Arranque en Windows

Haz doble clic en `INICIAR_TIENDA.bat`, escribe la contraseña que quieras utilizar para el panel y mantén abierta la ventana negra.

No hace falta instalar paquetes ni ejecutar `npm`: el lanzador utiliza el Node incluido en `../tools-node`.

También puede iniciarse manualmente con:

```powershell
$env:ADMIN_PASSWORD="una-clave-segura"
& "..\tools-node\node-v22.14.0-win-x64\node.exe" server.js
```

Abre `http://localhost:3000`. El panel está en `/admin.html` y solicita usuario `admin` y la contraseña definida en `ADMIN_PASSWORD`.

Desde el panel se pueden crear, editar, publicar, ocultar y eliminar productos, además de subir imágenes. Los datos se guardan en `data/products.json` y las imágenes en `uploads/`.


