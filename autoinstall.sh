#!/usr/bin/env bash
# Instalador de ArchRice para Arch Linux.
# Ejecutar como usuario normal (sin sudo); el script usa sudo internamente.

set -Eeuo pipefail
export LC_ALL=C

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# Las configuraciones del repo usan ~/.config de forma explícita.
CONFIG_DIR="$HOME/.config"
WALLPAPER_REPO="https://github.com/Casey-Lux/wallpapers-Qtile.git"

BACKUP_DIR=""
TEMP_DIRS=()
USER_NAME="$(id -un)"

die() {
    echo "ERROR: $*" >&2
    exit 1
}

warn() {
    echo "AVISO: $*" >&2
}

log() {
    echo "===> $*"
}

on_error() {
    local rc=$?
    echo "ERROR: fallo en la línea $1 (código de salida $rc)" >&2
    exit "$rc"
}

cleanup() {
    local rc=$?
    trap - EXIT ERR
    set +e
    local dir
    for dir in "${TEMP_DIRS[@]}"; do
        if [[ -n "$dir" && -d "$dir" ]]; then
            rm -rf -- "$dir"
        fi
    done
    exit "$rc"
}

trap cleanup EXIT
trap 'on_error $LINENO' ERR

# =========================
# Comprobaciones previas
# =========================
[[ $EUID -ne 0 ]] || die "No ejecutes este script con sudo/root. Ejecútalo como tu usuario normal."
[[ -n "${HOME:-}" && "$HOME" != "/" && -w "$HOME" ]] || die "HOME inválido: '$HOME'."
command -v sudo >/dev/null 2>&1 || die "sudo no está instalado."
command -v pacman >/dev/null 2>&1 || die "pacman no encontrado; esto no es Arch Linux."

for required_dir in qtile xinit alacritty kitty picom zsh tmux lf rofi btop scripts; do
    [[ -d "$SCRIPT_DIR/$required_dir" ]] \
        || die "Falta el directorio requerido: $SCRIPT_DIR/$required_dir"
done

# =========================
# Utilidades
# =========================
backup_item() {
    local target="$1"
    [[ -e "$target" || -L "$target" ]] || return 0

    if [[ -z "$BACKUP_DIR" ]]; then
        BACKUP_DIR="$HOME/.archrice-backup-$(date +%Y%m%d-%H%M%S)"
        mkdir -p -- "$BACKUP_DIR"
    fi

    local rel="${target#"$HOME"/}"
    local dest="$BACKUP_DIR/$rel"
    mkdir -p -- "$(dirname -- "$dest")"
    cp -a -- "$target" "$dest"
}

install_dir() {
    local src="$1" dst="$2"
    [[ -d "$src" ]] || die "Directorio origen inexistente: $src"
    [[ -n "$dst" && "$dst" != "/" ]] || die "Destino inválido: $dst"
    backup_item "$dst"
    rm -rf -- "$dst"
    install -d -- "$(dirname -- "$dst")"
    cp -a -- "$src" "$dst"
}

install_file() {
    local src="$1" dst="$2" mode="${3:-0644}"
    [[ -f "$src" ]] || die "Archivo origen inexistente: $src"
    backup_item "$dst"
    install -D -m "$mode" -- "$src" "$dst"
}

clone_if_missing() {
    local url="$1" dest="$2"
    if [[ ! -d "$dest" ]]; then
        git clone --depth 1 -- "$url" "$dest"
    fi
}

# =========================
# Paquetes
# =========================
# Incluye solo lo necesario para las configuraciones de este repositorio.
PACKAGES=(
    git
    xorg-server
    xorg-xinit
    xorg-xrandr
    xorg-setxkbmap
    qtile
    picom
    feh
    rofi
    alacritty
    kitty
    xterm
    neovim
    firefox
    thunar
    scrot
    btop
    lf
    bat
    poppler
    zathura
    zathura-pdf-poppler
    xdg-utils
    brightnessctl
    tmux
    zsh
    pipewire
    pipewire-pulse
    wireplumber
    libpulse
    ttf-ubuntu-mono-nerd
    ttf-nerd-fonts-symbols
    ttf-fira-code
)

log "Actualizando sistema"
sudo pacman -Syu --noconfirm

log "Instalando paquetes"
sudo pacman -S --needed --noconfirm "${PACKAGES[@]}"

command -v git >/dev/null 2>&1 || die "git no está disponible tras la instalación."

# Mejor esfuerzo: habilitar audio de usuario si la sesión systemd está disponible.
if systemctl --user list-unit-files >/dev/null 2>&1; then
    systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service \
        >/dev/null 2>&1 || warn "No se pudieron habilitar los servicios de audio de usuario."
fi

# =========================
# Qtile y entorno gráfico
# =========================
log "Copiando configuración de Qtile"
install_dir "$SCRIPT_DIR/qtile" "$CONFIG_DIR/qtile"
chmod +x "$CONFIG_DIR/qtile/autostart.sh"

log "Instalando .xinitrc"
install_file "$SCRIPT_DIR/xinit/.xinitrc" "$HOME/.xinitrc" 0755

log "Copiando configuraciones de Alacritty, Kitty y Picom"
install_file "$SCRIPT_DIR/alacritty/alacritty.toml" "$CONFIG_DIR/alacritty/alacritty.toml"
install_file "$SCRIPT_DIR/kitty/kitty.conf" "$CONFIG_DIR/kitty/kitty.conf"
install_file "$SCRIPT_DIR/picom/picom.conf" "$CONFIG_DIR/picom/picom.conf"

# =========================
# Wallpapers
# =========================
log "Preparando wallpapers"
if [[ ! -d "$HOME/wallpapers" || -z "$(ls -A -- "$HOME/wallpapers" 2>/dev/null || true)" ]]; then
    tmp_dir="$(mktemp -d)"
    TEMP_DIRS+=("$tmp_dir")
    if git clone --depth 1 -- "$WALLPAPER_REPO" "$tmp_dir/repo"; then
        if [[ -d "$tmp_dir/repo/wallpapers" ]]; then
            install -d -- "$HOME/wallpapers"
            cp -a -- "$tmp_dir/repo/wallpapers/." "$HOME/wallpapers/"
        else
            warn "El repositorio de wallpapers no contiene la carpeta wallpapers/."
        fi
    else
        warn "No se pudieron descargar los wallpapers; continúa sin fondos."
    fi
fi

# Usamos nuestro wallpaper.py (sin rutas hardcodeadas) en lugar del script upstream.
install_file "$SCRIPT_DIR/scripts/wallpaper.py" "$HOME/wallpapers/wallpaper.py" 0755

# =========================
# Zsh
# =========================
log "Instalando Oh My Zsh y plugins"
clone_if_missing "https://github.com/ohmyzsh/ohmyzsh.git" "$HOME/.oh-my-zsh"

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
install -d -- "$ZSH_CUSTOM/plugins" "$ZSH_CUSTOM/themes"
clone_if_missing "https://github.com/zsh-users/zsh-autosuggestions" \
    "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone_if_missing "https://github.com/zsh-users/zsh-syntax-highlighting" \
    "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
clone_if_missing "https://github.com/romkatv/powerlevel10k.git" \
    "$ZSH_CUSTOM/themes/powerlevel10k"

log "Copiando configuración de Zsh"
install_file "$SCRIPT_DIR/zsh/.zshrc" "$HOME/.zshrc"
install_file "$SCRIPT_DIR/zsh/.p10k.zsh" "$HOME/.p10k.zsh"

CURRENT_SHELL="$(getent passwd "$USER_NAME" | cut -d: -f7 || true)"
if [[ "$CURRENT_SHELL" != "/usr/bin/zsh" ]]; then
    log "Cambiando shell de $USER_NAME a zsh"
    sudo chsh -s /usr/bin/zsh "$USER_NAME" \
        || warn "No se pudo cambiar la shell; ejecuta: chsh -s /usr/bin/zsh"
fi

# =========================
# Otras configuraciones
# =========================
log "Copiando configuración de tmux"
install_file "$SCRIPT_DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"

log "Copiando configuración de lf"
install_dir "$SCRIPT_DIR/lf" "$CONFIG_DIR/lf"
chmod +x "$CONFIG_DIR/lf/previewer.sh"

log "Copiando configuración de rofi"
install_dir "$SCRIPT_DIR/rofi" "$CONFIG_DIR/rofi"

log "Copiando configuración de btop"
install_file "$SCRIPT_DIR/btop/btop.conf" "$CONFIG_DIR/btop/btop.conf"

log "Listo. Reinicia sesión para aplicar Zsh y el entorno gráfico."
if [[ -n "$BACKUP_DIR" ]]; then
    echo "Respaldo de configuraciones anteriores: $BACKUP_DIR"
fi
