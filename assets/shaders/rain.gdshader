shader_type canvas_item;
uniform float strength = 0.3;
float hash(float n) { return fract(sin(n * 127.1) * 43758.5); }
float layer(vec2 uv, float cols, float speed, float len) {
	uv.x += uv.y * 0.06;
	float id = floor(uv.x * cols);
	float f = abs(fract(uv.x * cols) - 0.5);
	float y = fract(uv.y * 0.9 - TIME * speed * (0.8 + hash(id) * 0.5) + hash(id + 7.0) * 9.0);
	return smoothstep(0.10, 0.0, f) * smoothstep(1.0 - len, 1.0, y) * step(0.45, hash(id + 3.0));
}
void fragment() {
	float r = layer(UV, 130.0, 1.7, 0.09) + layer(UV + 0.37, 80.0, 2.2, 0.13) * 0.8;
	COLOR = vec4(0.78, 0.83, 1.0, r * strength);
}
