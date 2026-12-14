# get.slopack.dev

Install script for [slopack](https://github.com/getslopack/slopack), served from GitHub Pages.

```bash
curl -fsSL https://get.slopack.dev/install.sh | sh
```

Pin a version:

```bash
curl -fsSL https://get.slopack.dev/install.sh | sh -s -- v0.1.0
# or
SLOPACK_VERSION=v0.1.0 curl -fsSL https://get.slopack.dev/install.sh | sh
```

Install directory defaults to `~/.local/bin`. Override with `SLOPACK_INSTALL_DIR`.

## GitHub Pages

1. Settings → Pages → Deploy from branch `main` / root.
2. Custom domain: `get.slopack.dev` (this repo’s `CNAME`).
3. DNS: `get` CNAME → `getslopack.github.io`, then enable Enforce HTTPS.

## Release assets (slopack repo)

The script expects each release tag (for example `v0.1.0`) to publish:

| Asset | Example |
|-------|---------|
| Archive | `slopack-v0.1.0-darwin-arm64.tar.gz` |
| | `slopack-v0.1.0-darwin-amd64.tar.gz` |
| | `slopack-v0.1.0-linux-arm64.tar.gz` |
| | `slopack-v0.1.0-linux-amd64.tar.gz` |
| Checksums | `slopack-v0.1.0-checksums.txt` |

Each archive contains a single binary named `slopack` at the root. Checksums are SHA-256 lines in the usual `sha256sum` format:

```text
<hex>  slopack-v0.1.0-darwin-arm64.tar.gz
```
