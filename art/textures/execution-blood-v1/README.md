# Execution Halls blood materials

Use `blood-wall.tres` and `blood-floor.tres`, not plain repeating PNGs.
The opaque spatial shader applies a smooth periodic four-sample edge treatment;
raw source edges still differ. Linear mipmaps, no ALPHA/emission/animation.
Default one repeat per UV square; caller chooses physical size. Edge transitions
can soften joints; review the native 3×3 and lit-corner captures before placement.

These remain unassigned while arena composition is held. No gameplay/light/
collision change. Native Mobile validated; physical iPhone performance remains.
`preview.gdshader` is for verification and shares the spatial sampling include.
See `docs/supplies-and-execution-blood-art.md` and the source manifest for provenance.
