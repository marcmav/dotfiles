#!/usr/bin/env bash
#
# Links the configs in this repo to where each program looks for them.
# Safe to run again: links that are already right are left alone, and any file
# in the way is moved to a backup folder, never deleted.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./install.sh [option]

  (no option)   Link every config into place
  --dry-run     Show what would happen without changing anything
  --check       Report links, packages and shell that need attention
  --packages    Install missing packages (asks for your sudo password)
  --help        Show this help
EOF
}

repo=$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")
config=${XDG_CONFIG_HOME:-$HOME/.config}
backup_dir=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/backups/$(date +%Y%m%d-%H%M%S)

# path in the repo | where it belongs
links=(
  "zsh/zshrc|$HOME/.zshrc"
  "zsh/zprofile|$HOME/.zprofile"
  "alacritty/alacritty.toml|$config/alacritty/alacritty.toml"
  "tmux/tmux.conf|$config/tmux/tmux.conf"
  "fontconfig/fonts.conf|$config/fontconfig/fonts.conf"
  "nvim/stylua.toml|$config/nvim/stylua.toml"
  "nvim/lua/config/autocmds.lua|$config/nvim/lua/config/autocmds.lua"
  "nvim/lua/config/keymaps.lua|$config/nvim/lua/config/keymaps.lua"
  "nvim/lua/config/options.lua|$config/nvim/lua/config/options.lua"
)

# Every Firefox and LibreWolf profile that has been opened at least once.
# Profile folder names are random, so they are looked up on each run.
add_browser_profiles() {
  local prefs
  for prefs in \
    "$config"/mozilla/firefox/*/prefs.js "$HOME"/.mozilla/firefox/*/prefs.js \
    "$config"/librewolf/librewolf/*/prefs.js "$HOME"/.librewolf/*/prefs.js; do
    [[ -f $prefs ]] || continue
    links+=("firefox/chrome|${prefs%/prefs.js}/chrome")
  done
}

dry_run=false
problems=0

say() { printf '%-9s %s\n' "$1" "$2"; }
warn() { say "$1" "$2"; problems=$((problems + 1)); }
short() { printf '%s' "${1/#"$HOME"/\~}"; }
run() { "$dry_run" || "$@"; }

# True when both paths reach the same file, also through a linked parent folder.
is_linked() { [[ -e $2 && $2 -ef $1 ]]; }

link() {
  local source=$repo/$1 target=$2 backup

  if is_linked "$source" "$target"; then
    say ok "$(short "$target")"
    return
  fi

  if [[ -e $target || -L $target ]]; then
    backup=$backup_dir/${target#"$HOME"/}
    say backup "$(short "$target") -> $(short "$backup")"
    run mkdir -p -- "$(dirname -- "$backup")"
    run mv -- "$target" "$backup"
  fi

  say link "$(short "$target") -> $(short "$source")"
  run mkdir -p -- "$(dirname -- "$target")"
  run ln -s -- "$source" "$target"
}

read_packages() { sed -E 's/#.*//; s/[[:space:]]+//g; /^$/d' "$repo/$1"; }

missing_packages() {
  local package
  while read -r package; do
    pacman -Q "$package" &>/dev/null || printf '%s\n' "$package"
  done < <(read_packages "$1")
}

install_packages() {
  local -a missing
  command -v pacman >/dev/null || { echo "pacman not found: --packages only works on Arch." >&2; exit 1; }

  mapfile -t missing < <(missing_packages packages.txt)
  if ((${#missing[@]})); then
    sudo pacman -S --needed -- "${missing[@]}"
  fi

  mapfile -t missing < <(missing_packages packages-aur.txt)
  if ((${#missing[@]})); then
    command -v yay >/dev/null || { echo "Install these from the AUR yourself: ${missing[*]}" >&2; exit 1; }
    yay -S --needed -- "${missing[@]}"
  fi
  echo "All packages are installed."
}

check() {
  local entry source target package shell

  for entry in "${links[@]}"; do
    source=$repo/${entry%%|*} target=${entry#*|}
    if is_linked "$source" "$target"; then
      say ok "$(short "$target")"
    elif [[ -L $target ]]; then
      warn wrong "$(short "$target") points to $(readlink -- "$target")"
    elif [[ -e $target ]]; then
      warn "not-link" "$(short "$target") is a separate copy. Compare: diff $(printf '%q %q' "$source" "$target")"
    else
      warn missing "$(short "$target")"
    fi
  done

  if command -v pacman >/dev/null; then
    while read -r package; do
      warn missing "package $package"
    done < <(missing_packages packages.txt; missing_packages packages-aur.txt)
  fi

  shell=$(getent passwd "$(id -un)" | cut -d: -f7)
  if [[ $shell == */zsh ]]; then
    say ok "login shell is $shell"
  else
    warn shell "login shell is $shell. To change it: chsh -s /usr/bin/zsh"
  fi

  echo
  if ((problems)); then
    echo "$problems to look at."
    return 1
  fi
  echo "Everything is in place."
}

main() {
  case ${1:-} in
    "") ;;
    --dry-run) dry_run=true ;;
    --check) ;;
    --packages) install_packages; return ;;
    -h | --help) usage; return ;;
    *) usage >&2; return 2 ;;
  esac

  add_browser_profiles
  if [[ ${1:-} == --check ]]; then
    check
    return
  fi

  local entry
  for entry in "${links[@]}"; do
    link "${entry%%|*}" "${entry#*|}"
  done

  echo
  if "$dry_run"; then
    echo "Dry run: nothing was changed."
  else
    echo "Done. Run ./install.sh --check to see if anything is left to do."
  fi
}

main "$@"
