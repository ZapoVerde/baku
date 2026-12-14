"""Enable the bundled VRM format add-on (io_scene_vrm) when Baku's Blender starts.

Baku's headless build omits three menu classes the add-on's registration imports, using them
only to append and remove menu entries, so no-op stubs let registration finish. The add-on lives
in scripts/addons_core of the system resources, which Baku's operator policy treats as stock
Blender Python: import_scene.vrm and export_scene.vrm are allowed, third-party add-ons are not.
"""

import sys

import addon_utils


def _stub_missing_menu_types() -> None:
    import bpy.types

    for name in (
        "TOPBAR_MT_file_export",
        "TOPBAR_MT_file_import",
        "VIEW3D_MT_armature_add",
    ):
        if not hasattr(bpy.types, name):
            setattr(
                bpy.types,
                name,
                type(
                    name,
                    (),
                    {
                        "append": staticmethod(lambda _fn: None),
                        "remove": staticmethod(lambda _fn: None),
                    },
                ),
            )


def _enable() -> None:
    _stub_missing_menu_types()
    for path in addon_utils.paths():
        if path not in sys.path:
            sys.path.append(path)
    # default_set writes the preference entry the add-on reads at setup; refresh_handled skips
    # the extension-repository refresh this legacy add-on does not need.
    if (
        addon_utils.enable(
            "io_scene_vrm",
            default_set=True,
            persistent=True,
            refresh_handled=True,
        )
        is None
    ):
        raise RuntimeError("io_scene_vrm did not enable")


try:
    _enable()
except Exception:
    import traceback

    traceback.print_exc()


def register() -> None:
    pass


def unregister() -> None:
    pass
