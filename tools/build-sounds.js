#!/usr/bin/env node
// Synthesizes assets/sounds/music_loop.wav and cheer.wav (ADR 0005).
// 16-bit mono PCM, no dependencies. Run: node tools/build-sounds.js
const fs = require('fs');
const path = require('path');

const RATE = 22050;
const outDir = path.join(__dirname, '..', 'assets', 'sounds');

const freq = (midi) => 440 * Math.pow(2, (midi - 69) / 12);

// Adds a soft bell-like note into buf. The envelope starts and ends at zero,
// so a note never clicks and a loop that contains whole notes is seamless.
function note(buf, startSec, durSec, midi, gain) {
  const f = freq(midi);
  const start = Math.round(startSec * RATE);
  const n = Math.round(durSec * RATE);
  for (let i = 0; i < n && start + i < buf.length; i++) {
    const t = i / RATE;
    const attack = Math.min(1, i / (0.01 * RATE));
    const release = Math.min(1, (n - i) / (0.03 * RATE));
    const decay = Math.exp(-3.2 * (i / n));
    const env = attack * release * decay;
    const s =
      Math.sin(2 * Math.PI * f * t) +
      0.35 * Math.sin(2 * Math.PI * f * 2 * t) +
      0.12 * Math.sin(2 * Math.PI * f * 3 * t);
    buf[start + i] += gain * env * s;
  }
}

function writeWav(name, samples) {
  const data = Buffer.alloc(samples.length * 2);
  let peak = 0;
  for (const s of samples) peak = Math.max(peak, Math.abs(s));
  const scale = peak > 0.95 ? 0.95 / peak : 1;
  samples.forEach((s, i) => {
    data.writeInt16LE(Math.round(Math.max(-1, Math.min(1, s * scale)) * 32767), i * 2);
  });
  const header = Buffer.alloc(44);
  header.write('RIFF', 0);
  header.writeUInt32LE(36 + data.length, 4);
  header.write('WAVEfmt ', 8);
  header.writeUInt32LE(16, 16);
  header.writeUInt16LE(1, 20); // PCM
  header.writeUInt16LE(1, 22); // mono
  header.writeUInt32LE(RATE, 24);
  header.writeUInt32LE(RATE * 2, 28);
  header.writeUInt16LE(2, 32);
  header.writeUInt16LE(16, 34);
  header.write('data', 36);
  header.writeUInt32LE(data.length, 40);
  fs.mkdirSync(outDir, { recursive: true });
  fs.writeFileSync(path.join(outDir, name), Buffer.concat([header, data]));
  console.log(`${name}: ${(samples.length / RATE).toFixed(2)} s, ${header.length + data.length} bytes`);
}

// Music: 8 bars of 4 beats at 96 bpm (20 s), C - Am - F - G twice.
// Every note ends inside its bar, so the last sample is silent and the loop
// has no click. Quiet on purpose: the animals' voices come first.
function music() {
  const beat = 60 / 96;
  const bar = beat * 4;
  const total = Math.round(bar * 8 * RATE);
  const buf = new Float32Array(total);
  const chords = [
    [60, 64, 67], // C
    [57, 60, 64], // Am
    [53, 57, 60], // F
    [55, 59, 62], // G
  ];
  const melody = [
    [72, 76, 79, 76],
    [72, 76, 81, 76],
    [72, 77, 81, 77],
    [74, 79, 83, 79],
  ];
  for (let b = 0; b < 8; b++) {
    const c = chords[b % 4];
    const m = melody[b % 4];
    const t0 = b * bar;
    // Bass on beats 1 and 3, bouncy arpeggio on every beat.
    note(buf, t0, beat * 1.8, c[0] - 12, 0.5);
    note(buf, t0 + beat * 2, beat * 1.8, c[0] - 12, 0.4);
    for (let k = 0; k < 4; k++) {
      note(buf, t0 + beat * k, beat * 0.9, m[k], 0.35);
      note(buf, t0 + beat * (k + 0.5), beat * 0.45, c[k % 3] + 12, 0.15);
    }
  }
  // Quiet: peak around 0.2 of full scale.
  let peak = 0;
  for (const s of buf) peak = Math.max(peak, Math.abs(s));
  const gain = 0.2 / peak;
  for (let i = 0; i < buf.length; i++) buf[i] *= gain;
  writeWav('music_loop.wav', buf);
}

// Cheer: rising C major arpeggio with a sparkle on top, 1.2 s.
function cheer() {
  const total = Math.round(1.2 * RATE);
  const buf = new Float32Array(total);
  [72, 76, 79, 84].forEach((m, i) => note(buf, i * 0.12, 0.5, m, 0.6));
  [88, 91, 96, 100, 103].forEach((m, i) =>
    note(buf, 0.5 + i * 0.07, 0.3, m, 0.25),
  );
  note(buf, 0.5, 0.65, 84, 0.5);
  note(buf, 0.5, 0.65, 79, 0.4);
  let peak = 0;
  for (const s of buf) peak = Math.max(peak, Math.abs(s));
  const gain = 0.7 / peak;
  for (let i = 0; i < buf.length; i++) buf[i] *= gain;
  writeWav('cheer.wav', buf);
}

music();
cheer();
