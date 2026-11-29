// Coches en vista trasera dibujados a mano, uno por uno, fieles a los originales.
// Unidades: 1 = 1 cm. Origen: centro del coche a nivel del suelo; y hacia arriba es negativo.

let _u2 = 0;
const FONT = "Inter, 'DejaVu Sans', sans-serif";

function defs(u, extra = '') {
  return `<defs>
  <linearGradient id="${u}sh" x1="0" x2="0" y1="0" y2="1">
    <stop offset="0" stop-color="#fff" stop-opacity=".42"/><stop offset=".3" stop-color="#fff" stop-opacity=".08"/>
    <stop offset=".65" stop-color="#000" stop-opacity=".08"/><stop offset="1" stop-color="#000" stop-opacity=".4"/></linearGradient>
  <linearGradient id="${u}side" x1="0" x2="1" y1="0" y2="0">
    <stop offset="0" stop-color="#000" stop-opacity=".35"/><stop offset=".12" stop-color="#000" stop-opacity="0"/>
    <stop offset=".88" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".35"/></linearGradient>
  <linearGradient id="${u}gl" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#3a4258"/><stop offset=".5" stop-color="#151a26"/><stop offset="1" stop-color="#07090f"/></linearGradient>
  <linearGradient id="${u}cr" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#fafafa"/><stop offset=".5" stop-color="#9aa0a8"/><stop offset="1" stop-color="#e4e6ea"/></linearGradient>
  <radialGradient id="${u}lamp" cx=".5" cy=".45" r=".6"><stop offset="0" stop-color="#fff1f1"/><stop offset=".25" stop-color="#ff4a55"/><stop offset="1" stop-color="#9c0716"/></radialGradient>
  <pattern id="${u}mesh" width="4" height="4" patternUnits="userSpaceOnUse"><rect width="4" height="4" fill="#111215"/><circle cx="2" cy="2" r=".9" fill="#2a2c32"/></pattern>
  <pattern id="${u}hex" width="6" height="5.2" patternUnits="userSpaceOnUse"><rect width="6" height="5.2" fill="#0e0f12"/><path d="M1.5,0 L4.5,0 L6,2.6 L4.5,5.2 L1.5,5.2 L0,2.6 Z" fill="none" stroke="#2b2d34" stroke-width=".7"/></pattern>
  <filter id="${u}glow" x="-40%" y="-80%" width="180%" height="260%"><feGaussianBlur stdDeviation="2.6" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  <filter id="${u}blur"><feGaussianBlur stdDeviation="3"/></filter>
  <filter id="${u}ug" x="-50%" y="-200%" width="200%" height="500%"><feGaussianBlur stdDeviation="7"/></filter>
  ${extra}</defs>`;
}
const tire = (x, y, w, h) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="5" fill="#0b0b0e" stroke="#2c2d35" stroke-width="1.4"/><line x1="${x + 3}" x2="${x + w - 3}" y1="${y + 4}" y2="${y + 4}" stroke="#25262d" stroke-width="1.2"/>`;
const tires = (xi, w, h) => tire(xi, -h, w, h) + tire(-xi - w, -h, w, h);
const both = (fn) => fn(1) + fn(-1);
// Pinta una forma con su color + capa de volumen
const solid = (u, d, fill, stroke = 'rgba(255,255,255,.22)', sw = .8) => `<path d="${d}" fill="${fill}"/><path d="${d}" fill="url(#${u}sh)" stroke="${stroke}" stroke-width="${sw}"/>`;
const mirror = (d, fn) => fn(d);

function wrapCar(c, u, inner, opts = {}) {
  const k = opts.pxPerUnit || 1, pad = 24, hw = c.w / 2;
  const vb = [-hw - pad, -c.h - 12, c.w + pad * 2, c.h + 12 + 16];
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${vb.join(' ')}" width="${vb[2] * k}" height="${vb[3] * k}">
  ${defs(u, c.defs ? c.defs(u) : '')}
  ${opts.underglow ? `<ellipse cx="0" cy="1" rx="${hw + 8}" ry="11" fill="${opts.underglow}" filter="url(#${u}ug)"/>` : ''}
  <ellipse cx="0" cy="-1" rx="${hw + 4}" ry="6" fill="#000" opacity=".65" filter="url(#${u}blur)"/>
  ${inner}</svg>`;
}

// ---------------------------------------------------------------- CHEVROLET ALTO (blanco, el coche real)
function alto(u, o) {
  const body = '#eef0f2', plate = o.plate ?? 'ADP-216';
  const shell = `M-73,-46 L73,-46 L73,-84 C72,-104 68,-122 60,-134 C55,-141 48,-145 38,-146 L-38,-146 C-48,-145 -55,-141 -60,-134 C-68,-122 -72,-104 -73,-84 Z`;
  const glass = `M-52,-84 L52,-84 C55,-84 57,-86 57,-89 C56,-104 53,-118 47,-127 C45,-130 42,-131 38,-131 L-38,-131 C-42,-131 -45,-130 -47,-127 C-53,-118 -56,-104 -57,-89 C-57,-86 -55,-84 -52,-84 Z`;
  const lamp = s => `<path d="M${s * 74},-46 L${s * 74},-92 C${s * 72},-100 ${s * 66},-100 ${s * 64},-92 L${s * 60},-58 C${s * 59},-50 ${s * 62},-46 ${s * 66},-46 Z" fill="#b5121e"/>
     <path d="M${s * 74},-46 L${s * 74},-62 L${s * 61},-62 L${s * 60},-58 C${s * 59},-50 ${s * 62},-46 ${s * 66},-46 Z" fill="#e8721f"/>
     <path d="M${s * 72},-90 L${s * 66},-90 L${s * 63},-66" stroke="#ffb3b8" stroke-width="1" fill="none" opacity=".7"/>`;
  return `${tires(50, 19, 26)}
  ${both(s => `<path d="M${s * 74},-104 q${s * 11},-2 ${s * 11},5 q0,6 ${s * -11},5 Z" fill="${body}" stroke="#bfc3c8" stroke-width=".8"/><path d="M${s * 74},-96 l${s * 8},-1" stroke="#222" stroke-width="2"/>`)}
  ${solid(u, shell, body, 'rgba(0,0,0,.25)', .8)}
  <path d="M-38,-146 L38,-146 C46,-145 52,-142 56,-138 L-56,-138 C-52,-142 -46,-145 -38,-146 Z" fill="#fbfcfd"/>
  ${both(s => `<path d="M${s * 30},-144.6 L${s * 40},-140.6" stroke="#3a3b40" stroke-width="1.6" stroke-linecap="round"/>`)}
  <path d="${glass}" fill="#0d0e12"/>
  <path d="M-49,-87 L49,-87 C51,-87 53,-88.5 53,-91 C52,-104 49,-116 44,-124 C43,-126 41,-127 38,-127 L-38,-127 C-41,-127 -43,-126 -44,-124 C-49,-116 -52,-104 -53,-91 C-53,-88.5 -51,-87 -49,-87 Z" fill="url(#${u}gl)"/>
  <path d="M-34,-89 L-12,-125" stroke="rgba(255,255,255,.07)" stroke-width="9"/>
  <rect x="-44" y="-123" width="20" height="8" rx="1" fill="#d61f2b"/>
  <text x="-34" y="-116.6" text-anchor="middle" font-family="${FONT}" font-weight="900" font-size="6.6" fill="#fff" letter-spacing=".2">CATO</text>
  <text x="14" y="-117.2" font-family="${FONT}" font-weight="800" font-size="5.2" fill="#e4262f">pro</text>
  <circle cx="24.6" cy="-122.4" r="1" fill="#fff"/><path d="M23.6,-121 h2 v4.2 h-2 Z" fill="#fff"/>
  <text x="26.6" y="-117.2" font-family="${FONT}" font-weight="700" font-size="5.2" fill="#fff">impreso</text>
  <path d="M8,-88 L-32,-93" stroke="#050506" stroke-width="2.4" stroke-linecap="round"/><path d="M8,-88 L-6,-90" stroke="#050506" stroke-width="3.6" stroke-linecap="round"/>
  <circle cx="8" cy="-88" r="2.4" fill="#141417" stroke="#444" stroke-width=".6"/>
  <path d="M-60,-84 L60,-84" stroke="rgba(0,0,0,.18)" stroke-width="1"/>
  <text x="-33" y="-55" text-anchor="middle" font-family="${FONT}" font-weight="800" font-size="5.6" fill="#3c3d42" letter-spacing="1">CHEVROLET</text>
  <text x="38" y="-55" text-anchor="middle" font-family="${FONT}" font-weight="800" font-size="5.6" fill="#3c3d42" letter-spacing="1">ALTO</text>
  <circle cx="0" cy="-57" r="4.2" fill="#18191c"/><circle cx="-1" cy="-58.2" r="1.4" fill="#6b6e78"/>
  <g filter="url(#${u}glow)">${both(lamp)}</g>
  <path d="M-75,-46 L75,-46 C77,-46 78,-44 78,-41 L77,-20 C77,-15 74,-12 69,-12 L-69,-12 C-74,-12 -77,-15 -77,-20 L-78,-41 C-78,-44 -77,-46 -75,-46 Z" fill="#26272b"/>
  <path d="M-75,-46 L75,-46 L76,-40 L-76,-40 Z" fill="#3a3b40"/>
  <path d="M-66,-16 L66,-16" stroke="#1a1a1d" stroke-width="2"/>
  ${plate ? `<rect x="-25" y="-36" width="50" height="15" rx="1.5" fill="#f2f2ec" stroke="#9a9a92" stroke-width=".7"/>
  <text x="0" y="-24.6" text-anchor="middle" font-family="${FONT}" font-weight="800" font-size="10" fill="#141414" letter-spacing=".3">${plate}</text>` : ''}`;
}

// ---------------------------------------------------------------- FERRARI LaFERRARI (rojo)
function ferrari(u, o) {
  const red = '#c4161c', dk = '#7e0b10';
  const haunch = s => `M${s * 72},-12 L${s * 98},-14 C${s * 102},-30 ${s * 102},-46 ${s * 99},-58 C${s * 97},-68 ${s * 92},-76 ${s * 84},-78 C${s * 76},-79 ${s * 70},-75 ${s * 66},-68 C${s * 61},-58 ${s * 60},-44 ${s * 63},-30 Z`;
  return `${tires(66, 31, 32)}
  <path d="M-26,-78 L26,-78 L20,-104 C19,-108 16,-110 12,-110 L-12,-110 C-16,-110 -19,-108 -20,-104 Z" fill="${red}"/>
  <path d="M-22,-80 L22,-80 L17,-100 C16,-103 14,-104 11,-104 L-11,-104 C-14,-104 -16,-103 -17,-100 Z" fill="url(#${u}gl)"/>
  <path d="M-11,-104 L11,-104 L12,-110 L-12,-110 Z" fill="#fff" opacity=".15"/>
  ${both(s => `<path d="M${s * 26},-78 L${s * 66},-74 L${s * 62},-70 L${s * 24},-74 Z" fill="#5c070b"/>`)}
  ${both(s => `<path d="M${s * 30},-96 q${s * 10},-3 ${s * 12},3 q-2,4 ${s * -12},3 Z" fill="${red}" stroke="#5c070b" stroke-width=".8"/>`)}
  <rect x="-66" y="-72" width="132" height="44" fill="url(#${u}mesh)"/>
  <path d="M-70,-74 C-40,-80 40,-80 70,-74 L70,-67 C40,-72 -40,-72 -70,-67 Z" fill="${red}"/><path d="M-70,-74 C-40,-80 40,-80 70,-74 L70,-67 C40,-72 -40,-72 -70,-67 Z" fill="url(#${u}sh)"/>
  ${both(s => solid(u, haunch(s), red, 'rgba(255,255,255,.28)', .9))}
  ${both(s => `<path d="M${s * 70},-30 C${s * 68},-48 ${s * 72},-62 ${s * 82},-70" stroke="${dk}" stroke-width="1.6" fill="none"/>`)}
  <path d="M-82,-28 L82,-28 L76,-10 L-76,-10 Z" fill="#121214"/>
  ${[-58, -36, -14, 14, 36, 58].map(x => `<path d="M${x},-26 L${x * 1.04},-4" stroke="#26272c" stroke-width="2.2"/>`).join('')}
  ${both(s => `<rect x="${s > 0 ? 24 : -40}" y="-27" width="16" height="2.2" rx="1" fill="#d11a24"/>`)}
  ${both(s => [52, 64].map(x => `<circle cx="${s * x}" cy="-18" r="5.2" fill="url(#${u}cr)"/><circle cx="${s * x}" cy="-18" r="3.4" fill="#1a1715"/>`).join(''))}
  <path d="M-8,-72 L8,-72 L7,-16 C7,-12 4,-10 0,-10 C-4,-10 -7,-12 -7,-16 Z" fill="${red}"/><path d="M-8,-72 L8,-72 L7,-16 C7,-12 4,-10 0,-10 C-4,-10 -7,-12 -7,-16 Z" fill="url(#${u}side)"/>
  <path d="M-4,-56 L4,-56 L4,-48 C4,-45 2,-43 0,-42 C-2,-43 -4,-45 -4,-48 Z" fill="#f6c51b" stroke="#8a6a00" stroke-width=".5"/>
  <rect x="-4" y="-56" width="2.67" height="1.4" fill="#1d9a3a"/><rect x="-1.33" y="-56" width="2.67" height="1.4" fill="#fff"/><rect x="1.33" y="-56" width="2.67" height="1.4" fill="#d61f26"/>
  <path d="M-1.5,-46 C-1.5,-49 0,-52 1.6,-52.5 L1,-50 L1.8,-47.5 Z" fill="#111"/>
  <g filter="url(#${u}glow)"><rect x="-3" y="-21" width="6" height="4" rx="1" fill="#ff3a44"/>
  ${both(s => `<circle cx="${s * 86}" cy="-66" r="9.6" fill="${dk}"/><circle cx="${s * 86}" cy="-66" r="7.6" fill="#161212"/><circle cx="${s * 86}" cy="-66" r="5.8" fill="url(#${u}lamp)"/>`)}</g>`;
}

// ---------------------------------------------------------------- LAMBORGHINI HURACÁN NEÓN (arcoíris)
function lamboNeon(u, o) {
  const rb = `url(#${u}rb)`, ol = '#111', ow = 1.6;
  return `${tires(62, 32, 31)}
  <path d="M-30,-102 L30,-102 L24,-116 L-24,-116 Z" fill="${rb}" stroke="${ol}" stroke-width="${ow}" stroke-linejoin="round"/>
  <path d="M-40,-84 L40,-84 L31,-102 L-31,-102 Z" fill="#101317" stroke="${ol}" stroke-width="${ow}" stroke-linejoin="round"/>
  ${[-93, -89, -85].map(y => `<path d="M${-34 + (y + 93) * -.4},${y} L${34 - (y + 93) * -.4},${y}" stroke="#2c3038" stroke-width="1.6"/>`).join('')}
  ${both(s => `<path d="M${s * 40},-84 L${s * 31},-102 C${s * 40},-102 ${s * 58},-98 ${s * 70},-90 L${s * 78},-84 Z" fill="${rb}" stroke="${ol}" stroke-width="${ow}" stroke-linejoin="round"/><path d="M${s * 40},-84 L${s * 31},-102 C${s * 40},-102 ${s * 58},-98 ${s * 70},-90 L${s * 78},-84 Z" fill="url(#${u}sh)"/>`)}
  ${both(s => `<path d="M${s * 34},-106 q${s * 12},-3 ${s * 13},3 q-1,4 ${s * -13},3 Z" fill="${rb}" stroke="${ol}" stroke-width="1.2"/>`)}
  <path d="M-94,-62 C-92,-72 -86,-80 -76,-84 L76,-84 C86,-80 92,-72 94,-62 Z" fill="${rb}" stroke="${ol}" stroke-width="${ow}" stroke-linejoin="round"/>
  <path d="M-94,-62 C-92,-72 -86,-80 -76,-84 L76,-84 C86,-80 92,-72 94,-62 Z" fill="url(#${u}sh)"/>
  <text x="0" y="-70" text-anchor="middle" font-family="${FONT}" font-weight="800" font-size="6.4" fill="#f2992a" letter-spacing="1.6">LAMBORGHINI</text>
  <rect x="-93" y="-62" width="186" height="24" fill="url(#${u}hex)" stroke="${ol}" stroke-width="${ow}"/>
  <g filter="url(#${u}glow)">${both(s => `<path d="M${s * 92},-60 L${s * 40},-60" stroke="#ff2a3a" stroke-width="2.2"/>
     <path d="M${s * 90},-58 L${s * 74},-58 L${s * 68},-52 L${s * 74},-46 L${s * 90},-46" fill="none" stroke="#ff2a3a" stroke-width="2.6" stroke-linejoin="round"/>`)}</g>
  ${both(s => [13, 27].map(x => `<circle cx="${s * x}" cy="-45" r="6" fill="url(#${u}cr)"/><circle cx="${s * x}" cy="-45" r="4.2" fill="#121212"/>`).join(''))}
  <path d="M-97,-38 L97,-38 L95,-16 C94,-13 91,-12 88,-12 L-88,-12 C-91,-12 -94,-13 -95,-16 Z" fill="${rb}" stroke="${ol}" stroke-width="${ow}" stroke-linejoin="round"/>
  <path d="M-97,-38 L97,-38 L95,-16 C94,-13 91,-12 88,-12 L-88,-12 C-91,-12 -94,-13 -95,-16 Z" fill="url(#${u}sh)"/>
  <path d="M-58,-34 L58,-34 L52,-12 L-52,-12 Z" fill="#0f1114" stroke="${ol}" stroke-width="1.2"/>
  ${[-36, -18, 0, 18, 36].map(x => `<path d="M${x},-32 L${x},-13" stroke="#2a2d33" stroke-width="2"/>`).join('')}
  <path d="M-94,-17 L-60,-15 M94,-17 L60,-15" stroke="#ff8a1f" stroke-width="3" stroke-linecap="round"/>
  <path d="M-80,-24 L-62,-22 M80,-24 L62,-22" stroke="#ff2bd6" stroke-width="2" stroke-linecap="round"/>`;
}

// ---------------------------------------------------------------- LAMBORGHINI AVENTADOR ROADSTER (plata)
function lambo(u, o) {
  const sv = '#c2c6cd', dk = '#7d828b';
  const Y = (x, s) => `<path d="M${s * x},-54 L${s * (x + 9)},-61 M${s * x},-54 L${s * (x + 9)},-47 M${s * x},-54 L${s * (x - 8)},-54" stroke="#ff2a3a" stroke-width="2.6" stroke-linecap="round" fill="none"/>`;
  return `${tires(66, 32, 32)}
  <path d="M-50,-104 L50,-104" stroke="#18191d" stroke-width="3" stroke-linecap="round"/>
  ${both(s => `<rect x="${s > 0 ? 12 : -44}" y="-100" width="32" height="26" rx="7" fill="${sv}"/><rect x="${s > 0 ? 12 : -44}" y="-100" width="32" height="26" rx="7" fill="url(#${u}sh)"/>
     <rect x="${s * 28 - 8}" y="-104" width="16" height="9" rx="4" fill="#c9ab7e"/>`)}
  <path d="M-12,-96 L12,-96 L9,-78 L-9,-78 Z" fill="#1a1612"/>
  ${both(s => `<path d="M${s * 58},-96 q${s * 12},-3 ${s * 13},4 q-1,5 ${s * -13},4 Z" fill="${sv}" stroke="${dk}" stroke-width=".8"/>`)}
  <path d="M-92,-66 C-88,-74 -80,-78 -66,-80 L66,-80 C80,-78 88,-74 92,-66 Z" fill="${sv}"/><path d="M-92,-66 C-88,-74 -80,-78 -66,-80 L66,-80 C80,-78 88,-74 92,-66 Z" fill="url(#${u}sh)" stroke="rgba(255,255,255,.4)" stroke-width=".8"/>
  <path d="M-44,-79 L44,-79 L38,-69 L-38,-69 Z" fill="#141519"/>
  ${[-26, 0, 26].map(x => `<path d="M${x},-79 L${x * .92},-69 M${x - 6},-79 L${x * .92},-73 L${x + 6},-79" stroke="${sv}" stroke-width="2" fill="none"/>`).join('')}
  <path d="M-84,-66 L84,-66 L80,-30 L-80,-30 Z" fill="url(#${u}hex)"/>
  ${both(s => solid(u, `M${s * 100},-16 C${s * 102},-34 ${s * 100},-54 ${s * 92},-66 L${s * 84},-66 C${s * 86},-56 ${s * 86},-46 ${s * 82},-36 L${s * 74},-14 Z`, sv, 'rgba(255,255,255,.4)', .8))}
  ${both(s => `<path d="M${s * 92},-62 L${s * 46},-62 L${s * 44},-46 L${s * 90},-46 Z" fill="#0a0a0c" stroke="#2c2e34" stroke-width=".8"/>`)}
  <g filter="url(#${u}glow)">${both(s => Y(56, s) + Y(76, s))}</g>
  <path d="M-80,-30 L80,-30 L74,-10 L-74,-10 Z" fill="#111215"/>
  ${[-54, -30, 30, 54].map(x => `<path d="M${x},-28 L${x * 1.05},-6" stroke="#2a2b31" stroke-width="2.4"/>`).join('')}
  <path d="M-17,-44 L17,-44 L22,-34 L17,-24 L-17,-24 L-22,-34 Z" fill="url(#${u}cr)"/>
  <path d="M-14,-41 L14,-41 L18,-34 L14,-27 L-14,-27 L-18,-34 Z" fill="#141210"/>
  ${[-8, 0, 8].map(x => `<circle cx="${x}" cy="-34" r="3.6" fill="#2a2522" stroke="#8a8f98" stroke-width="1"/>`).join('')}
  <path d="M-80,-31 L80,-31" stroke="${dk}" stroke-width="1.4"/>`;
}

// ---------------------------------------------------------------- MAZDA CX-3 (Soul Red)
function mazda(u, o) {
  const red = '#b0131c', dk = '#6e0a10', blk = '#1c1d21';
  const shell = `M-84,-34 L84,-34 L86,-80 C85,-98 80,-118 70,-132 C66,-137 60,-140 52,-140 L-52,-140 C-60,-140 -66,-137 -70,-132 C-80,-118 -85,-98 -86,-80 Z`;
  return `${tires(56, 27, 32)}
  ${both(s => `<path d="M${s * 86},-106 q${s * 11},-2 ${s * 11},5 q0,6 ${s * -11},5 Z" fill="${red}" stroke="${dk}" stroke-width=".8"/>`)}
  ${solid(u, shell, red, 'rgba(255,255,255,.28)', .9)}
  <path d="M-60,-88 L60,-88 C64,-88 66,-90 65,-94 C62,-108 58,-120 52,-128 C50,-131 47,-132 43,-132 L-43,-132 C-47,-132 -50,-131 -52,-128 C-58,-120 -62,-108 -65,-94 C-66,-90 -64,-88 -60,-88 Z" fill="${blk}"/>
  <path d="M-55,-91 L55,-91 C58,-91 59,-92.5 58.5,-95 C56,-107 52,-117 47,-124 C46,-125.6 44,-126.4 41,-126.4 L-41,-126.4 C-44,-126.4 -46,-125.6 -47,-124 C-52,-117 -56,-107 -58.5,-95 C-59,-92.5 -58,-91 -55,-91 Z" fill="url(#${u}gl)"/>
  <path d="M-30,-93 L-8,-124" stroke="rgba(255,255,255,.07)" stroke-width="10"/>
  <path d="M-44,-134 L44,-134 C48,-134 50,-136 50,-138 L-50,-138 C-50,-136 -48,-134 -44,-134 Z" fill="${dk}"/>
  <g filter="url(#${u}glow)"><rect x="-12" y="-137.6" width="24" height="2" rx="1" fill="#ff2a3a"/></g>
  <path d="M10,-92 L-38,-98" stroke="#050506" stroke-width="2.2" stroke-linecap="round"/><circle cx="10" cy="-92" r="2" fill="#111"/>
  <path d="M-84,-86 C-50,-82 50,-82 84,-86" stroke="${dk}" stroke-width="1" fill="none" opacity=".7"/>
  ${both(s => `<path d="M${s * 87},-84 C${s * 80},-80 ${s * 62},-74 ${s * 42},-72 L${s * 40},-68 C${s * 60},-68 ${s * 78},-70 ${s * 86},-72 Z" fill="#3a0306"/>`)}
  <g filter="url(#${u}glow)">${both(s => `<path d="M${s * 86},-82 C${s * 78},-78 ${s * 62},-74 ${s * 44},-72" stroke="#ff2a3a" stroke-width="2" fill="none"/>
     <circle cx="${s * 72}" cy="-75" r="3.4" fill="none" stroke="#ff4a55" stroke-width="1.8"/><circle cx="${s * 60}" cy="-72.6" r="2.8" fill="none" stroke="#ff4a55" stroke-width="1.6"/>`)}</g>
  <ellipse cx="0" cy="-70" rx="9.5" ry="6.6" fill="none" stroke="url(#${u}cr)" stroke-width="1.8"/>
  <path d="M-6.4,-66.4 C-4,-71 -2,-72.5 0,-69 C2,-72.5 4,-71 6.4,-66.4" stroke="url(#${u}cr)" stroke-width="1.5" fill="none" stroke-linecap="round"/>
  <text x="-50" y="-60" text-anchor="middle" font-family="${FONT}" font-style="italic" font-weight="700" font-size="6" fill="#e6e8ec">CX-3</text>
  <text x="0" y="-50" text-anchor="middle" font-family="${FONT}" font-weight="600" font-size="6.6" fill="#f4f4f6" letter-spacing="1.8">MAZDA</text>
  <path d="M-86,-34 L86,-34 L86,-44 L-86,-44 Z" fill="${red}"/><path d="M-86,-44 L86,-44" stroke="${dk}" stroke-width="1.2"/>
  <path d="M-88,-34 L88,-34 L86,-16 C86,-13 84,-12 81,-12 L-81,-12 C-84,-12 -86,-13 -86,-16 Z" fill="${blk}"/>
  ${both(s => `<rect x="${s > 0 ? 66 : -80}" y="-31" width="14" height="2.6" rx="1.2" fill="#c11420"/>`)}
  ${both(s => `<ellipse cx="${s * 62}" cy="-17" rx="5" ry="3.6" fill="url(#${u}cr)"/><ellipse cx="${s * 62}" cy="-17" rx="3.4" ry="2.2" fill="#121212"/>`)}`;
}

// ---------------------------------------------------------------- KIA SPORTAGE 2ª gen (gris oliva)
function kia(u, o) {
  const b = '#5b5b52', dk = '#38382f';
  const shell = `M-90,-44 L90,-44 L91,-98 C90,-120 86,-140 78,-152 C75,-157 70,-158 64,-158 L-64,-158 C-70,-158 -75,-157 -78,-152 C-86,-140 -90,-120 -91,-98 Z`;
  return `${tires(58, 28, 34)}
  ${both(s => `<path d="M${s * 90},-118 q${s * 12},-2 ${s * 12},6 q0,6 ${s * -12},6 Z" fill="${b}" stroke="${dk}" stroke-width=".8"/>`)}
  ${solid(u, shell, b, 'rgba(255,255,255,.25)', .9)}
  <path d="M-64,-158 L64,-158 L66,-170 C66,-172 64,-173 62,-173 L-62,-173 C-64,-173 -66,-172 -66,-170 Z" fill="#6d6d63"/>
  ${both(s => `<path d="M${s * 54},-172 L${s * 54},-160" stroke="#1d1d1a" stroke-width="3.2" stroke-linecap="round"/><path d="M${s * 54},-171 L${s * 40},-171" stroke="#1d1d1a" stroke-width="2.2"/>`)}
  <path d="M-62,-100 L62,-100 C65,-100 67,-102 67,-105 L64,-144 C64,-148 61,-150 57,-150 L-57,-150 C-61,-150 -64,-148 -64,-144 L-67,-105 C-67,-102 -65,-100 -62,-100 Z" fill="#141511"/>
  <path d="M-59,-103 L59,-103 C61,-103 62.5,-104.5 62.5,-107 L60,-142 C60,-144.5 58,-146 55,-146 L-55,-146 C-58,-146 -60,-144.5 -60,-142 L-62.5,-107 C-62.5,-104.5 -61,-103 -59,-103 Z" fill="url(#${u}gl)"/>
  ${[-30, 0, 30].map(x => `<rect x="${x - 11}" y="-122" width="22" height="13" rx="5" fill="#1d2230" opacity=".7"/>`).join('')}
  <path d="M-36,-105 L-12,-144" stroke="rgba(255,255,255,.06)" stroke-width="11"/>
  <path d="M-62,-152 L62,-152 C63,-155 61,-157 58,-157 L-58,-157 C-61,-157 -63,-155 -62,-152 Z" fill="${dk}"/>
  <g filter="url(#${u}glow)"><rect x="-16" y="-156" width="32" height="3" rx="1.5" fill="#ff3340"/></g>
  <path d="M6,-104 L-34,-106" stroke="#050506" stroke-width="2.4" stroke-linecap="round"/><circle cx="6" cy="-104" r="2.4" fill="#111"/>
  <path d="M-70,-98 L70,-98" stroke="${dk}" stroke-width="1.2"/>
  ${both(s => `<path d="M${s * 91},-98 C${s * 91},-110 ${s * 86},-112 ${s * 80},-110 L${s * 70},-104 L${s * 70},-56 C${s * 70},-52 ${s * 73},-50 ${s * 77},-50 L${s * 91},-50 Z" fill="#9c1016" stroke="#3a0608" stroke-width="1"/>`)}
  <g filter="url(#${u}glow)">${both(s => `<path d="M${s * 89},-96 C${s * 89},-104 ${s * 86},-106 ${s * 81},-104 L${s * 73},-100 L${s * 73},-76 L${s * 89},-76 Z" fill="#ff3340" opacity=".9"/>`)}</g>
  ${both(s => `<rect x="${s > 0 ? 74 : -88}" y="-73" width="7" height="8" rx="1" fill="#e2701e"/><rect x="${s > 0 ? 81 : -81}" y="-73" width="7" height="8" rx="1" fill="#e9ecef"/>`)}
  <rect x="-30" y="-74" width="60" height="16" rx="2" fill="#24241f"/>
  <path d="M-48,-79 C-20,-81 20,-81 48,-79 L46,-76 C20,-78 -20,-78 -46,-76 Z" fill="url(#${u}cr)"/>
  <ellipse cx="0" cy="-85" rx="12" ry="5.6" fill="#f2f3f5" stroke="url(#${u}cr)" stroke-width="1.4"/>
  <text x="0" y="-82.6" text-anchor="middle" font-family="${FONT}" font-weight="900" font-size="6.4" fill="#2a2a2a" letter-spacing=".6">KIA</text>
  <path d="M-92,-44 L92,-44 L92,-24 C92,-18 88,-14 82,-14 L-82,-14 C-88,-14 -92,-18 -92,-24 Z" fill="${b}"/>
  <path d="M-92,-44 L92,-44 L92,-24 C92,-18 88,-14 82,-14 L-82,-14 C-88,-14 -92,-18 -92,-24 Z" fill="url(#${u}sh)"/>
  <path d="M-70,-44 L70,-44 L68,-36 L-68,-36 Z" fill="${dk}"/>
  <path d="M-80,-22 L80,-22 L78,-14 L-78,-14 Z" fill="#26261f"/>
  ${both(s => `<ellipse cx="${s * 64}" cy="-18" rx="7" ry="3.4" fill="url(#${u}cr)"/><ellipse cx="${s * 64}" cy="-18" rx="5" ry="2" fill="#111"/>`)}`;
}

// ---------------------------------------------------------------- PREDETERMINADO (crossover blanco)
function predet(u, o) {
  const w = '#f1f2f3', blk = '#1b1c20';
  const shell = `M-86,-40 L86,-40 L87,-92 C86,-114 82,-132 74,-144 C70,-149 65,-151 58,-151 L-58,-151 C-65,-151 -70,-149 -74,-144 C-82,-132 -86,-114 -87,-92 Z`;
  return `${tires(56, 27, 32)}
  ${both(s => `<path d="M${s * 87},-112 q${s * 11},-2 ${s * 11},5 q0,6 ${s * -11},5 Z" fill="${w}" stroke="#b8bcc2" stroke-width=".8"/><path d="M${s * 87},-104 l${s * 9},-1" stroke="#222" stroke-width="2"/>`)}
  ${solid(u, shell, w, 'rgba(0,0,0,.22)', .8)}
  <path d="M-58,-151 L58,-151 L60,-160 C60,-162 58,-163 56,-163 L-56,-163 C-58,-163 -60,-162 -60,-160 Z" fill="#fafbfc"/>
  ${both(s => `<path d="M${s * 50},-162 L${s * 52},-152" stroke="${blk}" stroke-width="3" stroke-linecap="round"/>`)}
  <path d="M-70,-94 L70,-94 C74,-94 76,-97 75,-101 C72,-116 68,-130 60,-139 C58,-141 55,-142 51,-142 L-51,-142 C-55,-142 -58,-141 -60,-139 C-68,-130 -72,-116 -75,-101 C-76,-97 -74,-94 -70,-94 Z" fill="${blk}"/>
  <path d="M-62,-98 L62,-98 C65,-98 66,-100 65.4,-103 C63,-115 59,-126 53,-133 C52,-134.6 50,-135.4 47,-135.4 L-47,-135.4 C-50,-135.4 -52,-134.6 -53,-133 C-59,-126 -63,-115 -65.4,-103 C-66,-100 -65,-98 -62,-98 Z" fill="url(#${u}gl)"/>
  <path d="M-34,-100 L-10,-133" stroke="rgba(255,255,255,.07)" stroke-width="10"/>
  <path d="M-52,-144 L52,-144 C55,-144 57,-146 57,-148 L-57,-148 C-57,-146 -55,-144 -52,-144 Z" fill="#dfe1e4"/>
  <g filter="url(#${u}glow)"><rect x="-14" y="-147.4" width="28" height="2.2" rx="1" fill="#ff2a3a"/></g>
  <path d="M8,-99 L-34,-103" stroke="#050506" stroke-width="2.2" stroke-linecap="round"/><circle cx="8" cy="-99" r="2.2" fill="#111"/>
  ${both(s => `<path d="M${s * 88},-70 L${s * 88},-96 C${s * 86},-108 ${s * 80},-116 ${s * 74},-114 L${s * 66},-90 C${s * 64},-84 ${s * 66},-78 ${s * 72},-76 Z" fill="#7d0d1a" stroke="#3b050b" stroke-width="1"/>`)}
  <g filter="url(#${u}glow)">${both(s => `<path d="M${s * 85},-74 L${s * 85},-95 C${s * 83},-104 ${s * 79},-109 ${s * 75},-108 L${s * 69},-90" stroke="#ff2a3a" stroke-width="2.2" fill="none" stroke-linecap="round"/>`)}</g>
  <path d="M-66,-86 C-30,-83 30,-83 66,-86" stroke="rgba(0,0,0,.18)" stroke-width="1" fill="none"/>
  <rect x="-10" y="-80" width="20" height="4" rx="2" fill="#2a2b30"/>
  <rect x="-26" y="-68" width="52" height="16" rx="2" fill="#e6e8ea" stroke="#c4c8cd" stroke-width=".8"/>
  <path d="M-88,-40 L88,-40 L88,-22 C88,-16 84,-12 78,-12 L-78,-12 C-84,-12 -88,-16 -88,-22 Z" fill="${w}"/>
  <path d="M-88,-40 L88,-40 L88,-22 C88,-16 84,-12 78,-12 L-78,-12 C-84,-12 -88,-16 -88,-22 Z" fill="url(#${u}sh)"/>
  <path d="M-74,-24 L74,-24 L70,-12 L-70,-12 Z" fill="#2a2b30"/>
  <path d="M-40,-20 L40,-20 L38,-14 L-38,-14 Z" fill="#a9adb3"/>
  ${both(s => `<rect x="${s > 0 ? 74 : -84}" y="-36" width="10" height="3" rx="1.4" fill="#c11420"/>`)}`;
}

const CARS2 = {
  alto:       { name: 'Chevrolet Alto', file: 'alto',           w: 152, h: 146, draw: alto },
  ferrari:    { name: 'Ferrari',        file: 'ferrari',        w: 200, h: 110, draw: ferrari },
  lambo_neon: { name: 'Lambo Neón',     file: 'lambo_neon',     w: 196, h: 116, draw: lamboNeon,
    defs: u => `<linearGradient id="${u}rb" gradientUnits="userSpaceOnUse" x1="-98" x2="98" y1="0" y2="0">
      <stop offset="0" stop-color="#ff7a1a"/><stop offset=".14" stop-color="#ffd21f"/><stop offset=".3" stop-color="#5dff5a"/>
      <stop offset=".44" stop-color="#1ee3ff"/><stop offset=".56" stop-color="#5a5cff"/><stop offset=".68" stop-color="#c22bff"/>
      <stop offset=".82" stop-color="#ff2b9c"/><stop offset="1" stop-color="#ff5a2a"/></linearGradient>` },
  lambo:      { name: 'Lambo Roadster', file: 'lambo',          w: 202, h: 106, draw: lambo },
  mazda:      { name: 'Mazda CX-3',     file: 'mazda',          w: 178, h: 140, draw: mazda },
  kia:        { name: 'Kia Sportage',   file: 'kia_sportage',   w: 186, h: 173, draw: kia },
  predet:     { name: 'Predeterminado', file: 'predeterminado', w: 178, h: 163, draw: predet },
};

function carSVG2(key, opts = {}) {
  const c = CARS2[key], u = 'k' + (++_u2);
  return wrapCar(c, u, c.draw(u, opts), opts);
}
