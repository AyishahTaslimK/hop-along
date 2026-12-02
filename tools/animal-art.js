/* Hop Along animal art: one source for the prototype and the app's SVG assets.
 * animalArt(id, frame, {sleep}) -> inner SVG markup for viewBox 0 0 120 120.
 * Full-body flat vector animals, 2-frame loops that act out each move.
 * Fixed palette (DESIGN.md: animal art has its own palette); outline #2B1A0E.
 * Ground line is y=108. No CSS variables, so the output works in flutter_svg.
 */
(function (root) {
  const OL = "#2B1A0E", W = 2.6, PINK = "#F7A8B8", BLUSH = "#FF8FA3";
  const S = `stroke="${OL}" stroke-width="${W}" stroke-linejoin="round" stroke-linecap="round"`;
  const sh = (hex, k) => {
    const n = parseInt(hex.slice(1), 16);
    const f = v => Math.max(0, Math.min(255, Math.round(k > 1 ? v + (255 - v) * (k - 1) : v * k)));
    return "#" + [n >> 16, (n >> 8) & 255, n & 255].map(v => f(v).toString(16).padStart(2, "0")).join("");
  };
  const r1 = v => Math.round(v * 10) / 10;
  const C = (x, y, r, c) => `<circle cx="${r1(x)}" cy="${r1(y)}" r="${r1(r)}" fill="${c}" ${S}/>`;
  const Cn = (x, y, r, c, o = 1) => `<circle cx="${r1(x)}" cy="${r1(y)}" r="${r1(r)}" fill="${c}"${o < 1 ? ` opacity="${o}"` : ""}/>`;
  const E = (x, y, rx, ry, c, rot = 0) => `<ellipse cx="${r1(x)}" cy="${r1(y)}" rx="${r1(rx)}" ry="${r1(ry)}" fill="${c}" ${S}${rot ? ` transform="rotate(${rot} ${r1(x)} ${r1(y)})"` : ""}/>`;
  const En = (x, y, rx, ry, c, rot = 0, o = 1) => `<ellipse cx="${r1(x)}" cy="${r1(y)}" rx="${r1(rx)}" ry="${r1(ry)}" fill="${c}"${o < 1 ? ` opacity="${o}"` : ""}${rot ? ` transform="rotate(${rot} ${r1(x)} ${r1(y)})"` : ""}/>`;
  const P = (d, c) => `<path d="${d}" fill="${c}" ${S}/>`;
  const Pn = (d, c, o = 1) => `<path d="${d}" fill="${c}"${o < 1 ? ` opacity="${o}"` : ""}/>`;
  const L = (d, w = W, c = OL, dash) => `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"${dash ? ` stroke-dasharray="${dash}"` : ""}/>`;
  const limb = (d, w, c) => L(d, w + W * 2, OL) + L(d, w, c);
  const pair = fn => fn(-1) + fn(1);
  const poly = (x, y, r, k, pts) => "M" + pts.map(([dx, dy]) => `${r1(x + k * dx * r)} ${r1(y + dy * r)}`).join(" L") + "Z";
  const g = (t, inner) => t ? `<g transform="${t}">${inner}</g>` : inner;
  const shadow = (rx = 32, cx = 60, o = 0.14) => `<ellipse cx="${cx}" cy="111" rx="${rx}" ry="4.5" fill="${OL}" opacity="${o}"/>`;
  const eye = (x, y, sl, r = 3.4, look = 0) => sl
    ? L(`M${r1(x - r)} ${r1(y)} q${r1(r)} ${r1(r * 0.9)} ${r1(2 * r)} 0`)
    : Cn(x + look, y, r, OL) + Cn(x + look + r * 0.38, y - r * 0.42, r * 0.38, "#fff");
  const smile = (x, y, w = 4) => L(`M${r1(x - w)} ${r1(y)} q${r1(w)} ${r1(w * 0.85)} ${r1(2 * w)} 0`);
  const cheeks = (x, y, gap) => En(x - gap, y, 3.4, 2.2, BLUSH, 0, 0.6) + En(x + gap, y, 3.4, 2.2, BLUSH, 0, 0.6);

  /* ---------- mammal head, facing the viewer ---------- */
  function head(o, x, y, r, sl, fr) {
    const c = o.c, d = sh(c, 0.72), lt = o.muzzle || sh(c, 1.45);
    let back = "", s = "";
    switch (o.ears) {
      case "point": back += pair(k => P(poly(x, y, r, k, [[0.95, -0.1], [0.78, -1.3], [0.12, -0.86]]), c) + Pn(poly(x, y, r, k, [[0.78, -0.32], [0.72, -1.02], [0.36, -0.8]]), o.earIn || PINK)); break;
      case "round": back += pair(k => C(x + k * 0.74 * r, y - 0.72 * r, 0.38 * r, c) + Cn(x + k * 0.74 * r, y - 0.72 * r, 0.2 * r, o.earIn || lt)); break;
      case "long": back += pair(k => E(x + k * 0.38 * r, y - 1.45 * r, 0.27 * r, 0.78 * r, c, k * 10) + En(x + k * 0.38 * r, y - 1.42 * r, 0.13 * r, 0.56 * r, PINK, k * 10)); break;
      case "floppy": back += pair(k => E(x + k * 0.98 * r, y + 0.12 * r, 0.33 * r, 0.66 * r, d, -k * 16)); break;
      case "big": back += pair(k => C(x + k * 1.0 * r, y - 0.32 * r, 0.6 * r, c) + Cn(x + k * 1.0 * r, y - 0.32 * r, 0.36 * r, o.earIn || lt)); break;
      case "small": back += pair(k => P(poly(x, y, r, k, [[0.8, -0.35], [0.82, -1.08], [0.3, -0.8]]), c)); break;
    }
    if (o.mane && o.maneHead !== false && o.tail === "tuft") { for (let i = 0; i < 12; i++) { const t = i / 12 * Math.PI * 2; back += C(x + Math.cos(t) * r * 1.12, y + Math.sin(t) * r * 1.12, r * 0.42, o.mane); } back += Cn(x, y, r * 1.2, o.mane); }
    if (o.antlers) back += pair(k => limb(`M${r1(x + k * 0.4 * r)} ${r1(y - 0.85 * r)} L${r1(x + k * 0.75 * r)} ${r1(y - 1.9 * r)} M${r1(x + k * 0.58 * r)} ${r1(y - 1.4 * r)} L${r1(x + k * 1.12 * r)} ${r1(y - 1.62 * r)} M${r1(x + k * 0.7 * r)} ${r1(y - 1.72 * r)} L${r1(x + k * 0.5 * r)} ${r1(y - 2.15 * r)}`, 2.6, "#8A5A30"));
    if (o.ossicones) back += pair(k => limb(`M${r1(x + k * 0.32 * r)} ${r1(y - 0.8 * r)} L${r1(x + k * 0.38 * r)} ${r1(y - 1.5 * r)}`, 3, o.c) + C(x + k * 0.38 * r, y - 1.55 * r, 0.17 * r, "#B5702A"));
    s += o.longHead ? E(x, y + 0.08 * r, r * 0.92, r * 1.06, c) : C(x, y, r, c);
    if (o.forelock) s += P(`M${r1(x - 0.45 * r)} ${r1(y - 0.85 * r)} Q${r1(x)} ${r1(y - 1.45 * r)} ${r1(x + 0.45 * r)} ${r1(y - 0.85 * r)} Q${r1(x)} ${r1(y - 0.55 * r)} ${r1(x - 0.45 * r)} ${r1(y - 0.85 * r)}Z`, o.forelock);
    if (o.headStripes) s += L(`M${r1(x - 0.9 * r)} ${r1(y - 0.15 * r)} q${r1(0.25 * r)} 0 ${r1(0.35 * r)} ${r1(0.2 * r)} M${r1(x + 0.9 * r)} ${r1(y - 0.15 * r)} q${r1(-0.25 * r)} 0 ${r1(-0.35 * r)} ${r1(0.2 * r)} M${r1(x - 0.75 * r)} ${r1(y - 0.55 * r)} q${r1(0.2 * r)} 0 ${r1(0.3 * r)} ${r1(0.2 * r)} M${r1(x + 0.75 * r)} ${r1(y - 0.55 * r)} q${r1(-0.2 * r)} 0 ${r1(-0.3 * r)} ${r1(0.2 * r)}`, 3.2);
    if (o.tabby) s += L(`M${r1(x)} ${r1(y - r)} v${r1(0.3 * r)} M${r1(x - 0.3 * r)} ${r1(y - 0.92 * r)} v${r1(0.24 * r)} M${r1(x + 0.3 * r)} ${r1(y - 0.92 * r)} v${r1(0.24 * r)}`, 2.4, d);
    if (o.facePatch) s += En(x, y + 0.2 * r, r * 0.72, r * 0.68, o.facePatch);
    if (o.eyeBands) s += pair(k => En(x + k * 0.36 * r, y - 0.02 * r, 0.3 * r, 0.17 * r, "#5C4632", k * -12));
    const er = r * 0.2, ey = y - 0.06 * r;
    s += eye(x - 0.36 * r, ey, sl, er) + eye(x + 0.36 * r, ey, sl, er);
    s += cheeks(x, y + 0.3 * r, 0.62 * r);
    const yawn = o.yawn && fr === 2 && !sl;
    const q = v => r1(v);
    switch (o.snout) {
      case "cat":
        s += Pn(`M${q(x - 0.12 * r)} ${q(y + 0.18 * r)} h${q(0.24 * r)} l${q(-0.12 * r)} ${q(0.14 * r)}Z`, PINK) + L(`M${q(x)} ${q(y + 0.32 * r)} q${q(-0.12 * r)} ${q(0.16 * r)} ${q(-0.24 * r)} 0 M${q(x)} ${q(y + 0.32 * r)} q${q(0.12 * r)} ${q(0.16 * r)} ${q(0.24 * r)} 0`, 1.8);
        s += L(`M${q(x - 0.5 * r)} ${q(y + 0.28 * r)} h${q(-0.55 * r)} M${q(x - 0.5 * r)} ${q(y + 0.4 * r)} l${q(-0.5 * r)} ${q(0.14 * r)} M${q(x + 0.5 * r)} ${q(y + 0.28 * r)} h${q(0.55 * r)} M${q(x + 0.5 * r)} ${q(y + 0.4 * r)} l${q(0.5 * r)} ${q(0.14 * r)}`, 1.4);
        break;
      case "muzzle": case "dog":
        s += E(x, y + 0.4 * r, 0.44 * r, 0.32 * r, lt);
        s += En(x, y + 0.27 * r, 0.17 * r, 0.12 * r, OL);
        s += yawn ? E(x, y + 0.58 * r, 0.2 * r, 0.18 * r, "#7A2E2E") : smile(x, y + 0.48 * r, 0.14 * r);
        if (o.snout === "dog" && !sl) s += P(`M${q(x - 0.1 * r)} ${q(y + 0.56 * r)} h${q(0.2 * r)} v${q(0.16 * r)} a${q(0.1 * r)} ${q(0.1 * r)} 0 0 1 ${q(-0.2 * r)} 0Z`, "#E86A7A");
        break;
      case "long":
        s += E(x, y + 0.52 * r, 0.5 * r, 0.36 * r, lt);
        s += Cn(x - 0.17 * r, y + 0.5 * r, 0.07 * r, OL) + Cn(x + 0.17 * r, y + 0.5 * r, 0.07 * r, OL);
        s += smile(x, y + 0.68 * r, 0.12 * r);
        break;
      case "bunny":
        s += Pn(`M${q(x - 0.1 * r)} ${q(y + 0.2 * r)} h${q(0.2 * r)} l${q(-0.1 * r)} ${q(0.12 * r)}Z`, PINK);
        s += L(`M${q(x)} ${q(y + 0.32 * r)} v${q(0.08 * r)} M${q(x)} ${q(y + 0.4 * r)} q${q(-0.12 * r)} ${q(0.1 * r)} ${q(-0.2 * r)} 0 M${q(x)} ${q(y + 0.4 * r)} q${q(0.12 * r)} ${q(0.1 * r)} ${q(0.2 * r)} 0`, 1.8);
        s += `<rect x="${q(x - 0.1 * r)}" y="${q(y + 0.45 * r)}" width="${q(0.2 * r)}" height="${q(0.15 * r)}" rx="1" fill="#fff" stroke="${OL}" stroke-width="1.4"/>`;
        break;
      case "koala":
        s += E(x, y + 0.24 * r, 0.22 * r, 0.3 * r, "#3A2E2A") + smile(x, y + 0.64 * r, 0.12 * r);
        break;
      case "monkey":
        s += Cn(x - 0.07 * r, y + 0.3 * r, 0.05 * r, OL) + Cn(x + 0.07 * r, y + 0.3 * r, 0.05 * r, OL) + smile(x, y + 0.48 * r, 0.2 * r);
        break;
      case "sloth":
        s += En(x, y + 0.28 * r, 0.14 * r, 0.1 * r, OL) + smile(x, y + 0.45 * r, 0.14 * r);
        break;
    }
    return back + s;
  }

  /* ---------- four-legged animals ---------- */
  function quad(o, fr, sl) {
    const c = o.c, d = sh(c, 0.74), belly = o.belly || sh(c, 1.4);
    const bl = o.bl || 26, bh = o.bh || 14, leg = o.leg || 16, lw = o.lw || 8, hr = o.hr || 15;
    const f2 = fr === 2 && !sl;
    const up = f2 && o.jump ? o.jump : 0;
    const bx = o.bx || 54, by = 108 - leg - bh * 0.5 - up;
    const top = by + bh * 0.25, foot = 108 - up - (o.jump && f2 ? 2 : 0);
    const xs = [bx - bl * 0.62, bx - bl * 0.3, bx + bl * 0.36, bx + bl * 0.66];
    const sw = o.jump ? 0 : (f2 ? 6 : -6) * (o.slow ? 0.5 : 1);
    const dxs = o.jump && f2 ? [-10, -10, 10, 10] : [sw * 0.7, -sw * 0.7, -sw * 0.7, sw * 0.7];
    const lp = (x, dx) => `M${r1(x)} ${r1(top)} L${r1(x + dx)} ${r1(foot)}`;
    const hoof = (x, dx) => o.hoof ? L(`M${r1(x + dx * 0.88)} ${r1(foot - 4)} L${r1(x + dx)} ${r1(foot)}`, lw, OL) : "";
    let s = shadow(bl + 8, bx + 4, up ? 0.08 : 0.14);
    s += limb(lp(xs[0], dxs[0]), lw, d) + hoof(xs[0], dxs[0]) + limb(lp(xs[2], dxs[2]), lw, d) + hoof(xs[2], dxs[2]);
    const tx = bx - bl * 0.95, ty = by - bh * 0.2, tc = o.tailC || c;
    switch (o.tail) {
      case "curl": s += limb(`M${r1(tx + 4)} ${r1(ty)} Q${r1(tx - 14)} ${r1(ty - 6)} ${r1(tx - 8)} ${r1(ty - (f2 ? 24 : 20))} Q${r1(tx - 4)} ${r1(ty - 28)} ${r1(tx + 2)} ${r1(ty - 22)}`, 5, tc); break;
      case "wag": s += limb(`M${r1(tx + 4)} ${r1(ty)} Q${r1(tx - 8)} ${r1(ty - 6)} ${r1(tx - (f2 ? 2 : 12))} ${r1(ty - 16)}`, 5, tc); break;
      case "tuft": s += limb(`M${r1(tx + 4)} ${r1(ty)} Q${r1(tx - 14)} ${r1(ty + 6)} ${r1(tx - 12)} ${r1(ty + 18)}`, 3.5, tc) + C(tx - 12, ty + 20, 4.5, o.mane || d); break;
      case "long": s += limb(`M${r1(tx + 4)} ${r1(ty - 2)} Q${r1(tx - 12)} ${r1(ty)} ${r1(tx - (f2 ? 16 : 10))} ${r1(ty + 24)}`, 7, tc); break;
      case "stub": s += C(tx + 2, ty - 2, 4, belly); break;
      case "thin": s += limb(`M${r1(tx + 4)} ${r1(ty)} Q${r1(tx - 6)} ${r1(ty + 2)} ${r1(tx - 8)} ${r1(ty + (f2 ? 10 : 16))}`, 3, tc) + C(tx - 8, ty + (f2 ? 11 : 17), 2.6, OL); break;
    }
    s += E(bx, by, bl, bh, c);
    s += `<clipPath id="b-${o.id}-${fr}${sl ? "s" : ""}"><ellipse cx="${r1(bx)}" cy="${r1(by)}" rx="${bl}" ry="${bh}"/></clipPath><g clip-path="url(#b-${o.id}-${fr}${sl ? "s" : ""})">`;
    s += En(bx + 2, by + bh * 0.62, bl * 0.78, bh * 0.55, belly);
    if (o.spots) [[-0.5, -0.35, 3.4], [0, -0.55, 3], [0.42, -0.25, 3.6], [-0.15, 0.05, 2.6], [-0.75, 0.05, 2.4]].forEach(([dx, dy, rr]) => s += En(bx + dx * bl, by + dy * bh, rr * (o.spotK || 1), rr * 0.8 * (o.spotK || 1), o.spots));
    if (o.stripes) for (let i = -3; i <= 3; i++) s += L(`M${r1(bx + i * bl * 0.24)} ${r1(by - bh)} q2 ${r1(bh * 0.6)} -1 ${r1(bh * 1.1)}`, o.stripeW || 3.6, o.stripes);
    if (o.patch) s += En(bx - bl * 0.35, by - bh * 0.3, bl * 0.3, bh * 0.45, o.patch);
    s += `</g>`;
    s += limb(lp(xs[1], dxs[1]), lw, c) + hoof(xs[1], dxs[1]) + limb(lp(xs[3], dxs[3]), lw, c) + hoof(xs[3], dxs[3]);
    if (o.paws) [[xs[1], dxs[1]], [xs[3], dxs[3]]].forEach(([x, dx]) => s += En(x + dx + 1, foot - 1, lw * 0.7, 2.6, belly));
    let hx = bx + bl * 0.82, hy = by - bh - hr * 0.3;
    if (o.neck) {
      const nl = o.neck + (f2 && o.stretch ? 10 : 0);
      hx = bx + bl * 0.95; hy = by - bh * 0.4 - nl;
      s += limb(`M${r1(bx + bl * 0.55)} ${r1(by - bh * 0.3)} Q${r1(bx + bl * 0.9)} ${r1(by - bh - nl * 0.3)} ${r1(hx)} ${r1(hy + hr * 0.6)}`, o.neckW || 9, c);
      if (o.spots && o.neck > 20) s += En(bx + bl * 0.82, by - bh - nl * 0.15, 2.6, 2.1, o.spots) + En(bx + bl * 0.92, by - bh - nl * 0.5, 2.3, 1.9, o.spots);
      if (o.mane) s += limb(`M${r1(bx + bl * 0.45)} ${r1(by - bh * 0.85)} Q${r1(bx + bl * 0.66)} ${r1(by - bh - nl * 0.45)} ${r1(hx - hr * 0.6)} ${r1(hy + hr * 0.1)}`, 3.6, o.mane);
      if (o.stripes) for (let i = 1; i <= 2; i++) s += L(`M${r1(bx + bl * (0.62 + i * 0.12))} ${r1(by - bh * 0.5 - nl * i * 0.3)} l7 2`, 3, o.stripes);
    }
    s += head(o, hx, hy, hr, sl, fr);
    if (o.snout === "elephant") {
      const tip = f2 ? `Q${r1(hx + hr * 1.7)} ${r1(hy + hr * 1.0)} ${r1(hx + hr * 1.5)} ${r1(hy - hr * 0.2)}` : `Q${r1(hx + hr * 0.2)} ${r1(hy + hr * 2.2)} ${r1(hx + hr * 0.9)} ${r1(hy + hr * 2.6)}`;
      s += pair(k => P(`M${r1(hx + k * 0.28 * hr)} ${r1(hy + 0.45 * hr)} q${r1(k * 0.1 * hr)} ${r1(0.5 * hr)} ${r1(k * 0.35 * hr)} ${r1(0.55 * hr)} q${r1(-k * 0.15 * hr)} ${r1(-0.25 * hr)} ${r1(-k * 0.2 * hr)} ${r1(-0.5 * hr)}Z`, "#FFF8E8"));
      s += limb(`M${r1(hx)} ${r1(hy + 0.25 * hr)} ${tip}`, 8, c);
    }
    return s;
  }

  /* ---------- upright mammals ---------- */
  function upright(o, fr, sl) {
    const c = o.c, d = sh(c, 0.74), belly = o.belly || sh(c, 1.45);
    const f2 = fr === 2 && !sl;
    const up = f2 && o.hop ? o.hop : 0;
    const bx = 60, brx = o.brx || 17, bry = o.bry || 21, hr = o.hr || 16;
    const by = (o.kneel ? 84 : 108 - bry - 8) - up;
    const hx = bx, hy = by - bry - hr * 0.5;
    let s = shadow(brx + 12, 60, up ? 0.07 : 0.14);
    if (o.tail === "roo") s += limb(`M${r1(bx - brx * 0.6)} ${r1(by + bry * 0.5)} Q${r1(bx - brx - 14)} ${r1(by + bry + 2 + up * 0.3)} ${r1(bx - brx - 22)} ${r1(108 - up * 0.4)}`, 9, c);
    if (o.tail === "curly") s += limb(`M${r1(bx - brx * 0.7)} ${r1(by + bry * 0.4)} Q${r1(bx - brx - 18)} ${r1(by + bry)} ${r1(bx - brx - 16)} ${r1(by - 4)} Q${r1(bx - brx - 14)} ${r1(by - 16)} ${r1(bx - brx - 6)} ${r1(by - 12)}`, 4, c);
    if (o.tail === "cotton") s += C(bx - brx * 0.9, by + bry * 0.55, 6, "#FFFFFF");
    const fy = 108 - up - 3, big = o.bigFeet;
    if (o.kneel) {
      s += limb(`M${bx - 8} ${r1(by + bry * 0.6)} L${bx - 10} 103`, 9, d) + E(bx - 9, 105, 10, 4, d);
      s += limb(`M${bx + 8} ${r1(by + bry * 0.6)} Q${bx + 24} ${r1(by + bry * 0.7)} ${bx + 22} 104`, 9, c) + E(bx + 25, 106, 8, 3.6, d);
    } else {
      s += pair(k => {
        const lift = o.climb ? ((f2 ? k < 0 : k > 0) ? 7 : 0) : 0;
        return limb(`M${bx + k * 8} ${r1(by + bry * 0.6)} L${bx + k * 9} ${r1(fy - lift)}`, 9, c) + E(bx + k * (big ? 12 : 10), fy + 1 - lift, big ? 11 : 7, big ? 4.6 : 4, d);
      });
    }
    s += E(bx, by, brx, bry, c);
    s += En(bx, by + bry * 0.18, brx * 0.66, bry * 0.7, belly);
    if (o.pouch) s += L(`M${r1(bx - brx * 0.45)} ${r1(by + bry * 0.3)} q${r1(brx * 0.45)} ${r1(bry * 0.3)} ${r1(brx * 0.9)} 0`, 2, sh(c, 0.6));
    const sx = brx * 0.78, sy = by - bry * 0.5, aw = o.armW || 7;
    const arm = (k, pose) => {
      let ex, ey;
      if (pose === "up") { ex = bx + k * (brx + 4); ey = hy - hr * 1.0; }
      else if (pose === "out") { ex = bx + k * (brx + 14); ey = sy + 2; }
      else if (pose === "hold") { ex = bx + k * 6; ey = by + 2; }
      else { ex = bx + k * (brx + 4); ey = by + bry * 0.35; }
      const mx = bx + k * (brx + (pose === "up" ? 9 : 6)), my = (sy + ey) / 2;
      return limb(`M${r1(bx + k * sx)} ${r1(sy)} Q${r1(mx)} ${r1(my)} ${r1(ex)} ${r1(ey)}`, aw, c) + C(ex, ey, aw * 0.62, o.hands || d);
    };
    const poses = f2 && o.arms2 ? o.arms2 : (o.arms || ["down", "down"]);
    s += head(o, hx, hy, hr, sl, fr);
    s += arm(-1, poses[0]) + arm(1, poses[1]);
    return s;
  }

  /* ---------- birds ---------- */
  function bird(o, fr, sl) {
    const c = o.c, d = sh(c, 0.75), f2 = fr === 2 && !sl;
    const s = shadow(o.shadow || 24, o.sx || 58);
    const beakC = o.beakC || "#F29D38", legC = o.legC || beakC;
    if (o.id === "penguin") {
      let p = pair(k => E(60 + k * 9, 106, 9, 4, legC));
      p += pair(k => E(60 + k * 22, 74, 6, 16, d, k * (f2 ? 32 : 16)));
      p += E(60, 70, 23, 33, c);
      p += En(60, 79, 16, 24, "#FFFFFF");
      p += En(60, 52, 14, 10, "#FFFFFF");
      p += eye(54, 50, sl, 3.4) + eye(66, 50, sl, 3.4) + cheeks(60, 57, 10);
      p += P("M55 57 L65 57 L60 63Z", beakC);
      return s + g(`rotate(${sl ? 0 : (f2 ? 7 : -7)} 60 108)`, p);
    }
    if (o.id === "owl") {
      const look = sl ? 0 : (f2 ? 2.4 : -2.4);
      let p = pair(k => E(60 + k * 8, 106, 6, 3.4, legC));
      p += pair(k => P(poly(60, 42, 20, k, [[0.95, 0.4], [0.9, -0.55], [0.4, 0.1]]), d));
      p += E(60, 72, 23, 33, c);
      p += En(60, 82, 15, 20, "#F6E7C8");
      for (let i = 0; i < 3; i++) p += L(`M54 ${76 + i * 8} l3 3 l3 -3 M60 ${76 + i * 8} l3 3 l3 -3`, 1.8, d);
      p += pair(k => E(60 + k * 21, 72, 7, 17, d, k * -8));
      p += C(51, 52, 9, "#F6E7C8") + C(69, 52, 9, "#F6E7C8");
      p += eye(51, 52, sl, 4.4, look) + eye(69, 52, sl, 4.4, look);
      p += P("M56 60 L64 60 L60 67Z", beakC);
      return s + g(`rotate(${sl ? 0 : (f2 ? 4 : -4)} 60 108)`, p);
    }
    if (o.id === "duck") {
      const lift = f2 ? -8 : 0, lift2 = f2 ? 0 : -8;
      let p = "";
      p += limb(`M54 84 L52 ${101 + lift2}`, 4, legC) + P(`M44 ${106 + lift2} L56 ${106 + lift2} L52 ${101 + lift2}Z`, legC);
      p += P("M32 66 L22 56 L40 62Z", c);
      p += E(54, 72, 24, 15, c);
      p += limb("M70 64 Q74 54 74 46", 10, c);
      p += C(74, 40, 13, c);
      p += limb(`M64 84 L66 ${101 + lift}`, 4, legC) + P(`M62 ${106 + lift} L74 ${106 + lift} L68 ${101 + lift}Z`, legC);
      p += E(52, 70, 13, 8, d, f2 ? -28 : -6);
      p += eye(70, 38, sl, 3) + eye(80, 38, sl, 3) + cheeks(75, 45, 8);
      p += E(85, 45, 9, 4.2, beakC);
      return s + p;
    }
    const bx = 50, by = 54, legTop = by + 10;
    let p = "";
    if (o.oneLeg) {
      p += limb(`M${bx + 2} ${legTop} L${bx + 2} 106`, 3.4, legC) + L(`M${bx - 4} 107 h12`, 3.4, legC);
      p += limb(`M${bx - 2} ${legTop} L${bx + 12} ${legTop + 16} L${bx + 2} ${legTop + 26}`, 3.4, legC);
    } else {
      const st = f2 ? 6 : -6;
      p += limb(`M${bx - 2} ${legTop} L${bx - 2 - st} 106`, 3.4, legC) + L(`M${bx - 8 - st} 107 h10`, 3.4, legC);
      p += limb(`M${bx + 4} ${legTop} L${bx + 4 + st} ${f2 ? 106 : 99}`, 3.4, legC) + L(`M${bx - 1 + st} ${f2 ? 107 : 100} h10`, 3.4, legC);
    }
    p += P(`M${bx - 18} ${by - 2} L${bx - 30} ${by - 8} L${bx - 26} ${by + 4}Z`, d);
    p += E(bx, by, 20, 13, c);
    p += E(bx - 2, by - 2, 12, 7, d, o.oneLeg ? (f2 ? -32 : -12) : -10);
    const hx = 76, hy = o.id === "heron" ? 18 : 20;
    p += limb(`M${bx + 14} ${by - 6} Q${bx + 34} ${by - 18} ${hx - 6} ${hy + 18} Q${hx - 12} ${hy + 8} ${hx - 2} ${hy + 4}`, 6, c);
    if (o.crest) p += limb(`M${hx - 4} ${hy - 7} Q${hx - 14} ${hy - 12} ${hx - 22} ${hy - 8}`, 2.2, OL);
    p += C(hx, hy, 10, c);
    p += eye(hx - 3.5, hy - 1, sl, 2.6) + eye(hx + 4, hy - 1, sl, 2.6) + cheeks(hx, hy + 4, 6);
    if (o.id === "flamingo") p += P(`M${hx + 6} ${hy + 1} L${hx + 18} ${hy + 4} Q${hx + 20} ${hy + 10} ${hx + 14} ${hy + 14} L${hx + 12} ${hy + 8} L${hx + 6} ${hy + 6}Z`, beakC) + Pn(`M${hx + 15} ${hy + 5} Q${hx + 20} ${hy + 8} ${hx + 14} ${hy + 14} L${hx + 12.5} ${hy + 8.5}Z`, OL);
    else p += P(`M${hx + 6} ${hy} L${hx + 26} ${hy + 4} L${hx + 6} ${hy + 6}Z`, beakC);
    return s + g(o.oneLeg ? `rotate(${sl ? 0 : (f2 ? 3 : -2)} ${bx + 2} 106)` : (f2 ? "translate(3 0)" : ""), p);
  }

  /* ---------- the rest, one by one ---------- */
  const OTHERS = {
    frog(o, fr, sl) {
      const c = o.c, d = sh(c, 0.72), f2 = fr === 2 && !sl;
      let p = "";
      if (f2) p += pair(k => limb(`M${60 + k * 18} 92 L${60 + k * 26} 102 L${60 + k * 22} 110`, 7, d) + E(60 + k * 24, 111, 9, 3.4, d));
      else p += pair(k => E(60 + k * 22, 98, 13, 9, d, k * 20) + E(60 + k * 30, 106, 10, 3.6, d));
      p += E(60, 86, 26, 17, c);
      p += En(60, 92, 17, 10, "#E9F7C8");
      p += pair(k => limb(`M${60 + k * 12} 92 L${60 + k * 14} ${f2 ? 78 : 103}`, 5, c) + E(60 + k * 15, f2 ? 76 : 106, 5, 3, d));
      p += pair(k => C(60 + k * 13, 68, 10, c) + C(60 + k * 13, 68, 6.4, "#FFFFFF") + eye(60 + k * 13, 68.5, sl, 3.6));
      p += smile(60, 86, 9) + cheeks(60, 84, 16) + Cn(56, 79, 1.2, OL) + Cn(64, 79, 1.2, OL);
      return shadow(f2 ? 22 : 32, 60, f2 ? 0.07 : 0.14) + g(f2 ? "translate(0 -16)" : "", p);
    },
    grasshopper(o, fr, sl) {
      const c = o.c, d = sh(c, 0.7), f2 = fr === 2 && !sl;
      let p = "";
      p += limb("M66 86 L64 104 M74 86 L77 104", 2.6, d);
      p += limb(f2 ? "M44 80 L28 92 L18 104" : "M44 80 L34 58 L26 104", 4.5, d);
      p += E(54, 82, 26, 9, c);
      p += E(48, 77, 20, 6, d, -6);
      p += limb(f2 ? "M46 82 L30 92 L20 104" : "M46 82 L38 60 L30 104", 5, c);
      p += limb("M60 88 L56 104", 2.6, c);
      p += limb("M84 66 Q90 44 100 36 M88 68 Q100 50 110 46", 1.6, OL);
      p += C(84, 74, 11, c);
      p += eye(80, 72, sl, 2.8) + eye(89, 72, sl, 2.8) + smile(85, 79, 3.6) + cheeks(85, 78, 7);
      return shadow(30, 58, f2 ? 0.07 : 0.14) + g(f2 ? "translate(-6 -16) rotate(-8 58 82)" : "", p);
    },
    butterfly(o, fr, sl) {
      const f2 = fr === 2 && !sl, k = f2 ? 0.5 : 1;
      const w1 = "#B98BE0", w2 = "#8E5CC7", dot = "#FFD25E";
      const wing = side => `<g transform="translate(60 0) scale(${side * k} 1) translate(-60 0)">` +
        P("M60 60 C40 26 14 30 20 54 C24 70 44 70 60 66Z", w1) + Cn(34, 50, 6, dot) + Cn(27, 60, 3, "#FFFFFF") +
        P("M60 68 C40 72 26 92 40 98 C50 102 58 88 60 76Z", w2) + Cn(44, 88, 4, dot) + `</g>`;
      let p = wing(-1) + wing(1);
      p += limb("M60 50 L60 92", 7, "#5B3A7A");
      p += limb("M57 40 Q50 26 44 22 M63 40 Q70 26 76 22", 1.6, OL) + Cn(44, 22, 2.4, OL) + Cn(76, 22, 2.4, OL);
      p += C(60, 44, 8, "#6E4790") + eye(57, 43, sl, 1.9) + eye(63, 43, sl, 1.9);
      return shadow(22, 60) + g("translate(0 4)", p);
    },
    inchworm(o, fr, sl) {
      const c = o.c, d = sh(c, 0.82), f2 = fr === 2 && !sl;
      let p = "";
      const n = 7, pts = [];
      for (let i = 0; i < n; i++) { const t = i / (n - 1); pts.push([f2 ? 34 + t * 52 : 22 + t * 72, f2 ? 100 - Math.sin(t * Math.PI) * 30 : 100]); }
      pts.forEach(([x, y], i) => { if (i < n - 1) p += C(x, y, 9, i % 2 ? c : d); });
      const [hx, hy] = pts[n - 1];
      p += limb(`M${r1(hx - 3)} ${r1(hy - 10)} L${r1(hx - 7)} ${r1(hy - 21)} M${r1(hx + 3)} ${r1(hy - 10)} L${r1(hx + 6)} ${r1(hy - 21)}`, 1.6, OL) + Cn(hx - 7, hy - 22, 2.4, OL) + Cn(hx + 6, hy - 22, 2.4, OL);
      p += C(hx, hy - 2, 11, c) + eye(hx - 4, hy - 4, sl, 2.6) + eye(hx + 4, hy - 4, sl, 2.6) + smile(hx, hy + 2, 3.6) + cheeks(hx, hy + 1, 7);
      return shadow(34, 60) + p;
    },
    turtle(o, fr, sl) {
      const f2 = fr === 2 && !sl, skin = "#9CCB7A", shell = "#6E8F3A", sd = "#4F6B26";
      const hx = f2 ? 102 : 95;
      let p = pair(k => limb(`M${58 + k * 22} 92 L${58 + k * 24 + (f2 ? -k * 4 : k * 2)} 105`, 9, skin));
      p += limb(`M84 88 L${hx - 6} 82`, 9, skin);
      p += P("M18 94 Q18 52 58 52 Q98 52 98 94Z", shell);
      p += Pn("M40 62 L50 56 L64 56 L74 62 L70 76 L46 76Z", sd, 0.5) + L("M46 76 L40 92 M70 76 L76 92 M46 76 L70 76 M40 62 L26 72 M74 62 L90 72", 2, sd);
      p += P("M14 94 Q58 100 102 94 Q58 106 14 94Z", "#C9A24A");
      p += C(hx, 78, 11, skin) + eye(hx - 4, 76, sl, 2.6) + eye(hx + 4, 76, sl, 2.6) + smile(hx, 82, 3.6) + cheeks(hx, 81, 7);
      return shadow(42, 58) + p;
    },
    crocodile(o, fr, sl) {
      const c = o.c, d = sh(c, 0.72), f2 = fr === 2 && !sl;
      let p = pair(k => limb(`M${54 + k * 18} 94 L${54 + k * 18 + (f2 ? k * 8 : -k * 2)} 106`, 7, d));
      p += P("M30 88 Q8 92 2 100 Q14 102 30 98Z", c);
      p += E(52, 92, 28, 10, c);
      p += En(54, 97, 22, 4, "#CFE7A6");
      for (let i = 0; i < 6; i++) p += P(`M${30 + i * 8} 83 l4 -6 l4 6Z`, d);
      p += pair(k => limb(`M${54 + k * 14} 95 L${54 + k * 14 + (f2 ? -k * 6 : k * 4)} 106`, 7, c));
      p += P("M76 84 L112 86 Q116 92 112 98 L76 100Z", c);
      p += L("M82 97 l2 -3 l2 3 l2 -3 l2 3 l2 -3 l2 3 l2 -3 l2 3 l2 -3 l2 3 l2 -3 l2 3", 1.4, "#FFFFFF");
      p += L("M80 92 L113 92", 2);
      p += pair(k => C(84 + k * 6, 80, 5.5, c) + eye(84 + k * 6, 79.5, sl, 2.4));
      p += Cn(108, 88, 1.2, OL);
      return shadow(50, 58) + g(f2 ? "translate(4 0)" : "", p);
    },
    snake(o, fr, sl) {
      const c = o.c, d = sh(c, 0.7), f2 = fr === 2 && !sl;
      const hy = f2 ? 34 : 52;
      const coil = "M22 100 Q22 88 46 88 Q86 88 90 98 Q92 108 60 108 Q30 108 30 100";
      let p = limb(coil, 12, c) + L(coil, 3, d, "2 8");
      const neck = `M84 96 Q76 ${hy + 34} 74 ${hy + 8}`;
      p += limb(neck, 11, c) + L(neck, 3, d, "2 8");
      if (!sl) p += L(`M74 ${hy + 12} v9 l-3 4 M74 ${hy + 21} l3 4`, 1.8, "#E0443E");
      p += E(74, hy + 2, 13, 11, c) + eye(69, hy, sl, 2.8) + eye(79, hy, sl, 2.8) + smile(74, hy + 5, 3.4) + cheeks(74, hy + 5, 8);
      return shadow(38, 58) + p;
    },
    starfish(o, fr, sl) {
      const c = o.c, f2 = fr === 2 && !sl, k = f2 ? 1.1 : 0.96;
      const pts = [];
      for (let i = 0; i < 10; i++) { const a = -Math.PI / 2 + i * Math.PI / 5, r = (i % 2 ? 18 : 44) * k; pts.push([60 + Math.cos(a) * r, 64 + Math.sin(a) * r]); }
      let p = `<path d="M${pts.map(([x, y]) => `${r1(x)} ${r1(y)}`).join(" L")}Z" fill="${c}" stroke="${OL}" stroke-width="3.2" stroke-linejoin="round"/>`;
      [[60, 34], [86, 56], [76, 88], [44, 88], [34, 56], [60, 46], [72, 60], [48, 60]].forEach(([x, y]) => p += Cn(60 + (x - 60) * k, 64 + (y - 64) * k, 2, "#FFE0B8"));
      p += eye(54, 62, sl, 3.2) + eye(66, 62, sl, 3.2) + smile(60, 69, 4.6) + cheeks(60, 68, 10);
      return shadow(30, 60) + g(f2 ? "rotate(-6 60 64)" : "", p);
    },
    octopus(o, fr, sl) {
      const c = o.c, d = sh(c, 0.75), f2 = fr === 2 && !sl;
      let p = "";
      [26, 38, 50, 70, 82, 94].forEach((x, i) => {
        const w = (i % 2 ? 1 : -1) * (f2 ? -1 : 1);
        p += limb(`M${60 + (x - 60) * 0.5} 70 Q${x + w * 8} 88 ${x} 100 Q${x - w * 6} 108 ${x + w * 6} 106`, 8, i < 3 ? d : c);
      });
      p += E(60, 52, 27, 26, c);
      p += En(50, 40, 5, 3.4, sh(c, 1.35)) + En(70, 36, 3.4, 2.4, sh(c, 1.35));
      p += eye(51, 56, sl, 3.6) + eye(69, 56, sl, 3.6) + smile(60, 64, 5) + cheeks(60, 63, 13);
      return shadow(34, 60) + p;
    },
    fish(o, fr, sl) {
      const c = o.c, d = sh(c, 0.72), f2 = fr === 2 && !sl;
      let s = Cn(98, f2 ? 30 : 38, 3, "#9BD3F0", 0.8) + Cn(104, f2 ? 20 : 28, 2, "#9BD3F0", 0.8);
      s += L("M8 108 q10 -5 20 0 t20 0 t20 0 t20 0 t20 0 t20 0", 2.4, "#7CC0E8");
      let p = P(f2 ? "M30 64 L8 46 L12 64 L8 84Z" : "M30 64 L6 52 L12 64 L6 78Z", d);
      p += P("M48 46 Q58 28 72 44Z", d) + P("M52 84 Q58 96 66 84Z", d);
      p += E(56, 64, 32, 21, c);
      p += En(58, 72, 24, 10, sh(c, 1.45));
      p += L("M40 48 Q46 64 40 80 M50 45 Q57 64 50 83", 2.2, d);
      p += E(56, 66, 7, 4, d, f2 ? -30 : 10);
      p += eye(76, 59, sl, 4) + smile(80, 69, 4) + En(73, 67, 3.4, 2.2, BLUSH, 0, 0.6);
      return s + g(f2 ? "translate(0 -6) rotate(-6 56 64)" : "", p);
    },
    crab(o, fr, sl) {
      const c = o.c, d = sh(c, 0.75), f2 = fr === 2 && !sl;
      let p = pair(k => [0, 1, 2].map(i => limb(`M${60 + k * 20} ${88 + i * 3} Q${60 + k * (34 + i * 3)} ${86 + i * 2} ${60 + k * (40 + i * 4) + (f2 ? 3 : -3)} 106`, 3.4, d)).join(""));
      const pinch = k => {
        const px = 60 + k * 36, py = f2 ? 40 : 46, open = f2 ? 18 : 6;
        return limb(`M${60 + k * 20} 80 Q${60 + k * 34} 70 ${px} ${py + 10}`, 5, c) +
          `<g transform="rotate(${k * -open} ${px} ${py + 8})">` + P(`M${px} ${py + 8} Q${px - k * 12} ${py - 6} ${px + k * 2} ${py - 12} Q${px + k * 2} ${py} ${px} ${py + 8}Z`, c) + `</g>` +
          `<g transform="rotate(${k * open} ${px} ${py + 8})">` + P(`M${px} ${py + 8} Q${px + k * 14} ${py - 2} ${px + k * 8} ${py - 10} Q${px + k * 4} ${py + 2} ${px} ${py + 8}Z`, c) + `</g>`;
      };
      p += pinch(-1) + pinch(1);
      p += limb("M52 76 L50 60 M68 76 L70 60", 3, d);
      p += E(60, 84, 28, 16, c) + En(60, 90, 18, 7, sh(c, 1.35));
      p += C(50, 58, 6.4, "#FFFFFF") + C(70, 58, 6.4, "#FFFFFF") + eye(50, 58, sl, 3.2) + eye(70, 58, sl, 3.2);
      p += smile(60, 86, 6) + cheeks(60, 84, 14);
      return shadow(38, 60) + g(f2 ? "translate(6 0)" : "translate(-4 0)", p);
    }
  };

  /* ---------- the 30 animals ---------- */
  const A = {
    flamingo: { plan: bird, c: "#F48FB1", beakC: "#FFF1F4", legC: "#E8739C", oneLeg: true, shadow: 18, sx: 52 },
    heron: { plan: bird, c: "#9FB7C9", beakC: "#F2C14E", legC: "#C9A24A", crest: true, shadow: 20, sx: 52 },
    owl: { plan: bird, c: "#A47148", legC: "#F29D38" },
    sloth: { plan: upright, c: "#B59A7A", snout: "sloth", facePatch: "#E9D8BE", eyeBands: true, kneel: true, arms: ["down", "out"], arms2: ["down", "up"], armW: 6, hands: "#5C4632" },
    cat: { plan: quad, c: "#F2A65A", ears: "point", snout: "cat", tabby: true, tail: "curl", bl: 24, bh: 12, leg: 16, lw: 6.5, hr: 15, stripes: "#D9822F", stripeW: 3, paws: true },
    penguin: { plan: bird, c: "#3B3B48", legC: "#F29D38" },
    frog: { plan: OTHERS.frog, c: "#7CC46B" },
    bunny: { plan: upright, c: "#EDE4DA", belly: "#FFFFFF", ears: "long", snout: "bunny", tail: "cotton", bigFeet: true, hop: 8, arms: ["hold", "hold"], hands: "#F5EFE8", hr: 15, brx: 16, bry: 18 },
    grasshopper: { plan: OTHERS.grasshopper, c: "#9BCB3C" },
    monkey: { plan: upright, c: "#9C6B45", ears: "round", earIn: "#E8C39E", snout: "monkey", facePatch: "#E8C39E", tail: "curly", hop: 10, arms: ["down", "down"], arms2: ["up", "up"], hands: "#E8C39E" },
    kangaroo: { plan: upright, c: "#B8733E", belly: "#F1D3B0", ears: "point", snout: "long", tail: "roo", bigFeet: true, hop: 16, pouch: true, arms: ["hold", "hold"], hands: "#C98450", hr: 14, brx: 17, bry: 22 },
    deer: { plan: quad, c: "#B07845", ears: "small", snout: "long", antlers: true, longHead: true, tail: "thin", tailC: "#FFFFFF", spots: "#FFF3E0", spotK: 0.6, bl: 24, bh: 12, leg: 22, lw: 5.5, hr: 13, neck: 12, neckW: 8, jump: 14, hoof: true },
    bear: { plan: quad, c: "#8D5A3B", ears: "round", snout: "muzzle", tail: "stub", bl: 30, bh: 18, leg: 12, lw: 11, hr: 17, paws: true },
    puppy: { plan: quad, c: "#D9A066", ears: "floppy", snout: "dog", tail: "wag", patch: "#A8733F", bl: 25, bh: 13, leg: 13, lw: 7.5, hr: 16, paws: true },
    turtle: { plan: OTHERS.turtle },
    inchworm: { plan: OTHERS.inchworm, c: "#B5D96B" },
    crab: { plan: OTHERS.crab, c: "#E8634A" },
    crocodile: { plan: OTHERS.crocodile, c: "#5E9E5A" },
    giraffe: { plan: quad, c: "#F2C14E", ears: "small", ossicones: true, snout: "long", longHead: true, tail: "thin", tailC: "#F2C14E", spots: "#C17D2A", bl: 22, bh: 12, leg: 26, lw: 5.5, hr: 12, neck: 34, neckW: 8, stretch: true, bx: 48, hoof: true },
    snake: { plan: OTHERS.snake, c: "#6DBF8B" },
    butterfly: { plan: OTHERS.butterfly },
    starfish: { plan: OTHERS.starfish, c: "#F59E5B" },
    elephant: { plan: quad, c: "#A9B0BC", ears: "big", earIn: "#E8C1CB", snout: "elephant", tail: "thin", tailC: "#A9B0BC", bl: 30, bh: 20, leg: 13, lw: 12, hr: 16, bx: 50, slow: true },
    lion: { plan: quad, c: "#E9B04F", ears: "round", snout: "muzzle", mane: "#C7742B", tail: "tuft", yawn: true, bl: 27, bh: 14, leg: 15, lw: 8, hr: 14, paws: true },
    duck: { plan: bird, c: "#FFD54F" },
    octopus: { plan: OTHERS.octopus, c: "#C77DCB" },
    fish: { plan: OTHERS.fish, c: "#4FB3E8" },
    koala: { plan: upright, c: "#9EA3AA", belly: "#E6E8EB", ears: "big", earIn: "#F2F2F2", snout: "koala", climb: true, arms: ["up", "down"], arms2: ["down", "up"], hands: "#6F757D" },
    horse: { plan: quad, c: "#8B5E3C", ears: "small", snout: "long", longHead: true, mane: "#3B2616", forelock: "#3B2616", tail: "long", tailC: "#3B2616", bl: 26, bh: 13, leg: 22, lw: 7, hr: 14, neck: 17, neckW: 10, jump: 8, hoof: true },
    zebra: { plan: quad, c: "#F7F7F7", ears: "small", snout: "long", muzzle: "#4A4A4A", longHead: true, headStripes: true, mane: "#2B2B2B", tail: "long", tailC: "#2B2B2B", stripes: "#2B2B2B", bl: 26, bh: 13, leg: 22, lw: 7, hr: 14, neck: 17, neckW: 10, jump: 12, hoof: true }
  };
  Object.entries(A).forEach(([id, o]) => (o.id = id));

  function animalArt(id, frame = 1, opts = {}) {
    const o = A[id];
    if (!o) throw new Error("unknown animal " + id);
    return o.plan(o, opts.sleep ? 1 : frame, !!opts.sleep);
  }
  const api = { animalArt, ANIMAL_IDS: Object.keys(A) };
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  else Object.assign(root, api);
})(typeof window !== "undefined" ? window : globalThis);
