#!/bin/sh
# Copyright 2026 Simon Hudishkin. MIT License.
# Install slopack from GitHub Releases. Keep this script small and auditable.
#
#   curl -fsSL https://get.slopack.dev/install.sh | sh
#
# Optional:
#   SLOPACK_VERSION=v0.1.0   # pin a release tag (default: latest)
#   SLOPACK_INSTALL_DIR=...  # install directory (default: ~/.local/bin)
#   SLOPACK_VERSION=v0.1.0 sh install.sh

set -e

REPO="getslopack/slopack"
BASE_URL="https://github.com/${REPO}/releases/download"

error() {
	echo "error: $*" >&2
	exit 1
}

need_cmd() {
	command -v "$1" >/dev/null 2>&1 || error "need '$1' (command not found)"
}

need_cmd curl
need_cmd tar
need_cmd mktemp
need_cmd uname

if [ -n "${1:-}" ]; then
	VERSION="$1"
elif [ -n "${SLOPACK_VERSION:-}" ]; then
	VERSION="$SLOPACK_VERSION"
else
	VERSION=""
fi

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
Darwin) GOOS="darwin" ;;
Linux) GOOS="linux" ;;
*) error "unsupported OS: $OS (supported: macOS, Linux)" ;;
esac

case "$ARCH" in
x86_64 | amd64) GOARCH="amd64" ;;
arm64 | aarch64) GOARCH="arm64" ;;
*) error "unsupported architecture: $ARCH (supported: amd64, arm64)" ;;
esac

# Resolve latest tag via the releases/latest redirect when unset.
if [ -z "$VERSION" ]; then
	latest_url="$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
		"https://github.com/${REPO}/releases/latest")" ||
		error "could not resolve latest release (are releases published?)"
	VERSION="${latest_url##*/}"
fi

case "$VERSION" in
v*) ;;
*) VERSION="v${VERSION}" ;;
esac

ASSET="slopack-${VERSION}-${GOOS}-${GOARCH}.tar.gz"
CHECKSUMS="slopack-${VERSION}-checksums.txt"
ASSET_URL="${BASE_URL}/${VERSION}/${ASSET}"
SUMS_URL="${BASE_URL}/${VERSION}/${CHECKSUMS}"

INSTALL_DIR="${SLOPACK_INSTALL_DIR:-${HOME}/.local/bin}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT HUP

echo "installing slopack ${VERSION} (${GOOS}/${GOARCH}) → ${INSTALL_DIR}"

curl -fsSL --proto '=https' --tlsv1.2 -o "${TMP}/${ASSET}" "$ASSET_URL" ||
	error "download failed: ${ASSET_URL}"

curl -fsSL --proto '=https' --tlsv1.2 -o "${TMP}/${CHECKSUMS}" "$SUMS_URL" ||
	error "checksum file missing: ${SUMS_URL}"

# Verify the asset hash. Prefer sha256sum, then shasum (macOS).
expected="$(
	awk -v f="$ASSET" '
		$2 == f || $2 == ("*" f) { print $1; found = 1; exit }
		END { if (!found) exit 1 }
	' "${TMP}/${CHECKSUMS}"
)" || error "no checksum entry for ${ASSET} in ${CHECKSUMS}"

if command -v sha256sum >/dev/null 2>&1; then
	actual="$(sha256sum "${TMP}/${ASSET}" | awk '{ print $1 }')"
elif command -v shasum >/dev/null 2>&1; then
	actual="$(shasum -a 256 "${TMP}/${ASSET}" | awk '{ print $1 }')"
else
	error "need sha256sum or shasum to verify the download"
fi

[ "$actual" = "$expected" ] ||
	error "checksum mismatch for ${ASSET} (expected ${expected}, got ${actual})"

tar -xzf "${TMP}/${ASSET}" -C "$TMP"
[ -f "${TMP}/slopack" ] || error "archive did not contain ./slopack"

mkdir -p "$INSTALL_DIR"
# Atomic replace when possible.
mv -f "${TMP}/slopack" "${INSTALL_DIR}/slopack"
chmod 755 "${INSTALL_DIR}/slopack"

echo "installed: ${INSTALL_DIR}/slopack"
if ! command -v slopack >/dev/null 2>&1; then
	echo "note: add ${INSTALL_DIR} to PATH, for example:"
	echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
fi
"${INSTALL_DIR}/slopack" --help >/dev/null 2>&1 || true
echo "done."
