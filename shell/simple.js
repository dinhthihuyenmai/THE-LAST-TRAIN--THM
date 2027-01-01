// Chế độ vẽ đơn giản: dùng khi trình duyệt không có WebGL2 (hoặc thêm ?dongian=1 vào địa chỉ).
// Game vẫn chạy nguyên phần điều khiển; mỗi khung hình nó gửi sang đây danh sách thứ cần vẽ,
// và trang vẽ lại bằng canvas 2D, thứ mà trình duyệt nào cũng có.
{
const probe = () => {
  try {
    const g = document.createElement('canvas').getContext('webgl2');
    if (!g) return false;
    g.getExtension('WEBGL_lose_context')?.loseContext();
    return true;
  } catch (e) { return false; }
};
const forced = window.TLT_SIMPLE || new URLSearchParams(location.search).has('dongian');
if (forced || !probe()) {
  // --- Bộ đồ họa giả: nhận mọi lệnh WebGL và bỏ qua ---
  const answers = {0x0D33: 4096, 0x851C: 4096, 0x8073: 2048, 0x88FF: 2048, 0x84E8: 4096, 0x8872: 16, 0x8B4D: 32, 0x8B4C: 16, 0x8A30: 65536,
    0x8A2F: 36, 0x8A34: 256, 0x8869: 16, 0x8D57: 4, 0x8824: 4, 0x8CDF: 4, 0x8DFB: 256, 0x8DFD: 224, 0x8DFC: 30, 0x9122: 64, 0x9125: 60, 0x8B4B: 120, 0x8B49: 1024, 0x8B4A: 4096, 0x8C8A: 64,
    0x1F00: 'Simple', 0x1F01: 'Simple', 0x1F02: 'WebGL 2.0', 0x8B8C: 'WebGL GLSL ES 3.00'};
  const make = (canvas) => {
    const own = {
      canvas, isContextLost: () => false, getContextAttributes: () => ({}), getSupportedExtensions: () => [], getExtension: () => null,
      getError: () => 0, checkFramebufferStatus: () => 0x8CD5, clientWaitSync: () => 0x911A, getSyncParameter: () => 0x9119,
      getParameter: (p) => p === 0x0D3A ? new Int32Array([4096, 4096]) : p === 0x0BA2 || p === 0x0C10 ? new Int32Array([0, 0, canvas.width, canvas.height]) : p in answers ? answers[p] : 0,
      getShaderParameter: () => true, getProgramParameter: (p, n) => n === 0x8B86 || n === 0x8A36 || n === 0x8B89 ? 0 : true,
      getShaderInfoLog: () => '', getProgramInfoLog: () => '', getUniformBlockIndex: () => 0, getAttribLocation: () => 0, getUniformLocation: () => null,
      getShaderPrecisionFormat: () => ({rangeMin: 127, rangeMax: 127, precision: 23}),
    };
    return new Proxy(own, {
      get: (o, k) => {
        if (k in o) return o[k];
        if (k === 'drawingBufferWidth') return canvas.width;
        if (k === 'drawingBufferHeight') return canvas.height;
        if (typeof k !== 'string' || k === 'then') return undefined;
        return (o[k] = /^(create|fenceSync)/.test(k) ? () => ({}) : /^is[A-Z]/.test(k) ? () => true : () => undefined);
      },
    });
  };
  const real = HTMLCanvasElement.prototype.getContext, fakes = new WeakMap();
  HTMLCanvasElement.prototype.getContext = function (type, ...a) {
    if (!/webgl/.test(type)) return real.call(this, type, ...a);
    if (!fakes.has(this)) fakes.set(this, make(this));
    return fakes.get(this);
  };

  // --- Phần vẽ ---
  const paper = document.createElement('canvas');
  paper.id = 'paper';
  paper.style.cssText = 'position:fixed;inset:0;width:100%;height:100%;pointer-events:none';
  document.getElementById('canvas').after(paper);
  const ctx = paper.getContext('2d', {alpha: false});
  const pics = {}, cache = new Map();
  let quality = 1, slow = 0, frame = 0, held = 0;
  // Khi Chrome thu hồi bộ đệm, dựng lại ảnh từ Blob, không giữ canvas rỗng.
  const sheet = (w, h) => {
    const c = document.createElement('canvas');
    c.width = Math.max(1, Math.round(w)); c.height = Math.max(1, Math.round(h));
    c.addEventListener('contextlost', () => {
      cache.clear();
      for (const p of Object.values(pics)) {
        if (p.levels && p.levels.includes(c)) p.levels = null;
      }
    });
    return c;
  };
  const css = (c) => `rgba(${c.slice(0, 3).map((v) => Math.round(Math.min(1, Math.max(0, v)) * 255)).join()},${Math.min(1, Math.max(0, c[3]))})`;
  // Ảnh gốc kèm các bản thu nhỏ, để không phải thu nhỏ ảnh lớn ở mọi khung hình
  const small = (id, scale) => {
    const p = pics[id];
    if (!p || !p.levels) return null;
    p.used = frame;
    let i = 0;
    while (scale < 0.5 && i < 3) { i++; scale *= 2; }
    for (let k = 1; k <= i; k++) if (!p.levels[k]) {
      const a = p.levels[k - 1], c = sheet(a.width / 2, a.height / 2), x = c.getContext('2d');
      x.imageSmoothingQuality = 'high';
      x.drawImage(a, 0, 0, c.width, c.height);
      p.levels[k] = c;
    }
    return p.levels[i];
  };
  const remember = (key, build) => {
    let c = cache.get(key);
    if (c) { cache.delete(key); cache.set(key, c); return c; }
    c = build();
    if (!c) return null;
    cache.set(key, c);
    let area = 0;
    for (const v of cache.values()) area += v.width * v.height;
    for (const [k, v] of cache) { if (area < 10e6 || k === key) break; area -= v.width * v.height; cache.delete(k); }
    return c;
  };
  const tint = (x, c, w, h) => {
    if (c[0] > 0.985 && c[1] > 0.985 && c[2] > 0.985) return;
    const t = sheet(w, h), y = t.getContext('2d');
    y.drawImage(x.canvas, 0, 0);
    y.globalCompositeOperation = 'multiply'; y.fillStyle = css([c[0], c[1], c[2], 1]); y.fillRect(0, 0, w, h);
    y.globalCompositeOperation = 'destination-in'; y.drawImage(x.canvas, 0, 0);
    x.clearRect(0, 0, w, h); x.drawImage(t, 0, 0);
  };
  const round = (v, s) => Math.round(v * s) / s;
  // Một nhân vật hoặc bức ảnh: biểu cảm, biến hình, cúi đầu và màu đã trộn sẵn
  const figure = (d, scale) => {
    const f = d.fx || {}, c = d.c.map((v) => round(v, 24)), sm = round(f.smile || 0, 12), mo = round(f.morph || 0, 24), bo = round(f.bow || 0, 10);
    const base = small(d.t, scale);
    if (!base) return null;
    const plain = !sm && !mo && !bo && c[0] > 0.985 && c[1] > 0.985 && c[2] > 0.985;
    if (plain) return base;
    const w = base.width, h = base.height;
    const extra = [sm && f.tex3, mo && f.tex2].filter(Boolean);
    if (extra.some((e) => !pics[e] || !pics[e].levels)) return base;
    return remember([d.t, w, sm && f.tex3, sm, mo && f.tex2, mo, bo, c.slice(0, 3)].join('|'), () => {
      const o = sheet(w, h), x = o.getContext('2d');
      x.globalAlpha = 1 - sm; x.drawImage(base, 0, 0);
      if (sm) { x.globalCompositeOperation = 'lighter'; x.globalAlpha = sm; x.drawImage(small(f.tex3, scale), 0, 0, w, h); }
      if (mo) {
        // Hình mới lan dần từ tóc xuống
        const edge = (mo * 1.5 - 0.12) * h, soft = 0.16 * h;
        const part = (img, a, b) => {
          const p = sheet(w, h), y = p.getContext('2d'), g = y.createLinearGradient(0, edge - soft, 0, edge);
          y.drawImage(img, 0, 0, w, h); y.globalCompositeOperation = 'destination-in';
          g.addColorStop(0, `rgba(0,0,0,${a})`); g.addColorStop(1, `rgba(0,0,0,${b})`); y.fillStyle = g; y.fillRect(0, 0, w, h);
          return p;
        };
        const was = part(o, 0, 1), now = part(small(f.tex2, scale), 1, 0);
        x.globalAlpha = 1; x.globalCompositeOperation = 'source-over'; x.clearRect(0, 0, w, h);
        x.drawImage(was, 0, 0); x.globalCompositeOperation = 'lighter'; x.drawImage(now, 0, 0);
      }
      x.globalAlpha = 1;
      if (bo) {
        const g = x.createLinearGradient(0, h * 0.13, 0, h * 0.2);
        g.addColorStop(0, `rgba(0,0,0,${0.6 * bo})`); g.addColorStop(1, 'rgba(0,0,0,0)');
        x.globalCompositeOperation = 'source-atop'; x.fillStyle = g; x.fillRect(0, 0, w, h * 0.2);
      }
      x.globalCompositeOperation = 'source-over';
      tint(x, c, w, h);
      return o;
    });
  };
  const box = (d) => {
    const s = d.s, [w, h] = d.r;
    ctx.beginPath();
    if (ctx.roundRect) ctx.roundRect(0.5, 0.5, w - 1, h - 1, s.rad); else ctx.rect(0.5, 0.5, w - 1, h - 1);
    if (s.bg[3] > 0) { ctx.fillStyle = css(s.bg); ctx.fill(); }
    if (s.edge[3] > 0) { ctx.strokeStyle = css(s.edge); ctx.lineWidth = 1; ctx.stroke(); }
  };
  const wrap = (text, width, on) => {
    const out = [];
    for (const row of text.split('\n')) {
      let now = '';
      for (const word of row.split(' ')) {
        const next = now ? now + ' ' + word : word;
        if (on && now && ctx.measureText(next).width > width) { out.push(now); now = word; } else now = next;
      }
      out.push(now);
    }
    return out;
  };
  const write = (d) => {
    const pad = d.pad || 0, [w, h] = d.r;
    ctx.font = `${d.size}px "${d.font}", system-ui, sans-serif`;
    ctx.textBaseline = 'alphabetic';
    ctx.textAlign = ['left', 'center', 'right'][d.al] || 'left';
    const rows = wrap(d.txt, w - pad * 2 + 1, d.wrap), x = [pad, w / 2, w - pad][d.al] || 0;
    let y = d.mid ? (h - rows.length * d.lh) / 2 : 0;
    for (const r of rows) {
      if (d.shadow) { ctx.fillStyle = 'rgba(0,0,0,.8)'; ctx.fillText(r, x + 1, y + d.asc + 2); }
      ctx.fillStyle = css(d.c); ctx.fillText(r, x, y + d.asc);
      y += d.lh;
    }
  };
  const kinds = {
    pic(d) {
      const m = ctx.getTransform(), scale = Math.hypot(m.a, m.b);
      const pic = pics[d.t];
      if (!pic || !pic.levels) return;
      const [x, y, w, h] = d.r, img = figure(d, scale * w / pic.levels[0].width);
      if (!img) return;
      const k = d.fx && d.fx.contort || 0;
      if (d.flip) { ctx.translate(x * 2 + w, 0); ctx.scale(-1, 1); }
      if (k > 0.01) {
        // Cơ thể cong vặn: vẽ từng lát ngang, mỗi lát lệch đi một chút
        const n = 90, t = performance.now() / 1000;
        for (let i = 0; i < n; i++) {
          const v = i / n, up = Math.max(0, 1 - v / 0.75), dx = -k * (Math.sin(v * 13) * 0.045 + up * 0.05 * Math.sin(t * 9) + Math.sin(v * 41 + t * 23) * 0.005) * h;
          ctx.drawImage(img, 0, v * img.height, img.width, img.height / n, x + dx, y + v * h, w, h / n + 0.6);
        }
      } else ctx.drawImage(img, x, y, w, h);
    },
    // Khung toa tàu: hai bên nối thêm phần soi gương, tối dần ra ngoài
    wide(d) {
      const base = small(d.t, 0.5);
      if (!base) return;
      const w = base.width, h = base.height, q = Math.round(w / 4);
      const c = remember('wide' + d.t, () => {
        const o = sheet(w * 1.5, h), x = o.getContext('2d');
        for (const s of [0, 1]) {
          x.save(); x.translate(s ? q + 2 * w : q, 0); x.scale(-1, 1); x.drawImage(base, s ? w - q : 0, 0, q, h, s ? w - q : 0, 0, q, h); x.restore();
          const a = s ? q + w : q, g = x.createLinearGradient(a, 0, a + (s ? 1 : -1) * w * 0.085, 0);
          g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, 'rgba(0,0,0,.9)');
          x.globalCompositeOperation = 'source-atop'; x.fillStyle = g; x.fillRect(s ? q + w : 0, 0, q, h); x.globalCompositeOperation = 'source-over';
        }
        x.drawImage(base, q, 0);
        return o;
      });
      ctx.drawImage(c, d.r[0], d.r[1], d.r[2], d.r[3]);
    },
    // Tàu chạy: cột điện và ánh đèn lướt qua sau ô kính
    ride(d) {
      kinds.pic(d);
      if (!d.panes.length) return;
      const [, , W, H] = d.r;
      ctx.scale(W / 1344, H / 756);
      ctx.beginPath();
      for (const p of d.panes) ctx.rect(p[0], p[1], p[2] - p[0], p[3] - p[1]);
      ctx.clip();
      const soft = 10 + 40 * d.blur;
      for (let i = 0; i < 2; i++) {
        const x = 1344 + 700 * i - ((d.travel * 1.25 + i * 1150) % 2300);
        const g = ctx.createLinearGradient(x - soft, 0, x + soft, 0), k = d.night ? '5,8,12' : '34,34,26';
        g.addColorStop(0, `rgba(${k},0)`); g.addColorStop(0.5, `rgba(${k},.75)`); g.addColorStop(1, `rgba(${k},0)`);
        ctx.fillStyle = g; ctx.fillRect(x - soft, 100, soft * 2, 470);
      }
      const g = ctx.createLinearGradient(0, 470, 0, 560), k = d.night ? '5,8,12' : '40,40,30';
      g.addColorStop(0, `rgba(${k},0)`); g.addColorStop(1, `rgba(${k},.8)`); ctx.fillStyle = g; ctx.fillRect(-60, 470, 1470, 100);
    },
    rect(d) { ctx.fillStyle = css(d.c); ctx.fillRect(0, 0, d.r[0], d.r[1]); },
    poly(d) { ctx.beginPath(); d.p.forEach((v, i) => i % 2 || ctx.lineTo(v, d.p[i + 1])); ctx.fillStyle = css(d.c); ctx.fill(); },
    glow(d) {
      const [x, y, w, h] = d.r;
      ctx.translate(x + w / 2, y + h / 2); ctx.scale(w / 2, h / 2);
      const g = ctx.createRadialGradient(0, 0, 0, 0, 0, 1);
      d.stops.forEach((s) => g.addColorStop(s[0], css([s[1] * d.c[0], s[2] * d.c[1], s[3] * d.c[2], s[4]])));
      ctx.fillStyle = g; ctx.fillRect(-1, -1, 2, 2);
    },
    rain(d) {
      const [w, h] = d.r, t = performance.now() / 1000;
      ctx.beginPath(); ctx.rect(0, 0, w, h); ctx.clip();
      ctx.strokeStyle = `rgba(199,212,255,${Math.min(0.5, d.strength * 1.3)})`; ctx.lineWidth = 1; ctx.beginPath();
      for (let i = 0; i < 70; i++) {
        const a = (i * 0.618034) % 1, y = ((t * (1.5 + a) + i * 0.377) % 1.2 - 0.1) * h, x = ((i * 0.7548) % 1) * w - y * 0.06, l = h * (0.05 + a * 0.05);
        ctx.moveTo(x, y); ctx.lineTo(x - l * 0.06, y + l);
      }
      ctx.stroke();
    },
    petals() {
      const t = performance.now() / 1000;
      ctx.fillStyle = 'rgba(236,180,210,.85)';
      for (let i = 0; i < 24; i++) {
        const a = (i * 0.618034) % 1, u = (t / 9 + i / 24) % 1;
        ctx.beginPath(); ctx.ellipse((a - 0.5) * 840 - u * 190, u * 620, 3.2, 1.8, t * (a + 0.5) + i, 0, 7); ctx.fill();
      }
    },
    box, text: write,
  };
  // Giải nén ảnh khi cần; ảnh lâu không dùng thì bỏ ra khỏi bộ nhớ (vẫn giữ file nén)
  const open = (id) => {
    const p = pics[id];
    if (!p || p.levels || p.busy) return !p || !!p.levels;
    p.busy = true;
    const i = new Image(), url = URL.createObjectURL(p.file);
    i.onload = () => {
      const k = Math.min(1, 1920 / Math.max(i.naturalWidth, i.naturalHeight)), c = sheet(i.naturalWidth * k, i.naturalHeight * k), x = c.getContext('2d');
      x.imageSmoothingQuality = 'high';
      x.drawImage(i, 0, 0, c.width, c.height);
      p.levels = [c]; p.used = frame; p.busy = false;
      URL.revokeObjectURL(url);
      const old = Object.values(pics).filter((q) => q.levels).sort((a, b) => b.used - a.used);
      let area = 0;
      for (const q of old) { area += q.levels[0].width * q.levels[0].height * 1.33; if (area > 28e6 && q.used < frame - 4) q.levels = null; }
    };
    i.onerror = () => { console.error('Không mở được ảnh ' + id); p.levels = [sheet(1, 1)]; p.busy = false; URL.revokeObjectURL(url); };
    i.src = url;
    return false;
  };
  window.TLT2D = {
    font(name, b64) { const a = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0)); new FontFace(name, a).load().then((f) => document.fonts.add(f)); },
    picture(id, b64) {
      if (!pics[id]) pics[id] = {file: new Blob([Uint8Array.from(atob(b64), (c) => c.charCodeAt(0))], {type: 'image/webp'})};
    },
    draw(json) {
      const f = JSON.parse(json), start = performance.now();
      frame++;
      // Ảnh chưa mở xong thì giữ nguyên hình cũ thêm chút, để màn hình không chớp
      let ready = true;
      for (const d of f.d) for (const t of [d.t, d.fx && d.fx.tex2, d.fx && d.fx.tex3]) if (t && !open(t)) ready = false;
      if (!ready && held++ < 45) return;
      held = 0;
      // Máy yếu thì vẽ ít điểm ảnh hơn rồi phóng lên
      const s = Math.min(window.devicePixelRatio || 1, 1600 / innerWidth) * quality, W = Math.round(innerWidth * s), H = Math.round(innerHeight * s);
      if (paper.width !== W || paper.height !== H) { paper.width = W; paper.height = H; }
      const k = W / f.w;
      ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalAlpha = 1; ctx.fillStyle = '#0d0a17'; ctx.fillRect(0, 0, W, H);
      for (const d of f.d) {
        if (d.k === 'clip') { ctx.save(); ctx.setTransform(k, 0, 0, k, 0, 0); ctx.beginPath(); ctx.rect(...d.r); ctx.clip(); continue; }
        if (d.k === 'end') { ctx.restore(); continue; }
        ctx.save();
        ctx.setTransform(d.m[0] * k, d.m[1] * k, d.m[2] * k, d.m[3] * k, d.m[4] * k, d.m[5] * k);
        ctx.globalAlpha = Math.min(1, Math.max(0, d.a));
        kinds[d.k](d);
        ctx.restore();
      }
      const took = performance.now() - start;
      slow = took > 45 ? slow + 1 : Math.max(0, slow - 0.2);
      if (slow > 25 && quality > 0.5) { quality -= 0.2; slow = 0; }
      window.TLT2D.took = took; window.TLT2D.worst = Math.max(window.TLT2D.worst || 0, took); window.TLT2D.sum = (window.TLT2D.sum || 0) + took; window.TLT2D.count = (window.TLT2D.count || 0) + 1; window.TLT2D.pictures = Object.values(pics).filter((p) => p.levels).length; window.TLT2D.quality = quality;
    },
  };
  window.TLT_SIMPLE_ON = true;
}
}
