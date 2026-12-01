"""Get BiRefNet's cut-out mask of a picture from the running local ComfyUI (docs/local-3d-generation.md).

Saves the mask as a PNG and prints its bounding box. TripoSG fits the mesh to that box, so crop a
front-view painting to it before projecting it with tools/triposg/blender/project_front.py.

    C:\AI\ComfyUI_windows_portable\python_embeded\python.exe tools/triposg/mask.py PICTURE.png MASK.png
"""
# Ask the running ComfyUI for BiRefNet's mask of an image and save it as a PNG.
import json, sys, time, uuid, urllib.request, os, shutil
src, out = sys.argv[1], sys.argv[2]
srv="http://127.0.0.1:8188"
b=uuid.uuid4().hex; data=open(src,'rb').read(); name=os.path.basename(src)
body=(f"--{b}\r\nContent-Disposition: form-data; name=\"overwrite\"\r\n\r\ntrue\r\n--{b}\r\nContent-Disposition: form-data; name=\"image\"; filename=\"{name}\"\r\nContent-Type: application/octet-stream\r\n\r\n").encode()+data+f"\r\n--{b}--\r\n".encode()
up=json.load(urllib.request.urlopen(urllib.request.Request(srv+"/upload/image",data=body,headers={"Content-Type":f"multipart/form-data; boundary={b}"})))["name"]
wf={"1":{"class_type":"LoadImage","inputs":{"image":up}},
    "8":{"class_type":"LoadBackgroundRemovalModel","inputs":{"bg_removal_name":"birefnet.safetensors"}},
    "9":{"class_type":"RemoveBackground","inputs":{"bg_removal_model":["8",0],"image":["1",0]}},
    "10":{"class_type":"MaskToImage","inputs":{"mask":["9",0]}},
    "11":{"class_type":"SaveImage","inputs":{"images":["10",0],"filename_prefix":"depths_mask"}}}
pid=json.load(urllib.request.urlopen(urllib.request.Request(srv+"/prompt",data=json.dumps({"prompt":wf}).encode(),headers={"Content-Type":"application/json"})))["prompt_id"]
while True:
    h=json.load(urllib.request.urlopen(srv+f"/history/{pid}")).get(pid)
    if h and h.get("status",{}).get("completed") is not None: break
    time.sleep(0.5)
img=h["outputs"]["11"]["images"][0]
shutil.copyfile(os.path.join(r"C:\AI\ComfyUI_windows_portable\ComfyUI\output",img.get("subfolder",""),img["filename"]),out)
from PIL import Image
m=Image.open(out).convert('L'); bb=m.point(lambda v:255 if v>127 else 0).getbbox(); print('MASK',m.size,'bbox',bb)
