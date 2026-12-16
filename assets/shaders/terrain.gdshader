shader_type spatial;
uniform vec4 tint:source_color;
uniform float mode;
varying vec3 world;
float hash(vec3 v){
 v=fract(v*.1031);
 v+=dot(v,v.yzx+33.33);
 return fract((v.x+v.y)*v.z);
}
float field(vec3 v){
 vec3 a=floor(v), t=fract(v);
 t=t*t*(3.-2.*t);
 vec3 d=vec3(1,0,0);
 return mix(mix(mix(hash(a),hash(a+d),t.x),mix(hash(a+d.yxz),hash(a+d+d.yxz),t.x),t.y),
 mix(mix(hash(a+d.yzx),hash(a+d+d.yzx),t.x),mix(hash(a+d.yyx+d.yxz),hash(a+1.),t.x),t.y),t.z);
}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec3 v=world;
 float d=field(v*3.);
 float fine=field(v*22.);
 float color=.86+.21*d+.09*fine;
 if(mode==1.) color=.78+.13*sin(31.*v.x+4.*d)+.25*d;
 if(mode==2.) color=.84+.14*floor(3.*d)+.1*fine;
 ALBEDO=tint.rgb*color;
 ROUGHNESS=.88;
}
