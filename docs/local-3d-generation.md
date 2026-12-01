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

For images with their own alpha, the terminal generator explicitly inverts
ComfyUI's background mask before passing it to TripoSG (#332). The node's
automatic polarity guess otherwise reconstructs background mass when the object
covers over half the canvas. BiRefNet's route is unchanged. Retained original
and corrected raw trials are in `build/local-static-dressing-v1`.

## Good input pictures

**Owner's standard for newly generated source concepts (2026-11-30, #330):**

- Exactly one whole, uncropped object or character per image, centred with
  clear margins around the entire silhouette.
- One three-quarter view. TripoSG guesses the back; no additional front,
  side or back panels in the same image.
- A genuinely transparent alpha background. Set `transparent_background=true`
  when generating. No scenery, ground plane, added display plinth or cast shadow.
- No scale figures, human-reference silhouettes, extra characters, labels,
  measurements, borders or detached sample parts.
- Leave out flames, glow, smoke, mist and water, and keep rope, cords, fringes,
  torn cloth and hair simple or out (see the firepit and goblin stash examples
  below). The same guidance for ChatGPT, which paints most sources, is in AGENTS.md.
- Painted, pixel-art and concept pictures work. The existing 1254px
  transparent sources in `art/source/` are good candidates.

### Reusable source-concept prompt

```text
Paint exactly one [OBJECT OR CHARACTER] as a source concept for image-to-3D
generation in Depths. Show the entire subject, whole and uncropped, centred
with clear transparent margins, in one clear three-quarter view. Use a genuine
transparent alpha background. Match the game's worn, muted painted materials
and use clear, even lighting that explains the solid forms.

No background, scenery, ground plane, added display plinth or cast shadow.
No scale figures, reference silhouettes, extra characters, labels, measurements,
borders, detached sample parts or additional views. Leave out flames, glow,
smoke, mist and water. Keep cords, fringes, torn cloth and hair simple and solid.
For a creature intended for animation, use a calm neutral pose with limbs clear.
```

Use `transparent_background=true` for the image-generation call. Retain the
exact prompt and unmodified output with the object's source/provenance record.
Older paintings may need extraction or cropping for experiments; they remain
retained references. New source concepts use the standard above.

## Turning the output into a Depths asset

TripoSG gives about 300K faces, centred, in an arbitrary scale of about 1.7–1.9 units
across, with no UVs or materials. It's a starting sculpt, not a finished asset.

See the firepit example below for these steps done with scripts.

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

## Cleaning up a generated prop (worked example: the firepit)

The owner generated a stone-ring firepit (459K faces, 2026-11-30). The stones and
logs came out well, but TripoSG also made the flames a solid spike and the
glowing embers a noisy, stepped carpet. **Flames, glow, mist and water have no
real shape, so TripoSG guesses them badly.** Either erase them from the picture
before generating, or remove them as below, and make them separate effects
(the live hearth keeps its flames separate too).

Scripts in `tools/triposg/blender/` run in Blender with no window
(`blender -b`; Blender 5.2 is at `C:\Program Files\Blender Foundation\Blender 5.2\blender.exe`):

1. **Strip unwanted pieces:** `strip.py IN.glb OUT.blend` keeps only the largest
   connected piece (add a vertex count, e.g. `200`, to keep every piece at least
   that big instead). On the firepit the flame spike was its own piece, so it
   came off cleanly, along with 433 ember crumbs. Check the renders: anything
   wanted that was a separate piece must be kept by hand.
2. **Clean, scale and simplify:** `clean.py OUT.blend OUT.glb 0.06 2900`
   - Scales it to 1.0 m across, centred, sitting on the floor (y=0).
   - Voxel remesh at 8 mm turns thin noisy layers into solid shapes.
   - Cuts away everything below 6 cm: the ember carpet, plus the bottoms of the
     stones, which then look bedded in.
   - Deletes leftover crumbs, simplifies to 2,580 triangles and smooths the
     shading.
   - Adds a simple 320-triangle ash mound (5 cm high) to replace the floor.
   - UV-unwraps both.

   **Lesson:** simplifying the noisy carpet directly (first try) shredded it
   into spiky shards with holes. Cutting it off and replacing it with a clean
   shape worked. A cut at 3.5 cm still left shards between stones; 6 cm cleared
   them.
3. **Separate materials:** `wood.py 0.27 OUT.glb` gives faces within 0.27 m of
   the centre (the logs) a wood material, so stone, wood and ash can be textured
   separately. This works because the parts are separated by distance from the
   centre. Other props need their own rule, or painting materials by hand.
4. **Check it:** `render.py OUT` renders four clay views (front, side, back,
   high). Compare them with the original before trusting any step.

Result: 0.99 × 0.95 × 0.24 m and 2,900 triangles, close to the live hearth
(`art/features/campfire-3d-v1/hearth.glb`: 1.0 × 0.97 × 0.24 m, 2,008 triangles).
Placeholder stone/wood/ash materials with UVs, no textures yet. It's kept for review
only (owner, 2026-11-30) in `build/local-firepit-v1/`, with its .blend master,
before/after renders and a README. Textures and a scene come before any live use.

The ash mound, the 1.0 m size and the wood radius suit a firepit. `strip.py`
and `clean.py` take options for other props (see the top of each script).

### Second example: the goblin stash (partly successful)

`strip.py IN.glb OUT.blend 200` kept 13 of 48 pieces: the pile, 11 loose rocks
and the hanging bone charm. Only the largest piece would have lost all of
those. Then:

`clean.py OUT.blend stash.blend stash.glb 0.005 2900 voxel=0 mound=0 piece=0.03 name=goblin_stash main=pile`

This gave 0.94 × 1.0 × 0.48 m (including the staff) and 2,900 triangles. The
stones, rocks and staff read well. **The leather bundle's frayed flaps and the
cords did not:** TripoSG models them as thin strips, and any simplification to
~3,000 triangles breaks them into shards. Voxel remesh at 5, 10 and 14 mm
didn't fix it, and the coarser ones also lost the small rocks. Both Blender's
simplifier and the quadric one in `generate.py` do this. So:

- **Thin, frayed or stringy detail** (rope, cords, fringes, torn cloth, hair)
  doesn't survive the props budget. Paint it out of the source picture before
  generating, or fix it by hand: delete the strips, simplify the shape.
- Remeshing helps with *noise* (the firepit's embers) but not with *thin real
  parts*. Use `voxel=0` when the mesh has no noise.

Review files: `build/local-goblin-stash-v1/` (kept for review only, with a README).

### Third example: the idol niche (split out a focal part)

The idol niche picture is a plain front view of solid stone, and TripoSG made a
deep alcove with a convincing back and a clean seated idol (764K faces, 18 s).
At 3,000 triangles for the whole thing, though, the rock shell took almost
everything and the idol became a blob. **Give a small focal part its own object
and its own triangle budget:**

`clean.py ... 0.005 2900 size=1.2 voxel=0 mound=0 name=idol_niche main=niche split=-0.26,0.28,-0.27,0.23,0.235,0.9 split_tris=1000 split_name=idol`

- `split` is a box in final metres (after scaling and the floor cut). Faces
  inside it become their own object. Only the largest connected chunk is
  taken; stray slivers of wall the box also touched stay with the niche.
- The holes on both sides of the seam are filled, so either part works alone.
  The niche floor shows a flat footprint where the idol stood.
- To find the box, read the vertex positions slice by slice: the idol's plinth
  sat on the ledge top, with a clear gap to the back wall the whole way up.

Result: niche 1.2 × 1.06 × 1.19 m (1,900 triangles) plus idol 0.39 × 0.40 × 0.55 m
(1,000 triangles), each with its own material. Because the idol is a separate
object, a taken, toppled or defiled state can swap just the idol. Review files:
`build/local-idol-niche-v1/` (review only).

**Small fixes:** a highlight pixel on the painted idol's chest became a little
bump. `smooth_patch.py MODEL.blend -- idol_niche_idol 0.035,-0.042,0.53 0.03 OUT.blend OUT.glb`
relaxed the 8 front-facing vertices within 3 cm of that point into the chest,
leaving everything else untouched. To find the point, a vertex check flagged the
chin first, so mark the candidates on a render before smoothing. The general recipe is: strip loose junk, remesh,
cut or replace the noisy parts, simplify to budget, split materials, then render
to check.

### Fourth example: the old workings (rock failed)

`art/source/backlog96-v1/old-workings.png` (faceted dark rock with ore veins,
pickaxe, broken basket): 13 s. **The pickaxe and basket came out well, but the
rock's whole surface became a maze of thin ridges and grooves** that falls into
confetti when simplified. The following all gave the same maze, so it comes
from the picture, not from the AMD setup's precision:
- full precision (`--precision fp32`, 249 s instead of 13 s) and `bf16`;
- another seed, and 50 steps;
- a coarser surface grid (`--octree-depth 7`);
- a smoothed copy of the picture.

A coarse remesh (1.5 and 2.5 cm) didn't rescue it either: the rock isn't solid
inside, so it became a shell full of holes. The firepit's "ember" stripes were
probably the same thing. Large, dark, sharply faceted rock faces seem to be the
trigger; the rounder boulders in the stash, firepit ring and idol niche were
fine. For pictures like this, ask for rounder rock forms, or generate the tools
on their own and use existing rock models. Trial renders are in
`build/local-triposg/old-workings_*`.

## Concept sheets with several views (e.g. enemies)

This section is for reusing **existing** sheets. New generation-source concepts
are commissioned as the single-object, transparent three-quarter image above,
without a scale figure or additional view panels.

TripoSG takes **one picture of one object**. A sheet with front, side,
three-quarter and scale views (like `art/concepts/damp-creatures-v1/pale-newt.png`)
would be read as a single scene, with every view and the scale figure fused
together. So:
- **Crop one view into its own image.** The three-quarter view is best. Leave
  out the labels and the scale figure. BiRefNet removes the dark background.
- **Thin parts will struggle:** feathery gills, fingers and claws, antennae,
  wing membranes, tails tapering to a point.
- **Prefer a calm, neutral pose** (standing, mouth closed, limbs apart) if the
  model will be rigged and animated. An action pose is baked into the mesh.
- **The result is a static sculpt.** Depths creatures need a clean low-poly
  mesh, a rig and animation clips, so it's a starting point for that work, not
  a replacement.

**Tried on the Pale Newt (2026-11-30):** the three-quarter view was cropped from
the sheet (870 × 380, no labels; input kept in `build/local-triposg/inputs/`) and
BiRefNet cut it out. 15 s, 101,616 faces. The body, raised head with open mouth
and teeth, four legs with splayed toes, and the long tapering tail all came out
clean, with a plausible underside and far side. At 3,000 faces the silhouette
holds. **The feathery gills shredded** into spiky strips with floating crumbs, as
expected for thin detail. For a game model, delete the gills and rebuild them
as simple fins or cards; they would also need to sway in animation anyway.
Renders: `build/local-triposg/pale-newt-3q_renders.png` and `_closeup.png`.

**Removing the gills (cleanup of the newt):**
1. `strip.py` (largest piece) dropped 134 loose gill crumbs.
2. **Find the thin parts first.** I mapped the share of faces less than 2 cm
   from the opposite surface, slice by slice around the head. The gills formed
   a clear block behind the skull. The open mouth (lips, teeth) and the toes
   were thin too, but outside that block.
3. `remove_thin.py STRIPPED.blend -- OUT.blend 0.04 -1,1,-0.71,-0.38,0.03,0.4`
   deleted every face in that block thinner than 4 cm (12,337 faces); the skull
   and neck are far thicker. At 2 cm, stubs were left at the gill roots.
   - **Lesson:** the gill roots left tangled holes, where one vertex touches
     several holes. The hole filler skipped those, and the open holes showed as
     dark notches that smoothing couldn't fix. The script now removes those
     tangle points first so each hole is a simple ring, then fills them all;
     the mesh is closed again (0 open edges).
4. `clean.py ... 0.003 2000 size=1.8 voxel=0 mound=0 piece=0.03 name=pale_newt main=body`
   makes it 1.8 m long (the live newt must fit a 2 m tile) at 1,999 triangles.
   A 1 cm remesh broke the surface, so `voxel=0`.
5. `smooth_patch.py ... facing=all iters=6` on both sides of the neck. The
   `facing` and `iters` options are new; fewer passes avoid shrinking the neck.

Result: a clean, gill-less newt sculpt with one small dip on top of the back of
the head. No rig, animation, texture or replacement gills; it's a starting
point for modelling and rigging, not a live asset. Review files:
`build/local-pale-newt-v1/` (review only).

**Tried on the Blind Crawler (2026-11-30):** three-quarter view cropped from
`art/concepts/damp-creatures-v1/blind-crawler.png` (845 × 372; input in
`build/local-triposg/inputs/`), 15 s, 236,908 faces. The best creature result so
far:
- the head plate, the big toothed crushing claw, the smaller pincer, the
  jointed legs with pointed tips, the segmented body and the fan tail all came
  out, with believable legs on the far side and underside;
- the two long antennae survived as continuous thin rods, unlike flat strips
  (cords, gills), because they're round tubes;
- weaker: the back plates on top are lumpy and their segment edges blurred.

At 3,000 faces the silhouette holds, with chunkier antennae. Renders:
`build/local-triposg/blind-crawler-3q_renders.png` and `_closeup.png`. Armoured,
hard-shelled creatures suit TripoSG better than ones with frills or membranes.

**Tried on the Drowned Mother (2026-11-30):** three-quarter view cropped from
`art/concepts/damp-creatures-v1/drowned-mother.png` (867 × 407), 17 s, 244,816
faces.
- **Good:** the heavy body with its sagging belly, the four legs with toes, the
  curled tail, and the raised head with open mouth.
- **Gills:** they mostly didn't form. All that's left is a cloud of loose crumbs
  and a dark crater at the neck where they attach. `strip.py` would drop the
  crumbs; the crater needs closing by hand or with `smooth_patch.py`.
- **Leeches:** the leeches clinging to her back merged into the skin as low
  blisters, not separate creatures.

**Small parts lying on a bigger body** (leeches, barnacles, buckles) tend to
melt into it. Generate them separately and place them by hand, or ask for them
to stand out clearly in the picture. Renders:
`build/local-triposg/drowned-mother-3q_renders.png` and `_closeup.png`.

**Tried on the Leech Swarm (2026-11-30):** three-quarter view cropped from
`art/concepts/damp-creatures-v1/leech-swarm.png` (834 × 380), dark leeches on a
dark background in a wet puddle. 14 s, 182,096 faces.
- **Good:** BiRefNet left the puddle out, so there was no ground slab to remove.
  The pile came out as distinct round tubes, not one lump. The big front leech
  kept its ringed segments, and the bodies taper to their tails.
- **Weak:** the mouth openings and some tail tips became the same perforated
  lattice noise as the old workings' rock, and the middle of the tangle is a
  bit blobby.
- **At 3,000 faces** the many tubes turn into flat, angular ribbons, since each
  leech only gets a few hundred triangles.

The live swarm spreads and regroups in animation, so separate leeches matter.
A better route is one or two single leeches generated on their own, copied and
arranged by hand, rather than the whole tangle as one mesh. Renders:
`build/local-triposg/leech-swarm-3q_renders.png` and `_closeup.png`.

**A single leech, cut from the swarm (2026-11-30):** no single-leech picture
exists, so the big foreground leech was traced out of the three-quarter view
by hand (`build/local-triposg/inputs/leech-single.png`). It was only about 290
pixels across, so it was enlarged three times. 10 s, 99,556 faces.
- **Kept:** the overall curve and the round sucker mouth.
- **Lost:** the ringed segments the swarm version kept; the result is a
  smooth-sided, blocky tube with flat facets.
- **Rear end:** where the leech had been cut off from the pile, the end became
  an odd bent knob.

**Lesson:** small, enlarged crops give TripoSG too little detail, and it falls
back on a plain, generic shape. Crops should be large and sharp at their
original size. For a single leech, paint a new picture to the source standard
(one leech, whole, transparent background, three-quarter view). Renders:
`build/local-triposg/leech-single_renders.png` and `_closeup.png`.

**The Pale Newt's front view vs its three-quarter view (2026-11-30):** the front
view crop (445 × 257, original size) took 15 s and made 256,786 faces.
- **Different animal:** head-on, the body and tail are hidden behind the head,
  so TripoSG invented a short, barrel-shaped body ending in a rounded rump,
  with no tail.
- **Better gills:** seen face-on, they came out as distinct, chunky stalks on
  each side instead of shreds.
- **Same:** the legs with toes and the head with its open mouth are as good as
  in the three-quarter version.

**Lesson:** TripoSG can only guess what the picture hides, and it guesses
short. Use a view that shows the full length (three-quarter), and take hard
details from a view that shows them best. For example, model the gills from the
front view and attach them to the three-quarter body by hand. Comparison:
`build/local-triposg/pale-newt-front_vs_3q.png` (top: front, bottom: three-quarter).

**Done for the newt (2026-11-30):** the front view's gills were moved onto the
cleaned three-quarter newt.
1. **Cut:** after `strip.py`, everything sticking out past the neck's width
   (more than 0.29 units from the midline), behind the snout and above the body
   was kept: two clusters of three curved, serrated stalks.
2. **Fit:** they were scaled by head length (gill roots to snout tip, × 0.44)
   and turned so that line and the left-to-right root line matched the cleaned
   newt's raised, slightly turned head, then placed at the old gill seams.
3. **Snap:** they floated about 4 cm off the neck, so each cluster's root was
   moved onto the nearest neck surface, sunk 1.5 cm in, and enlarged × 1.4 to
   match the concept's longer fronds.
4. **Budget:** gills simplified to 400 triangles and the body to 1,650, for
   2,048 in total (the live newt has 2,064). The gills are a separate object
   with their own red material, so they can sway in animation.

The gills are chunky and solid at 400 triangles; fine filaments would need a
texture or flat cards. The newt-specific scripts (`gills_cut.py`,
`gills_attach.py`, `gills_snap.py`) and renders are in `build/local-pale-newt-v1/`
(review only). The same cut → fit by a matching line → snap-to-surface method
works for moving any part between two generated models of the same creature.

### Ancient stonework (front view, 2026-12-01)

`art/source/descent-production-v1/stonework-master.png` (1024 × 1536) is a
straight front view of the Drowned Galleries' carved wall slab (live as a
192px sprite plus a separate pulse). Its alpha channel isn't usable (the
dark halo is about as opaque as the stone), so `generate.py --remove-background`
let BiRefNet cut it out. 20 s, 192,752 faces.
- **Good:** a solid oval slab about 0.24 m thick at its 1.75 m height, the ring
  of boulders, the palm-worn hollow, and a plain flat back that suits a wall
  piece. No maze, unlike the old workings' rock.
- **Weak:** the carved grooves are soft and shallow and only loosely follow the
  painted pattern, with a few faint streaks; at ~3,000 triangles most of the
  carving would vanish anyway.

**Suggested route:** model only the mass (slab, ring, hollow) and project
the front-view painting straight onto the front face as its texture, which lines
up almost exactly because the source is a front view. The painting then
carries the carving and blue inlays, and the existing pulse overlay stays
separate as the art library asks. A new three-quarter painting isn't needed
for a wall piece whose back is never seen. Renders:
`build/local-triposg/stonework-master_renders.png` and `_vs_painting.png`.

**Built (2026-12-01, review only):** `build/local-ancient-stonework-v1/`.
1. `tools/triposg/mask.py PICTURE MASK` gets BiRefNet's outline from the running
   ComfyUI and prints its bounding box. TripoSG fits the mesh to that box, so the
   box's proportions match the mesh's (here 0.633 vs 0.631).
2. `strip.py`, then `clean.py ... 0.003 1500 size=1.105 voxel=0 mound=0` gives
   1.11 × 0.24 × 1.75 m at 1,500 triangles.
3. The painting is cropped to the box and shrunk to 512 × 808.
4. `tools/triposg/blender/project_front.py OBJECT TEXTURE R,G,B OUT.blend OUT.glb`
   projects it straight onto the front faces. Rim faces get a strip of the
   painting's rocky border mapped by depth, since the straight projection
   smeared into streaks there; the back gets plain stone.

Straight on it looks like the painting, and under side light the rim and
boulders show real depth. This route suits any **front-view** painting of a
wall piece or relief: the painting supplies the detail, the mesh only the
mass.

**Live (2026-12-01):** `art/props/ancient-stonework-v1/scene.tscn` now uses the
model as `Stone`, with the existing pulse sprite moved to the model's centre and
just in front of its face. The "Old stonework" quest on floor 6 shows it with
no other change. Checks: `check_descent_library.gd` (49, now including floor,
height, opaque surfaces, budget and pulse-in-front), `galleries_check.gd`
(placement and vision), and `check_ancient_stonework.gd` on the hidden desktop
(14 render checks; captures in `art/concepts/descent-production-v1/stone-*.png`).

Review folders under `build/` made for these tests contain a `.gdignore`, so
the Godot editor doesn't import their GLBs and renders.

## Test result (2026-11-30)

`art/source/backlog96-v1/goblin-stash.png` (own alpha, seed 42, 25 steps,
depth 8): 17 s for the mesh, 24 s in total, 354,428 faces. The rock pile, bundle
and charm staff read correctly from all sides, and the back was plausibly
invented. The 3,000-face copy keeps the silhouette. Renders:
`build/local-triposg/goblin-stash_renders.png`.

`art/items/starter-v1/oil-flask.png`: 24 s in total, 305,396 faces. It became a
flat leather canteen with the spout, stopper, cord loop and stitched seam. At
3,000 faces the thin cord and seam get chunky. Renders: `build/local-triposg/oil-flask_renders.png`.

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
