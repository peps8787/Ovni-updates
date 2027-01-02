shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D sable : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relief : filter_linear_mipmap, repeat_enable;
uniform sampler2D fibre : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D appui : filter_linear_mipmap, repeat_disable;
varying vec3 p;
varying vec3 n;
varying vec3 taille;
varying vec3 teinte;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n=normalize(mat3(MODEL_MATRIX)*NORMAL);
	taille=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	teinte=COLOR.rgb;
}
void fragment(){
	vec3 c=teinte;
	if(taille.x>7.95 && taille.z>7.95){
		vec2 q=p.xz;
		vec3 grain=texture(sable,q*.18).rgb;
		vec2 rg=texture(relief,q*.18).rg-.5;
		float macro=texture(sable,vec2(q.x+q.y,q.y-q.x)*.034).g;
		float detail=dot(grain,vec3(.31,.53,.16));
		vec2 uv=(q+vec2(48.,54.))/96.;
		float ao=.31*textureLod(appui,uv,1.55).r+.25*textureLod(appui,uv,3.).r;
		float d=max(abs(q.x)-36.,abs(q.y+7.)-32.);
		vec3 dalle=c*(.48+detail*.86+macro*.36);
		// Les bandes d'origine marquent les voies. Garder les couleurs du biome.
		if(taille.x<9.){
			float bord=smoothstep(.462,.499,max(abs(UV.x-.5),abs(UV.y-.5)));
			dalle*=1.-.08*bord;
		}
		vec3 mer=mix(vec3(.24,.56,.58),vec3(.12,.32,.41),smoothstep(.0,28.,d));
		mer+=vec3(.24*rg.x+.11*rg.y+.14*detail);
		mer=mix(mer,vec3(.88,.9,.81),1.-smoothstep(.0,.63,abs(d-6.1+macro*2.+rg.y)));
		float eau=smoothstep(4.,6.,d+macro*1.6);
		ALBEDO=mix(dalle*(1.-ao),mer,eau);
		ROUGHNESS=mix(.87,.27,eau);
		NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(rg.x*.6,1.,rg.y*.6)),0.)).xyz);
	}else if(taille.y<.34){
		ALBEDO=c;
		EMISSION=c*.13;
		ROUGHNESS=.42;
	}else{
		vec2 q=abs(n.y)>.6?p.xz:vec2(abs(n.z)>.6?p.x:p.z,p.y);
		float grain=texture(fibre,q*.42).r;
		vec2 cell=abs(fract(q*vec2(.8,1.6))-.5);
		float joint=smoothstep(.465,.498,max(cell.x,cell.y));
		vec2 bord=abs(UV-.5);
		float cadre=smoothstep(.442,.481,max(bord.x,bord.y));
		float poussiere=1.-smoothstep(.02,.53,p.y+.13*grain);
		vec3 plaque=c*(.78+grain*.47-joint*.23-cadre*.21);
		ALBEDO=mix(plaque,vec3(.37,.277,.17),poussiere*.45);
		METALLIC=.22;
		ROUGHNESS=.68-grain*.29;
	}
}
