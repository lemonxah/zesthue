#!/usr/bin/env bash
set -euo pipefail

destination="${2:-clipboard}"
case "$destination" in
    clipboard|save) ;;
    *) printf 'Usage: %s [region|all] [clipboard|save]\n' "$0" >&2; exit 2 ;;
esac

freeze_pid=""

unfreeze() {
    [[ -n "$freeze_pid" ]] || return 0
    kill "$freeze_pid" 2>/dev/null || true
    wait "$freeze_pid" 2>/dev/null || true
    freeze_pid=""
}
trap unfreeze EXIT

freeze() {
    command -v hyprpicker >/dev/null 2>&1 || return 0
    hyprpicker -r -z >/dev/null 2>&1 &
    freeze_pid=$!
    for _ in {1..40}; do
        if ! kill -0 "$freeze_pid" 2>/dev/null; then
            freeze_pid=""
            return 0
        fi
        [[ "$(hyprctl layers 2>/dev/null)" == *"namespace: hyprpicker"* ]] && return 0
        sleep 0.025
    done
    return 0
}

capture_args=()
case "${1:-region}" in
    region)
        freeze
        # Escape cancels selection without saving a file or changing the clipboard.
        geometry="$(slurp)" || exit 0
        [[ -n "$geometry" ]] || exit 0
        capture_args=(-g "$geometry")
        ;;
    all) ;;
    *) printf 'Usage: %s [region|all] [clipboard|save]\n' "$0" >&2; exit 2 ;;
esac

if [[ "$destination" == clipboard ]]; then
    if grim "${capture_args[@]}" - | wl-copy --type image/png; then
        unfreeze
        notify-send -a Screenshot 'Screenshot copied' 'Ready to paste. No file saved.' || true
    else
        unfreeze
        notify-send -a Screenshot -u critical 'Screenshot failed' 'Could not capture or copy the screen.' || true
        exit 1
    fi
    exit 0
fi

pictures_dir="$(xdg-user-dir PICTURES 2>/dev/null)" || pictures_dir="$HOME/Pictures"
screenshot_dir="${pictures_dir:-$HOME/Pictures}/Screenshots"
mkdir -p -- "$screenshot_dir"
screenshot_file="$(mktemp --tmpdir="$screenshot_dir" --suffix=.png "Screenshot-$(date +%Y-%m-%d_%H-%M-%S)-XXXXXX")"

if ! grim "${capture_args[@]}" "$screenshot_file"; then
    unfreeze
    rm -f -- "$screenshot_file"
    notify-send -a Screenshot -u critical 'Screenshot failed' 'Could not capture the screen.' || true
    exit 1
fi
unfreeze

if wl-copy --type image/png < "$screenshot_file"; then
    notify-send -a Screenshot 'Screenshot saved and copied' "$screenshot_file" || true
else
    notify-send -a Screenshot 'Screenshot saved' "$screenshot_file (clipboard unavailable)" || true
fi
