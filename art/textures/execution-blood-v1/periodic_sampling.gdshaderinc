// C1 periodic seam treatment. Shifted samples are suppressed at their own wrap.
// Explicit gradients avoid fract-induced mip discontinuities. No source pixel edits.
vec3 periodic_albedo(vec2 coordinates) {
    vec2 uv = fract(coordinates);
    vec2 shifted = fract(uv + vec2(0.5));
    vec2 weight = smoothstep(vec2(0.0), vec2(edge_blend), min(uv, vec2(1.0)-uv));
    vec2 dx = dFdx(coordinates);
    vec2 dy = dFdy(coordinates);
    vec3 a = textureGrad(albedo_texture, uv, dx, dy).rgb;
    vec3 b = textureGrad(albedo_texture, vec2(shifted.x,uv.y), dx, dy).rgb;
    vec3 c = textureGrad(albedo_texture, vec2(uv.x,shifted.y), dx, dy).rgb;
    vec3 d = textureGrad(albedo_texture, shifted, dx, dy).rgb;
    return mix(mix(d,c,weight.x),mix(b,a,weight.x),weight.y);
}
