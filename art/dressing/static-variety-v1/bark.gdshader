shader_type spatial;
render_mode specular_disabled;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 vec2 p=UV+vec2(UV2.y*3.1);
 float drift=noise(p*vec2(8,3));
 float plates=noise(vec2(p.x*32.0+drift*1.8,p.y*9.0));
 float cracks=smoothstep(.2,.55,plates);
 float wear=noise(p*vec2(65,30));
 ALBEDO=COLOR.rgb*mix(.65,1.22,cracks)*(0.88+wear*.23);
 ROUGHNESS=1.0;
}
