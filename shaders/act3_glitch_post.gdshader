shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
global uniform float sim_wireframe_mix;

void fragment() {
	float glitch = clamp(sim_wireframe_mix, 0.0, 1.0);
	float scan = sin(SCREEN_UV.y * 420.0 + TIME * 18.0) * 0.002 * glitch;
	vec2 uv_r = SCREEN_UV + vec2(scan, 0.0);
	vec2 uv_b = SCREEN_UV - vec2(scan, 0.0);
	float r = texture(screen_texture, uv_r).r;
	float g = texture(screen_texture, SCREEN_UV).g;
	float b = texture(screen_texture, uv_b).b;
	COLOR = vec4(r, g, b, 1.0);
}
