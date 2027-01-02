shader_type sky;
uniform sampler2D ciel : source_color, filter_linear_mipmap, repeat_enable;
void sky(){
	vec3 dir=EYEDIR;
	float h=max(dir.y,0.);
	vec2 coord=vec2(atan(dir.z,dir.x)*.15915494+.46,acos(clamp(h,0.,1.))*.31830989);
	vec3 nuage=texture(ciel,coord).rgb;
	vec3 azur=mix(vec3(.79,.84,.86),vec3(.22,.46,.66),sqrt(h));
	float sun=max(0.,dot(dir,normalize(vec3(-.594,.637,.491))));
	COLOR=mix(azur,nuage,.73*smoothstep(-.02,.16,h))+vec3(1.,.84,.58)*(.23*pow(sun,12.)+.56*pow(sun,128.)+1.6*smoothstep(.9994,.9999,sun));
}
