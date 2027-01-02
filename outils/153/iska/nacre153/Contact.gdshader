shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
void fragment(){
	vec2 d=UV*2.-1.;
	float g=dot(d,d);
	ALBEDO=vec3(.041,.032,.024);
	ALPHA=.53*pow(max(0.,1.-g),2.1);
}
