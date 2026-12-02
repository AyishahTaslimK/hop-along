# 0003 Animal art is generated SVG drawn with flutter_svg

Status: accepted, 2026-12-02
Context: 30 full-body animals with 2-frame loops and a sleeping pose were approved in the prototype. Hand-drawing them again in CustomPainter would drift from what was approved.
Decision: `tools/animal-art.js` is the single source. `node tools/build-art.js` writes `assets/animals/<id>_{1,2,sleep}.svg` with static colours. `AnimalView` shows them with flutter_svg, swaps frames every 450 ms, holds frame 1 under Reduce Motion, and tints for silhouettes with a ColorFilter.
Consequences: Art changes happen in JS and are regenerated; SVG files are never hand-edited. flutter_svg must support clipPath and transforms (it does); a golden test per animal catches render breaks.
