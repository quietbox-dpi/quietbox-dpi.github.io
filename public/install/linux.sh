#!/usr/bin/env bash
set -euo pipefail

REPO="quietbox-dpi/quietbox-desktop"
SITE_URL="https://quietbox-dpi.github.io"
APP_NAME="quietbox"

info() {
  printf '==> %s\n' "$*"
}

warn() {
  printf 'warning: %s\n' "$*" >&2
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  BIN_DIR="/usr/local/bin"
  LIB_DIR="/usr/local/lib/$APP_NAME"
  DATA_DIR="/usr/local/share"
else
  BIN_DIR="$HOME/.local/bin"
  LIB_DIR="$HOME/.local/lib/$APP_NAME"
  DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
fi

APP_DIR="$DATA_DIR/applications"
ICON_DIR="$DATA_DIR/icons/hicolor/256x256/apps"

uninstall() {
  if [[ -e /etc/systemd/system/quietbox.service && ! -e /etc/NIXOS && -x "$LIB_DIR/quietboxd" ]]; then
    info "Removing the background service..."
    pkexec "$LIB_DIR/quietboxd" uninstall || die "the background service could not be removed"
  fi
  info "Removing $APP_NAME from $BIN_DIR and $DATA_DIR..."
  rm -f "$BIN_DIR/$APP_NAME"
  rm -rf "$LIB_DIR"
  rm -f "$APP_DIR/$APP_NAME.desktop"
  rm -f "$ICON_DIR/$APP_NAME.png"

  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
  fi

  info "$APP_NAME has been removed."
  exit 0
}

REQUESTED_VERSION="${QUIETBOX_VERSION:-}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --uninstall)
      uninstall
      ;;
    --version)
      [[ $# -ge 2 ]] || die "--version requires a tag (e.g. v0.2-debug)"
      REQUESTED_VERSION="$2"
      shift 2
      ;;
    -h|--help)
      cat <<EOF
Usage: curl -fsSL '$SITE_URL/install/linux.sh' | bash [-s -- [OPTIONS]]

Options:
  --version <tag>   Install a specific release tag (e.g. v0.2-debug)
  --uninstall       Remove installed quietbox binaries and desktop entry
  -h, --help        Show this help message
EOF
      exit 0
      ;;
    *)
      if [[ -z "$REQUESTED_VERSION" ]]; then
        REQUESTED_VERSION="$1"
        shift
      else
        die "unknown argument: $1"
      fi
      ;;
  esac
done

[[ "$(uname -s)" == "Linux" ]] || die "this installer only supports Linux"

case "$(uname -m)" in
  x86_64|amd64)
    ARCH="x86_64"
    ;;
  *)
    die "unsupported architecture: $(uname -m) (only x86_64 is currently available)"
    ;;
esac

[[ ! -e /etc/NIXOS ]] || die "on NixOS, use the flake: https://github.com/$REPO#nixos"

need_cmd curl
need_cmd tar
need_cmd mktemp

extract_tag() {
  grep -oE '"tag_name"[[:space:]]*:[[:space:]]*"[^"]+"' | head -n 1 | sed 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/'
}

resolve_version() {
  if [[ -n "$REQUESTED_VERSION" ]]; then
    printf '%s' "$REQUESTED_VERSION"
    return
  fi

  local api_base="https://api.github.com/repos/$REPO"
  local tag=""

  tag="$(curl -fsSL -H 'Accept: application/vnd.github+json' "$api_base/releases/latest" 2>/dev/null | extract_tag || true)"
  if [[ -n "$tag" ]]; then
    printf '%s' "$tag"
    return
  fi

  tag="$(curl -fsSL -H 'Accept: application/vnd.github+json' "$api_base/releases?per_page=1" 2>/dev/null | extract_tag || true)"
  if [[ -n "$tag" ]]; then
    warn "no stable release found yet; installing pre-release $tag"
    printf '%s' "$tag"
    return
  fi

  die "could not determine latest release from GitHub"
}

VERSION="$(resolve_version)"
ARCHIVE="quietbox-linux-${ARCH}-${VERSION}.tar.gz"
BASE_URL="https://github.com/$REPO/releases/download/$VERSION"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

info "Downloading quietbox $VERSION ($ARCH)..."
curl -fsSL --retry 3 -o "$TMP_DIR/$ARCHIVE" "$BASE_URL/$ARCHIVE" \
  || die "failed to download $BASE_URL/$ARCHIVE"

if command -v sha256sum >/dev/null 2>&1; then
  if curl -fsSL -o "$TMP_DIR/SHA256SUMS.txt" "$BASE_URL/SHA256SUMS.txt" 2>/dev/null; then
    expected="$(awk -v f="$ARCHIVE" '$2 == f || $2 == "*" f { print $1; exit }' "$TMP_DIR/SHA256SUMS.txt" || true)"
    if [[ -n "$expected" ]]; then
      actual="$(sha256sum "$TMP_DIR/$ARCHIVE" | awk '{print $1}')"
      [[ "$actual" == "$expected" ]] || die "checksum mismatch for $ARCHIVE"
      info "Checksum verified."
    fi
  fi
fi

info "Extracting archive..."
tar -xzf "$TMP_DIR/$ARCHIVE" -C "$TMP_DIR"

[[ -f "$TMP_DIR/quietbox/quietbox" && -f "$TMP_DIR/quietbox/quietboxd" ]] \
  || die "archive layout is invalid"

info "Installing binaries to $LIB_DIR..."
mkdir -p "$BIN_DIR" "$LIB_DIR" "$APP_DIR" "$ICON_DIR"

install -m 0755 "$TMP_DIR/quietbox/quietbox" "$LIB_DIR/quietbox"
install -m 0755 "$TMP_DIR/quietbox/quietboxd" "$LIB_DIR/quietboxd"
ln -sfn "$LIB_DIR/quietbox" "$BIN_DIR/quietbox"

if curl -fsSL -o "$TMP_DIR/icon.png" "$SITE_URL/icon.png" 2>/dev/null; then
  install -m 0644 "$TMP_DIR/icon.png" "$ICON_DIR/$APP_NAME.png"
fi

cat > "$APP_DIR/$APP_NAME.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=QuietBox
Comment=DPI bypass and encrypted DNS tool
Exec=$BIN_DIR/quietbox
Icon=$APP_NAME
Terminal=false
Categories=Network;Utility;
StartupWMClass=quietbox
EOF

if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t "$DATA_DIR/icons/hicolor" >/dev/null 2>&1 || true
fi

info "quietbox $VERSION installed successfully."

case ":$PATH:" in
  *":$BIN_DIR:"*)
    info "Run 'quietbox' or launch QuietBox from your application menu."
    ;;
  *)
    warn "$BIN_DIR is not in your PATH."
    printf '  Add this to your shell profile: export PATH="%s:$PATH"\n' "$BIN_DIR"
    printf '  Or launch directly: %s/quietbox\n' "$BIN_DIR"
    ;;
esac
