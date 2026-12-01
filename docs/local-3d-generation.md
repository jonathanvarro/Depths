# Local 3D shape generation (TripoSG on the owner's AMD PC)

Set up 2026-11-30 (Claude, owner's request). Turns **one picture of one object**
into an **untextured 3D mesh** on the owner's own PC, as a starting sculpt for
Depths props, dressing and creatures. Nothing leaves the PC.

## Why this and not TRELLIS.2

The owner asked for Microsoft's TRELLIS.2. It needs an NVIDIA GPU with 24 GB
and Linux; the owner's PC has an **AMD Radeon RX 9070 XT (16 GB)** on Windows 11.
A community AMD port of TRELLIS.2 (4lbi3/trellis2-rocm) only runs under Linux,
is untested on this card, and non-NVIDIA ports show surface holes
(microsoft/TRELLIS.2#169). TRELLIS.2's default background remover (RMBG-2.0)
is also non-commercial. So we use **TripoSG** inside **ComfyUI**, which runs
natively on Windows with AMD's ROCm.

## What is installed (outside the repo)

| Piece | Where | Licence |
| --- | --- | --- |
| ComfyUI v0.46.0 Windows portable for AMD (Python 3.12, PyTorch 2.9.1 + ROCm 7.2.1) | `C:\AI\ComfyUI_windows_portable` | GPL-3.0 (tool only; its output isn't covered) |
| ComfyUI-3D-rocm node pack, commit `97bb8e7` (2026-11-22) | `...\ComfyUI\custom_nodes\ComfyUI-3D-rocm` | Apache-2.0; vendored TripoSG code MIT |
| TripoSG weights, `VAST-AI/TripoSG` revision `2c1c516d` (7.4 GB) | `...\ComfyUI\models\triposg\TripoSG` | MIT |
| BiRefNet background removal, `Comfy-Org/BiRefNet` `birefnet.safetensors` (444 MB) | `...\ComfyUI\models\background_removal` | MIT |

The downloaded installer is in `C:\AI\downloads` and can be deleted.

**Texturing is deliberately not used.** The node pack also has a Hunyuan3D-2.1
"Paint" texturer. Tencent's licence for it doesn't apply in the EU, UK or South
Korea and forbids using its *output* there, which would be a problem for a game
sold in those places. Don't run its workflows for Depths. Its model isn't
downloaded; opening its template would fetch about 11 GB. Texture in Blender
instead.

## Using it

**With the window (ComfyUI in the browser):**

1. Double-click `tools/triposg/start_comfyui.cmd`. A console opens, then the
   browser at http://127.0.0.1:8188. Keep the console open while you work.
2. Drag `tools/triposg/depths_shape_only.json` onto the ComfyUI page.
3. In **Load Image**, choose your picture, then press **Run**.
4. The mesh appears in **Save 3D Model** and is saved to
   `C:\AI\ComfyUI_windows_portable\ComfyUI\output\3d\depths_*.glb`.
   Change **seed** for a different attempt.

**From a terminal (several images at once):** with ComfyUI running,

```
C:\AI\ComfyUI_windows_portable\python_embeded\python.exe tools/triposg/generate.py art/source/backlog96-v1/goblin-stash.png
```

It writes `<name>_raw.glb` and a simplified `<name>_3000.glb` to
`build/local-triposg/` (git-ignored). Options: `--seed`, `--faces`,
`--octree-depth 9` for finer detail, and `--remove-background` to force BiRefNet.
Pictures with a transparent background use their own outline; others go
through BiRefNet.

## Good input pictures

- One object, whole and uncropped, with a plain or transparent background.
- A three-quarter view shows the most of its shape. TripoSG guesses the back.
- Painted, pixel-art and concept pictures work. The existing 1254px
  transparent sources in `art/source/` are good candidates.

## Turning the output into a Depths asset

TripoSG gives about 300K faces, centred, in an arbitrary scale of about 1.7–1.9 units
across, with no UVs or materials. It's a starting sculpt, not a finished asset.

1. Import the GLB into Blender and scale it to real metres. Put it on the
   Depths floor origin (y=0 floor, +Z front, 2m tile).
2. Simplify to the budget (Decimate, or retopologise by hand). Current Depths
   props are 32–3,064 triangles; the 3,000-face copy shows how a silhouette
   survives at that budget.
3. UV it and use the shared physical-UV materials (`art/materials/worked-props-v2`,
   cave grain) as the hand-made props do.
4. Record provenance in the asset folder's README/catalogue: source picture,
   tool (TripoSG via ComfyUI-3D-rocm), seed, steps, octree depth, model revision,
   and what was changed by hand. MIT needs no credit in the game. Keep the record
   anyway, as `docs/free-3d-assets.md` asks for every asset.

## Test result (2026-11-30)

`art/source/backlog96-v1/goblin-stash.png` (own alpha, seed 42, 25 steps,
depth 8): 17 s for the mesh, 24 s in total, 354,428 faces. The rock pile, bundle
and charm staff read correctly from all sides, and the back was plausibly
invented. The 3,000-face copy keeps the silhouette. Renders:
`build/local-triposg/goblin-stash_renders.png`.

## Troubleshooting

- **First run of a session is slower:** models load from disk.
- **Very slow, disk busy:** another program is using GPU memory, so Windows is
  spilling to system RAM. Close games and other GPU programs.
- **AMD card not found:** update the Radeon driver. Some PCs need the
  integrated GPU disabled (ROCm/TheRock#9992). This PC's Intel graphics didn't
  interfere.
- **Updating:** `update\update_comfyui.bat` in the ComfyUI folder updates
  ComfyUI. `git pull` in the node pack's folder updates it. Re-test after
  either, and record new versions here.
