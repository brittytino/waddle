// Draws every icon from one penguin: node branding/build.mjs (needs Playwright's Chromium).
import { mkdirSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const { chromium } = createRequire(import.meta.url)('playwright')

// 108 x 108, as Android wants it. Everything that matters is inside the middle circle of 66.
const penguin = `
  <path fill="#1C3157" d="M54 26c17.500 0 27 12.500 27 28 0 6-1 10 2.500 16.500C89.500 81.500 92 94 92 112H16c0-18 2.500-30.500 8.500-41.500C28 64 27 60 27 54c0-15.500 9.500-28 27-28z"/>
  <path fill="#34588F" d="M54 26c17.500 0 27 12.500 27 28 0 6-1 10 2.500 16.500C89.500 81.500 92 94 92 112H54z" opacity=".55"/>
  <path fill="#FFF4E0" d="M54 53.500c3-5.500 8-7.800 12.300-6.600 6 1.700 8.700 7.600 7.700 14.100-.9 5.700-2.500 8 .5 13.500C79.500 84 82 95 82 112H26c0-17 2.500-28 7.500-37.500 3-5.500 1.400-7.800.5-13.500-1-6.500 1.700-12.400 7.700-14.100C46 45.700 51 48 54 53.500z"/>
  <path fill="#D9472F" d="M78.500 40l10.500 1-3 4 4 6.500-9.800-3.500z"/>
  <path fill="#FF6F52" d="M31.200 37.400C36.500 33.700 44.500 31.700 54 31.700s17.500 2 22.800 5.700c1.800 3.300 3 7 3.700 11C73.500 43.700 64.500 41.300 54 41.300s-19.500 2.400-26.500 7.100c.7-4 1.900-7.700 3.700-11z"/>
  <circle cx="43.500" cy="58.500" r="3.900" fill="#10141C"/><circle cx="64.500" cy="58.500" r="3.900" fill="#10141C"/>
  <circle cx="44.900" cy="57.100" r="1.250" fill="#fff"/><circle cx="65.900" cy="57.100" r="1.250" fill="#fff"/>
  <path fill="#E07E14" d="M45.500 66.500h17L54 76.500z"/><path fill="#FF9A2E" d="M54 60.500c4.500 0 8.700 3 9.300 5.400.3 1.300-3.800 3-9.300 3s-9.600-1.700-9.300-3c.6-2.400 4.800-5.400 9.300-5.400z"/>`

// One colour: body with the face, eyes and beak cut out.
const flat = `<path fill-rule="evenodd" fill="#fff" d="M54 26c17.500 0 27 12.500 27 28 0 6-1 10 2.500 16.500C89.500 81.500 92 94 92 112H16c0-18 2.500-30.500 8.500-41.500C28 64 27 60 27 54c0-15.500 9.500-28 27-28z
  M54 53.500C51 48 46 45.700 41.700 46.900 35.700 48.600 33 54.500 34 61c.9 5.700 2.500 8-.5 13.500C28.500 84 26 95 26 112h56c0-17-2.500-28-7.500-37.500-3-5.500-1.400-7.800-.5-13.500 1-6.500-1.700-12.400-7.700-14.100C62 45.700 57 48 54 53.500z"/>
  <circle cx="43.500" cy="59" r="4.200" fill="#fff"/><circle cx="64.500" cy="59" r="4.200" fill="#fff"/><path fill="#fff" d="M45 65h18l-9 10z"/>`

const svg = (inner, { box = '0 0 108 108', back = '', clip = '' } = {}) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${box}">${clip}${back}${inner}</svg>`
const full = `<rect width="108" height="108" fill="#FFD84A"/>`
// The part a launcher shows, for places that do not cut the shape themselves.
const [x, y, s] = [18, 18, 72]
const shaped = (r) => svg(`<g clip-path="url(#c)">${full}${penguin}</g>`, { box: `${x} ${y} ${s} ${s}`, clip: `<clipPath id="c"><rect x="${x}" y="${y}" width="${s}" height="${s}" rx="${r}"/></clipPath>` })
const square = svg(penguin, { box: `${x} ${y} ${s} ${s}`, back: full })

const browser = await chromium.launch()
const page = await browser.newPage()
async function png(source, size, path) {
  await page.setViewportSize({ width: size, height: size })
  await page.setContent(`<style>*{margin:0}svg{display:block;width:${size}px;height:${size}px}</style>${source}`)
  mkdirSync(dirname(resolve(root, path)), { recursive: true })
  await page.screenshot({ path: resolve(root, path), omitBackground: true })
}

const res = 'android/app/src/main/res'
for (const [name, k] of [['mdpi', 1], ['hdpi', 1.5], ['xhdpi', 2], ['xxhdpi', 3], ['xxxhdpi', 4]]) {
  await png(shaped(16), 48 * k, `${res}/mipmap-${name}/ic_launcher.png`)
  await png(svg(penguin), 108 * k, `${res}/drawable-${name}/ic_launcher_foreground.png`)
  await png(svg(flat), 108 * k, `${res}/drawable-${name}/ic_launcher_monochrome.png`)
  await png(svg(flat, { box: '20 24 68 68' }), 24 * k, `${res}/drawable-${name}/ic_notification.png`)
}
writeFileSync(resolve(root, `${res}/mipmap-anydpi-v26/ic_launcher.xml`), `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
    <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>
</adaptive-icon>
`)

const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for (const [pt, scales] of [[20, [1, 2, 3]], [29, [1, 2, 3]], [40, [1, 2, 3]], [50, [1, 2]], [57, [1, 2]], [60, [2, 3]], [72, [1, 2]], [76, [1, 2]], [83.5, [2]], [1024, [1]]])
  for (const k of scales) await png(square, pt * k, `${ios}/Icon-App-${pt}x${pt}@${k}x.png`)
for (const n of [16, 32, 64, 128, 256, 512, 1024]) await png(shaped(16), n, `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_${n}.png`)

await png(square, 512, 'logo.png')
writeFileSync(resolve(root, 'site/public/favicon.svg'), shaped(18))
await png(shaped(18), 48, 'site/public/favicon.png')
await png(square, 180, 'site/public/apple-touch-icon.png')
await png(square, 512, 'site/public/logo.png')
for (const [n, f] of [[192, 'Icon-192'], [512, 'Icon-512']]) await png(shaped(16), n, `web/icons/${f}.png`)
for (const [n, f] of [[192, 'Icon-maskable-192'], [512, 'Icon-maskable-512']]) await png(square, n, `web/icons/${f}.png`)
await png(shaped(18), 32, 'web/favicon.png')
await browser.close()
