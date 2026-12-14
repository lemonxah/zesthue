#!/usr/bin/env bash
set -euo pipefail

bootstrap() {
    local url="${ZESTHUE_REPO:-https://github.com/lemonxah/zesthue.git}"
    local dir="${ZESTHUE_DIR:-$HOME/.local/share/zesthue}"
    if (( EUID == 0 )); then
        printf 'Run this as your normal user, not with sudo. It asks for your password when it needs it.\n' >&2
        exit 1
    fi
    if ! command -v git >/dev/null 2>&1; then
        sudo pacman -S --needed git </dev/tty
    fi
    if [[ -d "$dir/.git" ]]; then
        printf 'Updating zesthue in %s\n' "$dir"
        git -C "$dir" pull --ff-only
    else
        printf 'Downloading zesthue to %s\n' "$dir"
        mkdir -p "$(dirname "$dir")"
        git clone --depth 1 "$url" "$dir"
    fi
    (( $# )) || set -- --packages
    exec bash "$dir/install.sh" "$@" </dev/tty
}

script_path="${BASH_SOURCE[0]:-}"
if [[ -z "$script_path" || ! -d "$(dirname "$script_path")/home" ]]; then
    bootstrap "$@"
fi

repo="$(cd "$(dirname "$script_path")" && pwd)"
src="$repo/home"
local_src="$repo/local"
backup="${XDG_STATE_HOME:-$HOME/.local/state}/zesthue/install-backup-$(date +%Y%m%d-%H%M%S)"
wallpaper_dir="$HOME/Pictures/Wallpapers"
zsh_plugins=(
    "zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions"
    "zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting"
    "fast-syntax-highlighting https://github.com/zdharma-continuum/fast-syntax-highlighting"
)

usage() {
    printf 'Usage: %s [--packages | --no-packages]\n\n  --packages     install the packages in packages.txt, oh-my-posh, oh-my-zsh and its plugins first\n  --no-packages  only link the configs (the default when run from a clone)\n' "$(basename "$0")" >&2
    exit 2
}

install_packages=0
for arg in "$@"; do
    case "$arg" in
        --packages) install_packages=1 ;;
        --no-packages) install_packages=0 ;;
        *) usage ;;
    esac
done

if (( install_packages )); then
    mapfile -t packages < <(grep -Ev '^[[:space:]]*$' "$repo/packages.txt")
    sudo pacman -S --needed "${packages[@]}"
    if ! command -v oh-my-posh >/dev/null 2>&1; then
        if command -v paru >/dev/null 2>&1; then
            paru -S --needed oh-my-posh-bin
        elif command -v yay >/dev/null 2>&1; then
            yay -S --needed oh-my-posh-bin
        else
            mkdir -p "$HOME/.local/bin"
            curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d "$HOME/.local/bin"
        fi
    fi
    if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
        git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh "$HOME/.oh-my-zsh"
    fi
    for entry in "${zsh_plugins[@]}"; do
        name=${entry%% *}
        url=${entry#* }
        dir="$HOME/.oh-my-zsh/custom/plugins/$name"
        [[ -d "$dir" ]] || git clone --depth 1 "$url" "$dir"
    done
fi

missing=()
for cmd in hyprctl hyprpaper rofi magick matugen jq flock waybar swaync kitty zsh eza thunar; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if (( ${#missing[@]} )); then
    printf 'Missing: %s\nRun %s --packages, or see packages.txt.\n' "${missing[*]}" "$0" >&2
    exit 1
fi

while IFS= read -r -d '' file; do
    rel=${file#"$src/"}
    dest="$HOME/$rel"
    if [[ -L "$dest" && "$(readlink "$dest")" == "$file" ]]; then
        continue
    fi
    mkdir -p "$(dirname "$dest")"
    if [[ -e "$dest" || -L "$dest" ]]; then
        mkdir -p "$backup/$(dirname "$rel")"
        cp -P "$dest" "$backup/$rel"
        printf 'backed up ~/%s\n' "$rel"
    fi
    ln -sfn "$file" "$dest.zesthue-new"
    mv -Tf "$dest.zesthue-new" "$dest"
    printf 'linked    ~/%s\n' "$rel"
done < <(find "$src" \( -type f -o -type l \) -print0)

while IFS= read -r -d '' file; do
    rel=${file#"$local_src/"}
    dest="$HOME/$rel"
    if [[ -L "$dest" && "$(readlink "$dest")" == "$src/"* ]]; then
        mkdir -p "$backup/$(dirname "$rel")"
        cp -P "$dest" "$backup/$rel"
        rm -f "$dest"
        printf 'replaced  ~/%s  (was a link to a shared file, now a machine file)\n' "$rel"
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        continue
    fi
    mkdir -p "$(dirname "$dest")"
    content=$(<"$file")
    printf '%s\n' "${content//@HOME@/$HOME}" > "$dest"
    printf 'copied    ~/%s  (machine-specific, edit it for this computer)\n' "$rel"
done < <(find "$local_src" -type f -print0)

find "$src/.local/bin" "$src/.config/hypr/scripts" -type f -exec chmod +x {} +

if [[ ! -f "$HOME/.config/hypr/hyprpaper.conf" ]]; then
    mkdir -p "$wallpaper_dir"
    [[ -e "$wallpaper_dir/neon-city.png" ]] || cp "$repo/assets/wallpapers/neon-city.png" "$wallpaper_dir/neon-city.png"
    printf 'splash = false\nwallpaper {\n    monitor =\n    path = %s\n    fit_mode = cover\n}\n' "$wallpaper_dir/neon-city.png" > "$HOME/.config/hypr/hyprpaper.conf"
    printf 'created   ~/.config/hypr/hyprpaper.conf\n'
fi

"$HOME/.local/bin/zesthue" seed
xdg-mime default thunar.desktop inode/directory 2>/dev/null || true
if [[ -f /usr/share/applications/swayimg.desktop ]]; then
    for type in $(grep "^MimeType=" /usr/share/applications/swayimg.desktop | cut -d= -f2 | tr ";" " "); do
        xdg-mime default swayimg.desktop "$type" 2>/dev/null || true
    done
fi

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/zesthue"
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    "$HOME/.local/bin/desktop-theme" dark || true
else
    mkdir -p "$state_dir"
    : > "$state_dir/first-login"
fi

zsh_path=$(command -v zsh)
login_shell=$(getent passwd "$(id -un)" | cut -d: -f7)
if [[ "$(basename "$login_shell")" != zsh ]]; then
    printf 'Making zsh your login shell. chsh asks for your password.\n'
    if ! chsh -s "$zsh_path"; then
        printf 'Could not change the shell. Run this yourself: chsh -s %s\n' "$zsh_path" >&2
    fi
fi

printf '\nDone.\n'
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    printf 'Open a new terminal to get zsh. Super+Ctrl+W picks a wallpaper.\n'
elif systemctl is-enabled display-manager.service >/dev/null 2>&1; then
    printf 'Log out, choose Hyprland on the login screen, and log in. The theme finishes setting itself up on that first login.\n'
else
    printf 'Log out, log back in on the text console, and type start-hyprland. The theme finishes setting itself up on that first login.\n'
fi
