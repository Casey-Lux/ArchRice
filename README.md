# ArchRice

Configuración (*rice*) técnica y minimalista para **Arch Linux**, orientada a estabilidad, productividad y mantenimiento a largo plazo.
El repositorio centraliza archivos de configuración y scripts para desplegar un entorno de trabajo coherente basado en herramientas clásicas del ecosistema Linux.

> Filosofía: simple, explícito, reproducible.

---

## Cadena de repositorios

Este repositorio forma parte de una cadena de instalación para levantar un Arch Linux funcional, reproducible y con herramientas seleccionadas:

```text
automaticArch  →  ArchRice  →  evilArch
```

* **Repositorio anterior — [automaticArch](https://github.com/Casey-Lux/automaticArch):** instala la base Arch Linux con UEFI + GPT, `NetworkManager`, `sudo`, `git`, `zsh` y usuario normal. Es el punto de partida recomendado; sigue su README para crear la base y reiniciar.
* **Este repositorio — ArchRice:** despliega el entorno gráfico y la configuración de escritorio (Qtile, Picom, Alacritty, Kitty, Zsh, Tmux, etc.) sobre la base de `automaticArch`.
* **Siguiente paso — [evilArch](https://github.com/Casey-Lux/evilArch):** añade de forma selectiva herramientas de seguridad ofensiva usando el repositorio BlackArch, sin meta-paquetes ni instalaciones masivas.

También puedes usar ArchRice sobre cualquier Arch Linux que cumpla los requisitos, pero el flujo probado es `automaticArch` → `ArchRice` → `evilArch`.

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

* **btop**
  Monitor de recursos en terminal con gráficos en bloques compatibles con Fira Code.

* **lf**
  Administrador de archivos en terminal.

* **Zathura**
  Visor de PDF usado por `lf`.

---

## Estructura del repositorio

```text
ArchRice/
├── alacritty/        # Configuración del terminal
├── btop/             # Configuración del monitor de recursos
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

* Arch Linux instalado (la base de [automaticArch](https://github.com/Casey-Lux/automaticArch) es compatible y recomendada)
* Usuario normal con privilegios `sudo` (grupo `wheel`)
* Conexión a Internet
* `git` instalado (la base de `automaticArch` ya lo incluye)
* Conocimientos básicos de terminal

No se recomienda ejecutar este rice en sistemas productivos sin revisión previa.

---

## Instalación completa (desde la base de automaticArch)

### 1. Preparar la base con automaticArch

Si partes de cero, sigue el tutorial de **[automaticArch](https://github.com/Casey-Lux/automaticArch)** desde el live de Arch Linux hasta el reinicio:

```bash
# En el live de Arch (como root)
pacman -Sy git
git clone https://github.com/Casey-Lux/automaticArch
cd automaticArch
chmod +x archInstaller.sh
./archInstaller.sh
```

Tras el reinicio, inicia sesión con el usuario creado (no como `root`).

### 2. Clonar ArchRice

```bash
git clone https://github.com/Casey-Lux/ArchRice.git
cd ArchRice
```

### 3. Ejecutar el instalador

```bash
chmod +x autoinstall.sh
./autoinstall.sh
```

Ejecuta el script **como usuario normal** (no con `sudo`); el propio script usa `sudo` internamente para `pacman` y `chsh`.

El script:

* actualiza el sistema e instala los paquetes necesarios con `pacman --needed`
* activa (mejor esfuerzo) los servicios de audio de usuario de PipeWire
* copia las configuraciones a `$HOME` y `~/.config`
* respalda configuraciones existentes en `~/.archrice-backup-<fecha>`
* descarga wallpapers la primera vez (si `~/wallpapers` está vacío) e instala `scripts/wallpaper.py`
* instala Oh My Zsh, plugins y Powerlevel10k mediante `git clone`
* cambia la shell del usuario a `zsh` (con aviso si falla)

> El contenido del script debe revisarse antes de ejecutarse.

### 4. Aplicar la shell y el entorno gráfico

Reinicia la sesión o la shell para aplicar Zsh:

```bash
exec zsh
# o cierra sesión y vuelve a iniciarla
```

Después inicia el entorno gráfico desde una TTY:

```bash
startx
```

Qtile se cargará automáticamente desde `~/.xinitrc`.

### 5. Siguiente paso: evilArch (opcional)

Si quieres añadir herramientas de seguridad ofensiva seleccionadas, continúa con **[evilArch](https://github.com/Casey-Lux/evilArch)** desde el usuario normal:

```bash
git clone https://github.com/Casey-Lux/evilArch.git
cd evilArch
chmod +x evil-tools.sh evil-zsh-aliases.sh
./evil-tools.sh
./evil-zsh-aliases.sh
source ~/.zshrc
```

`evil-tools.sh` configura el repositorio BlackArch y luego instala únicamente la lista de herramientas seleccionadas. Para los detalles completos, consulta el README de [evilArch](https://github.com/Casey-Lux/evilArch).

---

## Instalación manual

Para aplicar configuraciones de forma selectiva:

```sh
install -d "$HOME/.config"
cp -r qtile picom rofi btop lf alacritty kitty "$HOME/.config/"
cp tmux/.tmux.conf "$HOME/.tmux.conf"
cp zsh/.zshrc zsh/.p10k.zsh "$HOME/"
cp xinit/.xinitrc "$HOME/.xinitrc"
install -D -m 0755 scripts/wallpaper.py "$HOME/wallpapers/wallpaper.py"
```

Instalar los paquetes requeridos por `autoinstall.sh`:

```sh
sudo pacman -S --needed git xorg-server xorg-xinit xorg-xrandr xorg-setxkbmap \
  qtile picom feh rofi alacritty kitty xterm neovim firefox thunar scrot btop \
  lf bat poppler zathura zathura-pdf-poppler xdg-utils brightnessctl tmux zsh \
  pipewire pipewire-pulse wireplumber libpulse \
  ttf-ubuntu-mono-nerd ttf-nerd-fonts-symbols ttf-fira-code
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

* El wallpaper se gestiona con `~/wallpapers/wallpaper.py` (instalado por el script) sobre la carpeta `~/wallpapers`.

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

## Solución de problemas

* **No se puede cambiar de workspace en cuanto se abre una ventana (Qtile 0.37.1 + `python-xcffib` 1.11.0):**
  `python-xcffib 1.11.0-1`, disponible en los repositorios de Arch Linux, omite el método generado `UnmapWindowUnchecked` que libqtile usa al ocultar o mover ventanas entre grupos. `qtile/config.py` incluye un alias de compatibilidad (`UnmapWindowUnchecked = UnmapWindow`) que restaura el funcionamiento de los workspaces. Cuando Arch actualice `python-xcffib` a una versión corregida (1.11.2 o superior; 1.14.0 ya está en `extra-testing`), el alias dejará de aplicarse automáticamente.

---

## Licencia

Este proyecto incluye una licencia abierta definida en el archivo LICENSE.
Asegúrate de revisar los términos de dicha licencia para entender permisos y restricciones antes de redistribuir o reutilizar el código.

---

## Aviso

Este proyecto recopila configuraciones propias y adaptaciones de recursos públicos.
Úsalo bajo tu propia responsabilidad y adáptalo a tu hardware y flujo de trabajo.
