"""Make untextured 3D meshes from images with a running local ComfyUI (TripoSG, shape only).

Run with ComfyUI's own Python so trimesh is available for the simplified copy:

    C:\\AI\\ComfyUI_windows_portable\\python_embeded\\python.exe tools/triposg/generate.py IMAGE.png [IMAGE2.png ...]

ComfyUI must already be running (run_amd_gpu.bat or tools/triposg/start_comfyui.cmd).
Each image gives <name>_raw.glb (TripoSG's dense mesh) and <name>_<faces>.glb (a simplified
copy for judging the silhouette) in --out (default build/local-triposg, git-ignored).
Images with transparency use their own alpha; others go through BiRefNet background removal.
See docs/local-3d-generation.md.
"""

import argparse
import json
import os
import shutil
import sys
import time
import urllib.request
import uuid

COMFY_ROOT = r"C:\AI\ComfyUI_windows_portable\ComfyUI"


def post_json(server, path, payload):
    req = urllib.request.Request(server + path, data=json.dumps(payload).encode(),
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req) as r:
        return json.load(r)


def get_json(server, path):
    with urllib.request.urlopen(server + path) as r:
        return json.load(r)


def upload(server, path):
    boundary = uuid.uuid4().hex
    name = os.path.basename(path)
    with open(path, "rb") as f:
        data = f.read()
    body = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"overwrite\"\r\n\r\ntrue\r\n"
            f"--{boundary}\r\nContent-Disposition: form-data; name=\"image\"; filename=\"{name}\"\r\n"
            f"Content-Type: application/octet-stream\r\n\r\n").encode() + data + f"\r\n--{boundary}--\r\n".encode()
    req = urllib.request.Request(server + "/upload/image", data=body,
                                 headers={"Content-Type": f"multipart/form-data; boundary={boundary}"})
    with urllib.request.urlopen(req) as r:
        return json.load(r)["name"]


def has_alpha(path):
    try:
        from PIL import Image
    except ImportError:
        return False
    im = Image.open(path)
    return im.mode in ("RGBA", "LA") and im.getchannel("A").getextrema()[0] < 255


def with_clear_corner(path):
    """Return a path to a copy with a transparent margin if the object touches the top-left pixel.

    The node pack still re-flips a mask whose mean is over 0.5 and whose top-left pixel is set, so
    a transparent object that fills most of the canvas and reaches that corner would be read as
    background. A 10% clear margin keeps the corner transparent. Other pictures are used as they are.
    """
    import tempfile
    from PIL import Image
    im = Image.open(path).convert("RGBA")
    if im.getchannel("A").getpixel((0, 0)) < 128:
        return path
    pad = max(8, round(max(im.size) * 0.1))
    out = Image.new("RGBA", (im.width + 2 * pad, im.height + 2 * pad), (0, 0, 0, 0))
    out.paste(im, (pad, pad))
    padded = os.path.join(tempfile.mkdtemp(prefix="depths_triposg_"), os.path.basename(path))
    out.save(padded)
    return padded


def workflow(image_name, prefix, seed, steps, octree_depth, use_alpha, precision="fp16"):
    wf = {
        "1": {"class_type": "LoadImage", "inputs": {"image": image_name}},
        "2": {"class_type": "TripoSGLoaderROCm", "inputs": {"precision": precision}},
        "3": {"class_type": "TripoSGImageToMeshROCm", "inputs": {
            "model": ["2", 0], "image": ["1", 0], "steps": steps, "guidance": 7.0, "seed": seed,
            "octree_depth": octree_depth, "attention": "auto", "keep_loaded": False}},
        "4": {"class_type": "SaveGLB", "inputs": {"mesh": ["3", 0], "filename_prefix": prefix}},
    }
    if use_alpha:
        # LoadImage emits 1 = transparent/background. TripoSG expects object
        # alpha; its foreground heuristic cannot infer polarity reliably when
        # the object covers more than half the canvas. Supply it explicitly.
        # (The node still flips a mask that is mostly set *and* set at the
        # top-left pixel; with_clear_corner() keeps that corner transparent.)
        wf["10"] = {"class_type": "InvertMask", "inputs": {"mask": ["1", 1]}}
        wf["3"]["inputs"]["mask"] = ["10", 0]
    else:
        wf["8"] = {"class_type": "LoadBackgroundRemovalModel", "inputs": {"bg_removal_name": "birefnet.safetensors"}}
        wf["9"] = {"class_type": "RemoveBackground", "inputs": {"bg_removal_model": ["8", 0], "image": ["1", 0]}}
        wf["3"]["inputs"]["mask"] = ["9", 0]
    return wf


def find_glb(history):
    for node_out in history.get("outputs", {}).values():
        for key in ("3d", "result", "meshes", "files"):
            for item in node_out.get(key, []) or []:
                if isinstance(item, dict) and str(item.get("filename", "")).endswith(".glb"):
                    return os.path.join(COMFY_ROOT, "output", item.get("subfolder", ""), item["filename"])
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("images", nargs="+")
    ap.add_argument("--server", default="http://127.0.0.1:8188")
    ap.add_argument("--out", default="build/local-triposg")
    ap.add_argument("--seed", type=int, default=42)
    ap.add_argument("--steps", type=int, default=25)
    ap.add_argument("--octree-depth", type=int, default=8, help="8 = ~300K faces, 9 = ~1.2M")
    ap.add_argument("--faces", type=int, default=3000, help="face target for the simplified copy (0 = none)")
    ap.add_argument("--remove-background", action="store_true", help="use BiRefNet even if the image has alpha")
    ap.add_argument("--precision", default="fp16", choices=["fp16", "bf16", "fp32"])
    ap.add_argument("--suffix", default="", help="added to output names, e.g. _fp32, to keep trials apart")
    args = ap.parse_args()

    try:
        get_json(args.server, "/system_stats")
    except OSError:
        sys.exit(f"ComfyUI is not answering at {args.server}. Start it first (tools/triposg/start_comfyui.cmd).")
    os.makedirs(args.out, exist_ok=True)

    for path in args.images:
        stem = os.path.splitext(os.path.basename(path))[0] + args.suffix
        use_alpha = has_alpha(path) and not args.remove_background
        name = upload(args.server, with_clear_corner(path) if use_alpha else path)
        prompt_id = post_json(args.server, "/prompt", {
            "prompt": workflow(name, f"3d/depths_{stem}", args.seed, args.steps, args.octree_depth, use_alpha,
                               args.precision),
            "client_id": uuid.uuid4().hex})["prompt_id"]
        print(f"{stem}: queued ({'own alpha' if use_alpha else 'BiRefNet mask'})", flush=True)
        t0 = time.time()
        while True:
            hist = get_json(args.server, f"/history/{prompt_id}").get(prompt_id)
            if hist and hist.get("status", {}).get("completed") is not None or (
                    hist and hist.get("status", {}).get("status_str") == "error"):
                break
            time.sleep(1)
        status = hist.get("status", {})
        if status.get("status_str") == "error":
            msgs = [m for m in status.get("messages", []) if m[0] == "execution_error"]
            print(f"{stem}: FAILED {msgs[-1][1].get('exception_message', '') if msgs else ''}")
            continue
        src = find_glb(hist)
        if not src or not os.path.exists(src):
            print(f"{stem}: finished but no GLB found in the outputs: {json.dumps(hist.get('outputs'))[:300]}")
            continue
        raw = os.path.join(args.out, f"{stem}_raw.glb")
        shutil.copyfile(src, raw)
        line = f"{stem}: {time.time() - t0:.0f} s -> {raw}"
        try:
            import trimesh
            mesh = trimesh.load(raw, force="mesh")
            line += f" ({len(mesh.faces):,} faces)"
            if args.faces and len(mesh.faces) > args.faces:
                small = mesh.simplify_quadric_decimation(face_count=args.faces)
                small_path = os.path.join(args.out, f"{stem}_{args.faces}.glb")
                small.export(small_path)
                line += f", simplified {len(small.faces):,} faces -> {small_path}"
        except ImportError:
            line += " (run with ComfyUI's python for face counts and the simplified copy)"
        print(line, flush=True)


if __name__ == "__main__":
    main()
