shader_type spatial;
render_mode cull_disabled,depth_prepass_alpha;
uniform vec4 tint:source_color;
uniform vec4 edge:source_color;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float f=p.x*4.+TIME*1.3;
 float r=sin(f+sin(p.z*3.+TIME))+sin(p.z*9.+sin(f*.6)+p.y*12.+TIME)+sin(p.y*24.+p.x*1.6-TIME);
 float a=smoothstep(1.2,1.42,r)*.64+smoothstep(2.1,2.3,r)*.32;
 ALBEDO=mix(tint.rgb,edge.rgb,a);
 EMISSION=ALBEDO*.5+edge.rgb*a*.4;
 ROUGHNESS=.25;
 ALPHA=tint.a;
}
