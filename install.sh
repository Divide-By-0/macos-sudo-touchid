#!/usr/bin/env bash
set -euo pipefail

repo="${REPO:-Divide-By-0/macos-sudo-touchid}"
ref="${REF:-main}"
prefix="${PREFIX:-/usr/local}"
enable_after_install=0
enable_args=()

usage() {
  cat <<EOF
Usage: install.sh [--prefix DIR] [--enable] [--install-reattach] [--no-ignore-ard]

Installs sudo-touchid-fix and tsudo to DIR/bin.

Options:
  --prefix DIR          Install prefix. Default: /usr/local
  --enable              Run sudo-touchid-fix enable after install.
  --install-reattach    With --enable, install pam-reattach using Homebrew if missing.
  --no-ignore-ard       With --enable, skip the current-user ignoreArd workaround.
EOF
}

while (($#)); do
  case "$1" in
    --prefix)
      (($# >= 2)) || { printf 'install.sh: --prefix needs a value\n' >&2; exit 2; }
      prefix="$2"
      shift
      ;;
    --enable)
      enable_after_install=1
      ;;
    --install-reattach|--no-ignore-ard|--no-reattach)
      enable_args+=("$1")
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'install.sh: unknown option: %s\n' "$1" >&2
      exit 2
      ;;
  esac
  shift
done

if [[ "$(uname -s)" != "Darwin" ]]; then
  printf 'install.sh: this installer only supports macOS\n' >&2
  exit 1
fi

bin_dir="$prefix/bin"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

base_url="https://raw.githubusercontent.com/$repo/$ref"
for tool in sudo-touchid-fix tsudo; do
  curl -fsSL "$base_url/$tool" -o "$tmp_dir/$tool"
  chmod 0755 "$tmp_dir/$tool"
done

if [[ -w "$bin_dir" ]]; then
  install -m 0755 "$tmp_dir/sudo-touchid-fix" "$bin_dir/sudo-touchid-fix"
  install -m 0755 "$tmp_dir/tsudo" "$bin_dir/tsudo"
else
  sudo mkdir -p "$bin_dir"
  sudo install -m 0755 "$tmp_dir/sudo-touchid-fix" "$bin_dir/sudo-touchid-fix"
  sudo install -m 0755 "$tmp_dir/tsudo" "$bin_dir/tsudo"
fi

printf 'Installed:\n'
printf '  %s/sudo-touchid-fix\n' "$bin_dir"
printf '  %s/tsudo\n' "$bin_dir"

if ((enable_after_install)); then
  "$bin_dir/sudo-touchid-fix" enable "${enable_args[@]}"
else
  printf '\nNext step:\n'
  printf '  sudo-touchid-fix enable --install-reattach\n'
fi
