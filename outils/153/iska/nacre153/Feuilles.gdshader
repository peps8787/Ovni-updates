shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
uniform sampler2D feuilles : source_color, filter_linear_mipmap, repeat_disable;
varying vec3 monde;
void vertex(){
	monde=VERTEX;

}
void fragment(){
	vec4 f=texture(feuilles,UV);
	float clair=min(f.r,min(f.g,f.b));
	if(f.a<.53 || clair>.65 || (clair>.31 && f.g-f.b<.11))discard;
	vec3 vert=f.rgb*vec3(.66,.76,.62);
	float halo=.79+.21*sin(monde.y*1.02+monde.x*.73+monde.z*.84);
	float ambre=.67+.29*smoothstep(.1,21.,monde.y)+.27*halo;
	ALBEDO=vert*COLOR.r*ambre*vec3(1.04,1.,.865);
	ROUGHNESS=.74;
	SPECULAR=.17;
}
