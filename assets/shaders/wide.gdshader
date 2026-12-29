shader_type canvas_item;
// Màn hình rộng hơn ảnh: nối thêm hai bên bằng phần soi gương của toa tàu, tối dần ra ngoài.
void fragment() {
	vec2 uv = vec2(1.0 - abs(1.0 - abs(UV.x)), UV.y);
	vec4 c = texture(TEXTURE, uv);
	float off = max(-UV.x, UV.x - 1.0);
	c.rgb *= 1.0 - 0.9 * smoothstep(0.0, 0.085, off);
	COLOR = c;
}
