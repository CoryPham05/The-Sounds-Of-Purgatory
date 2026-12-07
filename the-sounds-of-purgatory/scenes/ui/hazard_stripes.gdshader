shader_type canvas_item;

uniform vec4 color_a : source_color = vec4(0.85, 0.1, 0.12, 1.0);
uniform vec4 color_b : source_color = vec4(0.0, 0.0, 0.0, 1.0);

uniform float stripe_width = 22.0; // px
uniform float speed = 60.0; // px per second

void fragment() {
	// x + y gives diagonal stripes
	float diagonal = FRAGCOORD.x + FRAGCOORD.y + TIME * speed;
	// repeat every stripe_width * 2 (both colors)
	float stripe = step(0.5, fract(diagonal / (stripe_width * 2.0)));
	COLOR = mix(color_a, color_b, stripe);
}
