shader_type canvas_item;
// Planta morta: o mesmo desenho em tons de palha seca, até haver arte própria.

uniform vec4 dark : source_color = vec4(0.23, 0.15, 0.13, 1.0);
uniform vec4 light : source_color = vec4(0.74, 0.58, 0.36, 1.0);

void fragment() {
	float bright = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	// Em degraus, para continuar com poucas cores como o resto da arte.
	COLOR.rgb = mix(dark.rgb, light.rgb, floor(clamp(bright * 1.3, 0.0, 1.0) * 4.0 + 0.5) / 4.0);
}
