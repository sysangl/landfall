shader_type spatial;
render_mode cull_disabled;

uniform vec4 colour : source_color;

void fragment() {
	float world_height = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).y;
	if (world_height > 0.01) {
		float value = smoothstep(0.0,1.0, world_height);
		ALPHA = 1.0-value;
	} else {
		ALPHA = 0.0;
	}
	
	ALBEDO = colour.rgb;
}
