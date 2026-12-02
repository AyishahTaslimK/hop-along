// node tools/build-icon.js
// Draws the Hop Along icon (a frog on the warm orange) with no downloads and
// no image library: a small supersampling rasteriser plus a PNG writer.
// Writes:
//   android/app/src/main/res/mipmap-*/ic_launcher.png            (legacy, rounded)
//   android/app/src/main/res/mipmap-*/ic_launcher_foreground.png (adaptive, 108 dp layer)
//   android/app/src/main/res/mipmap-*/ic_launcher_monochrome.png (themed icon)
//   android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
//   android/app/src/main/res/values/ic_launcher_background.xml   (accent token)
//   ios/Runner/Assets.xcassets/AppIcon.appiconset/*.png          (opaque, full bleed)
// Colours are the accent and onAccent tokens in DESIGN.md / lib/core/theme/tokens.dart.
const fs = require("fs"), path = require("path"), zlib = require("zlib");
const root = path.join(__dirname, "..");

const ACCENT = "#FF8A1F"; // tokens light.accent
const GREEN = "#7CC46B", GREEN_EDGE = "#4E9A43"; // frog palette (animal art)
const INK = "#2B1A0E", WHITE = "#FFFFFF", CHEEK = "#FF9E8A";

const rgb = h => [1, 3, 5].map(i => parseInt(h.slice(i, i + 2), 16));

// Frog in a unit box. op "paint" draws a colour; "erase" cuts a hole (monochrome).
const E = (cx, cy, rx, ry) => ({ cx, cy, rx, ry });
const FROG = [
  { s: E(0.30, 0.34, 0.162, 0.162), c: GREEN_EDGE },
  { s: E(0.70, 0.34, 0.162, 0.162), c: GREEN_EDGE },
  { s: E(0.50, 0.58, 0.412, 0.312), c: GREEN_EDGE },
  { s: E(0.30, 0.34, 0.15, 0.15), c: GREEN },
  { s: E(0.70, 0.34, 0.15, 0.15), c: GREEN },
  { s: E(0.50, 0.58, 0.40, 0.30), c: GREEN },
  { s: E(0.30, 0.34, 0.10, 0.10), c: WHITE, hole: true },
  { s: E(0.70, 0.34, 0.10, 0.10), c: WHITE, hole: true },
  { s: E(0.32, 0.355, 0.05, 0.05), c: INK },
  { s: E(0.68, 0.355, 0.05, 0.05), c: INK },
  { s: E(0.24, 0.67, 0.045, 0.045), c: CHEEK },
  { s: E(0.76, 0.67, 0.045, 0.045), c: CHEEK },
  { s: E(0.50, 0.675, 0.17, 0.09), c: INK, hole: true },
  { s: E(0.50, 0.635, 0.19, 0.09), c: GREEN, mouthCover: true },
];

// mode: "color" (frog on transparent), "mono" (black silhouette with holes)
function renderFrog(size, scale, mode) {
  const px = new Float64Array(size * size * 4); // premultiplied-free RGBA, 0..1
  const SS = 3;
  const inside = (e, x, y) => ((x - e.cx) / e.rx) ** 2 + ((y - e.cy) / e.ry) ** 2 <= 1;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      let r = 0, g = 0, b = 0, a = 0;
      for (let sy = 0; sy < SS; sy++) {
        for (let sx = 0; sx < SS; sx++) {
          // unit coordinates of the frog box, centred in the canvas
          const u = ((x + (sx + 0.5) / SS) / size - 0.5) / scale + 0.5;
          const v = ((y + (sy + 0.5) / SS) / size - 0.5) / scale + 0.5;
          let c = null; // [r,g,b,a]
          for (const f of FROG) {
            if (!inside(f.s, u, v)) continue;
            if (mode === "mono") {
              // body shapes opaque, eyes, pupils, mouth cut out; cheeks and
              // the mouth cover stay as the body.
              if (f.mouthCover) c = [0, 0, 0, 1];
              else if (f.hole) c = [0, 0, 0, 0];
              else if (f.c === INK) c = [0, 0, 0, 1];
              else if (f.c === CHEEK) c = [0, 0, 0, 1];
              else c = [0, 0, 0, 1];
            } else {
              c = [...rgb(f.c), 1];
            }
          }
          if (c) { r += c[0] * c[3]; g += c[1] * c[3]; b += c[2] * c[3]; a += c[3]; }
        }
      }
      const n = SS * SS, i = (y * size + x) * 4;
      if (a > 0) { px[i] = r / a; px[i + 1] = g / a; px[i + 2] = b / a; px[i + 3] = a / n; }
    }
  }
  return px;
}

// Composite frog over a background (colour or null for transparent).
function compose(size, scale, { bg, mode, round }) {
  const frog = renderFrog(size, scale, mode);
  const out = new Uint8Array(size * size * 4);
  const bgc = bg ? rgb(bg) : null;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      const i = (y * size + x) * 4;
      let cover = 1;
      if (round) { // rounded square, radius 22%, 2x2 edge smoothing
        const R = size * 0.22; let hit = 0;
        for (let k = 0; k < 4; k++) {
          const px = x + (k % 2) * 0.5 + 0.25, py = y + (k >> 1) * 0.5 + 0.25;
          const dx = Math.max(R - px, px - (size - R), 0), dy = Math.max(R - py, py - (size - R), 0);
          if (dx * dx + dy * dy <= R * R) hit++;
        }
        cover = hit / 4;
      }
      const fa = frog[i + 3];
      let r, g, b, a;
      if (bgc) {
        r = bgc[0] * (1 - fa) + frog[i] * fa; g = bgc[1] * (1 - fa) + frog[i + 1] * fa;
        b = bgc[2] * (1 - fa) + frog[i + 2] * fa; a = 1;
      } else { r = frog[i]; g = frog[i + 1]; b = frog[i + 2]; a = fa; }
      out[i] = Math.round(r); out[i + 1] = Math.round(g); out[i + 2] = Math.round(b);
      out[i + 3] = Math.round(a * cover * 255);
    }
  }
  return out;
}

// --- PNG writer ---
const CRC = (() => { const t = []; for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; } return t; })();
const crc32 = buf => { let c = 0xffffffff; for (const b of buf) c = CRC[(c ^ b) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
const chunk = (type, data) => {
  const len = Buffer.alloc(4); len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type), data]);
  const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
};
function png(size, rgba, alpha) {
  const ch = alpha ? 4 : 3, raw = Buffer.alloc(size * (size * ch + 1));
  for (let y = 0; y < size; y++) {
    raw[y * (size * ch + 1)] = 0;
    for (let x = 0; x < size; x++) {
      const i = (y * size + x) * 4, o = y * (size * ch + 1) + 1 + x * ch;
      raw[o] = rgba[i]; raw[o + 1] = rgba[i + 1]; raw[o + 2] = rgba[i + 2];
      if (alpha) raw[o + 3] = rgba[i + 3];
    }
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(size, 0); ihdr.writeUInt32BE(size, 4);
  ihdr[8] = 8; ihdr[9] = alpha ? 6 : 2;
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk("IHDR", ihdr), chunk("IDAT", zlib.deflateSync(raw, { level: 9 })), chunk("IEND", Buffer.alloc(0)),
  ]);
}
const write = (p, data) => { fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, data); };

// --- Android ---
const res = path.join(root, "android", "app", "src", "main", "res");
const DENS = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };
for (const [d, k] of Object.entries(DENS)) {
  const dir = path.join(res, `mipmap-${d}`);
  write(path.join(dir, "ic_launcher.png"), png(48 * k, compose(48 * k, 0.78, { bg: ACCENT, round: true }), true));
  // Adaptive layers are 108 dp; the visible mask is the centre 72 dp and the safe zone 66 dp.
  write(path.join(dir, "ic_launcher_foreground.png"), png(108 * k, compose(108 * k, 0.5, { mode: "color" }), true));
  write(path.join(dir, "ic_launcher_monochrome.png"), png(108 * k, compose(108 * k, 0.5, { mode: "mono" }), true));
}
write(path.join(res, "mipmap-anydpi-v26", "ic_launcher.xml"), `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
`);
write(path.join(res, "values", "ic_launcher_background.xml"), `<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">${ACCENT}</color>
</resources>
`);

// --- iOS ---
const set = path.join(root, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset");
const contents = JSON.parse(fs.readFileSync(path.join(set, "Contents.json"), "utf8"));
const done = new Set();
for (const im of contents.images) {
  const px = Math.round(parseFloat(im.size) * parseInt(im.scale));
  if (done.has(im.filename)) continue;
  done.add(im.filename);
  write(path.join(set, im.filename), png(px, compose(px, 0.78, { bg: ACCENT }), false));
}
console.log("icons written");
