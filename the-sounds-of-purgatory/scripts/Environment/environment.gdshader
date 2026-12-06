shader_type canvas_item;

// variation in grass
uniform sampler2D grass_shade_tex : filter_linear, repeat_enable;
// variation in dirt
uniform sampler2D dirt_shade_tex : filter_linear, repeat_enable;

uniform float grass_shade_world_size = 4096.0;
uniform float dirt_shade_world_size = 4096.0;

varying vec2 world_pos;

void vertex() {
	// pass world pos to frag shader
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

uniform float grass_threshold : hint_range(0.0, 1.0) = 0.62;
uniform float edge_softness : hint_range(0.001, 0.25) = 0.03;

uniform float grass_shade_threshold : hint_range(0.0, 1.0) = 0.5;
uniform float grass_shade_softness : hint_range(0.001, 0.5) = 0.15;

uniform float edge_shade : hint_range(0.0, 1.0) = 0.25;
uniform float dirt_variation : hint_range(0.0, 1.0) = 0.15;

uniform vec4 dirt_color : source_color = vec4(0.42, 0.33, 0.24, 1.0);
uniform vec4 grass_light : source_color = vec4(0.36, 0.55, 0.25, 1.0);
uniform vec4 grass_dark : source_color = vec4(0.18, 0.34, 0.15, 1.0);

// music pulse
uniform float pulse = 0.0;

void fragment() {
	// read grass patch texture
	float patch_frac = texture(TEXTURE, UV).r;
	
	// read grass shade texture
	float grass_shade_frac = texture(grass_shade_tex, world_pos / grass_shade_world_size).r;
	// read dirt shade texture
	float dirt_shade_frac = texture(dirt_shade_tex, world_pos / dirt_shade_world_size).r;

	// blend between patches
	float grass = smoothstep(grass_threshold - edge_softness, grass_threshold + edge_softness, patch_frac);
	float grass_shade = smoothstep(grass_shade_threshold - grass_shade_softness, grass_shade_threshold + grass_shade_softness, grass_shade_frac);

	vec3 grass_col = mix(grass_light.rgb, grass_dark.rgb, grass_shade);
	
	// use dirt_color as base, then brighten or darken based on noise
	vec3 dirt_col = dirt_color.rgb * (1.0 + (dirt_shade_frac - 0.5) * 2.0 * dirt_variation);

	// add outline around grass patches (see: https://www.desmos.com/calculator/mquvv9acr5)
	// 
	float rim = 1.0 - abs(grass * 2.0 - 1.0);
	grass_col *= 1.0 - rim * edge_shade;

	vec3 col = mix(dirt_col, grass_col, grass);
	col *= 1.0 + pulse * grass * 0.15;
	COLOR = vec4(col, 1.0);
}
