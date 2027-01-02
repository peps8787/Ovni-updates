shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D sable : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D canop : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relief : filter_linear_mipmap, repeat_enable;
uniform sampler2D appui : filter_linear_mipmap, repeat_disable;
uniform float heure=0.;
float h(vec2 p){
  vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
  q+=dot(q,q.yzx+33.33);
  return fract((q.x+q.y)*q.z);
}
float bruit(vec2 p){
  vec2 i=floor(p);vec2 f=fract(p);
  f=f*f*(3.-2.*f);
  return mix(mix(h(i),h(i+vec2(1.,0.)),f.x),mix(h(i+vec2(0.,1.)),h(i+1.),f.x),f.y);
}
varying vec3 monde;
void vertex(){monde=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 q=monde.xz;
	vec2 t=q*.245;
	vec3 fin=texture(sable,t).rgb;
	vec3 large=texture(sable,mat2(vec2(.051,.031),vec2(-.031,.051))*q).rgb;
	float grain=dot(fin,vec3(.299,.587,.114));
	float banc=texture(relief,q*.024).g-.5;
	float cel=sin(q.x*.63+q.y*.28)+sin(q.y*.91-q.x*.28);
	float rive=q.x+39.85+6.6*smoothstep(-13.,2.,q.y)+.79*sin(q.y*.163)+.41*sin(q.y*.47)+.32*sin(q.y*.62+heure*.82);
	rive+=smoothstep(37.,142.,-q.y)*1.5+smoothstep(128.,215.,-q.y)*35.-smoothstep(24.,86.,q.y)*16.;
	float eau=rive+.4+cel*.33+banc*.95+.8*(grain-.4);
	float vrac=bruit(q*.69)*.68+bruit(q*2.7)*.32;
	float zone=eau+vrac*.42;

	vec2 pente=texture(relief,t).rg-.5;
	if(zone<.51){
		vec2 mer=q*vec2(1.,1.71);
		float tps=heure*.57;
		vec2 vague=texture(relief,vec2(q.x*.096,q.y*.053+heure*.015)).rg-.5;
		vec2 clapot=texture(relief,vec2(q.x*.51-heure*.074,q.y*.19)).gr-.5;
		vec2 sillage=texture(relief,vec2(q.x*.041-heure*.013,q.y*.082+heure*.008)).gr-.5;
		float courant=bruit(mer*.35+tps*.18);
		float vag=bruit(mer*2.2+vec2(tps,0.));
		float ride=bruit(mer*6.7+vec2(tps,-tps))-.5;
		vec2 n=1.88*vague+clapot+sillage+vec2(ride,.58*(vag-.5)+.52*ride);
		float remous=sin(zone*1.83-heure*1.32+courant*5.+vag*1.9+cel*.51);
		float dentelle=vrac+.38*ride+vague.x+.44*clapot.x+.36*remous;
		float rouleau=smoothstep(.71,1.,remous)*smoothstep(.42,.91,dentelle)*exp(min(0.,zone*.18));
		float mousse=smoothstep(.33,.65,dentelle-.38*abs(zone+.16)+.16)+rouleau;
		vec3 bleu=mix(vec3(.033,.204,.31),vec3(.158,.526,.504),exp(min(0.,zone*.116)));
		bleu=mix(bleu,vec3(.44,.55,.49),smoothstep(-2.,.66,zone+.52*vag));
		float eclat=pow(clamp(n.x*.79+n.y+.25,.0,1.),6.)*.55;
		float reflet=pow(1.-clamp(VIEW.y,0.,1.),4.)*.044;
		ALBEDO=mix(bleu*(.68+.46*courant+.39*n.y)+vec3(eclat+reflet),vec3(.67,.723,.707),clamp(mousse*.89,0.,1.));
		NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(n.x*.55,1.,n.y*.68)),0.)).xyz);
		ROUGHNESS=mix(.28,.65,clamp(mousse,0.,1.));
		SPECULAR=.48;
	}else{
		vec3 sec=fin*.81+large*.19;
		sec*=.89+.21*vrac;
		float humide=1.-smoothstep(1.,5.4,eau+1.7*banc+vrac);
		float sentier=1.-smoothstep(1.7,6.,abs(q.x-1.6*sin(.27*q.y)));
		float foret=max(smoothstep(-47.,-19.,q.x+3.*cel)*smoothstep(38.,55.,-q.y+4.*cel),smoothstep(22.,43.,q.x+cel*1.35+3.*banc));
		float bord=max(foret,smoothstep(14.,21.,q.x+cel*1.35+2.*banc));
		float pied=1.-smoothstep(1.7,6.,min(distance(q,vec2(-18.,-24.)),distance(q,vec2(16.,-17.)))+.6*cel);
		bord=max(pied,bord);
		float usure=smoothstep(.16,.78,.32+cel*.12+banc+grain*.26);
		vec3 teinte=sec*vec3(1.32,1.23,1.155)+vec3(.061,.053,.046);
		teinte*=1.-.425*humide-.134*usure+.065*sentier;
		vec3 feuilles=texture(canop,q*.225).rgb;
		teinte=mix(teinte,feuilles*vec3(1.12,1.21,.93),bord*(.36+.55*usure));
		vec2 uv=(q+vec2(48.,54.))/96.;
		float ao=.32*textureLod(appui,uv,1.45).r+.25*textureLod(appui,uv,3.).r;
		ALBEDO=teinte*(1.-ao)*(1.-.29*bord-.51*foret-.36*pied);
		NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(pente.x*1.43,1.,pente.y*1.43)),0.)).xyz);
		ROUGHNESS=mix(.92,.33,humide);
		SPECULAR=.32;
	}
}
