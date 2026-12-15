// Sinh cảnh ASCII động dạng SVG (hoạt ảnh SMIL/CSS, không cần script).
// Mỗi khối = ô vuông màu + 1 ký tự; ~30% khối có "bản sao" đổi ký tự theo nhịp
// nên nền luôn chuyển động. Vị trí đều nội suy liên tục -> chuyển động mượt.

export type ThemeId = 'jelly' | 'koi' | 'honu' | 'cloud' | 'boat' | 'firefly' | 'moon' | 'leaf'

export const THEMES: { id: ThemeId; name: string }[] = [
  { id: 'jelly', name: 'Sứa phát sáng' },
  { id: 'koi', name: 'Hồ cá Koi' },
  { id: 'honu', name: 'Đầm rùa biển' },
  { id: 'cloud', name: 'Mây trôi' },
  { id: 'boat', name: 'Thuyền giấy' },
  { id: 'firefly', name: 'Đom đóm' },
  { id: 'moon', name: 'Đêm trăng' },
  { id: 'leaf', name: 'Lá thu rơi' },
]

const W = 420
const H = 600
const C = 12
const GL = 't%S$;:x#'

const BELL = ['..aaaaa..', '.aabbbaa.', 'aabbbbbaa', 'aaaaaaaaa', 'a.a.a.a.a']
const KOI = ['r......oo...', 'rr..oowooo..', '.rrowoooooow', 'rr..oowooo..', 'r......oo...']
const PAD = ['..ggg..', '.ggggg.', 'ggg.ggg', 'gggg.gg', '.ggggg.', '..ggg..']
const TURTLE = ['...sssss....', '..sSsSsSs.hh', '..sssssss.hh', '..sSsSsSs...', '...sssss....']
const BOAT = ['....w....', '...ww....', '..wwW....', '.wwwW....', 'bbbbbbbbb', '.bbbbbbb.']
const MOON = ['...mmmm..', '.mmmm....', 'mmmm.....', 'mmm......', 'mmm......', 'mmm......', 'mmmm.....', '.mmmm....', '...mmmm..']
const LEAF = ['..l..', '.lll.', 'lllll', 'lllll', '.lll.', '..s..']

const f = (n: number) => Number(n.toFixed(1))

function rng(seed: number) {
  let a = seed >>> 0
  return () => {
    a = (a + 0x6d2b79f5) | 0
    let t = Math.imul(a ^ (a >>> 15), 1 | a)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

// keySplines êm (ease-in-out) cho n đoạn
const ease = (n: number) => Array(n).fill('.45 0 .55 1').join(';')
const loop = (attr: string) => `${attr} repeatCount="indefinite"`

class Scene {
  private defs: string[] = []
  private syms = new Map<string, string>()
  out: string[] = []
  r: () => number
  constructor(seed: number) { this.r = rng(seed) }
  rand(a: number, b: number) { return a + this.r() * (b - a) }
  pick<T>(xs: T[]): T { return xs[Math.floor(this.r() * xs.length)] as T }

  sym(color: string, g: string) {
    const key = color + g
    let id = this.syms.get(key)
    if (!id) {
      id = 'k' + this.syms.size
      this.syms.set(key, id)
      const fill = color === 'cur' ? 'currentColor' : color
      this.defs.push(`<symbol id="${id}" overflow="visible"><rect x=".5" y=".5" width="${C - 1}" height="${C - 1}" rx="2" fill="${fill}"/><text x="${C / 2}" y="${C / 2 + 0.5}">${g}</text></symbol>`)
    }
    return id
  }
  glyph(): string { return GL.charAt(Math.floor(this.r() * GL.length)) }
  use(color: string, x: number, y: number, extra = '') {
    let s = `<use href="#${this.sym(color, this.glyph())}" x="${f(x)}" y="${f(y)}"${extra}/>`
    if (this.r() < 0.3) s += `<use href="#${this.sym(color, this.glyph())}" x="${f(x)}" y="${f(y)}" class="f${1 + Math.floor(this.r() * 4)}"${extra}/>`
    return s
  }
  // các khối của 1 hình, tâm tại (0,0)
  tiles(rows: string[], pal: Record<string, string>) {
    const h = rows.length, w = (rows[0] ?? '').length
    let s = ''
    for (let r = 0; r < h; r++) for (let k = 0; k < w; k++) {
      const col = pal[(rows[r] ?? '').charAt(k)]
      if (col) s += this.use(col, (k - w / 2) * C, (r - h / 2) * C)
    }
    return s
  }
  cloudRows(w: number, h: number) {
    const rows: string[] = []
    for (let r = 0; r < h; r++) {
      const fr = r / (h - 1)
      const half = (w / 2) * Math.sqrt(Math.max(0, 1 - Math.pow((fr - 0.62) / 0.62, 2))) * this.rand(0.85, 1)
      let s = ''
      for (let k = 0; k < w; k++) s += Math.abs(k - w / 2 + 0.5) < half ? (r === h - 1 ? 'g' : 'w') : '.'
      rows.push(s)
    }
    return rows
  }
  stars(n: number, color: string, maxY = H) {
    for (let i = 0; i < n; i++) {
      this.out.push(`<circle class="tw" cx="${f(this.rand(0, W))}" cy="${f(this.rand(0, maxY))}" r="${f(this.rand(0.6, 1.5))}" fill="${color}" style="animation-delay:-${f(this.rand(0, 6))}s;animation-duration:${f(this.rand(2, 5))}s"/>`)
    }
  }
  svg(bg: string[]) {
    const stops = bg.map((c, i) => `<stop offset="${f(i / (bg.length - 1))}" stop-color="${c}"/>`).join('')
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" preserveAspectRatio="xMidYMid slice">` +
      `<defs><style>text{font:700 8.6px ui-monospace,Menlo,Consolas,monospace;fill:rgba(0,0,0,.42);text-anchor:middle;dominant-baseline:central}` +
      `.f1{animation:fl 1.7s steps(1) infinite}.f2{animation:fl 2.3s steps(1) -.6s infinite}.f3{animation:fl 3.1s steps(1) -1.2s infinite}.f4{animation:fl 2.7s steps(1) -2s infinite}` +
      `@keyframes fl{0%{opacity:0}50%{opacity:1}}.tw{animation:tw 3s ease-in-out infinite alternate}@keyframes tw{from{opacity:.12}to{opacity:.9}}</style>` +
      `<linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">${stops}</linearGradient>` +
      `<radialGradient id="gB"><stop offset="0" stop-color="#a8c4ff" stop-opacity=".28"/><stop offset="1" stop-color="#a8c4ff" stop-opacity="0"/></radialGradient>` +
      `<radialGradient id="gY"><stop offset="0" stop-color="#ecea7a" stop-opacity=".55"/><stop offset="1" stop-color="#ecea7a" stop-opacity="0"/></radialGradient>` +
      `<radialGradient id="gM"><stop offset="0" stop-color="#fff2cc" stop-opacity=".3"/><stop offset="1" stop-color="#fff2cc" stop-opacity="0"/></radialGradient>` +
      `<linearGradient id="ray" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fffbe6" stop-opacity=".18"/><stop offset="1" stop-color="#fffbe6" stop-opacity="0"/></linearGradient>` +
      this.defs.join('') + `</defs><rect width="${W}" height="${H}" fill="url(#bg)"/>${this.out.join('')}</svg>`
  }
}

// đường đi dạng sóng, lấy mẫu dày để chuyển động liền mạch
function wavePath(x0: number, y0: number, x1: number, y1: number, amp: number, period: number, ph: number) {
  const n = Math.max(8, Math.round(Math.hypot(x1 - x0, y1 - y0) / 14))
  const pts: string[] = []
  const len = Math.hypot(x1 - x0, y1 - y0), nx = -(y1 - y0) / len, ny = (x1 - x0) / len
  for (let i = 0; i <= n; i++) {
    const t = i / n, w = amp * Math.sin((t * len) / period + ph)
    pts.push(`${f(x0 + (x1 - x0) * t + nx * w)},${f(y0 + (y1 - y0) * t + ny * w)}`)
  }
  return 'M' + pts.join('L')
}

const SCENES: Record<ThemeId, (s: Scene) => string[]> = {
  jelly(s) {
    s.stars(70, '#9fbfff')
    const pals = [{ a: '#e46fb6', b: '#ffb3dd' }, { a: '#4cc9e6', b: '#b4f0ff' }, { a: '#9b7cf0', b: '#d6c8ff' }, { a: '#5fe0b0', b: '#c4ffe8' }]
    for (let i = 0; i < 5; i++) {
      const p = s.pick(pals), sc = s.rand(0.6, 1.05), x0 = s.rand(50, W - 50), dur = s.rand(30, 46), b = s.rand(0, dur)
      const path = wavePath(x0, H + 100, x0 + s.rand(-40, 40), -160, s.rand(12, 30), 70, s.rand(0, 6))
      let tent = ''
      for (let k = 0; k < 4; k++) {
        let col = ''
        for (let j = 0; j < 7; j++) col += s.use(p.a, -C / 2, j * C * 1.25, ` opacity="${f(0.8 - j * 0.09)}"`)
        const pd = s.rand(2.2, 3.2)
        tent += `<g transform="translate(${f((k * 2 - 3) * C * 1.1)},${C * 2.6})"><g transform="scale(.62)"><g>` +
          `<animateTransform attributeName="transform" type="skewX" values="-9;9;-9" dur="${f(pd)}s" begin="-${f(s.rand(0, pd))}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>${col}</g></g></g>`
      }
      s.out.push(`<g><animateMotion path="${path}" dur="${f(dur)}s" begin="-${f(b)}s" ${loop('')}/>` +
        `<circle r="${f(70 * sc)}" fill="url(#gB)"/><g transform="scale(${f(sc)})">${tent}<g>` +
        `<animateTransform attributeName="transform" type="scale" values="1 1;.88 1.1;1 1" dur="1.9s" begin="-${f(s.rand(0, 2))}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>` +
        `${s.tiles(BELL, p)}</g></g></g>`)
    }
    return ['#1d3163', '#0f1b40', '#070c22']
  },

  koi(s) {
    for (let i = 0; i < 6; i++) {
      const d = s.rand(5, 9), b = s.rand(0, d)
      s.out.push(`<circle cx="${f(s.rand(20, W - 20))}" cy="${f(s.rand(20, H - 20))}" r="0" fill="none" stroke="#d8efe8" stroke-width="2" stroke-dasharray="2 7">` +
        `<animate attributeName="r" values="0;70" dur="${f(d)}s" begin="-${f(b)}s" ${loop('')}/><animate attributeName="opacity" values=".55;0" dur="${f(d)}s" begin="-${f(b)}s" ${loop('')}/></circle>`)
    }
    const pals = [{ o: '#f08a3c', w: '#f3efe6', r: '#d8433a' }, { o: '#f3efe6', w: '#f08a3c', r: '#e2dccf' }, { o: '#e9b840', w: '#fff2c4', r: '#c98c20' }]
    for (let i = 0; i < 5; i++) {
      const cx = s.rand(110, W - 110), cy = s.rand(120, H - 120), rx = s.rand(70, 150), ry = s.rand(50, 130), dur = s.rand(22, 38)
      const dir = s.r() < 0.5 ? 0 : 1
      const path = `M${f(cx - rx)},${f(cy)}a${f(rx)},${f(ry)} 0 1,${dir} ${f(2 * rx)},0a${f(rx)},${f(ry)} 0 1,${dir} ${f(-2 * rx)},0`
      s.out.push(`<g><animateMotion path="${path}" dur="${f(dur)}s" begin="-${f(s.rand(0, dur))}s" rotate="auto" ${loop('')}/>` +
        `<g transform="scale(${f(s.rand(0.8, 1.1))})">${s.tiles(KOI, s.pick(pals))}</g></g>`)
    }
    for (let i = 0; i < 6; i++) {
      const d = s.rand(8, 13)
      s.out.push(`<g transform="translate(${f(s.rand(30, W - 30))},${f(s.rand(30, H - 30))}) scale(${f(s.rand(0.8, 1.3))})"><g>` +
        `<animateTransform attributeName="transform" type="rotate" values="-7;7;-7" dur="${f(d)}s" begin="-${f(s.rand(0, d))}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>` +
        `${s.tiles(PAD, { g: '#5f9a4a' })}</g></g>`)
    }
    return ['#33625b', '#284f4b', '#1b3a37']
  },

  honu(s) {
    for (let i = 0; i < 4; i++) {
      const x = s.rand(0, W), w = s.rand(30, 90), d = s.rand(7, 12)
      s.out.push(`<polygon points="${f(x)},0 ${f(x + w)},0 ${f(x + w * 2.6)},${H} ${f(x - w)},${H}" fill="url(#ray)">` +
        `<animate attributeName="opacity" values=".35;1;.35" dur="${f(d)}s" begin="-${f(s.rand(0, d))}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/></polygon>`)
    }
    for (let i = 0; i < 14; i++) {
      const x = s.rand(0, W), d = s.rand(8, 14)
      s.out.push(`<circle r="${f(s.rand(1.5, 3.5))}" fill="none" stroke="#e9fbff" stroke-opacity=".6"><animateMotion path="${wavePath(x, H + 10, x + 10, -20, 4, 30, 0)}" dur="${f(d)}s" begin="-${f(s.rand(0, d))}s" ${loop('')}/></circle>`)
    }
    const pal = { s: '#6f9450', S: '#4c6d37', h: '#93b46d' }
    for (let i = 0; i < 3; i++) {
      const y = s.rand(100, H - 100), dur = s.rand(45, 65), sc = s.rand(0.85, 1.25)
      const flip = (x: number, y: number, rev: boolean) => {
        const vals = rev ? '25;-25;25' : '-25;25;-25'
        return `<g transform="translate(${f(x)},${f(y)})"><g><animateTransform attributeName="transform" type="rotate" values="${vals}" dur="2.6s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>` +
          s.use('#86a862', -C, -C / 2) + s.use('#86a862', -C * 2, -C / 2 + (y < 0 ? -C * 0.4 : C * 0.4)) + `</g></g>`
      }
      s.out.push(`<g><animateMotion path="${wavePath(-120, y, W + 120, y + s.rand(-60, 60), 16, 60, s.rand(0, 6))}" dur="${f(dur)}s" begin="-${f(s.rand(0, dur))}s" ${loop('')}/>` +
        `<g transform="scale(${f(sc)})">${flip(C * 1.5, -C * 2.4, false)}${flip(C * 1.5, C * 2.4, true)}${flip(-C * 2.5, -C * 2.2, true)}${flip(-C * 2.5, C * 2.2, false)}${s.tiles(TURTLE, pal)}</g></g>`)
    }
    return ['#5ab9c2', '#2f8fa0', '#1a5d70']
  },

  cloud(s) {
    const items = Array.from({ length: 6 }, () => ({ sc: s.rand(0.5, 1.1), y: s.rand(30, H - 60) })).sort((a, b) => a.sc - b.sc)
    for (const c of items) {
      const dur = 110 / c.sc
      s.out.push(`<g opacity="${f(0.6 + c.sc * 0.35)}"><animateTransform attributeName="transform" type="translate" values="-200 ${f(c.y)};${W + 200} ${f(c.y)}" dur="${f(dur)}s" begin="-${f(s.rand(0, dur))}s" ${loop('')}/>` +
        `<g transform="scale(${f(c.sc)})">${s.tiles(s.cloudRows(Math.floor(s.rand(10, 20)), Math.floor(s.rand(4, 6))), { w: '#ffffff', g: '#d6e4f2' })}</g></g>`)
    }
    for (let i = 0; i < 3; i++) {
      const y = s.rand(50, 260), dur = s.rand(16, 24)
      const wing = (dx: number) => `<g><animateTransform attributeName="transform" type="translate" values="0 0;0 -5;0 0" dur=".55s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>${s.use('#4b5a6e', dx, -C / 2, ' transform="scale(.6)"')}</g>`
      s.out.push(`<g><animateMotion path="${wavePath(-30, y, W + 30, y - 30, 10, 50, 0)}" dur="${f(dur)}s" begin="-${f(s.rand(0, dur))}s" ${loop('')}/>${s.use('#4b5a6e', -C / 2, -C / 2, ' transform="scale(.6)"')}${wing(-C * 1.5)}${wing(C / 2)}</g>`)
    }
    return ['#8fbfe8', '#b5d8f2', '#dcecf9']
  },

  boat(s) {
    for (let y = 22, k = 0; y < H; y += 34, k++) {
      let dots = ''
      for (let x = -24; x < W + 24; x += 12) dots += `<rect x="${x}" y="${f(y + Math.sin(x * 0.02 + y) * 4)}" width="2" height="2"/>`
      s.out.push(`<g fill="#e8f1f4" opacity=".35"><animateTransform attributeName="transform" type="translate" values="0 0;24 0" dur="${3 + (k % 3)}s" ${loop('')}/>${dots}</g>`)
    }
    const pals = [{ w: '#f7f4ee', W: '#d9d4c9', b: '#ece7dc' }, { w: '#f3d998', W: '#d8b96a', b: '#ead09a' }, { w: '#f2b9b0', W: '#d69186', b: '#eab0a6' }]
    const boats = Array.from({ length: 5 }, () => ({ y: s.rand(80, H - 60), sc: s.rand(0.85, 1.3), dur: s.rand(55, 90) })).sort((a, b) => a.y - b.y)
    for (const b of boats) {
      const bob = s.rand(2.8, 4)
      s.out.push(`<g><animateTransform attributeName="transform" type="translate" values="-90 ${f(b.y)};${W + 90} ${f(b.y)}" dur="${f(b.dur)}s" begin="-${f(s.rand(0, b.dur))}s" ${loop('')}/>` +
        `<g><animateTransform attributeName="transform" type="translate" values="0 -5;0 5;0 -5" dur="${f(bob)}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>` +
        `<g><animateTransform attributeName="transform" type="rotate" values="-5;5;-5" dur="${f(bob)}s" begin="-${f(bob / 4)}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>` +
        `<g transform="scale(${f(b.sc)})">${s.tiles(BOAT, s.pick(pals))}</g></g></g></g>`)
    }
    return ['#b7c7ce', '#91a8b3', '#6c8592']
  },

  firefly(s) {
    for (let x = 0; x < W; x += C) {
      const h = Math.floor(s.rand(2, 7)), d = s.rand(4, 6.5)
      let col = ''
      for (let k = 0; k < h; k++) col += s.use(k === h - 1 ? '#3f7a3a' : '#2c5a2c', -C / 2, -(k + 1) * C)
      s.out.push(`<g transform="translate(${x + C / 2},${H})"><g><animateTransform attributeName="transform" type="skewX" values="-7;7;-7" dur="${f(d)}s" begin="-${f(s.rand(0, d))}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>${col}</g></g>`)
    }
    for (let i = 0; i < 22; i++) {
      const cx = s.rand(20, W - 20), cy = s.rand(40, H - 60), rx = s.rand(15, 45), ry = s.rand(10, 30), dur = s.rand(9, 16), bl = s.rand(2, 4)
      s.out.push(`<g><animateMotion path="M${f(cx - rx)},${f(cy)}a${f(rx)},${f(ry)} 0 1,0 ${f(2 * rx)},0a${f(rx)},${f(ry)} 0 1,0 ${f(-2 * rx)},0" dur="${f(dur)}s" begin="-${f(s.rand(0, dur))}s" ${loop('')}/>` +
        `<g><animate attributeName="opacity" values=".08;1;.08" dur="${f(bl)}s" begin="-${f(s.rand(0, bl))}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>` +
        `<circle r="20" fill="url(#gY)"/><g transform="scale(.6)">${s.use('#e8e46a', -C / 2, -C / 2)}</g></g></g>`)
    }
    return ['#11241b', '#0b1912', '#050d09']
  },

  moon(s) {
    s.stars(110, '#dfe6ff')
    s.out.push(`<g transform="translate(${W * 0.72},${H * 0.17})"><circle r="120" fill="url(#gM)"/>${s.tiles(MOON, { m: '#ece3c4' })}</g>`)
    for (let i = 0; i < 4; i++) {
      const y = s.rand(60, H - 120), dur = s.rand(150, 230)
      s.out.push(`<g opacity=".85"><animateTransform attributeName="transform" type="translate" values="-260 ${f(y)};${W + 260} ${f(y)}" dur="${f(dur)}s" begin="-${f(s.rand(0, dur))}s" ${loop('')}/>` +
        s.tiles(s.cloudRows(Math.floor(s.rand(14, 26)), Math.floor(s.rand(3, 5))), { w: '#59628f', g: '#454d76' }) + `</g>`)
    }
    return ['#0c1130', '#1b2350', '#2d3567']
  },

  leaf(s) {
    for (let i = 0; i < 16; i++) {
      const x0 = s.rand(20, W - 20), dur = s.rand(18, 30), b = f(s.rand(0, dur)), rd = s.rand(3, 5)
      // màu lá đổi dần trong lúc rơi: xanh -> vàng -> cam -> đỏ
      s.out.push(`<g color="#5c9a3a"><animateMotion path="${wavePath(x0, -50, x0 + s.rand(-40, 40), H + 50, s.rand(20, 45), 55, s.rand(0, 6))}" dur="${f(dur)}s" begin="-${b}s" ${loop('')}/>` +
        `<animate attributeName="color" values="#5c9a3a;#a8b53a;#dcab3a;#e07a2a;#b8392a" dur="${f(dur)}s" begin="-${b}s" ${loop('')}/>` +
        `<g transform="scale(${f(s.rand(0.6, 1))})"><g><animateTransform attributeName="transform" type="rotate" values="-40;40;-40" dur="${f(rd)}s" begin="-${f(s.rand(0, rd))}s" calcMode="spline" keySplines="${ease(2)}" ${loop('')}/>` +
        `${s.tiles(LEAF, { l: 'cur', s: 'cur' })}</g></g></g>`)
    }
    return ['#f2e6d2', '#e7d4b6', '#d9c29c']
  },
}

export function sceneSvg(id: ThemeId): string {
  const s = new Scene(id.split('').reduce((a, c) => a * 31 + c.charCodeAt(0), 7))
  const bg = SCENES[id](s)
  return s.svg(bg)
}
