shader_type spatial;
render_mode specular_disabled;
// #334 woven wicker: an over-under weave as shading only (the mesh stays a solid shell).
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
	vec2 p=(UV+vec2(UV2.y*2.1))*vec2(60.0,60.0);
	vec2 cell=floor(p); vec2 f=fract(p);
	float over=mod(cell.x+cell.y,2.0);
	float strand=over>0.5?sin(f.x*3.14159):sin(f.y*3.14159);
	float gap=smoothstep(0.0,0.12,min(min(f.x,1.0-f.x),min(f.y,1.0-f.y)));
	float fade=clamp(1.0-length(fwidth(p))*0.6,0.0,1.0);
	float weave=mix(1.0,(0.72+0.30*strand)*mix(0.65,1.0,gap),fade);
	ALBEDO=COLOR.rgb*weave*(0.92+noise(UV*40.0)*0.14);
	ROUGHNESS=0.95;
}
