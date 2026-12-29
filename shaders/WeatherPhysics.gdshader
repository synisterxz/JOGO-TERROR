shader_type particles;
render_mode disable_force, disable_velocity;
uniform int mode = 0;
uniform vec3 half_box = vec3(14.,0.,15.);
uniform float wind = 0.5;
float noise1(float i){
	return fract(sin(mod(i,12617.34) * 12.9898) * 4375.5453);
}
uniform sampler2D ground_heights : filter_linear, repeat_disable;
float ground(vec2 p) {
	return textureLod(ground_heights,(p+vec2(156.5))/313.,0.0).r;
}
void start(){
	float seed = float(NUMBER)+.01;
	vec3 r = vec3(noise1(seed),noise1(seed+9.8),noise1(seed*3.14)) * 2. - 1.;
	TRANSFORM = mat4(1.);
	TRANSFORM[3].xyz = EMISSION_TRANSFORM[3].xyz + r * half_box;
	CUSTOM = vec4(noise1(seed*2.73)*6.283,0.,.58+.68*noise1(seed+11.),0.);
	VELOCITY = vec3(0.);
	if (mode == 0) {
		VELOCITY = vec3(1.8+wind*1.5,-14.2-3.2*r.z,.82);
	} else if (mode == 1) {
		TRANSFORM[3].y = ground(TRANSFORM[3].xz)+.025;
		VELOCITY = vec3(r.x*.42,.83+r.y*.4,r.z*.54);
	} else if (mode == 2) {
		TRANSFORM[3].y = ground(TRANSFORM[3].xz) + .18 + .29*(r.y+1.);
		VELOCITY = vec3(.43+.39*wind,0.,.06);
	} else if (mode == 3 || mode == 4) {
		VELOCITY = vec3(.018*r.x,.03*r.y,.021*r.z);
	} else if (mode == 5) {
		VELOCITY = vec3(1.36+wind,.04,.24*r.z);
	} else if (mode == 6) {
		VELOCITY = vec3(0.,-1.35,0.);
	}
}
void process(){
	CUSTOM.y += DELTA/LIFETIME;
	float t = CUSTOM.y;
	float phase = CUSTOM.x;
	vec3 v = VELOCITY;
	if(mode==1 || mode==6) VELOCITY.y -= 9.81 * DELTA;
	if(mode==2) v.y=.017*sin(TIME*.74+phase);
	if(mode==3 || mode==4) v += .034*vec3(sin(phase+TIME),cos(phase+TIME*.7),cos(TIME*1.07+phase));
	if(mode==5) {
		v.y = 0.;
		TRANSFORM[3].y = ground(TRANSFORM[3].xz)+.09+pow(.5+.5*sin(t*12.+phase),2.)*(.15+.65*wind);
	}
	TRANSFORM[3].xyz += v*DELTA;
	float alpha = smoothstep(.0,.14,t)*(1.-smoothstep(.75,.998,t));
	if(mode==0 || mode==1){
		vec3 p = TRANSFORM[3].xyz;
		bool porch = abs(p.x)<7.42 && p.z<3.52 && p.z> -9. && p.y<4.68;
		bool indoor = abs(p.x)<7.08 && p.z<.3 && p.z> -17.37 && p.y<9.9;
		bool shed = (abs(p.x-81.)<2.95 && abs(p.z-7.)<2.79 && p.y<3.51) || (abs(p.x+10.)<2.25 && abs(p.z-80.)<2.19 && p.y<3.02);
		if(porch || indoor || shed || p.y<ground(p.xz)-.018) alpha=0.;
	}
	if(mode==6 && TRANSFORM[3].y<1.56) alpha=0.;
	COLOR = vec4(1.,1.,1.,alpha);
}
