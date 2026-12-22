// Puts a caption above each raw screen in build/shots (iPhone) or build/shots-ipad:
// node store/screenshots.mjs <folder with sharp's package.json> [ipad]
import { createRequire } from 'module'
const sharp = createRequire(process.argv[2] + '/package.json')('sharp')
const pad = process.argv[3] === 'ipad', tag = pad ? '-ipad' : ''
const [W, H, pw, y, r] = pad ? [2064, 2752, 1660, 560, 60] : [1320, 2868, 1060, 520, 120]
const ph = Math.round(pw * H / W), x = (W - pw) / 2
const shots = [
  [0, 'Tap an animal,', 'start exploring', '#F2A93B'], [1, 'Meet 44 cute', 'animals', '#4FA9DC'], [5, 'Learn by playing', 'little games', '#6DB65B'],
  [2, 'Splash into', 'ten colors', '#E8707A'], [3, 'Count from', 'one to ten', '#3E9FB8'], [4, 'Find shapes', 'with Pip', '#8E6CC9'],
]
let n = 1
for (const [i, a, b, bg] of shots) {
  const phone = await sharp(`build/shots${tag}/${i}.png`).resize(pw, ph).composite([{ input: Buffer.from(`<svg width="${pw}" height="${ph}"><rect width="${pw}" height="${ph}" rx="${r}"/></svg>`), blend: 'dest-in' }]).png().toBuffer()
  const back = Buffer.from(`<svg width="${W}" height="${H}"><rect width="${W}" height="${H}" fill="${bg}"/><circle cx="${W - 120}" cy="180" r="330" fill="#fff" opacity=".14"/><circle cx="60" cy="470" r="230" fill="#fff" opacity=".12"/>
    <g font-family="Arial Rounded MT Bold" font-size="128" fill="#fff" text-anchor="middle">${pad ? `<text x="${W / 2}" y="330">${a} ${b}</text>` : `<text x="660" y="245">${a}</text><text x="660" y="395">${b}</text>`}</g>
    <rect x="${x - 18}" y="${y - 18}" width="${pw + 36}" height="${ph + 36}" rx="${r + 18}" fill="#fff"/></svg>`)
  await sharp(back).composite([{ input: await sharp(phone).extract({ left: 0, top: 0, width: pw, height: Math.min(ph, H - y) }).toBuffer(), left: x, top: y }]).flatten({ background: bg }).removeAlpha().png().toFile(`store/screenshots${tag}/${n++}.png`)
}
