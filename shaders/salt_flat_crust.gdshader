shader_type spatial;

uniform vec4 salt_albedo : source_color = vec4(0.957, 0.965, 0.973, 1.0);
uniform float wet_line_y = 3.8;

void fragment() {
	vec3 world_pos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec2 cell = floor(world_pos.xz * 0.8);
	vec2 f = fract(world_pos.xz * 0.8);
	float voronoi_hint = length(f - vec2(0.5 + 0.2 * sin(cell.x * 12.9898), 0.5 + 0.2 * cos(cell.y * 78.233)));

	float wet_mask = 1.0 - smoothstep(wet_line_y - 0.3, wet_line_y + 0.3, world_pos.y);
	ALBEDO = mix(salt_albedo.rgb, salt_albedo.rgb * 0.82, wet_mask * 0.4 + voronoi_hint * 0.08);
	ROUGHNESS = mix(0.78, 0.08, wet_mask);
}
