// The stacked Apex Mapper logo building itself, drawn as a function of time.
//
// A port of the iOS `SplashLogoArtwork` (ios/ApexMapper/Views/Theme/SplashLogoArtwork.swift):
// same timeline, same masks, same brand image. Every frame is the real logo image seen through
// moving masks, so once the build is over the image is simply drawn whole. Keep the two in step.
//
// The build, in order: the prism edges sweep clockwise from the top apex behind a spark; the
// grid unfolds from the centre of the diamond; then the wordmark rises in a letter at a time.

type Point = { x: number; y: number };
type Range = readonly [number, number];

/** The brand kit's logo canvas, in canvas units. The image fills it exactly. */
export const canvasSize = { width: 1280, height: 1240 } as const;

/** Seconds from the first frame to the finished logo. */
export const buildDuration = 1.2;

/** Seconds the splash is fully visible, including the logo building itself. */
export const hold = 2.0;
/** Seconds the splash takes to fade into the editor. */
export const fade = 0.4;
/** The size the logo is drawn at, in CSS pixels, matching the iOS splash's points. */
export const logoSize = { width: 200, height: 194 } as const;

// Timeline (seconds)
export const edgeSweep: Range = [0, 0.65];
export const gridUnfold: Range = [0.35, 0.9];
export const wordmarkStart = 0.7;
export const letterStagger = 0.03;
export const letterDuration = 0.23;
/** How far below its resting place each letter starts, in canvas units. */
export const letterRise = 18;

// Geometry (canvas units)
export const centre: Point = { x: 640, y: 532 };
/** Centre-to-apex distance where the coloured edges meet the grid. */
export const innerRadius = 325;
/** Centre-to-apex distance of the middle of the coloured edges, which the spark follows. */
export const edgeMidRadius = 357;
/** Further than the edges and their soft outline reach from the centre. */
export const sweepReach = 800;
/** The edge mask and the grid mask overlap by this much so no seam shows between them. */
export const maskOverlap = 3;
export const sparkRadius = 46;
/** Everything below this line is wordmark; everything above it is the diamond. */
export const wordmarkTop = 1040;
/** The left and right edge of each letter of "APEX MAPPER", measured from the image. */
export const letterSpans: readonly Range[] = [
  [113.3, 191.7],
  [220.0, 288.3],
  [316.7, 381.7],
  [410.0, 490.0],
  [585.0, 675.0],
  [701.7, 781.7],
  [808.3, 878.3],
  [905.0, 975.0],
  [1001.7, 1068.3],
  [1095.0, 1166.7],
];
/** Room left round each letter's span for its soft edge. Less than half the tightest gap. */
export const letterPadding = 12;

/**
 * Whether this page load opens with the splash. The phone's Map Pad remote skips it (`mapPad` is
 * the store's own rule, so `?map-pad` and `/map-pad/` both count), and so do automated browsers
 * (so every end-to-end test isn't 2.4s slower) unless `?splash` asks for it.
 */
export function wantsSplash(mapPad: boolean, search: string, automated: boolean): boolean {
  if (mapPad) return false;
  return new URLSearchParams(search).has("splash") || !automated;
}

// Progress

/** Where `time` falls in `range`, clamped to 0...1. */
export function phase(time: number, [lower, upper]: Range): number {
  const span = upper - lower;
  if (!(span > 0) || Number.isNaN(time)) return 0;
  return Math.min(Math.max((time - lower) / span, 0), 1);
}

export const easeInOut = (x: number) =>
  x < 0.5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2;
export const easeOut = (x: number) => 1 - Math.pow(1 - x, 3);

/** How far round the diamond the edge sweep has got, 0 to 1. */
export const edgeProgress = (time: number) => easeInOut(phase(time, edgeSweep));
/** How far the grid has unfolded from the centre, 0 to 1. */
export const gridProgress = (time: number) => easeOut(phase(time, gridUnfold));
/** How far letter `index` of the wordmark has arrived, 0 to 1. */
export function letterProgress(index: number, time: number): number {
  const start = wordmarkStart + index * letterStagger;
  return easeOut(phase(time, [start, start + letterDuration]));
}

/** How bright the spark at the front of the sweep is. Gone before the sweep closes. */
export function sparkOpacity(progress: number): number {
  if (!(progress > 0 && progress < 1)) return 0;
  return Math.min(progress / 0.08, 1) * Math.min((1 - progress) / 0.15, 1);
}

/** Whether the build is over, so the logo is simply the whole image. */
export const isComplete = (time: number) => time >= buildDuration;

// Shapes

/** The part of the canvas that holds one letter of the wordmark: x, y, width, height. */
export function letterCell([left, right]: Range): [
  number,
  number,
  number,
  number,
] {
  return [
    left - letterPadding,
    wordmarkTop,
    right - left + letterPadding * 2,
    canvasSize.height - wordmarkTop,
  ];
}

function diamond(path: Path2D, radius: number) {
  path.moveTo(centre.x, centre.y - radius);
  path.lineTo(centre.x + radius, centre.y);
  path.lineTo(centre.x, centre.y + radius);
  path.lineTo(centre.x - radius, centre.y);
  path.closePath();
}

/** The direction the sweep points at `progress`: straight up at 0, then clockwise. */
export const sweepAngle = (progress: number) =>
  -Math.PI / 2 + 2 * Math.PI * Math.min(Math.max(progress, 0), 1);

/** Where the front of the sweep crosses the middle of the coloured edges. */
export function sweepFront(progress: number): Point {
  const angle = sweepAngle(progress);
  const distance =
    edgeMidRadius / (Math.abs(Math.cos(angle)) + Math.abs(Math.sin(angle)));
  return {
    x: centre.x + distance * Math.cos(angle),
    y: centre.y + distance * Math.sin(angle),
  };
}

function sweepWedge(progress: number): Path2D {
  const start = sweepAngle(0);
  const turn = sweepAngle(progress) - start;
  const steps = Math.max(1, Math.ceil(turn / (Math.PI / 36)));
  const path = new Path2D();
  path.moveTo(centre.x, centre.y);
  for (let step = 0; step <= steps; step++) {
    const angle = start + (turn * step) / steps;
    path.lineTo(
      centre.x + sweepReach * Math.cos(angle),
      centre.y + sweepReach * Math.sin(angle),
    );
  }
  path.closePath();
  return path;
}

// Drawing

/** Draws the logo as it looks `time` seconds into the build, fitted and centred. */
export function drawSplashLogo(
  context: CanvasRenderingContext2D,
  width: number,
  height: number,
  time: number,
  image: CanvasImageSource,
) {
  const scale = Math.min(width / canvasSize.width, height / canvasSize.height);
  if (!(scale > 0) || !Number.isFinite(scale)) return;
  context.save();
  context.clearRect(0, 0, width, height);
  context.translate(
    (width - canvasSize.width * scale) / 2,
    (height - canvasSize.height * scale) / 2,
  );
  context.scale(scale, scale);
  context.imageSmoothingQuality = "high";
  const logo = () =>
    context.drawImage(image, 0, 0, canvasSize.width, canvasSize.height);

  if (isComplete(time) || Number.isNaN(time)) {
    logo();
    context.restore();
    return;
  }

  const swept = edgeProgress(time);
  const unfolded = gridProgress(time);

  if (unfolded > 0) {
    context.save();
    const grid = new Path2D();
    diamond(grid, (innerRadius + maskOverlap) * unfolded);
    context.clip(grid);
    logo();
    context.restore();
  }

  if (swept > 0) {
    context.save();
    // Above the wordmark and outside the grid: a rectangle with a diamond hole.
    const edges = new Path2D();
    edges.rect(0, 0, canvasSize.width, wordmarkTop);
    diamond(edges, innerRadius - maskOverlap);
    context.clip(edges, "evenodd");
    if (swept < 1) context.clip(sweepWedge(swept));
    logo();
    context.restore();
  }

  const spark = sparkOpacity(swept);
  if (spark > 0) {
    const point = sweepFront(swept);
    const glow = context.createRadialGradient(
      point.x,
      point.y,
      0,
      point.x,
      point.y,
      sparkRadius,
    );
    glow.addColorStop(0, "rgba(255,255,255,1)");
    glow.addColorStop(0.5, "rgba(255,255,255,0.35)");
    glow.addColorStop(1, "rgba(255,255,255,0)");
    context.save();
    context.globalCompositeOperation = "lighter";
    context.globalAlpha = spark;
    context.fillStyle = glow;
    context.beginPath();
    context.arc(point.x, point.y, sparkRadius, 0, Math.PI * 2);
    context.fill();
    context.restore();
  }

  letterSpans.forEach((span, index) => {
    const arrived = letterProgress(index, time);
    if (!(arrived > 0)) return;
    context.save();
    context.globalAlpha = arrived;
    context.translate(0, letterRise * (1 - arrived));
    context.beginPath();
    context.rect(...letterCell(span));
    context.clip();
    logo();
    context.restore();
  });

  context.restore();
}
