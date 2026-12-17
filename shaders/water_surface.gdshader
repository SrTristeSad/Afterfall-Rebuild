shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;

// UV.x is the physical depth of the surface vertices; no collision or
// terrain height is displaced. Keep shallow water visibly translucent.
varying vec2 water_world;
void vertex() {
	water_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment() {
	float depth = max(UV.x, 0.0);
	float ripple = sin(dot(water_world, vec2(2.0, 0.8)) + TIME * 1.1);
	float cross_ripple = sin(dot(water_world, vec2(-0.7, 2.6)) - TIME * 0.8);
	float glint = (ripple * cross_ripple + 1.0) * 0.5;
	vec3 shallow = vec3(0.32, 0.65, 0.59);
	vec3 deep = vec3(0.08, 0.31, 0.38);
	ALBEDO = mix(shallow, deep, smoothstep(0.15, 3.0, depth)) + glint * 0.055;
	ROUGHNESS = mix(0.14, 0.30, glint);
	SPECULAR = 0.45;
	ALPHA = mix(0.26, 0.75, smoothstep(0.08, 3.0, depth));
}
