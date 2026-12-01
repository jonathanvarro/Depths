shader_type spatial;
render_mode specular_disabled;
// #334 fungal flesh: soft mottling, fine veins and scattered pores over the painted vertex colour.
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
	vec2 p=UV+vec2(UV2.y*2.9);
	float mottle=noise(p*14.0)*0.18+noise(p*47.0)*0.10;
	float vein=1.0-smoothstep(0.0,0.06,abs(noise(p*vec2(22.0,9.0))-0.5));
	float pores=smoothstep(0.78,0.95,noise(p*190.0));
	ALBEDO=COLOR.rgb*(0.86+mottle)*(1.0-vein*0.10)*(1.0-pores*0.22);
	ROUGHNESS=0.82;
}
