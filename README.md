# Yeti Stick

Yeti Stick graba imágenes ISO en memorias USB de arranque y formatea memorias USB en Yeti Linux. Está en español por defecto; para usarlo en inglés, ejecute `LANGUAGE=en yetistick -m iso`.

- `yetistick -m iso`: grabar una imagen ISO o IMG en una memoria USB.
- `yetistick -m format`: formatear una memoria USB (FAT32, exFAT, NTFS o EXT4).
- `yetistick-verify imagen.iso`: comprobar la suma SHA256 y la firma GPG de una imagen.

En Dolphin, el menú contextual de un archivo `.iso` o `.img` ofrece "Yeti Stick". El notificador de dispositivos de Plasma ofrece "Formatear memoria USB".

## Permisos

Grabar y formatear borran la memoria USB, así que Yeti Stick pide la contraseña de un administrador por medio de polkit (`auth_admin_keep`). La cuenta `student` no puede grabar ni formatear sin esa contraseña; `itadmin` (grupo `wheel`) escribe la suya. polkit la recuerda unos minutos.

## Compilar e instalar

```sh
nix-build            # ./result/bin/yetistick
```

En `configuration.nix`, agregue el paquete a `environment.systemPackages` (NixOS solo lee las acciones de polkit de los paquetes instalados ahí) y mantenga `security.polkit.enable = true;` (KDE Plasma 6 ya lo activa):

```nix
(pkgs.callPackage ./yetistick { })
```

## Traducciones

El texto fuente está en inglés y la traducción al español está en `po/es.po`. Después de cambiar un texto, ejecute `./makepot` y actualice `po/es.po`.

## Créditos y licencia

Yeti Stick es una bifurcación de [mintstick](https://github.com/linuxmint/mintstick) de Linux Mint, versión 1.7.1. Gracias al equipo de Linux Mint.

Licencia GPL: el código original es GPL-2.0 o posterior (`COPYING`); los cambios de Yeti Linux se publican como GPL-3.0 o posterior.

---

# Yeti Stick (English)

Yeti Stick writes ISO images to bootable USB sticks and formats USB sticks on Yeti Linux. It starts in Spanish; run `LANGUAGE=en yetistick -m iso` for English. Writing and formatting ask for an administrator password through polkit. Build with `nix-build`. Fork of Linux Mint's mintstick 1.7.1, GPL-2.0-or-later upstream, GPL-3.0-or-later for Yeti changes.
