shader_type canvas_item;
// Troca os verdes da arte pelas cores da estação, conforme o tom. Terra, água, troncos e
// contornos ficam como estão.

uniform sampler2D ramp : source_color, repeat_disable, filter_linear;
uniform bool blossoms = false;

varying vec4 tint;

void vertex() {
	// Em fragment(), COLOR já vem multiplicada pela textura.
	tint = COLOR;
}

vec3 to_hsv(vec3 c) {
	vec4 p = mix(vec4(c.bg, -1.0, 2.0 / 3.0), vec4(c.gb, 0.0, -1.0 / 3.0), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	vec3 hsv = to_hsv(pixel.rgb);
	bool green = hsv.x > 0.17 && hsv.x < 0.5 && hsv.y > 0.2 && hsv.z > 0.25;
	bool pink = blossoms && (hsv.x > 0.92 || hsv.x < 0.04 || (hsv.x < 0.08 && hsv.y < 0.22)) && hsv.y > 0.1 && hsv.y < 0.62 && hsv.z > 0.6;
	if (green || pink) {
		float tone = dot(pixel.rgb, vec3(0.3, 0.59, 0.11));
		pixel.rgb = texture(ramp, vec2(tone, 0.5)).rgb;
	}
	COLOR = pixel * tint;
}
