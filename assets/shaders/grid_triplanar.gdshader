shader_type spatial;

uniform float grid_thickness = 0.02;
uniform float unit = 1.0;
uniform vec4 grid_colour : source_color = vec4(1.0,1.0,1.0,1.0);
uniform vec4 grid_fill : source_color = vec4(1.0,1.0,1.0,0.0);
uniform float fade_start = 0;
uniform float fade_end = 10;
uniform vec3 offset = vec3(0.0,0.0,0.0);


void fragment() {
	vec3 pos_world = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz + offset;
	vec2 pos_grid = mod(pos_world.xz + unit * 0.5, unit) / unit - 0.5;
	pos_grid = abs(pos_grid) * 2.0;
	float line = min(step(grid_thickness, pos_grid.x), step(grid_thickness, pos_grid.y));
	float dist = distance(pos_world.xz, (INV_VIEW_MATRIX * vec4(NODE_POSITION_VIEW, 1.0)).xz);
	float fade = 1.0 - clamp((dist - fade_start)/(fade_end - fade_start),0.0, 1.0);
	ALPHA = mix(grid_colour.a, grid_fill.a, line) * fade;
	ALBEDO = mix(grid_colour.rgb, grid_fill.rgb, line);
}