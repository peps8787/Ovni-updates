extends RefCounted

# Aucune horloge globale. Le rendu peut être plus lent que la lecture.
const CODE := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D ref : source_color, filter_linear, repeat_disable;
uniform vec2 cadre;
uniform vec2 taille;
uniform vec3 accent : source_color;
uniform bool nuit;
uniform bool ville;
uniform bool foret;
uniform bool palette;
uniform bool acteur;
uniform int style;
uniform int meteo;
uniform float instant;
uniform float graine;
uniform float recul;
uniform float lateral;

float hash(vec2 p) {
	vec3 v=fract(p.xyx*vec3(.1031,.103,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float bruit(float x) {
	return mix(hash(vec2(floor(x),graine)),hash(vec2(floor(x)+1.,graine)),smoothstep(0.,1.,fract(x)));
}
float relief(float x) {
	return bruit(x)*.54+bruit(x*3.)*.25+bruit(x*8.)*.13+bruit(x*26.)*.06+bruit(x*68.)*.02;
}
float gris(vec3 c){return dot(c,vec3(.299,.587,.114));}
vec3 photo(vec2 uv) {
	vec2 d=1./taille;
	if(style==3)uv=(floor(uv*taille/7.)+.5)*7.*d;
	vec4 im=texture(ref,uv);
	vec3 c=mix(vec3(.036,.077,.136),im.rgb,im.a);
	if(style==1||style==2) {
		float gx=gris(texture(ref,uv+vec2(d.x,0.)).rgb-texture(ref,uv-vec2(d.x,0.)).rgb);
		float gy=gris(texture(ref,uv+vec2(0.,d.y)).rgb-texture(ref,uv-vec2(0.,d.y)).rgb);
		float contour=smoothstep(.08,.38,length(vec2(gx,gy)));
		float l=gris(c);
		float lignes=sin((uv.x*cadre.x+uv.y*cadre.y)*1.41);
		if(style==2) {
			float hachures=(1.-smoothstep(.2,.82,l))*smoothstep(.2,.7,lignes);
			c=mix(vec3(.08,.1,.16),vec3(.99,.955,.87),clamp(.24+1.15*l-.28*hachures-contour,0.,1.));
		} else {
			vec3 encres=mix(vec3(.05,.07,.17),vec3(1.,.96,.82),floor(l*5.+.45)/5.);
			c=mix(encres,clamp(floor(c*6.+.5)/6.,0.,1.),.66);
			c=mix(c,vec3(.025,.034,.105),contour*.8);
			c*=1.-.105*(1.-smoothstep(.2,.5,l))*smoothstep(.25,.68,lignes);
		}
	}
	if(style==3)c=floor(c*7.+.5)/7.;
	return c;
}
vec3 paysage(vec2 uv) {
	float ratio=cadre.x/cadre.y;
	float x=(uv.x-.5)*ratio;
	float y=uv.y;
	vec3 haut=nuit?vec3(.025,.026,.13):vec3(.182,.166,.415);
	vec3 bas=nuit?vec3(.19,.62,.72):vec3(1.,.54,.285);
	vec3 clair=nuit?vec3(.76,.985,1.):vec3(1.,.906,.613);
	if(palette) {
		haut=mix(haut,accent*.32,.75);
		bas=mix(bas,accent,.81);
		clair=mix(vec3(1.),accent,.39);
	}
	float h=.705;
	float eau=max(0.,y-h);
	float rides=sin(875.*eau+8.*instant+bruit(x*25.)*6.)*.0025;
	float v=(y>h)?2.*h-y+rides+bruit(eau*381.+instant*3.)*.013:y;
	float dx=x+((acteur)?.248:.136)*ratio+.017*lateral;
	float r=length(vec2(dx,v-.365));
	vec3 c=mix(haut,bas,smoothstep(.0,.71,v));
	c+=clair*(.3*exp(-r*4.8)+.20*exp(-abs(v-.552)*14.));
	vec2 st=vec2(x,v)*64.;
	float etoile=step(.921,hash(floor(st)+graine))*(1.-smoothstep(.01,.064,length(fract(st)-.5)));
	c+=etoile*(1.-smoothstep(.05,.52,v))*(.65+.32*sin(instant*5.+floor(st.x)));
	float nuage=relief(x*2.+instant*.036+graine*.1);
	float brume=smoothstep(.75,.95,bruit(v*58.+nuage*3.1))*smoothstep(.11,.5,v)*.21;
	c=mix(c,clair,brume);
	c=mix(c,clair,1.-smoothstep(.126,.129,r));
	float anneau=abs(length(vec2(dx,(v-.365+dx*.29)*4.))-.225);
	if(v>.365-dx*.29||r>.13)c+=clair*.44*(1.-smoothstep(.004,.012,anneau));
	for(int i=0;i<5;i++){
		float j=float(i);
		float xx=x*(3.+j*.9)+j*12.+lateral*(.04+j*.044);
		float pente=relief(xx);
		float sommet=.296+j*.065+pente*.215-.082*abs(x);
		if(ville && i==2) {
			float bloc=floor(xx*5.);
			sommet=.42+hash(vec2(bloc,graine))*.201;
			if(fract(xx*5.)<.08)sommet-=.044;
		}
		if(foret && i>=3) {
			float tronc=abs(fract(xx*6.)-.5)*2.;
			sommet-=(1.-tronc)*(.04+.12*bruit(floor(xx*6.)));
		}
		vec3 montagne=mix(bas*.76+haut*.25,vec3(.027,.047,.12),.23+j*.184);
		montagne+=clair*(.142-.029*j)*smoothstep(0.,.11,v-sommet);
		if(ville && i==2 && fract(x*128.)<.36 && fract(v*93.)<.31 && hash(floor(vec2(x*128.,v*93.)))>.61)montagne+=clair*.67;
		c=mix(c,montagne,smoothstep(sommet,sommet+.0019,v));
	}
	if(y>h) {
		float lune=exp(-abs(dx)*13.)*(.225+.58*bruit(455.*eau+instant*4.));
		c=mix(c,haut,.45)+clair*(lune+.038*sin(777.*eau+instant*7.+x));
	}
	return c;
}
void fragment(){
	vec2 uv=UV;
	vec2 q=(uv-.5)/recul+.5+vec2(lateral*.043,0.);
	vec3 c;
	if(style==0)c=paysage(q);
	else {
		vec2 echelle=(cadre/taille);
		echelle/=max(echelle.x,echelle.y);
		c=photo((q-.5)*echelle+.5);
	}
	if(meteo!=0) {
		for(int i=0;i<2;i++){
			float k=float(i);
			vec2 p=uv*vec2(cadre.x/cadre.y,1.);
			p*=mix(12.,21.,k);
			p.x-=instant*(meteo==2?-1.07:.217);
			p.y-=instant*(meteo==2?10.:meteo==1?1.52:-.61)*(1.+k*.52);
			float id=hash(floor(p)+k+graine);
			vec2 a=fract(p)-.2-.60*vec2(id,fract(id*23.32));
			if(meteo==2)a=vec2((a.x+a.y*.102)*6.,a.y*.34);
			float l=length(a);
			float lumiere=(1.-smoothstep(.014,.057,l))*smoothstep(.68,.98,id);
			if(meteo==3)lumiere+=exp(-l*16.)*.48*step(.77,id);
			c+=lumiere*(meteo==3?vec3(1.,.667,.268):vec3(.82,.92,1.));
		}
	}
	float grain=(hash(floor(uv*cadre))-.5)*.021;
	c=c*(1.-.39*dot(uv-.5,uv-.5))+grain;
	COLOR=vec4(c,1.);
}
"""

var shader:ShaderMaterial
var camera:Camera3D
var acteur:Node3D
var joueur:AnimationPlayer
var plateau:SubViewport

func installer(vue:SubViewport, p:Dictionary, source:Image, accent:Color, objet:Node3D):
	var fond:=CanvasLayer.new()
	fond.layer=-2
	vue.add_child(fond)
	var toile:=ColorRect.new()
	toile.size=vue.size
	fond.add_child(toile)
	shader=ShaderMaterial.new()
	shader.shader=Shader.new()
	shader.shader.code=CODE
	toile.material=shader
	var style:=0
	if source and p.style!="palette" and p.type!="modele":
		style={"bd":1,"crayon":2,"pixel":3,"photo":4}[p.style]
		shader.set_shader_parameter("ref",ImageTexture.create_from_image(source))
	shader.set_shader_parameter("taille",Vector2(source.get_size()) if source else Vector2.ONE)
	shader.set_shader_parameter("cadre",Vector2(vue.size))
	shader.set_shader_parameter("accent",accent)
	shader.set_shader_parameter("palette",p.style=="palette" or (p.couleur!="" and not objet))
	shader.set_shader_parameter("acteur",objet!=null)
	shader.set_shader_parameter("style",style)
	shader.set_shader_parameter("meteo",{"neige":1,"pluie":2,"lueurs":3,"":0}[p.effet])
	shader.set_shader_parameter("graine",float(p.seed%251))
	for cle in ["nuit","ville","foret"]:shader.set_shader_parameter(cle,p[cle])
	if not objet:return
	# Avec le rendu de compatibilité, séparer les deux passes évite de
	# réécrire les couleurs du personnage en composant un fond BG_CANVAS.
	plateau=SubViewport.new()
	plateau.size=vue.size
	plateau.own_world_3d=true
	plateau.transparent_bg=true
	plateau.msaa_3d=Viewport.MSAA_2X
	plateau.render_target_update_mode=SubViewport.UPDATE_DISABLED
	vue.add_child(plateau)
	var calque:=TextureRect.new()
	calque.size=vue.size
	calque.texture=plateau.get_texture()
	calque.material=CanvasItemMaterial.new()
	calque.material.blend_mode=CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	vue.add_child(calque)
	acteur=objet
	plateau.add_child(acteur)
	joueur=acteur.get_node_or_null("AnimationPlayer")
	if joueur:
		joueur.play("Veille")
		joueur.pause()
	camera=Camera3D.new()
	camera.fov=48 if p.get("taille_scene",0)>0 else 34
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("cadfff")
	camera.environment.ambient_light_energy=.58
	plateau.add_child(camera)
	for param in [[Vector3(-3,4,-4),"ffe5c0",1.24],[Vector3(2,2,4),"70dfff",2.4]]:
		var lampe:=DirectionalLight3D.new()
		lampe.light_color=Color(param[1])
		lampe.light_energy=param[2]
		plateau.add_child(lampe)
		lampe.look_at_from_position(param[0],Vector3.ZERO)
	if p.get("taille_scene",0)>0:return
	# Socle de présentation absent du modèle exporté.
	var socle:=MeshInstance3D.new()
	var forme:=CylinderMesh.new()
	forme.top_radius=1.09
	forme.bottom_radius=1.19
	forme.height=.22
	forme.radial_segments=60
	forme.material=StandardMaterial3D.new()
	forme.material.albedo_color=Color("20304b")
	socle.mesh=forme
	socle.position.y=-.117
	plateau.add_child(socle)
	var anneau:=MeshInstance3D.new()
	var tore:=TorusMesh.new()
	tore.inner_radius=.86
	tore.outer_radius=.89
	tore.material=StandardMaterial3D.new()
	tore.material.albedo_color=Color("7dfff8")
	anneau.mesh=tore
	plateau.add_child(anneau)

func poser(p:Dictionary, instant:float, fraction:float):
	var courbe:=smoothstep(0.,1.,fraction)
	var zoom:float=courbe if p.zoom>0 else 1.-courbe if p.zoom<0 else 0.
	var sens:float=p.direction*(courbe*2.-1.)
	shader.set_shader_parameter("instant",instant)
	shader.set_shader_parameter("recul",1.+absf(float(p.direction))*.105+zoom*.125)
	shader.set_shader_parameter("lateral",sens)
	if acteur:
		plateau.render_target_update_mode=SubViewport.UPDATE_ONCE
		if joueur:joueur.seek(fmod(instant,3.),true)
		if p.get("taille_scene",0)>0:
			var angle:float=.36+sens*.54
			var rayon:float=p.taille_scene*(1.55-.24*zoom)
			if camera.get_viewport().size.aspect()<1.:rayon/=camera.get_viewport().size.aspect()
			camera.look_at_from_position(Vector3(sin(angle)*rayon,rayon*.53,cos(angle)*rayon),Vector3(0,1.05,0))
			return
		var a:float=.32+sens*.41
		var distance:=4.94-.46*zoom
		if camera.get_viewport().size.aspect()<.8:distance*=1.24
		camera.look_at_from_position(Vector3(sin(a)*distance,1.49,-cos(a)*distance),Vector3(0,1.09,0))
