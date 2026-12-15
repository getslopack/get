# get.slopack.dev

The install script for [slopack](https://github.com/getslopack/slopack), served by GitHub Pages.

```bash
curl -fsSL https://get.slopack.dev/install.sh | sh
```

A specific version, or another directory (the default is `~/.local/bin`):

```bash
curl -fsSL https://get.slopack.dev/install.sh | sh -s -- v0.1.0-alpha.1
curl -fsSL https://get.slopack.dev/install.sh | SLOPACK_INSTALL_DIR=/usr/local/bin sh
```

Without a version, it installs the latest stable release, or the newest pre-release while there is no stable one. It works on macOS and Linux, on amd64 and arm64, and checks the download against the release's `checksums.txt` before it installs anything.

## What it expects from a release

The release workflow of slopack (GoReleaser) publishes, for each tag such as `v0.1.0-alpha.1`:

| File | Example |
|---|---|
| Archive with the `slopack` binary at its root | `slopack_0.1.0-alpha.1_darwin_arm64.tar.gz` |
| SHA-256 checksums, in `sha256sum` format | `checksums.txt` |

If those names change in slopack's `.goreleaser.yaml`, change them here too.

## GitHub Pages

1. Settings → Pages → Deploy from branch `main`, root.
2. Custom domain: `get.slopack.dev`, as in `CNAME`.
3. DNS: a `CNAME` record for `get` pointing to `getslopack.github.io`; then turn on Enforce HTTPS.
