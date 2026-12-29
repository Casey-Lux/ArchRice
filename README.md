# ArchRice

Configuración (*rice*) técnica y minimalista para **Arch Linux**, orientada a estabilidad, productividad y mantenimiento a largo plazo.
El repositorio centraliza archivos de configuración y scripts para desplegar un entorno de trabajo coherente basado en herramientas clásicas del ecosistema Linux.

> Filosofía: simple, explícito, reproducible.

---

## Objetivo del proyecto

* Proveer una **base funcional** para un escritorio en Arch Linux.
* Evitar configuraciones frágiles o excesivamente experimentales.
* Facilitar reinstalaciones y migraciones del sistema.
* Servir como punto de partida para personalización futura.

Este rice **no pretende ser universal** ni "plug-and-play" para todos los usuarios.

---

## Componentes incluidos

### Gestor de ventanas y entorno gráfico

* **Qtile**
  Gestor de ventanas en mosaico, configurado en Python.

* **Picom**
  Compositor ligero para sombras y transparencia controlada.

* **Xinit**
  Inicio manual del servidor X, sin display manager.

### Terminal y shell

* **Alacritty**
  Terminal acelerada por GPU con configuración personalizada.

* **Kitty**
  Terminal alternativa para el atajo `Super+Shift+Return`.

* **Zsh**
  Shell interactiva con Oh My Zsh, plugins y Powerlevel10k.

* **Tmux**
  Multiplexor de terminal para sesiones persistentes.

### Utilidades

* **Rofi**
  Lanzador de aplicaciones y menús rápidos.

* **lf**
  Administrador de archivos en terminal.

* **Zathura**
  Visor de PDF usado por `lf`.

---

## Estructura del repositorio

```text
ArchRice/
├── alacritty/        # Configuración del terminal
├── kitty/            # Configuración de Kitty
├── picom/            # Compositor
├── qtile/            # Configuración del window manager
├── rofi/             # Lanzador de aplicaciones
├── scripts/          # Scripts auxiliares (wallpaper.py)
├── tmux/             # Multiplexor de terminal
├── zsh/              # Shell
├── xinit/            # Inicio de X
├── lf/               # Administrador de archivos
├── autoinstall.sh    # Script de instalación base
├── notas.txt         # Apuntes y recordatorios
└── README.md         # Este archivo
```

---

## Requisitos

* Arch Linux instalado (base de `automaticArch` es compatible)
* Usuario normal con privilegios `sudo`
* Conexión a Internet
* Conocimientos básicos de terminal

No se recomienda ejecutar este rice en sistemas productivos sin revisión previa.

---

## Instalación automática

1. Clonar el repositorio:

```sh
git clone https://github.com/Casey-Lux/ArchRice.git
cd ArchRice
```

2. Dar permisos de ejecución al script:

```sh
chmod +x autoinstall.sh
```

3. Ejecutar el instalador **como usuario normal** (no con `sudo`):

```sh
./autoinstall.sh
```

El script:

* instala los paquetes necesarios con `pacman --needed`
* copia las configuraciones a `$HOME` y `~/.config`
* respalda configuraciones existentes en `~/.archrice-backup-<fecha>`
* descarga wallpapers la primera vez e instala `scripts/wallpaper.py`
* instala Oh My Zsh, plugins y Powerlevel10k mediante `git clone`
* cambia la shell del usuario a `zsh` (con aviso si falla)

> El contenido del script debe revisarse antes de ejecutarse.

---

## Instalación manual

Para aplicar configuraciones de forma selectiva:

```sh
install -d "$HOME/.config"
cp -r qtile picom rofi lf alacritty kitty "$HOME/.config/"
cp tmux/.tmux.conf "$HOME/.tmux.conf"
cp zsh/.zshrc zsh/.p10k.zsh "$HOME/"
cp xinit/.xinitrc "$HOME/.xinitrc"
install -D -m 0755 scripts/wallpaper.py "$HOME/wallpapers/wallpaper.py"
```

Instalar paquetes requeridos (ejemplo; ver lista completa en `autoinstall.sh`):

```sh
sudo pacman -S --needed qtile picom rofi tmux alacritty kitty zsh \
  lf bat poppler zathura zathura-pdf-poppler xdg-utils firefox thunar \
  scrot brightnessctl pipewire pipewire-pulse wireplumber libpulse
```

Cambiar shell por defecto:

```sh
chsh -s /usr/bin/zsh
```

---

## Uso

* Iniciar entorno gráfico desde TTY:

```sh
startx
```

* Qtile se cargará automáticamente si está configurado en `.xinitrc`.

* Variables opcionales para `qtile/autostart.sh`:
  * `XRANDR_OUTPUT`: salida de video (por defecto se detecta la primera conectada).
  * `XRANDR_MODE`: modo preferido (por defecto `1366x768`; si no existe usa `xrandr --auto`).

---

## Mantenimiento

* Mantener Arch actualizado regularmente:

```sh
sudo pacman -Syu
```

* Revisar cambios en Qtile y Picom tras actualizaciones mayores.
* Respaldar `$HOME/.config` antes de modificar configuraciones críticas.

---

## Limitaciones conocidas

* No incluye gestor de login gráfico.
* No incluye temas GTK ni configuración de aplicaciones gráficas pesadas.
* Pensado para X11, no Wayland.

---

## Licencia

Este proyecto incluye una licencia abierta definida en el archivo LICENSE.
Asegúrate de revisar los términos de dicha licencia para entender permisos y restricciones antes de redistribuir o reutilizar el código.

---

## Aviso

Este proyecto recopila configuraciones propias y adaptaciones de recursos públicos.
Úsalo bajo tu propia responsabilidad y adáptalo a tu hardware y flujo de trabajo.
