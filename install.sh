#!/bin/sh
# Installs or updates freepass-wifi for this computer and turns it on.
# An update keeps it off when it was turned off.
#   curl -fsSL https://raw.githubusercontent.com/freepass-wifi/freepass-wifi/main/install.sh | sh
set -eu

tmp=

cleanup() {
  [ -n "$tmp" ] && { rm -rf -- "$tmp" || true; }
  tmp=
}

fail() {
  echo "error: $*" >&2
  exit 1
}

install_macos() {
  command -v brew >/dev/null 2>&1 || fail "Homebrew is required: https://brew.sh"
  taps=$(brew tap)
  if printf '%s\n' "$taps" | grep -Fqx 'freepass-wifi/freepass-wifi'; then
    brew update || echo "warning: brew update failed; continuing" >&2
  else
    brew tap freepass-wifi/freepass-wifi https://github.com/freepass-wifi/freepass-wifi
  fi
  if brew list --formula freepass-wifi >/dev/null 2>&1; then
    brew upgrade freepass-wifi/freepass-wifi/freepass-wifi
  else
    brew install freepass-wifi/freepass-wifi/freepass-wifi
  fi
}

install_linux() {
  for cmd in curl tar sha256sum; do
    command -v "$cmd" >/dev/null 2>&1 || fail "$cmd is required"
  done
  case "$(uname -m)" in
    x86_64 | amd64) arch=amd64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *) fail "unsupported architecture: $(uname -m)" ;;
  esac
  asset="freepass-wifi-linux-$arch.tar.gz"
  url="https://github.com/freepass-wifi/freepass-wifi-linux/releases/latest/download/$asset"
  tmp=$(mktemp -d)
  trap cleanup EXIT
  trap 'cleanup; trap - HUP; kill -HUP $$' HUP
  trap 'cleanup; trap - INT; kill -INT $$' INT
  trap 'cleanup; trap - TERM; kill -TERM $$' TERM
  curl -fsSL -o "$tmp/$asset" "$url" || fail "cannot download $asset"
  curl -fsSL -o "$tmp/$asset.sha256" "$url.sha256" || fail "cannot download $asset.sha256"
  expected=
  IFS=$(printf ' \t\r') read -r expected _ < "$tmp/$asset.sha256" || true
  case "$expected" in
    *[!0123456789abcdef]* | "") fail "invalid checksum file for $asset" ;;
  esac
  [ "${#expected}" -eq 64 ] || fail "invalid checksum file for $asset"
  actual_line=$(cd "$tmp" && sha256sum "$asset") || fail "cannot checksum $asset"
  actual=${actual_line%%[[:space:]]*}
  [ "$expected" = "$actual" ] || fail "checksum mismatch for $asset"
  mkdir "$tmp/package"
  tar -xzf "$tmp/$asset" -C "$tmp/package"
  (cd "$tmp/package" && ./install.sh)
}

main() {
  was_off=false
  if command -v freepass-wifi >/dev/null 2>&1; then
    case "$(freepass-wifi status 2>/dev/null || true)" in
      "freepass-wifi is off (not installed)"*) was_off=false ;;
      "freepass-wifi is off"*) was_off=true ;;
    esac
  fi

  case "$(uname -s)" in
    Darwin) install_macos ;;
    Linux) install_linux ;;
    *) fail "unsupported system: $(uname -s)" ;;
  esac

  hash -r
  command -v freepass-wifi >/dev/null 2>&1 ||
    fail "freepass-wifi not found on PATH after install"

  if [ "$was_off" = true ]; then
    freepass-wifi status
  else
    freepass-wifi on
  fi
}

main "$@"
