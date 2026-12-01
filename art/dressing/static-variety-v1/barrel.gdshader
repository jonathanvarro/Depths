shader_type spatial;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 vec2 p=UV+vec2(UV2.y*1.7);
 float grain=noise(p*vec2(120,3));
 float grain2=noise(p*vec2(260,11));
 vec3 wood=COLOR.rgb*(.73+grain*.3+grain2*.1);
 float edge=min(abs(UV2.x-.24),abs(UV2.x-.73));
 float band=1.0-smoothstep(.042,.048,edge);
 float rust=smoothstep(.54,.82,noise(p*22.0));
 vec3 iron=mix(vec3(.12,.12,.11),vec3(.12,.065,.025),rust*.5)*(0.83+noise(p*95.0)*.17);
 ALBEDO=mix(wood,iron,band);
 METALLIC=band*.38;ROUGHNESS=mix(.96,.78,band);SPECULAR=.18;
}
