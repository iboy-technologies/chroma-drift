shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 deep_indigo : source_color = vec4(0.035, 0.051, 0.141, 0.92);
uniform vec4 scanline_foam : source_color = vec4(0.369, 0.376, 0.808, 1.0);
uniform float wave_speed = 0.35;
uniform float wave_scale = 0.18;

global uniform float sim_wireframe_mix;

void fragment() {
	vec3 world_pos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 uv1 = world_pos.xz * wave_scale + vec2(TIME * wave_speed, TIME * wave_speed * 0.6);
	vec2 uv2 = world_pos.xz * (wave_scale * 1.7) - vec2(TIME * wave_speed * 0.8, TIME * wave_speed * 0.4);

	float wave = sin(uv1.x * 6.2831) * cos(uv1.y * 6.2831) * 0.5 + sin(uv2.x * 6.2831 + uv2.y * 3.14) * 0.5;
	float scanline = step(0.86, fract(world_pos.x * 0.5 + world_pos.z * 0.5 + TIME * 0.5));
	float foam = smoothstep(0.65, 0.95, wave) * (0.4 + 0.6 * scanline);

	ALBEDO = mix(deep_indigo.rgb, scanline_foam.rgb, foam * 0.55);
	EMISSION = scanline_foam.rgb * (foam * 0.6 + scanline * sim_wireframe_mix * 0.9);
	ROUGHNESS = 0.08;
	METALLIC = 0.25;
	ALPHA = clamp(deep_indigo.a + foam * 0.08, 0.85, 1.0);
}
