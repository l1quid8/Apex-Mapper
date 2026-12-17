import { GPU, WATERMARK, driftCenter } from "./gpu";
import { driveMeter } from "./meterDriver";
import {
  createSlot,
  preferences,
  type Project,
  type Slot,
  type style,
} from "./document";
import {
  project,
  fitted,
  outline,
  type Warp,
  type Rect,
  type Point,
} from "./geometry";
import { names } from "./catalog";
import type { Studio } from "./store";

const defaultProjectorStyle = preferences().externalMappingStyle;
type Ctx = CanvasRenderingContext2D;
export function path(ctx: Ctx, ps: Point[], close = true) {
  ctx.beginPath();
  ps.forEach((p, i) => (i ? ctx.lineTo(p.x, p.y) : ctx.moveTo(p.x, p.y)));
  if (close) ctx.closePath();
}
function surfaceStyle(
  ctx: Ctx,
  r: Rect,
  w: Warp,
  s: ReturnType<typeof style>,
  dim = false,
) {
  const points = outline(w).map((p) => project(p, r));
  ctx.save();
  ctx.globalAlpha = dim ? 0.22 : 1;
  path(ctx, points);
  ctx.save();
  ctx.clip();
  ctx.globalAlpha *= s.opacity;
  const n = s.checkerboardSections;
  const xs = points.map((p) => p.x),
    ys = points.map((p) => p.y),
    x = Math.min(...xs),
    y = Math.min(...ys),
    width = Math.max(...xs) - x,
    height = Math.max(...ys) - y;
  ctx.fillStyle = s.primaryColorHex;
  ctx.fillRect(x, y, width, height);
  if (s.pattern !== "Fill") {
    ctx.fillStyle = s.secondaryColorHex;
    for (let i = 0; i < n; i++)
      for (let j = 0; j < n; j++) {
        const a = x + (i * width) / n,
          b = y + (j * height) / n;
        if (s.pattern === "Grid") {
          ctx.fillRect(a, b, 1, height / n + 1);
          ctx.fillRect(a, b, width / n + 1, 1);
        } else if ((i + j) % 2)
          ctx.fillRect(a, b, width / n + 0.4, height / n + 0.4);
      }
  }
  if (w.kind === "text") {
    ctx.font = "bold " + Math.min(height * 0.6, width * 0.3) + "px sans-serif";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillStyle = s.borderColorHex;
    ctx.fillText(w.text || "APEX", x + width / 2, y + height / 2, width);
  }
  ctx.restore();
  ctx.lineWidth = w.isSelected ? 3 : 1.5;
  ctx.strokeStyle = s.borderColorHex;
  ctx.stroke();
  ctx.restore();
}
export function pattern(ctx: Ctx, r: Rect) {
  ctx.save();
  ctx.translate(r.x + r.w / 2, r.y + r.h / 2);
  const size = Math.min(r.w, r.h),
    d = size / 12;
  for (
    let i = -Math.ceil(Math.max(r.w, r.h) / d / 2);
    i <= Math.ceil(Math.max(r.w, r.h) / d / 2);
    i++
  ) {
    ctx.strokeStyle = i === 0 ? "white" : i % 3 === 0 ? "#758190" : "#323744";
    ctx.lineWidth = i === 0 ? 2 : 1;
    ctx.beginPath();
    ctx.moveTo(i * d, -r.h / 2);
    ctx.lineTo(i * d, r.h / 2);
    ctx.moveTo(-r.w / 2, i * d);
    ctx.lineTo(r.w / 2, i * d);
    ctx.stroke();
  }
  ctx.strokeStyle = "#fff";
  ctx.beginPath();
  ctx.arc(0, 0, size * 0.28, 0, Math.PI * 2);
  ctx.stroke();
  ctx.strokeStyle = "#D7FF3E";
  ctx.lineWidth = 3;
  ctx.strokeRect(-r.w / 2, -r.h / 2, r.w, r.h);
  for (const sx of [-1, 1])
    for (const sy of [-1, 1]) {
      ctx.save();
      ctx.scale(sx, sy);
      ctx.translate(-r.w / 2 + size * 0.025, -r.h / 2 + size * 0.025);
      ctx.beginPath();
      ctx.moveTo(0, size * 0.08);
      ctx.lineTo(0, 0);
      ctx.lineTo(size * 0.08, 0);
      ctx.stroke();
      ctx.restore();
    }
  ctx.restore();
}
function prepare(
  canvas: HTMLCanvasElement,
  width: number,
  height: number,
  dpr = 1,
) {
  const w = Math.max(1, Math.round(width * dpr)),
    h = Math.max(1, Math.round(height * dpr));
  if (canvas.width !== w) canvas.width = w;
  if (canvas.height !== h) canvas.height = h;
  const ctx = canvas.getContext("2d", { alpha: false })!;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.fillStyle = "black";
  ctx.fillRect(0, 0, width, height);
  return ctx;
}
function prepareOutput(
  canvas: HTMLCanvasElement,
  w: number,
  h: number,
  scale: number,
) {
  // Native teardown can precede the host's close notification by a frame.
  try {
    const view = canvas.ownerDocument.defaultView;
    if (view && !view.closed && canvas.getContext("2d", { alpha: false }))
      return prepare(canvas, w, h, scale);
  } catch (error) {
    console.warn("Output canvas unavailable", error);
  }
}

export type PreviewFrameSink = (
  bytes: Uint8Array,
  width: number,
  height: number,
) => void;

export class Renderer {
  gpu: GPU | undefined;
  // The mark drifts on wall time, so pausing the show doesn't park it.
  started = performance.now();
  lastThumb = 0;
  previewSink: PreviewFrameSink | undefined;
  private previewCanvas: HTMLCanvasElement | undefined;
  private lastPreviewAt = 0;
  private previewEncoding = false;
  visible = new Set<HTMLCanvasElement>();
  observer = new IntersectionObserver((entries) => {
    for (const e of entries) {
      const tile = e.target as HTMLCanvasElement;
      if (e.isIntersecting) this.visible.add(tile);
      else this.visible.delete(tile);
    }
  });
  tracked = new Set<HTMLCanvasElement>();
  refreshTiles(frame: HTMLElement) {
    const tiles = new Set(
      frame.querySelectorAll<HTMLCanvasElement>(
        "canvas[data-slot],canvas[data-scene],canvas[data-shader],canvas[data-raw],canvas[data-example]",
      ),
    );
    for (const tile of this.tracked)
      if (!tiles.has(tile)) {
        this.observer.unobserve(tile);
        this.visible.delete(tile);
      }
    for (const tile of tiles)
      if (!this.tracked.has(tile)) this.observer.observe(tile);
    this.tracked = tiles;
  }
  paint(
    app: Studio,
    doc: Project,
    time: number,
    stage: HTMLCanvasElement,
    screen: HTMLCanvasElement | null,
  ) {
    const prefs = app.preferences,
      r = app.displayRect ?? app.rect,
      width = app.frame.clientWidth,
      height = app.frame.clientHeight;
    const ctx = prepare(stage, width, height, Math.min(devicePixelRatio, 2));
    const mapping = app.mode === "Stage" && !app.isTimelinePreviewActive;
    let output: Ctx | undefined, ext: Rect | undefined;
    if (screen) {
      const [w, h] = app.resolution;
      const scale = app.fullPixels
        ? 1
        : Math.min(1, (Math.max(1, screen.clientWidth) * 2) / w);
      output = prepareOutput(screen, w, h, scale);
    }
    if (output) {
      const [w, h] = app.resolution;
      output.save();
      const turn = [
        "Default",
        "Vertical Right",
        "Upside Down",
        "Vertical Left",
      ].indexOf(prefs.projectorOrientation);
      output.translate(w / 2, h / 2);
      output.rotate((turn * Math.PI) / 2);
      const ow = turn % 2 ? h : w,
        oh = turn % 2 ? w : h;
      output.translate(-ow / 2, -oh / 2);
      ext = fitted(ow, oh, app.aspect);
      output.beginPath();
      output.rect(ext.x, ext.y, ext.w, ext.h);
      output.clip();
      if (app.connected && app.grid) pattern(output, ext);
    }
    const mirror = output && ext && app.connected && !app.grid;
    // Free installs project the fixed calibration style, so a custom fill can't stand in for a show.
    const projectorStyle =
      app.paywall.entitlement === "unlocked"
        ? prefs.externalMappingStyle
        : defaultProjectorStyle;
    let projecting = false;
    let renderedImage: HTMLCanvasElement | undefined;
    if (mapping && (!app.mapPad || app.background)) {
      ctx.save();
      if (app.mapPad && app.previewClip) {
        const box = app.previewClip;
        ctx.beginPath();
        ctx.rect(box.x, box.y, box.w, box.h);
        ctx.clip();
      }
      if (app.background) {
        const img = app.background,
          k = Math.max(r.w / img.width, r.h / img.height);
        ctx.save();
        ctx.beginPath();
        ctx.rect(r.x, r.y, r.w, r.h);
        ctx.clip();
        ctx.globalAlpha = 0.45;
        ctx.drawImage(
          img,
          r.x + (r.w - img.width * k) / 2,
          r.y + (r.h - img.height * k) / 2,
          img.width * k,
          img.height * k,
        );
        ctx.restore();
      }
      for (const w of doc.mapping.warpViews)
        if (w.isVisible) {
          surfaceStyle(
            ctx,
            r,
            w,
            prefs.deviceMappingStyle,
            app.panel === "Precision" && !w.isSelected,
          );
          if (mirror) surfaceStyle(output!, ext!, w, projectorStyle);
        }
      if (mirror && prefs.showBorder) {
        output!.strokeStyle = "white";
        output!.lineWidth = 3;
        output!.strokeRect(ext!.x + 1.5, ext!.y + 1.5, ext!.w - 3, ext!.h - 3);
      }
      ctx.restore();
    } else {
      const gpu = (this.gpu ??= new GPU());
      const target =
        (
          {
            "240p": 240,
            "480p": 480,
            "720p": 720,
            "1080p": 1080,
            "4K": 2160,
          } as Record<string, number>
        )[prefs.outputResolution] || 1080;
      const h = Math.max(
          1,
          Math.min(
            target,
            Math.ceil(
              Math.max(
                (stage.height * r.h) / height,
                mirror ? (app.fullPixels ? ext!.h : screen!.height) : 0,
              ),
            ),
            Math.floor(4096 / app.aspect),
          ),
        ),
        w = Math.max(1, Math.round(h * app.aspect));
      const image = gpu.render(doc, w, h, time, app.media);
      renderedImage = image;
      ctx.save();
      if (app.previewClip) {
        const box = app.previewClip;
        ctx.beginPath();
        ctx.rect(box.x, box.y, box.w, box.h);
        ctx.clip();
      }
      ctx.drawImage(image, r.x, r.y, r.w, r.h);
      if (mirror && mapping && app.paywall.entitlement !== "unlocked") {
        // Free Map mode projects only the calibration pattern, so it stays unmetered (docs/paywall.md rule 5).
        for (const v of doc.mapping.warpViews)
          if (v.isVisible) surfaceStyle(output!, ext!, v, projectorStyle);
        if (prefs.showBorder) {
          output!.strokeStyle = "white";
          output!.lineWidth = 3;
          output!.strokeRect(
            ext!.x + 1.5,
            ext!.y + 1.5,
            ext!.w - 3,
            ext!.h - 3,
          );
        }
      } else if (mirror) {
        // Only the projector gets the watermark, so the editor preview pays nothing for it.
        const shown = app.watermarkActive
          ? gpu.render(doc, w, h, time, app.media, undefined, false, {
              ...WATERMARK,
              center: driftCenter((performance.now() - this.started) / 1000),
            })
          : image;
        output!.drawImage(shown, ext!.x, ext!.y, ext!.w, ext!.h);
        projecting = true;
      }
      // The desktop crops where the show plays: with Crop open in Show the
      // preview is the uncropped source of the scene under the playhead.
      if (
        !app.black &&
        (app.mode === "Deck"
          ? app.panel === "Crop" || app.monitor !== "Projector"
          : app.desktop && app.mode === "Show" && app.panel === "Crop")
      ) {
        const slot = doc.play.slots[doc.play.activeSlotIndex];
        ctx.save();
        if (app.monitor === "Split" && app.panel !== "Crop") {
          ctx.beginPath();
          ctx.rect(r.x, r.y, r.w * app.wipe, r.h);
          ctx.clip();
        }
        ctx.drawImage(
          gpu.render(doc, w, h, time, app.media, slot, true),
          r.x,
          r.y,
          r.w,
          r.h,
        );
        ctx.restore();
      }
      ctx.restore();
    }
    output?.restore();
    this.capturePreviewFrame(app, doc, time, renderedImage);
    driveMeter(
      app,
      performance.now(),
      projecting && document.visibilityState === "visible",
    );
    if (this.visible.size && performance.now() - this.lastThumb > 100) {
      this.lastThumb = performance.now();
      const gpu = (this.gpu ??= new GPU()),
        seen = new Map<string, HTMLCanvasElement>();
      for (const tile of this.visible) {
        if (!tile.isConnected || !tile.clientWidth) continue;
        const d = tile.dataset,
          key = JSON.stringify(d);
        let slot: Slot | undefined,
          scene: Project = doc;
        if (d.example) {
          slot = createSlot("Tile comparison", "discoTexture");
          slot.fxStack = [
            { kind: "fx_tile", isEnabled: true, params: { tiles: 2 } },
          ];
          slot.fxCropSplitIndex = d.example === "Pre" ? 1 : 0;
          slot.cropRect = { x: 0.25, y: 0.25, w: 0.5, h: 0.5 };
        } else if (d.shader !== undefined)
          slot = createSlot("", names[Number(d.shader)] ?? d.shader);
        else if (d.raw) slot = doc.play.slots[doc.play.activeSlotIndex];
        else if (d.slot) slot = doc.play.slots.find((s) => s.slotID === d.slot);
        else if (d.scene) {
          const bank = doc.play.show.scenes.find((s) => s.id === d.scene);
          if (bank) scene = { ...doc, play: { ...doc.play, ...bank } };
        }
        const c = prepare(tile, 160, 90);
        const image =
          seen.get(key) ??
          gpu.render(scene, 160, 90, time, app.media, slot, !!d.raw);
        c.drawImage(image, 0, image.height - 90, 160, 90, 0, 0, 160, 90);
        seen.set(key, tile);
      }
    }
  }
  private capturePreviewFrame(
    app: Studio,
    doc: Project,
    time: number,
    renderedImage?: HTMLCanvasElement,
  ) {
    const sink = this.previewSink;
    if (!sink || this.previewEncoding) return;
    const now = performance.now();
    if (now - this.lastPreviewAt < 45) return;
    this.lastPreviewAt = now;

    const aspect = Math.max(0.25, Math.min(4, app.aspect || 16 / 9));
    const maxLongEdge = 640;
    let pw: number, ph: number;
    if (aspect >= 1) {
      pw = maxLongEdge;
      ph = Math.max(64, Math.round(maxLongEdge / aspect / 2) * 2);
    } else {
      ph = maxLongEdge;
      pw = Math.max(64, Math.round((maxLongEdge * aspect) / 2) * 2);
    }
    const canvas = (this.previewCanvas ??= document.createElement("canvas"));
    const pctx = prepare(canvas, pw, ph, 1);
    if (app.grid) {
      pattern(pctx, { x: 0, y: 0, w: pw, h: ph });
    } else {
      const source =
        renderedImage ??
        (this.gpu ??= new GPU()).render(doc, pw, ph, time, app.media);
      pctx.drawImage(source, 0, 0, pw, ph);
    }

    this.previewEncoding = true;
    canvas.toBlob(
      (blob) => {
        if (!blob || this.previewSink !== sink) {
          this.previewEncoding = false;
          return;
        }
        blob
          .arrayBuffer()
          .then((buf) => {
            if (this.previewSink === sink && buf.byteLength > 0) {
              sink(new Uint8Array(buf), pw, ph);
            }
          })
          .catch(() => {})
          .finally(() => {
            this.previewEncoding = false;
          });
      },
      "image/jpeg",
      0.68,
    );
  }
}
