shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;

uniform mat4 start_point = mat4(1.0);
uniform float pulse_width = 2.0;
uniform vec4 color : source_color = vec4(1.0);
uniform float radius = 5.0;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D DEPTH_TEXTURE : hint_depth_texture, filter_linear_mipmap;

varying mat4 CAMERA;

float sdSphere( vec3 p, float s ) {
	return length(p)-s;
}

float when_lt(float left_side, float right_side) {
	return max(sign(right_side - left_side), 0.0);
}
float when_gt(float left_side, float right_side) {
	return max(sign(left_side - right_side), 0.0);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);

	CAMERA = INV_VIEW_MATRIX;
}

void fragment() {
	vec4 original = textureLod(SCREEN_TEXTURE, SCREEN_UV, 0.0);

	float depth = textureLod(DEPTH_TEXTURE, SCREEN_UV, 0.0).x;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);

	vec4 world = CAMERA * INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 world_position = world.xyz / world.w;


	vec3 adjusted_position = (inverse(start_point) * vec4(world_position, 1.0)).xyz;
	float dist = sdSphere(adjusted_position, radius);

	float mix_ratio = 0.0;
	float check = when_lt(dist, 0.0) * when_gt(dist, -pulse_width);
	float percentage = abs(dist) / abs(pulse_width);
	mix_ratio = 1.0 * check - percentage;
	mix_ratio = clamp(mix_ratio, 0.0, 1.0);

	mix_ratio = smoothstep(0.0, 1.0, mix_ratio);
	float fdist = distance(world_position.xz, (INV_VIEW_MATRIX * vec4(NODE_POSITION_VIEW, 1.0)).xz);
	float fade = 1.0 - clamp((fdist-10.0)/(50.0-10.0), 0.0, 1.0);

	ALBEDO = mix(original.rgb, color.rgb, mix_ratio);
	ALPHA = mix_ratio * fade;
}