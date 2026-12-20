#!/bin/sh
# Installs or updates freepass-wifi for this computer and turns it on.
# An update keeps it off when it was turned off.
#   curl -fsSL https://raw.githubusercontent.com/freepass-wifi/freepass-wifi/main/install.sh | sh
set -eu

tmp=

cleanup() {
  if [ -n "$tmp" ]; then
    rm -rf -- "$tmp" || true
    tmp=
  fi
}

fail() {
  echo "error: $*" >&2
  exit 1
}

is_sha256() {
  case "$1" in
    *[!0123456789abcdefABCDEF]* | "") return 1 ;;
  esac
  [ "${#1}" -eq 64 ]
}

normalize_sha256() {
  case "$1" in
    *[ABCDEF]*) printf '%s' "$1" | LC_ALL=C tr 'ABCDEF' 'abcdef' ;;
    *) printf '%s' "$1" ;;
  esac
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1"
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1"
  else
    fail "sha256sum or shasum is required"
  fi
}

check_archive() {
  archive=$1
  list=$(tar -tzf "$archive") || fail "cannot list archive $archive"
  [ -n "$list" ] || fail "empty archive $archive"
  printf '%s\n' "$list" | while IFS= read -r entry; do
    case "$entry" in
      /* | .. | ../* | */../* | */..)
        fail "unsafe path in archive: $entry"
        ;;
    esac
  done || exit 1

  vlist=$(tar -tvzf "$archive") || fail "cannot inspect archive $archive"
  printf '%s\n' "$vlist" | while IFS= read -r line; do
    case "$line" in
      -* | d*) ;;
      *)
        fail "unsafe entry in archive: $line"
        ;;
    esac
  done || exit 1
}

install_macos() {
  command -v brew >/dev/null 2>&1 || fail "Homebrew is required: https://brew.sh"
  brew tap freepass-wifi/freepass-wifi https://github.com/freepass-wifi/freepass-wifi
  if brew list --formula freepass-wifi >/dev/null 2>&1; then
    brew upgrade freepass-wifi/freepass-wifi/freepass-wifi
  else
    brew install freepass-wifi/freepass-wifi/freepass-wifi
  fi
}

install_linux() {
  command -v curl >/dev/null 2>&1 || fail "curl is required"
  command -v tar >/dev/null 2>&1 || fail "tar is required"
  if ! command -v sha256sum >/dev/null 2>&1 && ! command -v shasum >/dev/null 2>&1; then
    fail "sha256sum or shasum is required"
  fi
  case "$(uname -m)" in
    x86_64 | amd64) arch=amd64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *) fail "unsupported architecture: $(uname -m)" ;;
  esac
  asset="freepass-wifi-linux-$arch.tar.gz"
  url="https://github.com/freepass-wifi/freepass-wifi-linux/releases/latest/download/$asset"
  old_umask=$(umask)
  umask 077
  trap cleanup EXIT
  trap 'cleanup; trap - HUP; kill -HUP $$' HUP
  trap 'cleanup; trap - INT; kill -INT $$' INT
  trap 'cleanup; trap - TERM; kill -TERM $$' TERM
  tmp=$(mktemp -d)
  chmod 700 -- "$tmp"
  curl -fsSL --proto '=https' --tlsv1.2 -o "$tmp/$asset" "$url" || fail "cannot download $asset"
  curl -fsSL --proto '=https' --tlsv1.2 -o "$tmp/$asset.sha256" "$url.sha256" || fail "cannot download $asset.sha256"
  expected=
  IFS=$(printf ' \t\r') read -r expected _ < "$tmp/$asset.sha256" || true
  is_sha256 "$expected" || fail "invalid checksum file for $asset"
  expected=$(normalize_sha256 "$expected")
  actual_line=$(CDPATH= cd -- "$tmp" >/dev/null && sha256_file "$asset") || fail "cannot checksum $asset"
  actual=
  IFS=$(printf ' \t\r') read -r actual _ <<EOF || true
$actual_line
EOF
  is_sha256 "$actual" || fail "cannot parse checksum for $asset"
  actual=$(normalize_sha256 "$actual")
  [ "$expected" = "$actual" ] || fail "checksum mismatch for $asset"
  check_archive "$tmp/$asset"
  mkdir -- "$tmp/package"
  chmod 700 -- "$tmp/package"
  umask "$old_umask"
  tar -xzf "$tmp/$asset" -C "$tmp/package"
  [ ! -L "$tmp/package" ] && [ -d "$tmp/package" ] &&
    [ ! -L "$tmp/package/install.sh" ] && [ -f "$tmp/package/install.sh" ] ||
    fail "missing or unsafe install.sh in $asset"
  (
    CDPATH= cd -- "$tmp/package" >/dev/null
    [ -x ./install.sh ] || fail "package install.sh is not executable"
    ./install.sh
  )
}

was_off=false
if command -v freepass-wifi >/dev/null 2>&1; then
  case "$(freepass-wifi status 2>/dev/null || true)" in
    "freepass-wifi is off"*) was_off=true ;;
  esac
fi

case "$(uname -s)" in
  Darwin) install_macos ;;
  Linux) install_linux ;;
  *) fail "unsupported system: $(uname -s)" ;;
esac

if $was_off; then
  freepass-wifi status
else
  freepass-wifi on
fi
