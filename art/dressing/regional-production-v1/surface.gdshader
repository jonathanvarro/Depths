shader_type spatial;
render_mode specular_disabled;
uniform int surface_kind = 0;
varying vec3 object_position;
void vertex(){object_position=VERTEX;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 vec2 p=(surface_kind==2 ? UV : object_position.xz+object_position.y*vec2(.31,.63))+vec2(UV2.y*1.9);
 float broad=noise(p*19.0),fine=noise(p*260.0);
 float tone=.78+.30*broad+.11*fine;
 if(surface_kind==0){
  float vein=1.0-smoothstep(.025,.08,abs(sin(p.x*32.0+noise(p*14.0)*7.0)));
  tone-=vein*.035;
 }else if(surface_kind==2){
  vec2 grid=p*vec2(90.0,80.0),f=fract(grid);
  float alternate=mod(floor(grid.x)+floor(grid.y),2.0);
  float reed=1.0-smoothstep(.30,.49,abs(mix(f.x,f.y,alternate)-.5));
  float fade=clamp(1.0-length(fwidth(grid))*.5,0.0,1.0);
  tone*=mix(1.0,.70+.40*reed,fade);
 }
 vec3 colour=COLOR.rgb*tone;
 if(surface_kind==1){colour=mix(colour,vec3(.22,.23,.20),smoothstep(.59,.78,broad)*.55);}
 ALBEDO=colour;
 ROUGHNESS=.96;
}
