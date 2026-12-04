shader_type canvas_item;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform float edge_blend : hint_range(0.02,0.25) = 0.12;
uniform vec2 tile_scale = vec2(3.0);
// Review-only GPU boundary probes; zero is the normal three-by-three repeat.
uniform int probe_axis = 0;
uniform bool probe_raw = false;
#include "periodic_sampling.gdshaderinc"
void fragment() {
    vec2 coordinates = UV * tile_scale;
    float epsilon = 1.0 / 65536.0;
    if (probe_axis == 1) { coordinates = vec2(UV.x < 0.5 ? epsilon : 1.0-epsilon, UV.y); }
    if (probe_axis == 2) { coordinates = vec2(UV.x, UV.y < 0.5 ? epsilon : 1.0-epsilon); }
    if (probe_axis != 0 && probe_raw) {
        COLOR = vec4(textureGrad(albedo_texture,coordinates,dFdx(coordinates),dFdy(coordinates)).rgb,1.0);
    } else { COLOR = vec4(periodic_albedo(coordinates),1.0); }
}
