# Zesthue

A complete Hyprland rice: Hyprland, Waybar, swaync, rofi, kitty, zsh, Thunar and their scripts, with a rofi wallpaper picker that recolours all of it from each wallpaper using matugen.


## Install

On a fresh Arch or CachyOS install, as your normal user (not with `sudo`):

```
curl -fsSL https://raw.githubusercontent.com/lemonxah/zesthue/main/install.sh | bash
```

That clones the repo to `~/.local/share/zesthue`, installs every package, and links the configs. Keep that folder: the configs are symlinks into it. Running the same command again pulls the latest version and re-links.

| Variant | Command |
| --- | --- |
| Configs only, no packages | `curl -fsSL https://raw.githubusercontent.com/lemonxah/zesthue/main/install.sh \| bash -s -- --no-packages` |
| Clone somewhere else | `curl -fsSL https://raw.githubusercontent.com/lemonxah/zesthue/main/install.sh \| ZESTHUE_DIR=~/storage/git/zesthue bash` |
| From an existing clone | `./install.sh --packages`, or `./install.sh` to only link the configs |

It also makes zsh your login shell (`chsh` asks for your password), then tells you how to start Hyprland. Log out, pick Hyprland on the login screen and log in: the dark theme for GTK, Qt and icons finishes setting itself up on that first login.

Monitors need no setup. The starter `monitors.lua` has one fallback rule that gives every screen its preferred resolution and refresh rate, places screens left to right, and picks the scale from pixel density. The starter Waybar config shows one bar on every screen, and Hyprland hands each screen its own workspaces. Name specific outputs in `monitors.lua` only if you want something else, such as a high-refresh mode the screen doesn't report as preferred (`hyprctl monitors` lists the names). The starter `nvidia.lua` only applies its settings when the NVIDIA driver is loaded.

`install.sh` is safe to re-run. It backs up anything it replaces to `~/.local/state/zesthue/install-backup-*`, swaps each file for its link in one step so a running Hyprland never sees a missing file, leaves existing machine files alone, and runs `zesthue seed` to create any missing generated files.

## What's in the repo

| Path | What it is | How `install.sh` installs it |
| --- | --- | --- |
| `home/` | Every shared config and script, laid out as in `$HOME` | Symlinked, so edits in either place are the same file |
| `local/` | Per-machine starter files: Hyprland's `hyprland.lua`, `monitors.lua`, `workspaces.lua`, `rules.lua` and `nvidia.lua`, and Waybar's `config.jsonc` (which bars go on which screens, persistent workspaces, the home disk path) | Copied once if missing, never overwritten, with `@HOME@` replaced by your home folder. Edit them for each computer |
| `assets/wallpapers/` | The default Neon City wallpaper | Copied to `~/Pictures/Wallpapers` on a fresh install |
| `packages.txt` | Every package the rice needs from the Arch and CachyOS repos | Installed by `./install.sh --packages` |

`hyprland.lua` stays a real file because Hyprland looks for `require`d modules next to the real path of `hyprland.lua`. The shared modules (`keybinds`, `theme`, `zesthue`, `autostart`) are symlinks beside it, so both kinds resolve.

## Wallpaper switcher

| Keys | Action |
| --- | --- |
| `Super + Ctrl + W` | Open the thumbnail picker |
| `Super + Shift + W` | Random wallpaper |

Picking a wallpaper:

1. Sets it on every monitor through hyprpaper's IPC.
2. Saves it to `~/.config/hypr/hyprpaper.conf`, so it survives a reboot.
3. Generates a palette with matugen and writes it to Hyprland borders, Waybar, rofi, kitty, fastfetch, swaync notifications, GTK apps such as Thunar, ZestBay, the zsh prompt and eza, then reloads them.

`zesthue default` restores the default colours, which last until the next pick.

### Commands

```
zesthue pick                  rofi thumbnail grid
zesthue random                random wallpaper other than the current one
zesthue set FILE              set a specific file
zesthue default               restore the default palette
zesthue gtk                   point GTK at the light or dark colours, following the system setting
zesthue current               print the current wallpaper path
```

### Settings

`~/.config/zesthue/wallpaper.conf`:

| Setting | Default | Meaning |
| --- | --- | --- |
| `WALLPAPER_DIRS` | `~/Pictures/Wallpapers` | Folders scanned recursively. Symlinked folders are followed. |
| `MATUGEN_SCHEME` | `scheme-vibrant` | Any matugen `--type`, e.g. `scheme-tonal-spot`, `scheme-fidelity` |
| `FIT_MODE` | `cover` | hyprpaper fit mode |
| `AUTO_THEME` | `1` | Set to `0` to change only the wallpaper |

## How the colours fit together

The configs read their colours from generated palette files instead of hard-coded values:

| Generated file | Read by |
| --- | --- |
| `~/.config/hypr/palette.lua` | `zesthue.lua` (borders, glow, shadow) |
| `~/.config/waybar/tokens/palette.css` | Waybar `style.css` via `@import` |
| `~/.config/rofi/palette.rasi` | rofi `config.rasi` via `@import` |
| `~/.config/kitty/kitty-theme.conf` | kitty `kitty.conf` via `include`; open windows reload on `SIGUSR1` |
| `~/.config/fastfetch/config.jsonc` | fastfetch directly; the whole config is generated, so edit the layout in `templates/fastfetch.jsonc` |
| `~/.config/ohmyposh/zesthue.omp.json` | oh-my-posh, loaded by `prompt.zsh`; it holds only the palette and extends `~/.config/zesthue/prompt.omp.json`, which holds the layout. Open shells re-initialise the prompt when either file changes |
| `~/.config/swaync/tokens/palette.css` | swaync `style.css` via `@import`; holds every colour variable, reloaded with `swaync-client -rs` |
| `~/.config/eza/theme.yml` | eza, read on every run. `LS_COLORS` overrides it, so the `ls` aliases run eza with `LS_COLORS=` |
| `~/.config/swayimg/colors.lua` | swayimg, loaded by `init.lua`, which falls back to the default palette if the file is missing. Read when swayimg starts |
| `~/.config/gtk-3.0/zesthue-{dark,light}.css` and the `gtk-4.0` pair | GTK via `gtk.css`, which `zesthue` rewrites to import the file matching the light or dark setting. Use the `adw-gtk3` theme so every colour comes from these names. GTK apps read them at startup, so reopen Thunar to see new colours. `desktop-theme` calls `zesthue gtk` when switching light and dark |
| `~/.config/zestbay/themes/zesthue.css` | ZestBay: pick **zesthue** once under Preferences › Appearance › Palette. ZestBay watches its themes folder and restyles itself within a second of the file changing, so it needs no reload. It holds a dark and a light set and follows ZestBay's Theme setting (System follows the light or dark switch) |
| `~/.local/share/icons/Papirus-Zesthue` and `Papirus-Zesthue-Dark` | Icon themes that inherit Papirus and override only the folder icons, pointing them at the Papirus folder colour nearest the wallpaper accent. Rebuilt on every wallpaper change without root. Used by GTK, Qt and rofi |

The templates are in `home/.config/zesthue/templates`, and the default palette is in `home/.config/zesthue/defaults`. The generated files are machine-specific and are not part of this repo.

## Prerequisites

Package names are for Arch and CachyOS.

### Core

Needed for the wallpaper switcher and recolouring. `install.sh` stops if the main commands are missing and points you at `--packages`.

| Package | Used for |
| --- | --- |
| `hyprland` | The compositor; the config uses the Lua format (0.57 or newer) |
| `hyprpaper` | Wallpaper, 0.8 or newer for the `wallpaper { }` block and IPC |
| `matugen` | Generates every palette from the wallpaper |
| `rofi` | App launcher and wallpaper picker, 2.x with native Wayland |
| `imagemagick` | Picker thumbnails |
| `jq` | Reads the monitor list from `hyprctl` |
| `util-linux` | `flock`, so two wallpaper changes can't overlap |
| `libnotify` | Wallpaper notifications |

### Desktop

| Package | Used for |
| --- | --- |
| `waybar` | Bar |
| `swaync` | Notification centre, opened from Waybar |
| `hyprpolkitagent` | Authentication prompts |
| `xdg-desktop-portal-hyprland`, `xdg-desktop-portal-gtk` | Screen sharing, screenshots and file pickers for sandboxed and browser apps |
| `hyprshutdown` | Clean logout from the exit keybind; falls back to plain exit without it |
| `grim`, `slurp`, `wl-clipboard`, `xdg-user-dirs` | Screenshot keybinds |
| `hyprpicker` | Freezes the screen during area selection so hover states can be captured; selection stays live without it |
| `playerctl` | Media play and pause key |
| `power-profiles-daemon` | Waybar power profile module |
| `network-manager-applet`, `blueman`, `pavucontrol` | Waybar network, Bluetooth and audio click actions |
| `thunar` | File manager, opened by Super+E and the Waybar button |
| `swayimg` | Image viewer and gallery, the default for images; recoloured from the wallpaper |
| `tumbler`, `ffmpegthumbnailer` | Image and video thumbnails in Thunar |
| `adw-gtk-theme` | GTK theme whose colours zesthue replaces with the wallpaper palette |
| `gvfs` | Drives, trash and network places in Thunar |
| `papirus-icon-theme` | Icons; zesthue recolours its folders |
| `plasma-workspace`, `kconfig`, `plasma-integration`, `breeze-icons`, `breeze-cursors` | The Waybar light/dark switch (`desktop-theme`) and Qt app theming |
| `ttf-jetbrains-mono-nerd`, `noto-fonts` | Fonts for kitty, Waybar, rofi and GTK apps |

### Terminal and shell

| Package | Used for |
| --- | --- |
| `kitty` | Terminal; recoloured live |
| `zsh` | Shell |
| `eza` | `ls`, `ll` and `lt`; recoloured live |
| `fzf` | Ctrl+R history search |
| `fastfetch` | System info shown when a terminal opens |
| oh-my-posh | Prompt. Not in the Arch repos: install it from the AUR as `oh-my-posh-bin`, or with the official installer into `~/.local/bin` |
| oh-my-zsh | Plugin framework, installed into `~/.oh-my-zsh` with its own installer |
| zsh plugins | `zsh-autosuggestions`, `zsh-syntax-highlighting` and `fast-syntax-highlighting`, cloned into `~/.oh-my-zsh/custom/plugins` |

The full list is `packages.txt`. `./install.sh --packages` installs all of it, then installs oh-my-posh from the AUR through `paru` or `yay` (or its official installer into `~/.local/bin` if neither is present), and clones oh-my-zsh and the three plugins.

The Waybar launcher buttons also open `brave`, `code`, `obsidian`, `spotify` and `onlyoffice-desktopeditors`, the browser keybind opens `firefox`, and Super+Z and Super+F10–F12 drive `zestbay`. Swap them for your own apps.

