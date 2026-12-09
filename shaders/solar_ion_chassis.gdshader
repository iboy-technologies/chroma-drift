shader_type spatial;

uniform vec4 cobalt_color : source_color = vec4(0.106, 0.231, 0.435, 1.0);
uniform vec4 amber_color : source_color = vec4(1.0, 0.624, 0.110, 1.0);
uniform float battery_charge : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = mix(cobalt_color.rgb, amber_color.rgb, fresnel * 0.85);
	METALLIC = 0.85;
	ROUGHNESS = 0.22;

	float side_strip = step(0.88, abs(UV.y - 0.5) * 2.0);
	EMISSION = amber_color.rgb * side_strip * battery_charge * 1.4;
}
