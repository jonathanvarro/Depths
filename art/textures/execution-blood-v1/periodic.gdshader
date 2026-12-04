shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap, repeat_disable;
uniform float edge_blend : hint_range(0.02,0.25) = 0.12;
uniform vec2 tile_scale = vec2(1.0);
#include "periodic_sampling.gdshaderinc"
void fragment() {
    ALBEDO = periodic_albedo(UV * tile_scale);
    ROUGHNESS = 0.96;
    METALLIC = 0.0;
    SPECULAR = 0.12;
}
