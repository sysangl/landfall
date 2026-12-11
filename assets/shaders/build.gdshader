shader_type spatial;
render_mode depth_prepass_alpha, cull_disabled;

uniform vec4 albedo : source_color;
uniform sampler2D texture_albedo : source_color;
uniform sampler2D dissolve_texture: source_color;
uniform float dissolve_value : hint_range(0,1);
uniform float dissolve_size: hint_range(0.0,1.0,0.01);
uniform vec4 dissolve_colour: source_color;

void fragment() {
	vec4 main_texture = texture(texture_albedo, UV);
	vec4 noise_texture = texture(dissolve_texture, UV);
	
	float dissolve_size_step = dissolve_size * step(0.001, dissolve_value) * step(dissolve_value, 0.999);
	float threshold = smoothstep(noise_texture.x-dissolve_size_step, noise_texture.x, dissolve_value);
	float border = smoothstep(noise_texture.x, noise_texture.x+dissolve_size_step, dissolve_value);
	
	ALPHA = main_texture.a * threshold;
	ALBEDO = mix(dissolve_colour.rgb, main_texture.rgb, border);
}
