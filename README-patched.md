# baku Patched — Local Checkout

This checkout is a fork of `anomalyco/baku` carrying local patches on top of the upstream
release. `PATCHES.md` is the authoritative ledger; upstream's `patches/` directory is its
Blender shim patch and unrelated to this ledger.

## Remotes

- `origin`: <https://github.com/ZapoVerde/baku> — fork; persistent local patch and integration
  branches
- `upstream`: <https://github.com/anomalyco/baku> — authoritative source

## Patch model

Patch branches contain one independent local source change and are based directly on the exact
upstream tag/commit they modify. The integration branch combines the upstream base with every
still-active local patch.

Current base: `v0.6.1` (`6f66abc372071d192bc8875b97ec1c2caf73a1df`).
Current integration branch: `baku-v0.6-patched`.
Active patch branch: `feat/vrm-roundtrip`.

### Adding a patch

1. Fetch upstream and identify the exact base tag/commit.
2. Create a version/base-qualified `fix/...` or `feat/...` branch directly from that upstream
   commit, never from `baku-v0.6-patched`.
3. Implement and verify exactly one local deviation.
4. Commit and push the independent patch branch to `origin`.
5. Cherry-pick it into `baku-v0.6-patched`.
6. Record it in `PATCHES.md`.
7. Re-run the relevant verification against the integrated branch.

### Updating upstream

Treat an update as a fresh upstream base, not as permission to carry patches forward
mechanically. Review every active ledger entry against the new upstream behaviour; retire what
upstream absorbed, and recreate or replay only what is still required. Note that `dev` after
`v0.6.1` removed embedded CPython (#196) and replaced the Python glTF add-on with a native Rust
importer/exporter, so `feat/vrm-roundtrip` needs a different implementation there.

## Installed tree

Baku 0.6.1 is installed under `/opencode2-state/data/baku/versions/0.6.1` (`current` symlink) by
the upstream installer. The VRM patch is already applied to that tree by running:

```sh
tools/fetch-vrm-addon.sh /opencode2-state/data/baku/current/lib
```

The same script is called from `tools/build-blender.sh` for source-built libraries. It pins the
VRM add-on release URL and SHA-256, so re-running replaces the add-on with the fixed copy.
A fresh upstream release must be re-patched with the matching ledger entry, or built from this
fork's integration branch.

## Toolchain

No Rust or Blender build was needed for the applied patch: `tools/fetch-vrm-addon.sh` only
unpacks the pinned add-on zip into the installed lib tree and installs the startup script. A
full source build of libbaku follows upstream `tools/build-blender.sh` / `tools/ci-build-lib.sh`
(Blender 5.3.0 + Python-free OpenUSD; budget RAM, CPU and disk accordingly).
