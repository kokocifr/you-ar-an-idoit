shader_type canvas_item;

uniform float stripe_spacing = 0.095;
uniform float line_thickness = 0.010;
uniform float rotation_speed = 0.12;
uniform float movement_speed = 0.18;
uniform float randomness_intensity = 0.72;
uniform float curvature_intensity = 0.055;
uniform float transition_smoothness = 6.0;
uniform float secondary_line_amount = 0.24;

float hash1(float value) { return fract(sin(value * 127.1) * 43758.5453); }
vec2 hash2(float value) { return vec2(hash1(value + 17.0), hash1(value + 71.0)); }

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 coordinate = SCREEN_UV * vec2(aspect, 1.0);
	float time = TIME * rotation_speed;
	float transition = max(transition_smoothness, 1.0);
	float segment = floor(time / transition);
	float local_time = fract(time / transition);
	float blend = smoothstep(0.0, 1.0, local_time);
	float angle_a = (hash1(segment * 2.31) - 0.5) * 3.14159265359 * randomness_intensity;
	float angle_b = (hash1((segment + 1.0) * 2.31) - 0.5) * 3.14159265359 * randomness_intensity;
	float angle = mix(angle_a, angle_b, blend);
	vec2 direction = vec2(cos(angle), sin(angle));
	vec2 movement_a = hash2(segment * 4.17) * 2.0 - 1.0;
	vec2 movement_b = hash2((segment + 1.0) * 4.17) * 2.0 - 1.0;
	vec2 movement = mix(movement_a, movement_b, blend) * movement_speed * TIME * 0.025;
	vec2 flowing_coordinate = coordinate + movement;
	float bend = sin(flowing_coordinate.y * 9.0 + TIME * 0.23) * curvature_intensity;
	float stripe_coordinate = dot(flowing_coordinate, direction) + bend;
	float line_position = mod(stripe_coordinate + 4.0, stripe_spacing);
	float line = step(line_position, line_thickness);
	float line_index = floor((stripe_coordinate + 4.0) / stripe_spacing);
	float secondary = step(1.0 - secondary_line_amount, hash1(line_index + 91.0));
	vec3 graphite_line = mix(vec3(0.4666667), vec3(0.2666667), secondary);
	vec3 graphite_paper = vec3(0.0666667);
	COLOR = vec4(mix(graphite_paper, graphite_line, line), 1.0);
}
