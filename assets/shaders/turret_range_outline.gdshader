shader_type spatial;

uniform vec4 colour:source_color;
uniform float width:hint_range(0.001, 0.01, 0.0005) = 0.01;

void fragment() {
	float dist = distance(UV, vec2(0.5));
	ALPHA = 0.0;
	if (dist >= 0.5 - 2.0*width && dist <=0.5) ALPHA = 1.0 * colour.a;
	ALBEDO=colour.rgb;
}