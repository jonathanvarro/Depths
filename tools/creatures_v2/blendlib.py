"""Blender helpers for the creature pipeline (#356): orthographic renders from a painting's view."""
import bpy
from mathutils import Vector, Matrix
from common import camera, box_bounds


def setup_scene(mode='silhouette'):
    sc = bpy.context.scene
    sc.render.engine = 'BLENDER_WORKBENCH'
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'
    sc.view_settings.view_transform = 'Standard'
    sh = sc.display.shading
    sh.show_object_outline = False; sh.show_cavity = False; sh.show_specular_highlight = False
    sh.show_shadows = False
    if mode == 'silhouette':
        sh.light = 'FLAT'; sh.color_type = 'SINGLE'; sh.single_color = (1, 1, 1)
    elif mode == 'texture':
        sh.light = 'FLAT'; sh.color_type = 'TEXTURE'
    elif mode == 'vertex':
        sh.light = 'STUDIO'; sh.color_type = 'VERTEX'
    elif mode == 'vertex_flat':          # unlit true colours (testbed colour score)
        sh.light = 'FLAT'; sh.color_type = 'VERTEX'
    sc.render.resolution_percentage = 100
    return sc


def render_ortho(cam_name, bounds, ppm, path, mode='silhouette', offset=(0, 0, 0), size=None):
    """Render whatever is visible from a view so that the picture spans `bounds` (u0, u1, v0, v1
    metres on that view's plane) at `ppm` pixels per metre, or exactly `size` (w, h) pixels.
    Returns the bounds actually covered (rounding to whole pixels)."""
    sc = setup_scene(mode)
    f, up, right = (Vector(a) for a in camera(cam_name))
    u0, u1, v0, v1 = bounds
    if size:
        w, h = size; ppm = min(w / (u1 - u0), h / (v1 - v0))
    else:
        w = max(8, int(round((u1 - u0) * ppm))); h = max(8, int(round((v1 - v0) * ppm)))
    uc, vc = (u0 + u1) / 2, (v0 + v1) / 2
    cam_data = bpy.data.cameras.new('View'); cam_data.type = 'ORTHO'
    cam_data.ortho_scale = max(w, h) / ppm; cam_data.clip_start = 0.01; cam_data.clip_end = 100
    cam = bpy.data.objects.new('View', cam_data); sc.collection.objects.link(cam)
    rot = Matrix((right, up, f)).transposed()
    cam.matrix_world = Matrix.Translation(right * uc + up * vc + f * 20 + Vector(offset)) @ rot.to_4x4()
    sc.camera = cam
    sc.render.resolution_x = w; sc.render.resolution_y = h
    sc.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam); bpy.data.cameras.remove(cam_data)
    hw, hh = w / ppm / 2, h / ppm / 2
    return [uc - hw, uc + hw, vc - hh, vc + hh], [w, h]


def only_visible(objs):
    for o in bpy.context.scene.objects:
        o.hide_render = o not in objs


def bounds_for(box, cam_name, margin=0.0):
    u0, u1, v0, v1 = box_bounds(box, cam_name)
    mu, mv = (u1 - u0) * margin, (v1 - v0) * margin
    return [u0 - mu, u1 + mu, v0 - mv, v1 + mv]
