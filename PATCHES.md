# baku Patch Changelog

Authoritative ledger of local source patches carried on top of upstream Baku.

Each active patch lives on its own branch based directly on the upstream commit/version it
modifies. The integration branch cherry-picks those independent patch branches. See
`README-patched.md` for the lifecycle.

---

## v0.6.1 — branch: `baku-v0.6-patched`

Upstream base: `6f66abc372071d192bc8875b97ec1c2caf73a1df` (tag `v0.6.1`, 2026-12-13, the same
commit as the installed 0.6.1 release).

### `feat/vrm-roundtrip` — bundle the VRM format add-on

**Why.** Baku 0.6.x embeds Blender's CPython but permits a Python operator only when its module
file lives under the system resources' `scripts/startup` or `scripts/addons_core`
(`py_class_is_stock` in `patches/blender-5.3-ba-lib.patch`, `OPTYPE_STOCK_PYTHON`). Baku's
bundled glTF add-on (`io_scene_gltf2`) ignores `extensions.VRM`: importing and re-exporting
`AvatarSample_A.vrm` drops the VRM extension (humanoid map, expression bindings, spring bones,
meta) and turns MToon into plain unlit materials, dropping shade, normal, sphere and emission
textures. The VRM format add-on reads and writes all of it, but as a third-party add-on its
operators are refused and `preferences.addon_enable` is refused outright.

**What.** One new dependency step and one startup script, no Rust or libbaku change:

- `tools/fetch-vrm-addon.sh <lib-dir>` pins VRM Add-on for Blender v4.10.5
  (`VRM_Addon_for_Blender-4_10_5.zip`, SHA-256
  `f305700eac4d48340c2845cdcad18964335760e4df4171a8f734daa4502a9479`) and installs it at
  `<lib-dir>/5.3/scripts/addons_core/io_scene_vrm`.
- `tools/vrm-addon/zz_vrm_enable.py` is installed at `<lib-dir>/5.3/scripts/startup/`. It
  stubs the three menu types Baku's headless Blender omits (`TOPBAR_MT_file_export`,
  `TOPBAR_MT_file_import`, `VIEW3D_MT_armature_add`; the add-on only appends/removes entries
  on them), adds `addons_core` to `sys.path` and enables `io_scene_vrm` with
  `default_set=True` so the add-on preferences it reads at setup exist.
- `tools/build-blender.sh` calls `tools/fetch-vrm-addon.sh "${INSTALL_DIR}"` after the Blender
  install, so source-built libraries carry the add-on and its startup script.

Because the add-on sits in `scripts/addons_core`, Baku treats `import_scene.vrm` and
`export_scene.vrm` as stock Blender Python operators and its normal rollback, session and render
machinery applies. The same script works against an installed release tree:

```sh
tools/fetch-vrm-addon.sh /opencode2-state/data/baku/current/lib
```

**Verified** against the installed 0.6.1 tree on 2026-12-14 (Linux x64, no GPU):

- `bpy.ops.import_scene.vrm({filepath: AvatarSample_A.vrm})` → `FINISHED`, 50 objects
  (armature 103 bones, 3 skinned meshes, collider helpers), 22 material datablocks, 28 images.
- `bpy.ops.export_scene.vrm({filepath: addon_roundtrip.vrm})` → `FINISHED`, 15,055,472 bytes
  against the original 15,097,732.
- Exported GLB JSON: `extensionsUsed: ["KHR_materials_unlit", "VRM"]`, `extensions.VRM`
  present, 54 humanoid bones with the same node names, 17 MToon material properties
  (`shader: "VRM/MToon"`, texture properties intact), 15 blend-shape groups with every bind
  pointing at a valid mesh/morph target, 3 skins × 103 joints, 56 Face morph targets, all 78
  `J_*` bones, meta intact. Nodes 108 → 106: the only omissions are the two empty helper nodes
  `Hairs` and `secondary`. Images 28 → 27: the original carried one 81-byte image twice, the
  export deduplicates it; every unique image's bytes are present and equal (total 10,859,413 →
  10,859,332 bytes).
- Loading the round-tripped file through `@pixiv/three-vrm` in the flyrail render harness
  produces the same MToon materials and the same rendered frame as the original.
- Repeat export is byte-identical (`e0833d864d79502c…` both runs).

**Notes.** `scene.validate` reports 10 `invalid_driver` warnings on the imported MToon node
groups (UV-transform drivers read `image.size[0]`/`[1]`, which does not resolve in Baku's
headless Blender). They do not affect export or the three-vrm render and were left alone.

**Upstream status.** Not submitted. Upstream `dev` removed embedded CPython in #196
(`WITH_PYTHON=OFF`) and moved glTF import/export to native Rust, after `v0.6.1`; this patch is
therefore v0.6.x-only. A `dev`/0.7 port needs the VRM extension handled in the Rust glTF
import/export instead (or an equivalent headless VRM reader/writer).

---

## Updating

Treat an upstream update as a fresh base, not as permission to carry patches forward
mechanically:

1. Fetch upstream tags and identify the exact base commit/tag.
2. Branch each still-needed patch directly from that base (never from the integration branch).
3. Review it against upstream behaviour: retire patches upstream absorbed, recreate the rest.
4. Cherry-pick into a version-qualified integration branch and record the new base and
   verification here.
5. Re-apply to the installed prefix (or build the patched lib) and re-run the round-trip check.
