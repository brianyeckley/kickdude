shader_type spatial;

uniform vec3 bg_color : source_color = vec3(0.01, 0.01, 0.04);
uniform vec3 grid_color : source_color = vec3(0.0, 0.7, 1.0);
uniform float grid_size = 2.0;
uniform float line_width = 0.05;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 pos = world_pos.xz / grid_size;
	vec2 grid = abs(fract(pos - 0.5) - 0.5) / (line_width * 0.5);
	float val = min(grid.x, grid.y);
	float line = clamp(1.0 - val, 0.0, 1.0);
	
	ALBEDO = mix(bg_color, grid_color, line);
	EMISSION = grid_color * line * 1.5;
	METALLIC = 0.8;
	ROUGHNESS = 0.2;
}
