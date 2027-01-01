shader_type canvas_item;
// Cảnh trong toa lúc tàu chạy: chỉ phần nằm trong ô kính chuyển động, khung gỗ đứng yên.
uniform vec4 panes[6];          // x trái, y trên, x phải, y dưới (tọa độ ảnh 1344x756)
uniform vec4 poster = vec4(-9.0); // tấm biển che trước kính
uniform float travel = 0.0;     // quãng đường đã chạy, tính bằng pixel
uniform float blur = 1.0;       // tàu càng nhanh vệt càng dài
uniform float night = 1.0;
uniform sampler2D mask : filter_linear, repeat_disable; // ô kính của cảnh trong toa
uniform bool tunnel = false;
uniform float car = 0.0;        // 1: nhìn ngang toa, tàu chạy sang phải

float hash(float n) { return fract(sin(n * 91.7) * 43758.5); }
float noise(float x) {
	float i = floor(x), f = fract(x);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f));
}
float inside(vec2 p, vec4 r, float rad) {
	vec2 q = abs(p - (r.xy + r.zw) * 0.5) - (r.zw - r.xy) * 0.5 + rad;
	return 1.0 - smoothstep(-2.0, 1.0, length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - rad);
}
float drops(vec2 p, float cols, float speed, float len) {
	p.x += p.y * 0.25;
	float id = floor(p.x / cols);
	float f = abs(fract(p.x / cols) - 0.5);
	float y = fract(p.y / 700.0 - TIME * speed * (0.8 + hash(id) * 0.5) + hash(id + 7.0) * 9.0);
	return smoothstep(0.12, 0.0, f) * smoothstep(1.0 - len, 1.0, y) * step(0.5, hash(id + 3.0));
}
void fragment() {
	vec2 uv = UV;
	vec2 p = uv * vec2(1344.0, 756.0);
	float m = 0.0;
	for (int i = 0; i < 6; i++) m = max(m, inside(p, panes[i], 28.0));
	m *= 1.0 - inside(p, poster, 4.0);
	// Phong cảnh rung nhẹ theo nhịp tàu
	vec2 sway = vec2(sin(TIME * 1.3) * 1.5, sin(TIME * 8.0) * 0.8) * blur * (car > 0.5 ? texture(mask, uv).r : m);
	vec3 c = texture(TEXTURE, uv + sway / vec2(1344.0, 756.0)).rgb;
	if (car > 0.5) {
		m = texture(mask, uv).r;
		// Tàu sang phải, cảnh ngoài kính trôi sang trái qua cả ba dãy ghế.
		float z = (p.x + travel) / 1250.0;
		float w = fract(z) - 0.5;
		if (tunnel) {
			float light = exp(-85.0 * w * w) * blur;
			c += vec3(1.0, 0.63, 0.28) * light * (0.065 + m * 0.32);
		} else {
		float pole = 1.0 - smoothstep(0.012, 0.03 + 0.05 * blur, abs(w));
		c = mix(c, vec3(0.03, 0.035, 0.06), pole * m * 0.8 * step(0.3, hash(floor(z))));
		// Sương trôi ngang thảm cỏ
		float mist = noise(z * 9.0) * noise(z * 4.0 + 3.0) * smoothstep(265.0, 420.0, p.y);
		c += vec3(0.28, 0.33, 0.45) * mist * m * 0.5;
		}
		// Ánh đèn trong toa chập chờn rất nhẹ
		c *= 1.0 + (1.0 - m) * (0.018 * sin(TIME * 11.0) * sin(TIME * 1.7));
		COLOR = vec4(c, 1.0);
	} else {
	// Bụi cây sát đường ray lướt qua
	float bx = (p.x + travel) / 95.0;
	float top = 548.0 - noise(bx) * 62.0 - noise(bx * 2.7) * 20.0;
	float soft = 10.0 + 26.0 * blur;
	vec3 bush = mix(vec3(0.17, 0.17, 0.13), vec3(0.018, 0.03, 0.045), night);
	c = mix(c, bush, m * smoothstep(top - soft, top + soft, p.y) * mix(0.62, 0.9, night));
	// Cột điện vụt qua
	float cell = (p.x + travel * 1.25) / 2300.0;
	float px = (fract(cell) - 0.3 - hash(floor(cell)) * 0.4) * 2300.0;
	float wide = 15.0 + 30.0 * blur;
	c = mix(c, bush * 0.8, m * (1.0 - smoothstep(6.0, wide, abs(px))) * mix(0.55, 0.85, night));
	// Đèn lồng trong đêm lướt qua thành vệt sáng
	float lc = (p.x + travel * 0.8) / 1500.0;
	float li = floor(lc);
	vec2 lp = vec2((fract(lc) - 0.5) * 1500.0 / (1.0 + 5.0 * blur), p.y - 330.0 - hash(li + 5.0) * 110.0);
	c += vec3(1.0, 0.58, 0.24) * exp(-dot(lp, lp) / 190.0) * 0.8 * m * night * step(0.35, hash(li));
	c += vec3(0.6, 0.7, 0.9) * (drops(p, 9.0, 1.9, 0.10) + drops(p + 31.0, 15.0, 2.5, 0.14)) * 0.16 * m * night;
	COLOR = vec4(c, 1.0);
	}
}
