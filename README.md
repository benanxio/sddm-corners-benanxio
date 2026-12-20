# sddm-corners-benanxio

Versión modificada de [sddm-theme-corners](https://github.com/aczw/sddm-theme-corners) de **aczw**.
El diseño base es suyo; esta versión se distribuye con la misma licencia, **GPL-3.0** (ver `LICENSE`).

![Vista del login](docs/preview.webp)

## Cambios sobre el original

- Adaptado a Qt6.
- Selector de fondos, con soporte de video.
- Frase de bienvenida aleatoria con efecto de escritura (clic para cambiarla).
- Línea de estado (equipo, distribución y kernel).
- Botón para mostrar la contraseña.
- Textos en español e inglés (`corners/i18n/Strings.js`).

## Instalación (Fedora)

```sh
./install.sh            # idioma del sistema
./install.sh --lang es  # forzar español
```

Ejecútalo como tu usuario; pide `sudo` solo cuando hace falta. Si usas otro gestor de inicio,
el instalador activa SDDM (se aplica al reiniciar).

Vista previa sin cerrar sesión:

```sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/corners-benanxio
```

## Fondos

El repositorio incluye `glacier.webp` y `leaves.webp` (del original). Los demás se descargan
según `remote-backgrounds.list` (`nombre|tipo|archivo|sha256|url`). Para usar otra lista (por ejemplo, una privada):
`BACKGROUNDS_LIST=/ruta/lista ./install.sh`. Si la URL está vacía o la
descarga falla, ese fondo no aparece en el selector.

El tipo `span` reparte una sola imagen entre todos los monitores (por ejemplo `luna-dual.webp`, 3840×1080);
con un solo monitor usa el archivo sin `-dual`.

## Frases e idiomas

Edita `corners/i18n/Strings.js`. Para añadir un idioma, copia un bloque y agrégalo también
a la lista de `--lang` en `install.sh`.
