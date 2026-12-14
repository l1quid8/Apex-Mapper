// Build directly from the iOS source functions. Keep the entry points, uniforms,
// sampler bindings and the Metal -> ES 3.0 translation local to this prototype.
import { existsSync, readFileSync, writeFileSync } from "node:fs";
const local = (path) => new URL(path, import.meta.url);
// Avoid restarting live Vite sessions when tests regenerate identical modules.
function generate(path, text) {
  if (!existsSync(path) || readFileSync(path, "utf8") !== text)
    writeFileSync(path, text);
}
const read = (name) =>
  readFileSync(
    local(
      "../ios/Packages/ApexRender/Sources/ApexRender/Shaders/" +
        name +
        ".metal",
    ),
    "utf8",
  );
const base = read("ApexShaders"),
  library = read("ApexVisualLibrary");
function section(s, start, end) {
  const i = s.indexOf(start),
    j = s.indexOf(end, i + 1);
  if (i < 0 || j < 0) throw Error("Native shader contract changed at " + start);
  return s.slice(i, j);
}
const prelude = `
#define saturate(x) clamp(x,0.,1.)
float ramp(float a,float b,float x){float v=clamp((x-a)/(b-a),0.,1.);return v*v*(3.-2.*v);}
`;
function translate(s) {
  return (
    prelude +
    s
      .replaceAll("static ", "")
      .replaceAll("float2", "vec2")
      .replaceAll("float3", "vec3")
      .replaceAll("float4", "vec4")
      .replaceAll("int2", "ivec2")
      .replaceAll("atan2(", "atan(")
      .replaceAll("fmod(", "mod(")
      .replaceAll("smoothstep(", "ramp(")
      .replaceAll("uint id)", "int id)")
  );
}
const core = section(
  base,
  "static float3 cosinePalette",
  "fragment float4 apex_procedural_fragment",
)
  .replace(/(?<![.\w])([0-9]+)(?=\*)/g, "$1.0")
  .replace(/\*(\d+)\b(?!\.)/g, "*$1.0");
const sources =
  translate(core + section(library, "#define VL_PI", "// Turns a colour")) +
  `
vec3 visual(int id,vec2 p,float t){
 if(id>=25)return vlLibraryPattern(p,t,id);
 if(id>=3)return studioPattern(p,t,id);
 if(id==2)return evalCalibrationGrid(p,t*.4,8.,1.,1.);
 if(id==1)return evalFlowGradient(p,t*.8,2.4,.9,1.);
 return evalDiscoPrism(p,t,5.,.65,1.);
}
`;
const effects = translate(
  section(base, "static float3 rotateHue", "static float3 spectral") +
    "vec4 effect(sampler2D sourceTex,vec2 uv,int code,float param1,float param2,float intensity,float time){\n" +
    section(
      base,
      "float amt = saturate(u.intensity);",
      "static float roundedRectCornerSDF",
    )
      .replaceAll("float2 uv = in.uv;", "")
      .replaceAll("u.effectKind", "code")
      .replaceAll("u.aux.x", "param2")
      .replaceAll(
        "float2(u.time * speed, 0.0)",
        "float2(u.time * speed, u.time * param2)",
      )
      .replaceAll("u.", "")
      .replace(/constexpr sampler repeatSampler.*;/, "")
      .replaceAll("sourceTex.sample(linearSampler,", "texture(sourceTex,")
      .replace(
        "sourceTex.sample(repeatSampler, shifted)",
        "texture(sourceTex, fract(shifted))",
      )
      .replace("sourceTex.get_width()", "textureSize(sourceTex,0).x")
      .replace("sourceTex.get_height()", "textureSize(sourceTex,0).y"),
);
generate(
  local("src/visuals.ts"),
  "export const sourceGLSL=" +
    JSON.stringify(sources) +
    "\nexport const fxGLSL=" +
    JSON.stringify(effects) +
    "\n",
);
const swift = readFileSync(
  local("../ios/Packages/ApexMedia/Sources/ApexMedia/VisualCatalog.swift"),
  "utf8",
);
const shaders = [
  ...section(
    swift,
    "public var displayName: String",
    "public var shaderIndex:",
  ).matchAll(/case \.(\w+): return "([^"]+)"/g),
];
const terms = new Map(
  [
    ...swift
      .slice(swift.indexOf("var searchTerms"))
      .matchAll(/case \.(\w+): return (christmas \+ )?\[([^\]]*)\]/g),
  ].map(([, name, xmas, words]) => [
    name,
    (xmas ? "christmas xmas holiday festive winter " : "") +
      words.replaceAll('"', ""),
  ]),
);
const indices = new Map(
  [
    ...section(
      swift,
      "public var shaderIndex:",
      "public var isLibraryVisual:",
    ).matchAll(/case \.(\w+): return (\d+)/g),
  ].map(([, name, index]) => [name, Number(index)]),
);
shaders.sort((a, b) => indices.get(a[1]) - indices.get(b[1]));
if (
  shaders.length !== 49 ||
  indices.size !== 49 ||
  shaders.some(([, name], i) => indices.get(name) !== i)
)
  throw Error("Update visual catalog");
generate(
  local("src/library.ts"),
  "export const library=" +
    JSON.stringify(
      shaders.map(([, name, title]) => ({
        name,
        title,
        terms: terms.get(name) || "",
      })),
    ) +
    "\n",
);
