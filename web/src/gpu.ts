import { sourceGLSL, fxGLSL } from "./visuals";
import { names, fxUniforms } from "./catalog";
import { assigned, type Project, type Slot } from "./document";
import { corners, unit, warp, surface, weights, type Warp } from "./geometry";
import markURL from "./assets/watermark-mark.png";
/** Free-tier mark, same numbers as WatermarkStyle.standard in ApexRender. */
export const WATERMARK = { opacity: 0.7, sizeFraction: 0.24 } as const;
export type WatermarkStyle = {
  center: [number, number];
  opacity: number;
  sizeFraction: number;
};
/** Shape-local UV centre of the mark, as WatermarkStyle.driftCenter. */
export function driftCenter(seconds: number): [number, number] {
  return [
    0.5 + 0.28 * Math.sin((2 * Math.PI * seconds) / 47),
    0.5 + 0.28 * Math.sin((2 * Math.PI * seconds) / 31 + 1.3),
  ];
}
const full = warp(corners(unit));
const vertex = `#version 300 es
layout(location=0) in vec3 position;
layout(location=1) in vec2 coord;
uniform float flip;
out vec2 uv;
void main(){
 gl_Position=vec4((position.xy*2.-1.)*vec2(1.,flip)*position.z,0.,position.z);
 uv=coord;
}`;
const header = `#version 300 es
precision highp float;
precision highp int;
in vec2 uv;
out vec4 frag;
uniform sampler2D src;
uniform float clockTime;
uniform int selector;
`;
const source =
  header +
  sourceGLSL +
  `
uniform vec3 solid;
uniform vec4 tune;
uniform float gain;
void main(){
 vec2 p=(uv-.5)*(.4+tune.y*1.4)+.5;
 vec3 color;
 if(selector==999) color=solid;
 else if(selector==-1) color=texture(src,uv).rgb;
 else if(selector==-2){
   float r=length((uv-.5)*vec2(1.7778,1.));
   float f=fract(clockTime*tune.x);
   color=vec3(.02,.04,.12)+vec3(.05,.87,1.)*exp(-abs(r-.52*f)*100.)+vec3(.93,.1,.46)*pow(abs(sin((uv.x+uv.y+f)*18.84956)),16.);
 }else color=visual(selector,p,clockTime*tune.x*2.);
 vec3 k=vec3(.577350269);
 float a=tune.z*6.2831853;
 color=color*cos(a)+cross(k,color)*sin(a)+k*dot(k,color)*(1.-cos(a));
 color=mix(vec3(dot(color,vec3(.2126,.7152,.0722))),color,tune.w*2.);
 frag=vec4(color*(.25+gain*1.5),1.);
}`;
const fx =
  header +
  fxGLSL +
  `
uniform vec4 crop;
uniform vec3 params;
void main(){
 if(selector==0)frag=texture(src,crop.xy+uv*crop.zw);
 else frag=effect(src,uv,selector,params.x,params.y,params.z,clockTime);
}`;
const projection =
  header +
  `
uniform vec4 shape;
uniform vec4 radius;
uniform vec3 transformUV;
uniform vec2 fit;
uniform vec4 watermarkRect;
uniform float watermarkOpacity;
uniform sampler2D watermarkTex;
void main(){
 vec2 v=uv-.5;
 float coverage=1.;
 if(shape.x>0.){
   float r=length(v)*2.;
   if(r>1.) discard;
   coverage=1.-smoothstep(.98,1.,r);
   if(shape.x>1.) {
     float z=sqrt(max(1.-r*r,.001));
     v=clamp(v/(.55+.45*z),vec2(-.5),vec2(.5));
   }
 }else{
   float r=v.y<0.?(v.x<0.?radius.x:radius.y):(v.x<0.?radius.w:radius.z);
   if(r>.002){
     vec2 q=abs(v)-(.5-r);
     float sdf=length(max(q,0.))+min(max(q.x,q.y),0.)-r;
     if(sdf>.005)discard;
     coverage=1.-smoothstep(-.004,.005,sdf);
   }
 }
 v*=transformUV.xy;
 for(int i=0;i<3;i++){if(float(i)<transformUV.z)v=vec2(v.y,-v.x);}
 v*=fit;
 if(any(greaterThan(abs(v),vec2(.5))))discard;
 vec3 c=texture(src,v+.5).rgb;
 float edge=.5-max(abs(uv.x-.5),abs(uv.y-.5));
 c+=vec3(.55,.85,1.)*exp(-edge*34.)*shape.y*.65;
 if(watermarkOpacity>0.){
   vec2 m=(uv-watermarkRect.xy)/watermarkRect.zw;
   vec4 k=texture(watermarkTex,m)*step(0.,min(m.x,m.y))*step(max(m.x,m.y),1.);
   c=mix(c,k.rgb,k.a*watermarkOpacity);
 }
 frag=vec4(c,shape.z*coverage);
}`;
export function mesh(w: Warp) {
  const g = w.apexShapeGeometry,
    data: number[] = [];
  if (
    !g.edgePoints.length &&
    !g.uvRotationQuarterTurns &&
    !g.uvFlipH &&
    !g.uvFlipV
  ) {
    const q = weights(w.points),
      uv = corners(unit);
    for (const i of [0, 1, 2, 0, 2, 3])
      data.push(w.points[i].x, w.points[i].y, q[i], uv[i].x, uv[i].y);
  } else {
    const at = surface(w),
      grid = Array.from({ length: 441 }, (_, i) => {
        const u = (i % 21) / 20,
          v = Math.floor(i / 21) / 20,
          p = at(u, v);
        return [p.x, p.y, 1, u, v];
      });
    for (let y = 0; y < 20; y++)
      for (let x = 0; x < 20; x++) {
        const i = y * 21 + x;
        for (const j of [0, 1, 22, 0, 22, 21]) data.push(...grid[i + j]);
      }
  }
  return new Float32Array(data);
}
export class GPU {
  canvas = document.createElement("canvas");
  gl = this.canvas.getContext("webgl2", {
    alpha: false,
    stencil: true,
    antialias: true,
    preserveDrawingBuffer: false,
  })!;
  private cache = new WeakMap<Warp, { key: string; vertices: Float32Array }>();
  private compile(body: string) {
    const gl = this.gl,
      program = gl.createProgram()!;
    for (const [type, code] of [
      [gl.VERTEX_SHADER, vertex],
      [gl.FRAGMENT_SHADER, body],
    ] as const) {
      const shader = gl.createShader(type)!;
      gl.shaderSource(shader, code);
      gl.compileShader(shader);
      if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS))
        throw Error(gl.getShaderInfoLog(shader)!);
      gl.attachShader(program, shader);
      gl.deleteShader(shader);
    }
    gl.linkProgram(program);
    if (!gl.getProgramParameter(program, gl.LINK_STATUS))
      throw Error(gl.getProgramInfoLog(program)!);
    const uniforms = new Map<string, WebGLUniformLocation | null>();
    return (flip = 1) => {
      gl.useProgram(program);
      const set = (name: string, ...args: number[]) => {
        if (!uniforms.has(name))
          uniforms.set(name, gl.getUniformLocation(program, name));
        const u = uniforms.get(name)!;
        if (name === "selector" || name === "watermarkTex")
          gl.uniform1i(u, args[0]);
        else if (args.length === 1) gl.uniform1f(u, args[0]);
        else if (args.length === 2) gl.uniform2fv(u, args);
        else if (args.length === 3) gl.uniform3fv(u, args);
        else gl.uniform4fv(u, args);
      };
      set("flip", flip);
      return set;
    };
  }
  private texture() {
    const gl = this.gl,
      t = gl.createTexture()!;
    gl.bindTexture(gl.TEXTURE_2D, t);
    for (const k of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER])
      gl.texParameteri(gl.TEXTURE_2D, k, gl.LINEAR);
    for (const k of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T])
      gl.texParameteri(gl.TEXTURE_2D, k, gl.CLAMP_TO_EDGE);
    gl.texImage2D(
      gl.TEXTURE_2D,
      0,
      gl.RGBA,
      1,
      1,
      0,
      gl.RGBA,
      gl.UNSIGNED_BYTE,
      null,
    );
    return t;
  }
  // Specialize only the live source. The large catalog shader is shared by
  // visible thumbnails, avoiding a compile storm when opening the Vault.
  private programs = new Map<number, ReturnType<GPU["compile"]>>();
  private source(id: number, thumb: boolean) {
    const key = thumb ? -3 : id;
    if (!this.programs.has(key)) {
      const code = thumb
        ? source
        : source.replace(
            "uniform int selector;",
            "const int selector = " + id + ";",
          );
      this.programs.set(key, this.compile(code));
    }
    return this.programs.get(key)!();
  }
  private fx = this.compile(fx);
  private projection = this.compile(projection);
  private video = this.texture();
  private mark: WebGLTexture | undefined;
  private markImage: HTMLImageElement | undefined;
  // Loads on first use and binds to unit 1. Until the image decodes there is no mark.
  private markTexture() {
    const gl = this.gl;
    if (!this.markImage) {
      this.markImage = new Image();
      this.markImage.src = markURL;
    }
    if (!this.mark && this.markImage.complete && this.markImage.naturalWidth) {
      gl.activeTexture(gl.TEXTURE1);
      this.mark = this.texture();
      gl.texImage2D(
        gl.TEXTURE_2D,
        0,
        gl.RGBA,
        gl.RGBA,
        gl.UNSIGNED_BYTE,
        this.markImage,
      );
      gl.generateMipmap(gl.TEXTURE_2D);
      gl.texParameteri(
        gl.TEXTURE_2D,
        gl.TEXTURE_MIN_FILTER,
        gl.LINEAR_MIPMAP_LINEAR,
      );
      gl.activeTexture(gl.TEXTURE0);
    }
    return this.mark;
  }
  private targets = new Map<
    string,
    { tex: WebGLTexture; fb: WebGLFramebuffer }[]
  >();
  constructor() {
    const gl = this.gl;
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.enableVertexAttribArray(0);
    gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 20, 0);
    gl.enableVertexAttribArray(1);
    gl.vertexAttribPointer(1, 2, gl.FLOAT, false, 20, 12);
    gl.blendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA);
  }
  private draw(w: Warp) {
    const gl = this.gl,
      key = JSON.stringify([w.points, w.apexShapeGeometry]);
    let entry = this.cache.get(w);
    if (entry?.key !== key) {
      entry = { key, vertices: mesh(w) };
      this.cache.set(w, entry);
    }
    gl.bufferData(gl.ARRAY_BUFFER, entry.vertices, gl.STREAM_DRAW);
    gl.drawArrays(gl.TRIANGLES, 0, entry.vertices.length / 5);
  }
  private buffers(width: number, height: number) {
    const gl = this.gl,
      key = width + "x" + height;
    if (!this.targets.has(key)) {
      if (this.targets.size >= 3) {
        const [k, old] = this.targets.entries().next().value!;
        for (const b of old) {
          gl.deleteTexture(b.tex);
          gl.deleteFramebuffer(b.fb);
        }
        this.targets.delete(k);
      }
      this.targets.set(
        key,
        [0, 1].map(() => {
          const tex = this.texture(),
            fb = gl.createFramebuffer()!;
          gl.texImage2D(
            gl.TEXTURE_2D,
            0,
            gl.RGBA,
            width,
            height,
            0,
            gl.RGBA,
            gl.UNSIGNED_BYTE,
            null,
          );
          gl.bindFramebuffer(gl.FRAMEBUFFER, fb);
          gl.framebufferTexture2D(
            gl.FRAMEBUFFER,
            gl.COLOR_ATTACHMENT0,
            gl.TEXTURE_2D,
            tex,
            0,
          );
          return { tex, fb };
        }),
      );
    }
    return this.targets.get(key)!;
  }
  render(
    doc: Project,
    width: number,
    height: number,
    time: number,
    media: Map<string, HTMLVideoElement | HTMLImageElement>,
    preview?: Slot,
    raw = false,
    watermark?: WatermarkStyle,
  ) {
    const gl = this.gl;
    const mark = watermark && !preview && !raw && this.markTexture();
    if (mark) {
      gl.activeTexture(gl.TEXTURE1);
      gl.bindTexture(gl.TEXTURE_2D, mark);
      gl.activeTexture(gl.TEXTURE0);
    }
    const thumb = width === 160 && height === 90;
    if ((!thumb || this.canvas.width < width) && this.canvas.width !== width)
      this.canvas.width = width;
    if (
      (!thumb || this.canvas.height < height) &&
      this.canvas.height !== height
    )
      this.canvas.height = height;
    const targets = this.buffers(width, height);
    gl.enable(gl.SCISSOR_TEST);
    gl.scissor(0, 0, width, height);
    gl.viewport(0, 0, width, height);
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    gl.clearColor(0, 0, 0, 1);
    gl.clear(gl.COLOR_BUFFER_BIT);
    const warps = doc.mapping.warpViews.filter((w) => w.isVisible);
    for (const slot of preview ? [preview] : doc.play.slots) {
      if (!preview && !slot.isVisible) continue;
      const a = slot.apexAdjust,
        name = slot.input.name,
        video = media.get(name),
        ready =
          video instanceof HTMLImageElement
            ? video.complete && !!video.naturalWidth
            : video && video.readyState >= 2,
        sourceAspect =
          video instanceof HTMLImageElement
            ? video.naturalWidth / video.naturalHeight
            : video?.videoWidth && video.videoWidth / video.videoHeight;
      let id = name.startsWith("solid:") ? 999 : names.indexOf(name);
      if (
        slot.input.kind === "video" &&
        name.includes("apex-demo-pulse") &&
        !video
      )
        id = -2;
      else if (id === -1 && !ready) continue;
      gl.disable(gl.BLEND);
      gl.disable(gl.STENCIL_TEST);
      gl.bindFramebuffer(gl.FRAMEBUFFER, targets[0].fb);
      gl.bindTexture(gl.TEXTURE_2D, this.video);
      if (video && ready)
        gl.texImage2D(
          gl.TEXTURE_2D,
          0,
          gl.RGBA,
          gl.RGBA,
          gl.UNSIGNED_BYTE,
          video,
        );
      const start = this.source(id, thumb);
      start("selector", id);
      start("clockTime", time);
      start("tune", a.speed, a.density, a.hue, a.saturation);
      start("gain", a.brightness);
      if (id === 999)
        start(
          "solid",
          ...[7, 9, 11].map((i) => parseInt(name.slice(i, i + 2), 16) / 255),
        );
      this.draw(full);
      let index = 0;
      const crop = slot.cropRect;
      if (!raw)
        for (let i = 0; i <= slot.fxStack.length; i++) {
          const gate = i === slot.fxCropSplitIndex,
            item = slot.fxStack[i];
          const stages: number[][] = [];
          if (gate) stages.push([0, 0, 0, 0]);
          if (item && item.isEnabled !== false) {
            const values = fxUniforms(item);
            if (values?.[0]) stages.push(values);
          }
          for (const [code, p1, intensity, p2 = 0] of stages) {
            if (!code && crop.w === 1 && crop.h === 1) continue;
            gl.bindTexture(gl.TEXTURE_2D, targets[index].tex);
            index = 1 - index;
            gl.bindFramebuffer(gl.FRAMEBUFFER, targets[index].fb);
            const pass = this.fx();
            pass("selector", code);
            pass("params", p1, p2, intensity);
            pass("clockTime", time);
            pass("crop", crop.x, crop.y, crop.w, crop.h);
            this.draw(full);
          }
        }
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
      gl.bindTexture(gl.TEXTURE_2D, targets[index].tex);
      const draw = this.projection(-1);
      const shape = (w: Warp, mask = false) => {
        const g = w.apexShapeGeometry;
        draw(
          "shape",
          w.kind === "sphere" ? (w.isSphere ? 2 : 1) : 0,
          raw ? 0 : Math.max(a.glow, slot.borderGlowEnabled ? 0.6 : 0),
          raw ? 1 : preview ? Math.max(0.25, slot.opacity) : slot.opacity,
          0,
        );
        draw(
          "radius",
          ...g.roundedCorners.map((v) => (v ? w.cornerRadius : 0)),
        );
        draw(
          "transformUV",
          g.uvFlipH ? -1 : 1,
          g.uvFlipV ? -1 : 1,
          g.uvRotationQuarterTurns,
        );
        const ps = w.points,
          d = (i: number, j: number) =>
            Math.hypot(
              (ps[i].x - ps[j].x) * width,
              (ps[i].y - ps[j].y) * height,
            );
        const ratio =
          (d(0, 1) + d(2, 3)) /
          (d(0, 3) + d(1, 2)) /
          (((sourceAspect || 16 / 9) * crop.w) / crop.h);
        const factor = mask || raw || a.fitMode === "Crop" ? 1 : ratio;
        const k =
          a.fitMode === "Aspect" ? Math.min(1, factor) : Math.max(1, factor);
        draw("fit", factor / k, 1 / k);
        if (mark && watermark && !mask) {
          // Square on the wall: size from the shape's shorter side in target pixels.
          const xs = ps.map((p) => p.x * width),
            ys = ps.map((p) => p.y * height),
            pw = Math.max(1, Math.max(...xs) - Math.min(...xs)),
            ph = Math.max(1, Math.max(...ys) - Math.min(...ys)),
            side = watermark.sizeFraction * Math.min(pw, ph),
            [cx, cy] = watermark.center;
          draw(
            "watermarkRect",
            cx - side / pw / 2,
            cy - side / ph / 2,
            side / pw,
            side / ph,
          );
          draw("watermarkOpacity", watermark.opacity);
          draw("watermarkTex", 1);
        } else draw("watermarkOpacity", 0);
        this.draw(w);
      };
      if (!preview && slot.maskWarpIDs.length) {
        gl.enable(gl.STENCIL_TEST);
        gl.stencilMask(255);
        gl.clear(gl.STENCIL_BUFFER_BIT);
        gl.stencilFunc(gl.ALWAYS, 1, 255);
        gl.stencilOp(gl.KEEP, gl.KEEP, gl.REPLACE);
        gl.colorMask(false, false, false, false);
        for (const w of warps)
          if (slot.maskWarpIDs.includes(w.warpID)) shape(w, true);
        gl.colorMask(true, true, true, true);
        gl.stencilMask(0);
        gl.stencilFunc(gl.EQUAL, slot.maskInverse ? 0 : 1, 255);
        gl.stencilOp(gl.KEEP, gl.KEEP, gl.KEEP);
      }
      gl.enable(gl.BLEND);
      if (preview || slot.fillViewEnabled) shape(full);
      if (!preview) for (const w of warps) if (assigned(slot, w)) shape(w);
      gl.disable(gl.STENCIL_TEST);
    }
    return this.canvas;
  }
}
