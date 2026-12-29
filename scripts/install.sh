#!/bin/sh
# Installs gloamy on Mac and Linux:
#
#   curl -fsSL https://gloamy.antinet.co/install.sh | sh
#
# It downloads the latest release, checks it, and puts it in ~/.local/bin.
# It never asks for a password. Run it again to update.
#
# Settings:
#   GLOAMY_VERSION=1.0.0        install one version instead of the latest
#   GLOAMY_INSTALL_DIR=/path    install somewhere else
#   GLOAMY_NO_MODIFY_PATH=1     leave your shell settings alone

set -eu

REPO="https://github.com/antinet-ai/gloamy"

say() { printf '%s\n' "$*"; }
fail() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}
have() { command -v "$1" >/dev/null 2>&1; }

detect_target() {
  os=$(uname -s)
  arch=$(uname -m)
  # An Intel terminal on an Apple silicon Mac reports the wrong chip.
  if [ "$os" = Darwin ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then
    arch=arm64
  fi
  case "$os:$arch" in
    Darwin:arm64) say aarch64-apple-darwin ;;
    Darwin:*) fail "there is no download for Intel Macs yet. With Rust installed, run: cargo install gloamy --locked" ;;
    Linux:x86_64 | Linux:amd64) say x86_64-unknown-linux-gnu ;;
    Linux:aarch64 | Linux:arm64) say aarch64-unknown-linux-gnu ;;
    Linux:*) fail "there is no download for $arch yet. With Rust installed, run: cargo install gloamy --locked" ;;
    *) fail "this script covers Mac and Linux. On Windows, run in PowerShell: irm https://gloamy.antinet.co/install.ps1 | iex" ;;
  esac
}

download() {
  if have curl; then
    curl -fsSL --retry 3 -o "$2" "$1"
  elif have wget; then
    wget -q -O "$2" "$1"
  else
    fail "curl or wget is needed"
  fi || fail "could not download $1"
}

checksum() {
  if have sha256sum; then
    sha256sum "$1" | cut -d ' ' -f 1
  elif have shasum; then
    shasum -a 256 "$1" | cut -d ' ' -f 1
  else
    fail "sha256sum or shasum is needed to check the download"
  fi
}

# Adds the install folder to PATH in the user's shell settings, once.
add_to_path() {
  case "${SHELL:-}" in
    */zsh) profile="${ZDOTDIR:-$HOME}/.zshrc" ;;
    */bash) if [ "$(uname -s)" = Darwin ]; then profile="$HOME/.bash_profile"; else profile="$HOME/.bashrc"; fi ;;
    */fish) profile="$HOME/.config/fish/config.fish" ;;
    *) profile="$HOME/.profile" ;;
  esac
  case "$profile" in
    */config.fish) line="fish_add_path \"$1\"" ;;
    *) line="export PATH=\"$1:\$PATH\"" ;;
  esac
  if [ -f "$profile" ] && grep -qF "$line" "$profile"; then
    return
  fi
  if mkdir -p "$(dirname "$profile")" 2>/dev/null && printf '\n# gloamy\n%s\n' "$line" 2>/dev/null >>"$profile"; then
    say "Added $1 to your PATH in $profile"
  else
    say "Add this line to your shell settings: $line"
  fi
}

# Everything runs from here, so a download cut off halfway does nothing.
main() {
  have tar || fail "tar is needed"
  target=$(detect_target)
  file="gloamy-$target.tar.gz"
  if [ -n "${GLOAMY_VERSION:-}" ]; then
    from="$REPO/releases/download/v${GLOAMY_VERSION#v}"
  else
    from="$REPO/releases/latest/download"
  fi
  dir="${GLOAMY_INSTALL_DIR:-$HOME/.local/bin}"

  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM

  say "Downloading gloamy for $target"
  download "$from/$file" "$tmp/$file"
  download "$from/SHA256SUMS" "$tmp/SHA256SUMS"
  expected=$(awk -v f="$file" '$2 == f { print $1 }' "$tmp/SHA256SUMS")
  [ -n "$expected" ] || fail "the release has no checksum for $file"
  [ "$(checksum "$tmp/$file")" = "$expected" ] || fail "the download does not match its checksum, so nothing was installed"

  tar -xzf "$tmp/$file" -C "$tmp"
  chmod 755 "$tmp/gloamy"
  # Try it before replacing anything.
  if ! version=$("$tmp/gloamy" --version 2>"$tmp/error"); then
    cat "$tmp/error" >&2
    fail "gloamy does not run on this system, so nothing was installed. It may be too old. Use Docker (ghcr.io/antinet-ai/gloamy), or with Rust installed run: cargo install gloamy --locked"
  fi

  mkdir -p "$dir" || fail "could not create $dir"
  updating=
  [ ! -e "$dir/gloamy" ] || updating=1
  # Copy, then rename, so a running gloamy is never half replaced.
  if ! { cp "$tmp/gloamy" "$dir/.gloamy.new" && mv -f "$dir/.gloamy.new" "$dir/gloamy"; }; then
    rm -f "$dir/.gloamy.new"
    fail "could not write to $dir"
  fi
  say "Installed $version in $dir"

  found=$(command -v gloamy || true)
  case ":$PATH:" in
    *":$dir:"*)
      if [ -n "$found" ] && [ "$found" != "$dir/gloamy" ]; then
        say "Note: your terminal still finds another gloamy first, at $found. Remove it to use this one."
      fi
      ;;
    *)
      if [ -z "${GLOAMY_NO_MODIFY_PATH:-}" ]; then
        add_to_path "$dir"
      fi
      say "Open a new terminal before you use it, or run: export PATH=\"$dir:\$PATH\""
      ;;
  esac

  say ""
  if [ -n "$updating" ]; then
    say "If gloamy runs in the background, restart it: gloamy service stop && gloamy service start"
  else
    say "Set it up: gloamy onboard --interactive"
  fi
}

main
