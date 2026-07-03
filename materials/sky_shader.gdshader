shader_type sky;

// Gradient
uniform vec3 top_color : source_color = vec3(0.02, 0.02, 0.06);
uniform vec3 mid_color : source_color = vec3(0.04, 0.05, 0.12);
uniform vec3 horizon_color : source_color = vec3(0.05, 0.25, 0.35);
uniform float horizon_falloff : hint_range(1.0, 24.0) = 8.0;

// Retro sun (also doubles as a moon with different colors/size)
uniform float sun_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sun_color : source_color = vec3(1.0, 0.25, 0.55);
uniform vec3 sun_color2 : source_color = vec3(1.0, 0.85, 0.3);
uniform vec3 sun_direction = vec3(0.0, 0.14, -1.0);
uniform float sun_size : hint_range(0.01, 0.5) = 0.16;
uniform float sun_stripes : hint_range(0.0, 1.0) = 0.0;
uniform float sun_glow : hint_range(0.0, 2.0) = 0.4;

// Stars
uniform float stars_amount : hint_range(0.0, 1.0) = 0.0;

// Clouds (storm)
uniform float clouds_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 cloud_color : source_color = vec3(0.09, 0.10, 0.14);
uniform float cloud_speed = 0.008;

// Lightning flash (driven from code)
uniform float flash : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * vnoise(p);
		p = p * 2.03 + vec2(17.3, 9.1);
		amp *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = EYEDIR;
	float h = clamp(dir.y, 0.0, 1.0);

	// Base vertical gradient with a glowing horizon band
	vec3 col = mix(mid_color, top_color, smoothstep(0.12, 0.65, h));
	col += horizon_color * exp(-h * horizon_falloff);

	// Stars (twinkling, hidden near the horizon haze)
	if (stars_amount > 0.001 && dir.y > 0.02) {
		vec2 sph = vec2(atan(dir.x, dir.z), dir.y);
		vec2 grid = sph * vec2(28.0, 52.0);
		vec2 id = floor(grid);
		vec2 f = fract(grid);
		float rnd = hash21(id);
		if (rnd > 0.82) {
			vec2 star_pos = vec2(hash21(id + 7.7), hash21(id + 3.3)) * 0.6 + 0.2;
			float d = length(f - star_pos);
			float tw = 0.6 + 0.4 * sin(TIME * (1.5 + rnd * 3.0) + rnd * 40.0);
			float star = smoothstep(0.10, 0.0, d) * tw;
			col += vec3(0.9, 0.95, 1.0) * star * stars_amount * smoothstep(0.02, 0.25, dir.y);
		}
	}

	// Sun / moon disc with optional vaporwave stripes
	if (sun_amount > 0.001) {
		vec3 sdir = normalize(sun_direction);
		float d = distance(dir, sdir);
		float disc = smoothstep(sun_size, sun_size * 0.94, d);
		// Vertical gradient across the disc
		float rel = clamp((dir.y - (sdir.y - sun_size)) / (2.0 * sun_size), 0.0, 1.0);
		vec3 scol = mix(sun_color2, sun_color, rel);
		// Horizontal cut lines, thicker toward the bottom of the disc
		if (sun_stripes > 0.001) {
			float bands = sin(pow(rel, 0.65) * 46.0);
			float stripe_mask = smoothstep(-0.35, 0.1, bands);
			float lower_half = 1.0 - smoothstep(0.42, 0.55, rel);
			disc *= mix(1.0, stripe_mask, sun_stripes * lower_half);
		}
		col = mix(col, scol, disc * sun_amount);
		// Soft halo around the disc
		col += sun_color * exp(-d * 7.0 / max(sun_size, 0.01)) * sun_glow * sun_amount;
	}

	// Rolling cloud layer
	if (clouds_amount > 0.001 && dir.y > 0.0) {
		vec2 cuv = dir.xz / max(dir.y + 0.22, 0.06) * 0.32;
		cuv += TIME * cloud_speed * vec2(1.0, 0.35);
		float n = fbm(cuv);
		float cover = clouds_amount * smoothstep(0.0, 0.18, dir.y) * (0.45 + 0.55 * n);
		vec3 ccol = cloud_color * (0.55 + 0.9 * n);
		// Lightning lights the clouds from within
		ccol += vec3(0.75, 0.8, 1.0) * flash * n * 1.6;
		col = mix(col, ccol, clamp(cover, 0.0, 1.0));
	}

	// Full-sky lightning flash, strongest near the horizon
	col += vec3(0.7, 0.75, 0.95) * flash * 0.6 * (0.25 + 0.75 * exp(-h * 2.5));

	COLOR = col;
}
