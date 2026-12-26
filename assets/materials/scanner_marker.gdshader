shader_type spatial;
render_mode depth_draw_always, unshaded, cull_disabled, fog_disabled;

uniform vec4 colour: source_color;

void fragment() {
	ALBEDO = colour.rgb;
	ALPHA = colour.a;
	EMISSION = ALBEDO * 2.0;
}
