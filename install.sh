#!/usr/bin/env bash

set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin_dir="${HOME}/.local/bin"
kitty_config="${HOME}/.config/kitty/kitty.conf"
kitty_lines=(
  "allow_remote_control socket-only"
  "listen_on unix:@kitty-{kitty_pid}.sock"
)

info() {
  printf '[restses] %s\n' "$*"
}

warn() {
  printf '[restses] %s\n' "$*" >&2
}

require_file() {
  [[ -f "$1" ]] || {
    warn "missing required file: $1"
    exit 1
  }
}

check_dependency() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    info "found dependency: $name"
  else
    warn "missing dependency: $name"
    return 1
  fi
}

install_file() {
  local source="$1"
  local target="$2"
  local mode="$3"

  install -Dm"$mode" "$source" "$target"
  info "installed $(basename "$target") -> $target"
}

file_has_exact_line() {
  local line="$1"
  local file="$2"

  if command -v rg >/dev/null 2>&1; then
    rg -qxF "$line" "$file" >/dev/null 2>&1
  else
    grep -Fxq "$line" "$file"
  fi
}

patch_kitty_conf() {
  local line

  mkdir -p "$(dirname "$kitty_config")"
  touch "$kitty_config"

  for line in "${kitty_lines[@]}"; do
    if ! file_has_exact_line "$line" "$kitty_config"; then
      printf '\n%s\n' "$line" >> "$kitty_config"
      info "added to kitty.conf: $line"
    else
      info "kitty.conf already contains: $line"
    fi
  done
}

maybe_install_rofi_config() {
  :
}

main() {
  local missing=0

  require_file "$repo_dir/bin/restses"

  check_dependency kitty || missing=1
  if [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
    check_dependency rofi || missing=1
  fi
  check_dependency fzf || warn "interactive terminal mode will not work until fzf is installed"

  if [[ "$missing" -ne 0 ]]; then
    warn "installing files anyway, but you are missing required dependencies"
  fi

  mkdir -p "$bin_dir"

  install_file "$repo_dir/bin/restses" "$bin_dir/restses" 755

  patch_kitty_conf
  maybe_install_rofi_config

  info "done"
  info "restart kitty after the first install so listen_on takes effect"
  info "then run: restses saveas dev"
}

main "$@"
