#!/bin/sh
# Installs slopack from GitHub Releases. MIT License.
# Kept small on purpose, so that you can read it before you run it.
#
#   curl -fsSL https://get.slopack.dev/install.sh | sh
#
# Options:
#   sh -s -- v0.1.0-alpha.1    # a specific release (default: the latest)
#   SLOPACK_VERSION=v0.1.0     # the same, from the environment
#   SLOPACK_INSTALL_DIR=...    # where to put it (default: ~/.local/bin)

set -e

REPO="getslopack/slopack"
BASE_URL="https://github.com/${REPO}/releases/download"

error() {
	echo "slopack install: $*" >&2
	exit 1
}

need_cmd() {
	command -v "$1" >/dev/null 2>&1 || error "this script needs '$1', and it is not installed"
}

fetch() {
	curl -fsSL --proto '=https' --tlsv1.2 "$@"
}

need_cmd curl
need_cmd tar
need_cmd mktemp
need_cmd uname

VERSION="${1:-${SLOPACK_VERSION:-}}"

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
Darwin) GOOS="darwin" ;;
Linux) GOOS="linux" ;;
*) error "$OS is not supported by this script; download a release from https://github.com/${REPO}/releases" ;;
esac

case "$ARCH" in
x86_64 | amd64) GOARCH="amd64" ;;
arm64 | aarch64) GOARCH="arm64" ;;
*) error "there is no slopack build for $ARCH yet (only amd64 and arm64)" ;;
esac

# The latest stable release, or, while there is none, the newest pre-release.
if [ -z "$VERSION" ]; then
	latest_url="$(curl -fsSLI --proto '=https' -o /dev/null -w '%{url_effective}' \
		"https://github.com/${REPO}/releases/latest" 2>/dev/null || true)"
	case "$latest_url" in
	*/releases/tag/*) VERSION="${latest_url##*/}" ;;
	*)
		VERSION="$(fetch "https://api.github.com/repos/${REPO}/releases?per_page=1" |
			sed -n 's/^ *"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1)"
		;;
	esac
	[ -n "$VERSION" ] || error "could not find a release of slopack; is one published yet?"
fi

case "$VERSION" in
v*) ;;
*) VERSION="v${VERSION}" ;;
esac

ASSET="slopack_${VERSION#v}_${GOOS}_${GOARCH}.tar.gz"
CHECKSUMS="checksums.txt"

INSTALL_DIR="${SLOPACK_INSTALL_DIR:-${HOME}/.local/bin}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT HUP

echo "Installing slopack ${VERSION} for ${GOOS}/${GOARCH} into ${INSTALL_DIR}"

fetch -o "${TMP}/${ASSET}" "${BASE_URL}/${VERSION}/${ASSET}" ||
	error "could not download ${ASSET} of ${VERSION}; check that the version exists"
fetch -o "${TMP}/${CHECKSUMS}" "${BASE_URL}/${VERSION}/${CHECKSUMS}" ||
	error "could not download the checksums of ${VERSION}"

expected="$(awk -v f="$ASSET" '$2 == f || $2 == ("*" f) { print $1; exit }' "${TMP}/${CHECKSUMS}")"
[ -n "$expected" ] || error "${CHECKSUMS} has no entry for ${ASSET}"

if command -v sha256sum >/dev/null 2>&1; then
	actual="$(sha256sum "${TMP}/${ASSET}" | awk '{ print $1 }')"
elif command -v shasum >/dev/null 2>&1; then
	actual="$(shasum -a 256 "${TMP}/${ASSET}" | awk '{ print $1 }')"
else
	error "this script needs sha256sum or shasum to check the download"
fi

[ "$actual" = "$expected" ] ||
	error "the checksum of ${ASSET} does not match, so it was not installed (expected ${expected}, got ${actual})"

tar -xzf "${TMP}/${ASSET}" -C "$TMP" slopack ||
	error "${ASSET} has no slopack binary"

mkdir -p "$INSTALL_DIR"
mv -f "${TMP}/slopack" "${INSTALL_DIR}/slopack"
chmod 755 "${INSTALL_DIR}/slopack"

echo "Installed $("${INSTALL_DIR}/slopack" version) at ${INSTALL_DIR}/slopack"
case ":${PATH}:" in
*":${INSTALL_DIR}:"*) ;;
*)
	echo
	echo "${INSTALL_DIR} is not in your PATH yet. Add it, for example:"
	echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
	;;
esac
echo
echo "Next: slopack inspect --project-dir ."
