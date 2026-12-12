const gravity = 9.80665;
export const lapDurationMs = 10_000;

// Fictional kart circuit in local coordinates (Y points up). The lap starts
// on the main straight, then runs through an S-bend and a tight hairpin.
const controlPoints = [
  [0, 0], [14, 0], [28, 0], [42, 0], [56, 0],
  [66, 8], [63, 20], [51, 26], [40, 27], [33, 37],
  [22, 43], [12, 37], [12, 27], [23, 22], [29, 15],
  [19, 11], [6, 13], [-5, 22], [-17, 23], [-25, 15],
  [-23, 5], [-14, 0],
];
// Scale the tabletop circuit to keep the 10-second demo within the G meter.
const metersPerUnit = 0.12;
const spanCount = controlPoints.length;
const spansPerSecond = spanCount / (lapDurationMs / 1000);
const samplesPerSpan = 12;

// A periodic cubic B-spline keeps position, velocity and acceleration
// continuous across every span, including the start/finish seam.
function makeSpan(i) {
  const p0 = controlPoints[(i + spanCount - 1) % spanCount];
  const p1 = controlPoints[i];
  const p2 = controlPoints[(i + 1) % spanCount];
  const p3 = controlPoints[(i + 2) % spanCount];
  return p1.map((value, axis) => {
    const before = p0[axis];
    const after = p2[axis];
    return [
      (before + 4 * value + after) / 6,
      (after - before) / 2,
      (before - 2 * value + after) / 2,
      (p3[axis] - 3 * after + 3 * value - before) / 6,
    ].map((coefficient) => coefficient * metersPerUnit);
  });
}

const spans = controlPoints.map((_, i) => makeSpan(i));

function position([a, b, c, d], t) {
  return ((d * t + c) * t + b) * t + a;
}

export const track = Array.from({ length: spanCount * samplesPerSpan + 1 }, (_, i) => {
  const span = i / samplesPerSpan;
  const index = Math.floor(span);
  const t = span - index;
  const [x, y] = spans[index % spanCount];
  return { x: position(x, t), y: position(y, t) };
});

export function sample(time) {
  const lapNo = Math.floor(time / lapDurationMs) + 1;
  const lapTimeMs = time % lapDurationMs;
  const span = lapTimeMs * spansPerSecond / 1000;
  const index = Math.floor(span);
  const t = span - index;
  const [x, y] = spans[index % spanCount];
  const [vx, vy] = [x, y].map(([, b, c, d]) =>
    (b + (2 * c + 3 * d * t) * t) * spansPerSecond);
  const [ax, ay] = [x, y].map(([, , c, d]) =>
    (2 * c + 6 * d * t) * spansPerSecond ** 2);
  const speed = Math.hypot(vx, vy);
  const speedGravity = speed * gravity;
  return {
    x: position(x, t),
    y: position(y, t),
    lapNo,
    lapTimeMs,
    // Scripted demo timing values, independent of lap detection.
    bestLapMs: lapDurationMs,
    deltaMs: 180 * Math.sin(2 * Math.PI * lapTimeMs / lapDurationMs),
    speedKmh: speed * 3.6,
    // Project world acceleration onto vehicle right and forward axes.
    gx: (vy * ax - vx * ay) / speedGravity,
    gy: (vx * ax + vy * ay) / speedGravity,
  };
}

export function formatTime(ms) {
  const centiseconds = Math.floor(ms / 10);
  const minutes = String(Math.floor(centiseconds / 6000)).padStart(2, '0');
  const seconds = String(Math.floor(centiseconds / 100) % 60).padStart(2, '0');
  const fraction = String(centiseconds % 100).padStart(2, '0');
  return `${minutes}:${seconds}.${fraction}`;
}
