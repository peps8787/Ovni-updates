shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D fibre : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D canop : source_color, filter_linear_mipmap, repeat_enable;
uniform int nature=0;
varying vec3 p;
varying vec3 n;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 uv=UV;
	if(nature==2) uv=abs(n.y)>.68?p.xz:vec2(abs(n.z)>abs(n.x)?p.x:p.z,-p.y);
	vec3 bois=texture(fibre,uv).rgb;
	vec3 f=texture(canop,p.xz*.19+p.y*.23).rgb;
	float vert=smoothstep(.22,.53,f.g+.08*sin(p.y))*.69;
	vec3 ecorce=mix(bois*vec3(.86,.79,.73),f*vec3(.73,.97,.56),vert);
	if(nature==2) ecorce=mix(vec3(.32,.276,.19),bois,.43)*vec3(.92,.9,.82);
	if(nature==6) ecorce=f*vec3(1.,.79,.44);
	ALBEDO=ecorce*COLOR.r*mix(.55,1.,smoothstep(.0,3.8,p.y));
	ROUGHNESS=.88;
	SPECULAR=.19;
}
