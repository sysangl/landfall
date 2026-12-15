shader_type spatial;
render_mode blend_mix, depth_draw_opaque, unshaded;

uniform vec4 grid_colour: source_color;
uniform float grid_thickness = 2.0;
uniform float unit = 1.0;
uniform vec3 offset = vec3(0.0,0.0,0.0);
uniform float fade_start = 0;
uniform float fade_end = 10;

void fragment() {
	vec3 ray_world = normalize(mat3(INV_VIEW_MATRIX) * VIEW) ;
	vec3 pos_world;
	float t = -(CAMERA_POSITION_WORLD.y - offset.y) / (ray_world.y );
	pos_world.y = -offset.y;
	pos_world.xz = CAMERA_POSITION_WORLD.xz + t * ray_world.xz + offset.xz;
	
	float dist = distance(pos_world.xz, offset.xz);
	
	vec2 threshold = fwidth(pos_world.xz) * grid_thickness * .5/unit;
	vec2 pos_wrapped = pos_world.xz/unit;
	vec2 lines = step(fract(-pos_wrapped), threshold) + step(fract(pos_wrapped), threshold);
	float line = clamp(max(lines.x, lines.y), 0.0, 1.0);
	
	float fade = 1.0 - clamp((dist - fade_start)/(fade_end - fade_start),0.0, 1.0);
	vec4 pp = (PROJECTION_MATRIX * (VIEW_MATRIX * vec4(pos_world, 1.0)));
	DEPTH = pp.z / pp.w;

	ALPHA = clamp(grid_colour.a * line, 0.0, 1.0) * step(t, 0.0) * fade;
	ALBEDO = grid_colour.rgb;
	
}