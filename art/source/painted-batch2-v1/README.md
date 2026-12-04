# Batch 2 surface source provenance

`generation.json` records all fifteen built-in image_gen requests and unchanged
output PNG SHA-256 hashes. Full-resolution paintings are stored once at their
versioned `source` paths under `art/textures/painted-batch2-v1`. They are immutable;
512px sizing is a Godot import setting, not a rewritten bitmap. Existing reference
hashes and the Galleries variant's base lineage are retained. Any subsequent seam
repair must produce derived siblings with separate provenance. See
`docs/painted-surfaces-batch2.md` for the water and junction contracts.
