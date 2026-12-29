shader_type canvas_item;
// Nhân vật trong cảnh nhà ga: tóc bay theo gió, cúi/ngẩng đầu, biến hình, cong vặn.
uniform sampler2D tex2 : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D tex3 : source_color, filter_linear_mipmap, repeat_disable; // biểu cảm khác
uniform float smile = 0.0;
uniform float wind = 1.0;
uniform float bow = 0.0;
uniform float morph = 0.0;
uniform float contort = 0.0;
uniform float seed = 0.0;
uniform float aspect = 0.75;
uniform float center = 0.505;
uniform float stop_at = -1.0; // >= 0: bị phong ấn, đứng yên tại thời điểm đó
uniform float one_side = 0.0; // 1: chỉ tóc bên trái bay

vec4 inside(vec4 c, vec2 uv) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) c.a = 0.0;
	return c;
}

varying vec4 tint;

void vertex() {
	tint = COLOR; // màu modulate (mờ dần, tối đi khi không được chọn)
}

void fragment() {
	vec2 uv = UV;
	float t = (stop_at >= 0.0 ? stop_at : TIME) + seed;
	float px = (uv.x - center) * aspect;
	// Tóc và dải lụa hai bên lay động; mặt, thân và tay đứng yên
	float side = (1.0 - one_side * step(0.0, px)) * smoothstep(0.075, 0.15, abs(px) - max(uv.y - 0.2, 0.0) * 0.12);
	float hair = side * smoothstep(0.08, 0.2, uv.y) * (1.0 - smoothstep(0.42, 0.6, uv.y));
	uv.x += wind * hair * (sin(t * 2.3 - uv.y * 16.0) * 0.009 + sin(t * 3.7 - uv.y * 27.0) * 0.004 + 0.005) / aspect;
	// Cúi đầu: đầu hạ xuống và ngắn lại, mặt chìm vào bóng tối
	float head = 1.0 - smoothstep(0.17, 0.25, uv.y);
	uv.y -= bow * 0.02 * head;
	uv.x += bow * 0.012 * head * (0.2 - uv.y) * 4.0;
	float up = 1.0 - smoothstep(0.0, 0.75, uv.y);
	uv.x += contort * (sin(uv.y * 13.0) * 0.045 + up * 0.05 * sin(t * 9.0) + sin(uv.y * 41.0 + t * 23.0) * 0.005) / aspect;
	uv.y += contort * (uv.x - center) * 0.2 * sin(uv.y * 9.0 + 1.0);
	vec4 a = inside(texture(TEXTURE, uv), uv);
	vec4 b = inside(texture(tex2, uv), uv);
	if (smile > 0.001) {
		vec4 e = inside(texture(tex3, uv), uv);
		float ea = mix(a.a, e.a, smile);
		a = vec4(mix(a.rgb * a.a, e.rgb * e.a, smile) / max(ea, 0.001), ea);
	}
	// Biến hình lan từ tóc xuống, mép loang lổ
	float edge = morph * 1.5 - uv.y - 0.12 + sin(uv.x * 37.0 + t) * 0.03 + sin(uv.x * 91.0) * 0.02;
	float k = smoothstep(0.0, 0.16, edge) * step(0.001, morph);
	float al = mix(a.a, b.a, k);
	vec3 rgb = mix(a.rgb * a.a, b.rgb * b.a, k) / max(al, 0.001);
	rgb *= 1.0 - bow * 0.6 * (1.0 - smoothstep(0.13, 0.2, uv.y));
	COLOR = vec4(rgb, al) * tint;
}
