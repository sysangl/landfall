shader_type spatial;
render_mode unshaded;

uniform float line_width : hint_range(0.0, 1.0) = 0.04;
uniform float unit : hint_range(0.0, 10.0) = 1.0;
uniform vec4 line_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 fill_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
	// Calculate world position
	vec3 world_pos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 grid_pos = mod(world_pos.xyz + unit * 0.5, unit) / unit - 0.5;
	grid_pos = abs(grid_pos) * 2.0;
	float line = min(min(step(line_width, grid_pos.x), step(line_width, grid_pos.y)), step(line_width, grid_pos.z));

	ALBEDO = mix(line_color.rgb, fill_color.rgb, line);
	ALPHA = mix(line_color.a, fill_color.a, line);
	EMISSION = ALBEDO * 5.0;
}