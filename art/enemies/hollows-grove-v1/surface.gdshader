shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform int surface_kind = 0;
uniform float opacity : hint_range(0.0,1.0) = 1.0;
uniform float glow : hint_range(0.0,1.0) = 0.0;
varying vec3 local_position;
void vertex(){local_position=VERTEX;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment(){
 vec2 p=UV;
 float broad=noise(p*19.0), fine=noise(p*190.0);
 float drift=noise(vec2(p.x*8.0,p.y*2.0));
 float grain=noise(vec2(p.x*220.0+drift*8.0,p.y*9.0));
 float cracks=pow(abs(sin(p.x*170.0+drift*7.0)),18.0);
 float green=step(COLOR.r*1.15,COLOR.g);
 float metal=surface_kind==2?step(COLOR.r*.91,COLOR.g)*(1.0-green):0.0;
 float tone=.70+broad*.29+fine*.12+grain*.10-cracks*.10;
 ALBEDO=COLOR.rgb*tone;
 float corrosion=smoothstep(.55,.78,broad)*metal*.55;
 ALBEDO=mix(ALBEDO,vec3(.18,.075,.025),corrosion);
 ROUGHNESS=clamp((surface_kind==1?.76:.86)+(fine-.5)*.15,.65,.96);
 SPECULAR=surface_kind==1?.22:.17;
 METALLIC=metal*.38*(1.0-corrosion);
 // Mood only, no Light3D and no gameplay illumination. Default exactly off.
 float pearl=step(COLOR.r*1.08,COLOR.g)*step(COLOR.r*1.08,COLOR.b);
 EMISSION=COLOR.rgb*glow*(pearl*.5+(surface_kind==1?.035:0.0));
 // Normal bodies are opaque. Only the explicit fade sibling writes alpha.
}
