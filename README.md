# Meshtastic OpenWrt

Meshtastic Packages for OpenWrt

Branches:
- `main` (SNAPSHOT)
- `openwrt-25.12`
- `openwrt-24.10`
- `openwrt-23.05`
- `openwrt-22.03`

## Local builds with Dev Containers

[`.devcontainer`](.devcontainer) has one [Dev Container](https://containers.dev)
per branch, based on the same OpenWrt SDK images our GitHub Actions builds use.

1. Check out the branch you want to build. The release branches carry extra
   dependencies, so `main` won't necessarily build in an older SDK.
2. In VS Code, run **Dev Containers: Reopen in Container** and pick the matching
   OpenWrt version. With the [CLI](https://github.com/devcontainers/cli):

   ```shell
   devcontainer up --workspace-folder . --config .devcontainer/main/devcontainer.json
   devcontainer exec --workspace-folder . --config .devcontainer/main/devcontainer.json bash
   ```

   The first start takes a while: it downloads the SDK and all feeds.
3. Build from the SDK directory, `/builder`:

   ```shell
   cd /builder

   # A single package
   make package/meshtasticd/compile V=s -j$(nproc)

   # Everything in this repository
   make CONFIG_AUTOREMOVE=y CONFIG_SIGNED_PACKAGES= -j$(nproc)
   ```

   Packages end up in `/builder/bin/packages/<arch>/meshtastic/`.

This repository is mounted at `/feed` and linked into the SDK, so edits apply to
the next build. After adding a new package, run
`./scripts/feeds update meshtastic && ./scripts/feeds install -p meshtastic -f -a`.

The default architecture is `x86_64`. To use another one, set `OPENWRT_ARCH` on
the host (e.g. `OPENWRT_ARCH=aarch64_cortex-a53`) before starting VS Code or the
CLI, then rebuild the container.

The SDK images are amd64-only. ARM hosts (e.g. Apple Silicon) run them under
emulation, which is much slower.
