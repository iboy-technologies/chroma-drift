shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back;

uniform vec4 base_tint : source_color = vec4(0.84, 0.95, 0.94, 0.88);
uniform vec4 rim_color : source_color = vec4(0.31, 0.95, 0.90, 1.0);

global uniform vec3 player_pos;
global uniform float pulse_radius;
global uniform float sim_wireframe_mix;

void fragment() {
	vec3 world_pos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float dist = distance(world_pos, player_pos);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);

	float pulse_mask = 1.0 - smoothstep(pulse_radius - 6.0, pulse_radius + 2.0, dist);
	float target_alpha = mix(base_tint.a, 0.16, pulse_mask * step(0.1, pulse_radius));

	vec3 grid = abs(fract(world_pos * 0.5) - 0.5);
	float line = step(0.47, max(grid.x, max(grid.y, grid.z)));

	ALBEDO = mix(base_tint.rgb, rim_color.rgb, fresnel * 0.65);
	EMISSION = rim_color.rgb * (fresnel * 0.4 + pulse_mask * 0.8 + line * sim_wireframe_mix * 1.5);
	ROUGHNESS = 0.12;
	ALPHA = clamp(target_alpha + fresnel * 0.25, 0.12, 0.96);
}
