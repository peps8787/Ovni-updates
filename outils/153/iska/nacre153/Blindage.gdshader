shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D sable: source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D fibre: source_color,filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
varying vec3 peinture;
void vertex(){
	p=VERTEX;
	n=NORMAL;
	peinture=OUTPUT_IS_SRGB?COLOR.rgb:pow(COLOR.rgb,vec3(2.2));
}
void fragment(){
	vec2 q=abs(n.y)>.65?p.xz:vec2(abs(n.z)>abs(n.x)?p.x:p.z,p.y);
	vec2 uv=q*vec2(.96,1.58);
	uv.x+=floor(uv.y)*.413;
	vec2 cellule=fract(uv);
	vec2 bord=min(cellule,1.-cellule);
	float loin=length(VERTEX);
	float joint=1.-smoothstep(.004,.016+loin*.0007,min(bord.x,bord.y));
	float boulon=1.-smoothstep(.011,.026,length(bord-vec2(.046)));
	float val=fract(sin(dot(floor(uv),vec2(12.42,42.57)))*747.7);
	float poussiere=texture(sable,q*.74).g;
	float acier=texture(fibre,q*vec2(.46,.19)).g;
	float k=dot(peinture,vec3(.3,.52,.18));
	vec3 couleur=mix(vec3(.225,.221,.209),vec3(.83,.796,.71),smoothstep(.23,.68,k));
	couleur=mix(couleur,peinture,.225);
	couleur*=mix(.78,1.07,val)*(.48+.58*acier+.42*poussiere);
	couleur*=1.-.53*joint-.44*boulon;
	ALBEDO=couleur*mix(.49,1.,smoothstep(.0,2.4,p.y));
	ROUGHNESS=.42+poussiere*.33;
	METALLIC=.31;
}
