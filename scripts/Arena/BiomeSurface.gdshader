shader_type spatial;
render_mode cull_disabled;

uniform int biome;
uniform int snow_surface = -1;
uniform bool crossing_deck = false;
uniform sampler2D surface_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_surface_tex = false;
uniform float tex_scale = 0.35;
uniform vec3 tint_color = vec3(1.0);
varying vec2 ground_position;

void vertex() {
	ground_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 p = ground_position;
	vec3 color = vec3(0.69, 0.48, 0.26);
	float variation = 0.5 + 0.5 * sin(p.x * 1.7 + cos(p.y * 2.1));
	if (use_surface_tex) {
		vec2 uv = p * tex_scale;
		if (crossing_deck && biome == 6) {
			vec2 board = vec2(dot(p, vec2(0.86, 0.51)), dot(p, vec2(-0.51, 0.86)));
			uv = board * tex_scale;
		} else if (biome == 3 && !crossing_deck && snow_surface < 0) {
			uv.x -= TIME * 0.45;
		} else if (biome == 4 && !crossing_deck) {
			uv += vec2(sin(p.y * 0.9 + TIME * 0.6) * 0.04, cos(p.x * 0.8 + TIME * 0.5) * 0.04);
		} else if (biome == 6 && !crossing_deck) {
			uv += vec2(cos(p.y * 1.3 + TIME * 0.45) * 0.03, sin(p.x * 1.1 + TIME * 0.4) * 0.03);
		}
		color = texture(surface_tex, uv).rgb * tint_color;
		if (biome == 1 && !crossing_deck) {
			float drifts = smoothstep(0.64, 0.97, sin(p.y * 2.4 + 0.62 * sin(p.x * 0.6)));
			color = mix(color, color * 1.12 + vec3(0.05, 0.03, 0.01), 0.16 * drifts);
		} else if (biome == 2 && !crossing_deck && snow_surface < 0) {
			float frost = smoothstep(0.45, 0.90, sin(p.x * 0.8 + p.y * 0.9) * cos(p.x * 0.6 - p.y * 0.7));
			color = mix(color, vec3(0.75, 0.91, 0.99), 0.12 * frost);
		} else if (biome == 4 && !crossing_deck) {
			EMISSION = color * 0.55;
		} else if (biome == 6 && !crossing_deck) {
			EMISSION = color * 0.28;
		}
	} else if (crossing_deck) {
		if (biome == 4) {
			float seam = smoothstep(0.03, 0.11, fract(p.x * 0.85));
			float grit = 0.5 + 0.5 * cos(p.x * 24.0) * sin(p.y * 19.0);
			color = mix(vec3(0.15, 0.16, 0.18), vec3(0.33, 0.36, 0.40), seam * (0.82 + 0.18 * grit));
		} else {
			vec2 board = vec2(dot(p, vec2(0.86, 0.51)), dot(p, vec2(-0.51, 0.86)));
			float seam = smoothstep(0.045, 0.15, fract(board.x * 1.8));
			float weave = 0.5 + 0.5 * sin(board.x * 39.0 + 0.5 * sin(board.y * 11.0));
			float age = 0.5 + 0.5 * sin(floor(board.x * 1.8) * 2.19);
			color = mix(vec3(0.14, 0.082, 0.043), vec3(0.44, 0.29, 0.16),
				seam * (0.75 + 0.12 * weave + 0.13 * age));
		}
	} else if (snow_surface >= 0) {
		vec3 snow = vec3(0.46, 0.53, 0.62);
		if (snow_surface == 1) {
			snow = vec3(0.32, 0.50, 0.60);
		} else if (snow_surface == 3) {
			snow = vec3(0.58, 0.63, 0.67);
		}
		float windpack = 0.5 + 0.5 * sin(p.x * 3.3 + p.y * 0.45) * cos(p.y * 3.7 - p.x * 0.92);
		color = snow * (0.92 + 0.08 * windpack);
	} else if (biome == 1) {
		float drifts = smoothstep(0.64, 0.97, sin(p.y * 2.4 + 0.62 * sin(p.x * 0.6)));
		color = mix(vec3(0.51, 0.27, 0.11), vec3(0.72, 0.44, 0.21), 0.24 + 0.34 * drifts);
	} else if (biome == 2) {
		float frost = smoothstep(0.40, 0.85, sin(p.x * 0.8 + p.y * 0.9) * cos(p.x * 0.6 - p.y * 0.7));
		color = mix(vec3(0.16, 0.43, 0.70), vec3(0.43, 0.66, 0.79), 0.16 + 0.35 * variation + 0.46 * frost);
	} else if (biome == 3) {
		float tread = smoothstep(0.10, 0.22, fract(p.x * 2.0 + 0.03 * sin(p.y * 8.0)));
		color = mix(vec3(0.17, 0.13, 0.11), vec3(0.36, 0.29, 0.20), tread);
	} else if (biome == 4) {
		float flow = sin(p.x * 1.2 + sin(p.y * 1.4) + sin(p.y * 2.9 - p.x * 1.9) * 0.3);
		float ribbons = smoothstep(0.64, 0.99, flow);
		color = mix(vec3(0.70, 0.14, 0.035), vec3(1.0, 0.44, 0.035), 0.16 + 0.57 * ribbons + 0.14 * variation);
		EMISSION = color * 0.24;
	} else if (biome == 6) {
		float ripples = cos(p.x * 1.8 + sin(p.y * 3.0)) * sin(p.y * 1.9 - 0.7 * cos(p.x * 1.1));
		color = mix(vec3(0.16, 0.33, 0.052), vec3(0.50, 0.62, 0.13), 0.18 + 0.53 * smoothstep(-0.5, 0.75, ripples));
	}
	ALBEDO = color;
	if (use_surface_tex) {
		float lum = dot(color, vec3(0.299, 0.587, 0.114));
		float bump = (biome == 2 || biome == 4 || biome == 6) && !crossing_deck ? 0.12 : 0.24;
		NORMAL = normalize(NORMAL + vec3(-dFdx(lum), 0.0, -dFdy(lum)) * bump);
		if (biome == 2 && snow_surface < 0 && !crossing_deck) {
			ROUGHNESS = 0.22;
		} else {
			ROUGHNESS = clamp(0.88 - lum * 0.14, 0.55, 0.95);
		}
	} else {
		ROUGHNESS = 0.89;
	}
}
