shader_type canvas_item;

// The pattern is rendered by the block's existing Polygon2D, so the polygon
// itself clips the procedural surface without adding any gameplay geometry.
uniform int pattern_type = 0;
uniform vec4 surface_color : source_color = vec4(0.16, 0.16, 0.16, 1.0);
uniform vec4 pattern_color : source_color = vec4(0.52, 0.52, 0.52, 1.0);
uniform float pattern_scale = 8.0;
uniform float pattern_spacing = 0.28;
uniform float pattern_thickness = 0.08;
uniform float pattern_rotation = 0.0;
uniform float pattern_rotation_speed = 0.0;
uniform float pattern_opacity = 0.75;
uniform bool animation_enabled = true;
uniform vec2 movement_direction = vec2(1.0, 0.0);
uniform float movement_speed = 0.35;
uniform float animation_speed_multiplier = 1.0;
uniform float animation_phase = 0.0;
uniform float brightness = 1.0;
varying vec2 world_position;

void vertex() {
	// World-space coordinates keep patterns continuous across adjacent blocks.
	// The Polygon2D still clips the result to the real gameplay surface.
	world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float band(float value, float spacing, float thickness) {
	float edge = thickness / max(spacing, 0.001);
	float f = fract(value / max(spacing, 0.001));
	return 1.0 - step(edge, f);
}

void fragment() {
	vec2 uv = world_position / max(pattern_scale, 0.001);
	float animated_rotation = pattern_rotation + radians(pattern_rotation_speed) * TIME * animation_speed_multiplier;
	float s = sin(animated_rotation);
	float c = cos(animated_rotation);
	uv = vec2(c * uv.x - s * uv.y, s * uv.x + c * uv.y);
	vec2 motion = animation_enabled ? movement_direction * movement_speed * (TIME * animation_speed_multiplier + animation_phase) : vec2(0.0);
	vec2 p = uv + motion;
	float spacing = max(pattern_spacing, 0.01);
	float thickness = clamp(pattern_thickness, 0.005, spacing * 0.9);
	float mask = 0.0;
	vec2 cell = fract(p / spacing);

	if (pattern_type == 0) {
		mask = band(p.x + p.y, spacing, thickness);
	} else if (pattern_type == 1) {
		vec2 center = cell - vec2(0.5);
		mask = 1.0 - step(0.22, length(center));
	} else if (pattern_type == 2) {
		mask = band(p.y, spacing, thickness);
	} else if (pattern_type == 3) {
		mask = band(p.x, spacing, thickness);
	} else if (pattern_type == 4) {
		mask = max(band(p.x, spacing, thickness), band(p.y, spacing, thickness));
	} else if (pattern_type == 5) {
		mask = step(0.5, cell.x) * step(0.5, cell.y) + step(cell.x, 0.5) * step(cell.y, 0.5);
	} else if (pattern_type == 6) {
		mask = band(p.y + floor(p.x / spacing) * spacing * 0.5, spacing, thickness);
		mask *= step(0.18, cell.x) * step(cell.x, 0.84);
	} else if (pattern_type == 7) {
		mask = band(p.x + p.y, spacing, thickness);
		mask *= step(0.25, cell.x) * step(cell.x, 0.8);
	} else if (pattern_type == 8) {
		mask = band(p.x - p.y, spacing, thickness);
	} else {
		mask = step(0.6, cell.x) * step(0.6, cell.y);
	}

	vec4 base = surface_color * brightness;
	vec4 pattern = pattern_color * brightness;
	vec3 rgb = mix(base.rgb, pattern.rgb, clamp(mask * pattern_opacity, 0.0, 1.0));
	COLOR = vec4(rgb, base.a);
}
