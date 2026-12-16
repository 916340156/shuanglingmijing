shader_type spatial;
render_mode unshaded,blend_add,depth_draw_never,cull_disabled;
uniform vec4 tint:source_color;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.),vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);}
void fragment(){
 float d=length(UV-.5)*2.;
 ALBEDO=tint.rgb;
 ALPHA=pow(max(0.,1.-d*d),3.)*tint.a*(.9+.1*sin(TIME*3.+NODE_POSITION_WORLD.x));
}
