shader_type spatial;
render_mode cull_disabled;

uniform vec3 bg_color : source_color = vec3(0.01, 0.01, 0.04);
uniform vec3 grid_color : source_color = vec3(0.0, 0.7, 1.0);
uniform float grid_size = 2.0;
uniform float line_width = 0.05;
uniform vec3 fog_color : source_color = vec3(0.01, 0.01, 0.04);
uniform float fog_start = 25.0;
uniform float fog_end = 110.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 pos = world_pos.xz / grid_size;
	// Widen lines by the screen-space derivative so distant lines stay smooth
	vec2 half_width = max(vec2(line_width * 0.5), fwidth(pos) * 0.75);
	vec2 grid = abs(fract(pos - 0.5) - 0.5) / half_width;
	float val = min(grid.x, grid.y);
	float line = clamp(1.0 - val, 0.0, 1.0);

	// Distance haze toward the horizon
	float dist = length(world_pos - CAMERA_POSITION_WORLD);
	float fog_f = smoothstep(fog_start, fog_end, dist);

	ALBEDO = mix(mix(bg_color, grid_color, line), fog_color, fog_f);
	EMISSION = grid_color * line * 1.5 * (1.0 - fog_f);
	METALLIC = 0.8;
	ROUGHNESS = 0.2;
}
