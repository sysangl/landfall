shader_type spatial;
render_mode blend_mix, depth_draw_opaque, unshaded;

uniform vec4 grid_colour: source_color;
uniform float grid_thickness = 2.0;
uniform float unit = 1.0;

void fragment() {
	vec4 world_pos = INV_VIEW_MATRIX * vec4(VERTEX,1.0);
	vec3 pos = world_pos.xyz;
	vec3 threshold = fwidth(VERTEX) * grid_thickness * .5/unit;
	vec3 pos_wrapped = VERTEX/unit;
	vec3 lines = step(fract(-pos_wrapped), threshold) + step(fract(pos_wrapped), threshold);
	float line = clamp(max(lines.x, lines.y), 0.0, 1.0);


	ALPHA = clamp(grid_colour.a * line, 0.0, 1.0);
	ALBEDO = grid_colour.rgb;
	
}