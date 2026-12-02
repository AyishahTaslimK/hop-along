// node tools/build-art.js
// 1. Writes assets/animals/<id>_1.svg, <id>_2.svg, <id>_sleep.svg (static colours, for flutter_svg).
// 2. Inlines tools/animal-art.js into prototype/index.html between /*ART-BEGIN*/ and /*ART-END*/.
// 3. Writes prototype/animal-sheet.html, a contact sheet of every animal and frame.
const fs = require("fs"), path = require("path");
const root = path.join(__dirname, "..");
const src = fs.readFileSync(path.join(__dirname, "animal-art.js"), "utf8");
const { animalArt, ANIMAL_IDS } = require("./animal-art.js");

const out = path.join(root, "assets", "animals");
fs.mkdirSync(out, { recursive: true });
const wrap = inner => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 120">${inner}</svg>\n`;
for (const id of ANIMAL_IDS) {
  fs.writeFileSync(path.join(out, `${id}_1.svg`), wrap(animalArt(id, 1)));
  fs.writeFileSync(path.join(out, `${id}_2.svg`), wrap(animalArt(id, 2)));
  fs.writeFileSync(path.join(out, `${id}_sleep.svg`), wrap(animalArt(id, 1, { sleep: true })));
}

const protoPath = path.join(root, "prototype", "index.html");
let proto = fs.readFileSync(protoPath, "utf8");
const a = proto.indexOf("/*ART-BEGIN*/"), b = proto.indexOf("/*ART-END*/");
if (a < 0 || b < 0) throw new Error("ART markers missing in prototype/index.html");
proto = proto.slice(0, a) + "/*ART-BEGIN*/\n" + src.replace(/<\/script/gi, "<\\/script") + "\n" + proto.slice(b);
fs.writeFileSync(protoPath, proto);

const cell = (id, f, sleep) => `<figure><svg viewBox="0 0 120 120">${animalArt(id, f, { sleep })}</svg><figcaption>${id} ${sleep ? "sleep" : f}</figcaption></figure>`;
const sheet = `<!doctype html><meta charset="utf-8"><title>Hop Along animals</title>
<style>body{font-family:system-ui;background:#FFF8EC;margin:16px}main{display:grid;grid-template-columns:repeat(6,1fr);gap:8px}
figure{margin:0;background:#FFEFD6;border-radius:16px;padding:4px;text-align:center}svg{width:100%;display:block}figcaption{font-size:11px;color:#6B4E37}</style>
<main>${ANIMAL_IDS.map(id => cell(id, 1) + cell(id, 2) + cell(id, 1, true)).join("")}</main>`;
fs.writeFileSync(path.join(root, "prototype", "animal-sheet.html"), sheet);
console.log(`wrote ${ANIMAL_IDS.length * 3} SVGs, prototype art, contact sheet`);
