shader_type spatial;
render_mode specular_disabled;
// #334 fired clay: fine grit, faint throwing rings and darker silt streaks over the painted colour.
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
	vec2 p=UV+vec2(UV2.y*3.7);
	float grit=noise(p*260.0)*0.10+noise(p*61.0)*0.08;
	float rings=0.5+0.5*sin(p.y*140.0+noise(p*9.0)*3.0);
	float silt=smoothstep(0.55,0.85,noise(vec2(p.x*6.0,p.y*1.5)));
	ALBEDO=COLOR.rgb*(0.88+grit+rings*0.04)*(1.0-silt*0.14);
	ROUGHNESS=0.9;
}
