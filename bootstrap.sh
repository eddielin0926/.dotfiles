#!/usr/bin/env bash

set -euo pipefail

readonly BUN_VERSION="1.4.2"
readonly UV_VERSION="0.12.13"
readonly RUSTUP_VERSION="1.29.1"
readonly ZIM_VERSION="1.20.1"
readonly STOW_PACKAGES=(agents ghostty git nvim opencode shell starship zsh)

fail() {
  local code="$1"
  shift
  printf 'bootstrap: %s\n' "$*" >&2
  exit "$code"
}

if [[ $# -ne 0 ]]; then
  fail 2 "this script accepts no arguments"
fi

if [[ "$(id -u)" -eq 0 ]]; then
  fail 3 "refusing to run as root; run as a regular user so sudo prompts normally"
fi

readonly REPO_ROOT="$(CDPATH= cd "$(dirname "$0")" && pwd -P)"
readonly CHECKOUT_ENV="$REPO_ROOT/shell/.config/shell/env"
[[ -r "$CHECKOUT_ENV" ]] || fail 4 "cannot read shared environment: $CHECKOUT_ENV"
# shellcheck source=/dev/null
source "$CHECKOUT_ENV"
cd "$REPO_ROOT"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-bootstrap.XXXXXX")" || fail 5 "could not create temporary workspace"
readonly TMP_DIR
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

verify_sha256() {
  local expected="$1"
  local file="$2"
  local output actual

  if command_exists sha256sum; then
    output="$(sha256sum "$file")" || fail 31 "could not calculate SHA-256 for $file"
  elif command_exists shasum; then
    output="$(shasum -a 256 "$file")" || fail 31 "could not calculate SHA-256 for $file"
  else
    fail 31 "neither sha256sum nor shasum is available"
  fi
  actual="${output%%[[:space:]]*}"
  [[ "$actual" == "$expected" ]] || fail 32 "checksum mismatch for $file: expected $expected, got $actual"
}

download_https() {
  local url="$1"
  local destination="$2"
  curl --proto '=https' --tlsv1.2 --location --fail --show-error --silent \
    --output "$destination" "$url" || fail 30 "download failed: $url"
}

install_binary() {
  local source="$1"
  local destination="$2"
  local destination_dir temporary

  destination_dir="$(dirname "$destination")"
  mkdir -p "$destination_dir"
  if [[ -e "$destination" && ! -f "$destination" ]]; then
    fail 33 "refusing to replace non-file install target: $destination"
  fi
  temporary="$destination.tmp.$$"
  rm -f "$temporary"
  cp "$source" "$temporary"
  chmod 755 "$temporary"
  mv -f "$temporary" "$destination"
}

reports_exact_version() {
  local executable="$1"
  local expected="$2"
  local output

  [[ -x "$executable" ]] || return 1
  output="$("$executable" --version 2>/dev/null)" || return 1
  [[ "$output" == "$expected" ]]
}

reports_prefixed_version() {
  local executable="$1"
  local prefix="$2"
  local output

  [[ -x "$executable" ]] || return 1
  output="$("$executable" --version 2>/dev/null)" || return 1
  case "$output" in
    "$prefix"|"$prefix "*) return 0 ;;
    *) return 1 ;;
  esac
}

readonly OS="$(uname -s)"
readonly MACHINE="$(uname -m)"
case "$OS:$MACHINE" in
  Linux:x86_64)
    BUN_ARCHIVE="bun-linux-x64.zip"
    BUN_SHA256="36368faef7527875d5ffa52e53cd48021741f2a83eb6208a8dd64068d422a913"
    UV_ARCHIVE="uv-x86_64-unknown-linux-gnu.tar.gz"
    UV_SHA256="745765a3b6e360ad76743599ae5c42e9278c7edf8bbff9fc76d05bf2623a04dd"
    UV_TARGET="uv-x86_64-unknown-linux-gnu"
    RUSTUP_TARGET="x86_64-unknown-linux-gnu"
    RUSTUP_SHA256="dda7234360b7f578ca8b0ddcb80145646fa61a67c1720a5abc7051b35c9fcb71"
    ;;
  Linux:aarch64|Linux:arm64)
    BUN_ARCHIVE="bun-linux-aarch64.zip"
    BUN_SHA256="54328bbc2d9c8e0c9f892c544d66c57a83b84139e34909e5ee81758f1ac8fda7"
    UV_ARCHIVE="uv-aarch64-unknown-linux-gnu.tar.gz"
    UV_SHA256="2eaa5d94f5db7b3a1a092156b9420459e42ab0217d917fe74a876309cef9b5e9"
    UV_TARGET="uv-aarch64-unknown-linux-gnu"
    RUSTUP_TARGET="aarch64-unknown-linux-gnu"
    RUSTUP_SHA256="15f6e4ce9f583b929c996c91562bad6d4454f3281de858b02cdfdef615fac433"
    ;;
  Darwin:x86_64)
    BUN_ARCHIVE="bun-darwin-x64.zip"
    BUN_SHA256="80520d7e17526308c9185d261679ac6d27798d3803a0e9f7ff9121ab8affb012"
    UV_ARCHIVE="uv-x86_64-apple-darwin.tar.gz"
    UV_SHA256="5e287ef61cb6a9b61b3a83fef124fd143e400468a7dac794230147a810e17119"
    UV_TARGET="uv-x86_64-apple-darwin"
    RUSTUP_TARGET="x86_64-apple-darwin"
    RUSTUP_SHA256="259e2b84274434085163fe8d556510571772cda2aa6d87ca6aa664f57bc644e3"
    ;;
  Darwin:arm64|Darwin:aarch64)
    BUN_ARCHIVE="bun-darwin-aarch64.zip"
    BUN_SHA256="90987a3a16d7db556d886ac3d551e7b6d3edf0a1cf43acaed622e8676be1d12f"
    UV_ARCHIVE="uv-aarch64-apple-darwin.tar.gz"
    UV_SHA256="7e6ddb9316acc00f2296c82ff4d99977870ee34b2f0ddcae9444d714db9364ed"
    UV_TARGET="uv-aarch64-apple-darwin"
    RUSTUP_TARGET="aarch64-apple-darwin"
    RUSTUP_SHA256="ec1b9233e7f72990ecd8e62063fa7f6c3dfc2bec8e97f88bff165f9100ac696a"
    ;;
  *)
    fail 19 "unsupported architecture: $MACHINE on $OS"
    ;;
esac
readonly BUN_ARCHIVE BUN_SHA256 UV_ARCHIVE UV_SHA256 UV_TARGET RUSTUP_TARGET RUSTUP_SHA256
case "$OS" in
  Linux)
    command_exists apt-get || fail 10 "unsupported Linux host: apt-get is required"
    command_exists sudo || fail 11 "sudo is required for apt package installation"
    sudo apt-get update || fail 12 "apt package metadata refresh failed"
    sudo apt-get install -y build-essential ca-certificates curl git jq stow unzip zsh \
      || fail 13 "apt package installation failed"
    ;;
  Darwin)
    if ! command_exists xcode-select || ! xcode-select -p >/dev/null 2>&1 || \
       ! command_exists xcrun || ! xcrun --find clang >/dev/null 2>&1; then
      fail 14 "working Xcode Command Line Tools are required: https://developer.apple.com/xcode/resources/"
    fi
    if command_exists brew; then
      BREW="$(command -v brew)"
    elif [[ -x /opt/homebrew/bin/brew ]]; then
      BREW=/opt/homebrew/bin/brew
    elif [[ -x /usr/local/bin/brew ]]; then
      BREW=/usr/local/bin/brew
    else
      fail 15 "preinstalled Homebrew is required: https://brew.sh/"
    fi
    readonly BREW
    brew_shellenv="$("$BREW" shellenv)" || fail 16 "Homebrew shell environment setup failed"
    eval "$brew_shellenv"
    unset brew_shellenv
    brew install git jq stow || fail 17 "Homebrew package installation failed"
    ;;
  *)
    fail 18 "unsupported operating system: $OS"
    ;;
esac

if ! stow --simulate --verbose --target="$HOME" "${STOW_PACKAGES[@]}"; then
  fail 20 "Stow simulation found a conflict; no target was adopted or overwritten"
fi
if ! stow --restow --target="$HOME" "${STOW_PACKAGES[@]}"; then
  fail 21 "Stow activation failed; no target was adopted or deleted"
fi
readonly CANONICAL_SKILL="$XDG_CONFIG_HOME/agents/skills/create-pr"
readonly CONSUMER_SKILL="$XDG_CONFIG_HOME/omp/agent/skills/create-pr"
[[ -d "$CANONICAL_SKILL" ]] || fail 22 "canonical create-pr skill is unavailable after Stow: $CANONICAL_SKILL"
if [[ -e "$CONSUMER_SKILL" || -L "$CONSUMER_SKILL" ]]; then
  [[ -L "$CONSUMER_SKILL" ]] || fail 23 "create-pr consumer path exists and is not a symlink: $CONSUMER_SKILL"
  resolved_consumer="$(CDPATH= cd "$CONSUMER_SKILL" 2>/dev/null && pwd -P)" \
    || fail 23 "create-pr consumer symlink is broken: $CONSUMER_SKILL"
  resolved_canonical="$(CDPATH= cd "$CANONICAL_SKILL" && pwd -P)"
  [[ "$resolved_consumer" == "$resolved_canonical" ]] \
    || fail 23 "create-pr consumer symlink targets a different skill: $CONSUMER_SKILL"
else
  mkdir -p "$(dirname "$CONSUMER_SKILL")"
  ln -s "$CANONICAL_SKILL" "$CONSUMER_SKILL" \
    || fail 24 "could not create create-pr consumer symlink: $CONSUMER_SKILL"
fi

readonly STOWED_ENV="$XDG_CONFIG_HOME/shell/env"
[[ -r "$STOWED_ENV" ]] || fail 25 "stowed shared environment is unavailable: $STOWED_ENV"
# shellcheck source=/dev/null
source "$STOWED_ENV"

install_bun() {
  local executable="$BUN_INSTALL/bin/bun"
  local archive="$TMP_DIR/$BUN_ARCHIVE"
  local extract_dir="$TMP_DIR/bun"
  local extracted="$extract_dir/${BUN_ARCHIVE%.zip}/bun"

  if ! reports_exact_version "$executable" "$BUN_VERSION"; then
    download_https "https://github.com/oven-sh/bun/releases/download/bun-v$BUN_VERSION/$BUN_ARCHIVE" "$archive"
    verify_sha256 "$BUN_SHA256" "$archive"
    mkdir -p "$extract_dir"
    unzip -q "$archive" -d "$extract_dir" || fail 40 "could not extract $BUN_ARCHIVE"
    [[ -f "$extracted" ]] || fail 41 "Bun archive did not contain the expected executable: $extracted"
    install_binary "$extracted" "$executable"
  fi
  reports_exact_version "$executable" "$BUN_VERSION" \
    || fail 42 "managed Bun does not report version $BUN_VERSION: $executable"
  mkdir -p "$TMP_DIR/home" "$TMP_DIR/zsh"
  HOME="$TMP_DIR/home" ZDOTDIR="$TMP_DIR/zsh" SHELL=zsh IS_BUN_AUTO_UPDATE=true \
    "$executable" completions || fail 43 "Bun completion generation failed"
  [[ -r "$BUN_INSTALL/_bun" ]] || fail 44 "Bun completion file was not created: $BUN_INSTALL/_bun"
  mkdir -p "$BUN_INSTALL_GLOBAL_DIR"
  if [[ ! -e "$BUN_INSTALL_GLOBAL_DIR/package.json" ]]; then
    printf '{"dependencies":{}}\n' >"$BUN_INSTALL_GLOBAL_DIR/package.json.tmp.$$"
    mv -f "$BUN_INSTALL_GLOBAL_DIR/package.json.tmp.$$" \
      "$BUN_INSTALL_GLOBAL_DIR/package.json"
  elif [[ ! -f "$BUN_INSTALL_GLOBAL_DIR/package.json" ]]; then
    fail 45 "Bun global package manifest is not a regular file: $BUN_INSTALL_GLOBAL_DIR/package.json"
  fi
}

install_uv() {
  local uv_executable="$XDG_BIN_HOME/uv"
  local uvx_executable="$XDG_BIN_HOME/uvx"
  local archive="$TMP_DIR/$UV_ARCHIVE"
  local extract_dir="$TMP_DIR/uv"

  if ! reports_prefixed_version "$uv_executable" "uv $UV_VERSION" || \
     ! reports_prefixed_version "$uvx_executable" "uvx $UV_VERSION"; then
    download_https "https://github.com/astral-sh/uv/releases/download/$UV_VERSION/$UV_ARCHIVE" "$archive"
    verify_sha256 "$UV_SHA256" "$archive"
    mkdir -p "$extract_dir"
    tar -xzf "$archive" -C "$extract_dir" || fail 50 "could not extract $UV_ARCHIVE"
    [[ -f "$extract_dir/$UV_TARGET/uv" && -f "$extract_dir/$UV_TARGET/uvx" ]] \
      || fail 51 "uv archive did not contain the expected executables"
    install_binary "$extract_dir/$UV_TARGET/uv" "$uv_executable"
    install_binary "$extract_dir/$UV_TARGET/uvx" "$uvx_executable"
  fi
  reports_prefixed_version "$uv_executable" "uv $UV_VERSION" \
    || fail 52 "managed uv does not report version $UV_VERSION: $uv_executable"
  reports_prefixed_version "$uvx_executable" "uvx $UV_VERSION" \
    || fail 53 "managed uvx does not report version $UV_VERSION: $uvx_executable"
}

install_rustup() {
  local rustup_executable="$CARGO_HOME/bin/rustup"
  local installer="$TMP_DIR/rustup-init"

  if ! reports_prefixed_version "$rustup_executable" "rustup $RUSTUP_VERSION"; then
    download_https "https://static.rust-lang.org/rustup/archive/$RUSTUP_VERSION/$RUSTUP_TARGET/rustup-init" "$installer"
    verify_sha256 "$RUSTUP_SHA256" "$installer"
    chmod 755 "$installer"
    "$installer" -y --no-modify-path --profile minimal --default-toolchain stable \
      || fail 60 "rustup installation failed"
  fi
  reports_prefixed_version "$rustup_executable" "rustup $RUSTUP_VERSION" \
    || fail 61 "managed rustup does not report version $RUSTUP_VERSION: $rustup_executable"
  "$rustup_executable" set profile minimal || fail 62 "could not set the rustup minimal profile"
  "$rustup_executable" toolchain install stable --profile minimal \
    || fail 63 "could not ensure the stable Rust toolchain"
  "$rustup_executable" default stable || fail 64 "could not select the stable Rust toolchain"
  [[ -x "$CARGO_HOME/bin/cargo" ]] || fail 65 "Cargo proxy is unavailable after rustup installation"
  "$CARGO_HOME/bin/cargo" --version >/dev/null || fail 66 "the stable Cargo toolchain is unavailable"
}

install_zim() {
  local executable="$ZIM_HOME/zimfw.zsh"
  local download="$TMP_DIR/zimfw.zsh"
  local output=""

  if [[ -r "$executable" ]]; then
    output="$(zsh "$executable" version 2>/dev/null)" || output=""
  fi
  if [[ "$output" != "$ZIM_VERSION" ]]; then
    download_https "https://github.com/zimfw/zimfw/releases/download/v$ZIM_VERSION/zimfw.zsh" "$download"
    verify_sha256 "730f7a86f7aac9c87b137e85ecf0ebec19530ab6af065289bcd0d60cb13d8689" "$download"
    install_binary "$download" "$executable"
  fi
  output="$(zsh "$executable" version 2>/dev/null)" \
    || fail 70 "managed Zim Framework could not report its version: $executable"
  [[ "$output" == "$ZIM_VERSION" ]] \
    || fail 71 "managed Zim Framework does not report version $ZIM_VERSION: $executable"
  zsh -c 'source "$1" init' bootstrap-zim "$executable" \
    || fail 72 "Zim module initialization failed"
  [[ -r "$ZIM_HOME/init.zsh" ]] || fail 73 "Zim did not create a readable init.zsh: $ZIM_HOME/init.zsh"
}

install_bun
install_uv
install_rustup
install_zim

printf 'bootstrap: complete\n'
printf '  Bun:    %s\n' "$BUN_INSTALL/bin/bun"
printf '  uv:     %s\n' "$XDG_BIN_HOME/uv"
printf '  rustup: %s\n' "$CARGO_HOME/bin/rustup"
printf '  Zim:    %s\n' "$ZIM_HOME/zimfw.zsh"
