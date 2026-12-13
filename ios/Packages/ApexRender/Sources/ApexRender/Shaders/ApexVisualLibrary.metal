#include <metal_stdlib>
using namespace metal;

// Apex Mapper visual library.
//
// Original procedural sources for the Visual Browser, kept apart from `ApexShaders.metal` so the
// renderer can compile them in the background instead of on the launch path. `StarterShaderID`
// cases with `isLibraryVisual` are drawn by `apex_library_fragment` at the end of this file, and
// their `shaderIndex` picks the pattern in `vlLibraryPattern`.
//
// Every pattern follows the same contract:
//   uv  source space of the slot, (0,0) top-left and y down. The Density slider scales it about
//       the centre, so a pattern has to keep working outside 0...1.
//   t   show time multiplied by the slot speed. It can stand still or run backwards.
// Empty areas stay black. A projector adds no light there, so the visual sits on the wall
// without a lit rectangle around it.
// Patterns call `vlPow`, `vlSmooth`, `vlAngle` and `vlMod`, never the built-ins they replace:
// Metal leaves those undefined for inputs that turn up here. VisualLibraryTests enforces it.

struct LibraryVertexOut {
    float4 position [[position]];
    float2 uv;
};

// Same layout as `ProceduralUniforms` in ApexShaders.metal and RenderTypes.swift (48 bytes).
struct LibraryUniforms {
    float time;
    uint shaderIndex;
    float2 resolution;
    float4 paramA; // x = speed
    float4 paramB; // x = hue turn, y = saturation, z = density, w = brightness
};

vertex LibraryVertexOut apex_library_vertex(uint vid [[vertex_id]]) {
    constexpr float2 positions[4] = {
        float2(-1.0,  1.0),
        float2( 1.0,  1.0),
        float2(-1.0, -1.0),
        float2( 1.0, -1.0)
    };
    constexpr float2 uvs[4] = {
        float2(0.0, 0.0),
        float2(1.0, 0.0),
        float2(0.0, 1.0),
        float2(1.0, 1.0)
    };
    LibraryVertexOut out;
    out.position = float4(positions[vid], 0.0, 1.0);
    out.uv = uvs[vid];
    return out;
}

#define VL_PI 3.14159265
#define VL_TAU 6.2831853

// MARK: Shared helpers

// Integer mixing keeps the random values identical on every GPU and stable far from the origin.
static uint vlMix(uint x) {
    x ^= x >> 16;
    x *= 0x7feb352du;
    x ^= x >> 15;
    x *= 0x846ca68bu;
    x ^= x >> 16;
    return x;
}

// One multiply round over a lattice point: cheap enough to call for every noise corner.
static uint vlCellSeed(float2 cell) {
    int2 c = int2(floor(cell));
    uint h = uint(c.x) * 0x9e3779b1u + uint(c.y) * 0x85ebca6bu;
    h ^= h >> 15;
    h *= 0x2c1b3c6du;
    h ^= h >> 12;
    return h;
}

static float vlUnit(uint h) {
    return float(h >> 8) * (1.0 / 16777216.0);
}

static float vlRand(float2 cell) {
    return vlUnit(vlCellSeed(cell));
}

static float vlRand(float2 cell, uint salt) {
    return vlUnit(vlMix(vlCellSeed(cell) + salt * 0x632be5abu));
}

static float2 vlRand2(float2 cell) {
    uint h = vlCellSeed(cell);
    return float2(vlUnit(h), vlUnit(vlMix(h + 0x51ed270bu)));
}

// Fully mixed bits for one cell. `vlPart` cuts three independent 10-bit values out of them,
// and `vlNext` steps to three more, so a shape can draw all of its randomness from one lookup.
static uint vlHash(float2 cell) {
    return vlMix(vlCellSeed(cell));
}

static uint vlNext(uint h) {
    return vlMix(h + 0x9e3779b9u);
}

static float vlPart(uint h, uint k) {
    return float((h >> (k * 10u)) & 1023u) * (1.0 / 1023.0);
}

static float vlMod(float x, float y) {
    return x - y * floor(x / y);
}

// The Metal spec leaves `pow`, `smoothstep` and `atan2` undefined for inputs these patterns
// produce, so the three helpers below stand in for them everywhere in this file.

// `pow` for a base that is meant to be positive. Fast-math `pow` is exp2(y * log2(x)), which has
// no answer at or below zero, and rounding can carry a base such as sin(pi * k) just under it.
static float vlPow(float base, float exponent) {
    return pow(max(base, 1e-6), exponent);
}

// `smoothstep` with its formula written out, so the edges may come in either order. The built-in
// is undefined when edge0 > edge1, and most fades here run from the outer edge inwards.
static float vlSmooth(float edge0, float edge1, float x) {
    float k = saturate((x - edge0) / (edge1 - edge0));
    return k * k * (3.0 - 2.0 * k);
}

// Angle of `p` from the +x axis. `atan2(0, 0)` is undefined and can come back NaN, which would
// leave a hole in the pixel at the exact centre of a pattern, so that one point gets angle 0.
static float vlAngle(float2 p) {
    if (p.x == 0.0 && p.y == 0.0) { return 0.0; }
    return atan2(p.y, p.x);
}

static float vlNoise(float2 p) {
    float2 i = floor(p);
    float2 f = p - i;
    float2 w = f * f * (3.0 - 2.0 * f);
    return mix(mix(vlRand(i), vlRand(i + float2(1.0, 0.0)), w.x),
               mix(vlRand(i + float2(0.0, 1.0)), vlRand(i + float2(1.0, 1.0)), w.x),
               w.y);
}

static float vlFbm(float2 p, int octaves) {
    float sum = 0.0;
    float amp = 0.5;
    for (int i = 0; i < octaves; i++) {
        sum += amp * vlNoise(p);
        p = float2(1.6 * p.x - 1.2 * p.y, 1.2 * p.x + 1.6 * p.y) + 7.3;
        amp *= 0.5;
    }
    return sum;
}

static float vlSegment(float2 p, float2 a, float2 b) {
    float2 pa = p - a;
    float2 ba = b - a;
    float h = saturate(dot(pa, ba) / max(dot(ba, ba), 1e-6));
    return length(pa - ba * h);
}

// 1 inside a...b, with soft edges `aa` wide.
static float vlBand(float k, float a, float b, float aa) {
    return vlSmooth(a - aa, a + aa, k) * (1.0 - vlSmooth(b - aa, b + aa, k));
}

static float3 vlSpectrum(float phase) {
    return 0.55 + 0.45 * cos(VL_TAU * (phase + float3(0.0, 0.33, 0.67)));
}

// The five colours of a classic string of lights.
static float3 vlBulbColor(float n) {
    float k = vlMod(floor(n), 5.0);
    if (k < 0.5) return float3(1.0, 0.13, 0.10);
    if (k < 1.5) return float3(0.12, 0.95, 0.28);
    if (k < 2.5) return float3(1.0, 0.70, 0.12);
    if (k < 3.5) return float3(0.16, 0.42, 1.0);
    return float3(1.0, 0.26, 0.72);
}

// Signed distance to a five-point star with one tip up. Negative inside.
static float vlStar(float2 p, float outer, float inner) {
    float sector = VL_TAU / 5.0;
    float a = vlAngle(float2(-p.y, p.x));
    a = abs(fract(a / sector + 0.5) - 0.5) * sector;
    float2 w = length(p) * float2(cos(a), sin(a));
    float2 tip = float2(outer, 0.0);
    float2 notch = inner * float2(cos(sector * 0.5), sin(sector * 0.5));
    float2 e = notch - tip;
    return dot(w - tip, normalize(float2(e.y, -e.x)));
}

// MARK: Christmas

// 25. Soft snowfall in six depth layers. Near flakes are large and out of focus.
static float3 vlFirstSnow(float2 uv, float t) {
    float3 col = float3(0.0);
    for (int i = 0; i < 6; i++) {
        float layer = float(i);
        float depth = layer / 5.0;
        float cells = mix(4.5, 17.0, depth);
        float fall = mix(0.16, 0.055, depth);
        float2 q = uv * cells;
        q.x += 0.45 * sin(t * 0.45 + layer * 1.9 + uv.y * 2.6) + layer * 3.0;
        float column = floor(q.x);
        float lane = vlRand(float2(column, layer));
        q.y += lane * 9.0 - t * fall * cells * (0.8 + 0.4 * lane);
        float2 cell = float2(column, floor(q.y));
        uint h = vlHash(cell + layer * 31.0);
        if ((h >> 30) == 0u) { continue; }
        float3 rnd = float3(vlPart(h, 0u), vlPart(h, 1u), vlPart(h, 2u));
        float focus = 1.0 - min(abs(depth - 0.4) / 0.6, 1.0);
        float radius = mix(0.07, 0.16, rnd.x) * mix(1.35, 0.9, depth);
        float2 centre = radius + (1.0 - 2.0 * radius) * rnd.yz;
        float room = min(centre.x - radius, 1.0 - radius - centre.x);
        centre.x += 0.7 * room * sin(t * (0.6 + rnd.x) + rnd.y * VL_TAU);
        float d = length(q - cell - centre);
        float flake = vlSmooth(radius, radius * mix(0.05, 0.55, focus), d);
        float twinkle = 0.8 + 0.2 * sin(t * 3.0 * (0.5 + rnd.x) + rnd.z * 40.0);
        float3 tint = mix(float3(0.70, 0.85, 1.0), float3(1.0), focus);
        col += tint * flake * twinkle * mix(0.32, 1.0, focus);
    }
    return col;
}

// 26. Four glossy candy canes side by side. Neighbours twist in opposite directions.
static float3 vlCandyCane(float2 uv, float t) {
    float canes = 4.0;
    float x = uv.x * canes;
    float index = floor(x);
    float s = 2.0 * (x - index) - 1.0;
    float body = 1.0 - vlSmooth(0.88, 0.95, abs(s));
    float theta = asin(clamp(s / 0.95, -1.0, 1.0));
    float hand = vlMod(index, 2.0) < 0.5 ? 1.0 : -1.0;
    float k = fract(hand * theta / VL_PI + uv.y * canes - t * 0.35);
    float facing = cos(theta);
    // Stripes bunch up toward the silhouette, so the edge softening widens with them.
    float aa = 0.006 + 0.004 / max(facing, 0.12);
    float3 col = float3(0.97, 0.95, 0.93);
    float3 red = float3(0.86, 0.04, 0.10);
    col = mix(col, red, vlBand(k, 0.05, 0.37, aa));
    col = mix(col, red, vlBand(k, 0.49, 0.545, aa));
    col = mix(col, float3(0.05, 0.55, 0.22), vlBand(k, 0.61, 0.665, aa));
    col = mix(col, red, vlBand(k, 0.73, 0.785, aa));
    // Two highlights across each cane. The offsets are negative on one side, so they are
    // squared by multiplying.
    float nearLight = (s + 0.36) / 0.10;
    float farLight = (s - 0.58) / 0.07;
    float gloss = exp(-nearLight * nearLight) * 0.55 + exp(-farLight * farLight) * 0.12;
    return (col * (0.30 + 0.70 * facing) + gloss) * body;
}

// 27. A peppermint wheel that turns and breathes. It fills the square so circles crop it cleanly.
static float3 vlPeppermintSwirl(float2 uv, float t) {
    float2 p = 2.0 * uv - 1.0;
    float r = length(p);
    float a = vlAngle(p);
    float twist = 1.9 + 0.5 * sin(t * 0.5);
    float k = fract((a + twist * r - t * 0.45) / VL_TAU * 6.0);
    float aa = 0.0045 / max(r, 0.03);
    float3 red = float3(0.88, 0.04, 0.11);
    float3 col = float3(0.98, 0.96, 0.94);
    col = mix(col, red, vlBand(k, 0.04, 0.44, aa));
    col = mix(col, red, vlBand(k, 0.60, 0.665, aa));
    col = mix(col, red, vlBand(k, 0.775, 0.84, aa));
    col = mix(col, float3(0.98, 0.96, 0.94), vlSmooth(0.10, 0.06, r));
    float dome = 0.80 + 0.20 * cos(min(r, 1.4) * 1.3);
    float2 h = p - float2(-0.36, -0.40);
    return col * dome + exp(-dot(h, h) * 9.0) * 0.30;
}

// 28. Draped strings of coloured bulbs that fade in and out at their own pace.
static float3 vlTwinkleLights(float2 uv, float t) {
    float3 col = float3(0.0);
    float pitch = 0.2;
    float span = 0.5;
    float spacing = 0.1;
    float nearestRow = floor((uv.y - 0.05) / pitch);
    for (int j = -1; j <= 1; j++) {
        float row = nearestRow + float(j);
        float top = 0.05 + row * pitch;
        // A string only reaches a little above its anchors and a little below its lowest bulb.
        if (uv.y - top < -0.10 || uv.y - top > 0.26) { continue; }
        float rr = vlRand(float2(row, 91.0));
        float xs = uv.x + rr * 0.37;
        float sag = 0.085 + 0.03 * rr;
        float sp = fract(xs / span);
        float wire = top + sag * 4.0 * sp * (1.0 - sp);
        col += float3(0.03, 0.11, 0.05) * vlSmooth(0.0045, 0.0015, abs(uv.y - wire));
        float first = floor(xs / spacing - 0.5);
        for (int m = 0; m <= 1; m++) {
            float n = first + float(m);
            float bx = (n + 0.5) * spacing;
            float bsp = fract(bx / span);
            float by = top + sag * 4.0 * bsp * (1.0 - bsp) + 0.022;
            float2 d = float2(xs - bx, (uv.y - by) * 0.78);
            float h = vlRand(float2(n, row * 7.0 + 3.0));
            float twinkle = 0.40 + 0.60 * vlSmooth(-0.35, 0.8, sin(t * (1.1 + 2.3 * h) + h * 40.0));
            float3 tint = vlBulbColor(n + row * 2.0);
            float core = exp(-dot(d, d) / (0.0135 * 0.0135));
            float halo = exp(-length(d) / 0.030) * 0.55;
            col += (mix(tint, float3(1.0), 0.6) * core + tint * halo) * twinkle;
        }
    }
    return col;
}

// 29. Six-sided ice crystals. Every flake grows its own branches, turns, and drifts down.
static float3 vlFrostCrystals(float2 uv, float t) {
    float3 col = float3(0.0);
    for (int i = 0; i < 2; i++) {
        float layer = float(i);
        float cells = i == 0 ? 2.6 : 5.4;
        float2 q = uv * cells + layer * 11.0;
        float column = floor(q.x);
        float lane = vlRand(float2(column, 40.0 + layer));
        q.y += lane * 5.0 - t * (i == 0 ? 0.045 : 0.028) * cells * (0.7 + 0.6 * lane);
        float2 cell = float2(column, floor(q.y));
        uint h0 = vlHash(cell + layer * 57.0);
        uint h1 = vlNext(h0);
        uint h2 = vlNext(h1);
        uint h3 = vlNext(h2);
        float size = mix(0.26, 0.40, vlPart(h0, 0u));
        float2 centre = 0.5 + (0.43 - size) * (2.0 * float2(vlPart(h0, 1u), vlPart(h0, 2u)) - 1.0);
        float2 d = q - cell - centre;
        float spin = t * mix(-0.22, 0.22, vlPart(h1, 0u)) + vlPart(h1, 1u) * VL_TAU;
        float sector = VL_TAU / 6.0;
        float ang = vlAngle(d) + spin;
        ang = abs(fract(ang / sector + 0.5) - 0.5) * sector;
        // One 30 degree wedge of the flake, with the arm running along +x from 0 to 1.
        float2 w = length(d) * float2(cos(ang), sin(ang)) / size;
        float dist = vlSegment(w, float2(0.0), float2(1.0, 0.0));
        for (int b = 0; b < 3; b++) {
            // A branch no longer than its distance from the centre stays inside the wedge.
            float at = 0.34 + 0.22 * float(b) + 0.05 * (vlPart(h2, uint(b)) - 0.5);
            float reach = at * mix(0.35, 0.95, vlPart(h3, uint(b))) * (b == 2 ? 0.45 : 1.0);
            dist = min(dist, vlSegment(w, float2(at, 0.0), float2(at, 0.0) + float2(0.5, 0.8660254) * reach));
        }
        float plate = mix(0.14, 0.30, vlPart(h1, 2u));
        dist = min(dist, abs(dot(w, float2(0.8660254, 0.5)) - plate * 0.8660254));
        dist *= size;
        float px = cells / 768.0;
        float weight = i == 0 ? 2.6 : 1.7;
        float core = vlSmooth(weight * px, 0.5 * weight * px, dist);
        float glow = exp(-dist * 46.0) * 0.45;
        float shimmer = 0.75 + 0.25 * sin(t * 1.3 + vlPart(h0, 0u) * 30.0);
        float level = (i == 0 ? 1.0 : 0.5) * shimmer;
        col += (float3(0.92, 0.97, 1.0) * core + float3(0.40, 0.72, 1.0) * glow) * level;
    }
    return col;
}

static float3 vlTartanThread(float u) {
    float k = fract(u);
    float aa = 0.004;
    float3 c = float3(0.70, 0.04, 0.07);
    c = mix(c, float3(0.02, 0.30, 0.12), vlBand(k, 0.36, 0.64, aa));
    c = mix(c, float3(0.01, 0.05, 0.03), vlBand(k, 0.32, 0.36, aa) + vlBand(k, 0.64, 0.68, aa));
    c = mix(c, float3(0.95, 0.78, 0.25), vlBand(k, 0.16, 0.185, aa) + vlBand(k, 0.49, 0.51, aa));
    c = mix(c, float3(0.95, 0.95, 0.90), vlBand(k, 0.815, 0.84, aa));
    return c;
}

// 30. Red and green tartan with gold and white lines, woven in twill, sliding slowly.
static float3 vlHolidayPlaid(float2 uv, float t) {
    float2 q = uv * 3.0 + float2(t * 0.035, t * 0.02);
    float3 warp = vlTartanThread(q.x);
    float3 weft = vlTartanThread(q.y + 0.31);
    float rib = abs(fract((q.x + q.y) * 32.0) - 0.5) * 2.0;
    float3 col = mix(warp, weft, mix(0.5, vlSmooth(0.3, 0.7, rib), 0.7));
    float sheen = vlPow(0.5 + 0.5 * sin((uv.x - uv.y) * 2.2 + t * 0.6), 6.0);
    return col * (0.80 + 0.38 * sheen) * (0.92 + 0.08 * vlNoise(q * 140.0));
}

// 31. Glass ornaments on gold strings, swinging like slow pendulums.
static float3 vlBaubles(float2 uv, float t) {
    float3 col = float3(0.0);
    float pitch = 0.2;
    float nearest = floor(uv.x / pitch);
    float3 light = normalize(float3(-0.45, -0.55, 0.70));
    float3 halfway = normalize(light + float3(0.0, 0.0, 1.0));
    for (int j = -1; j <= 1; j++) {
        float n = nearest + float(j);
        uint h = vlHash(float2(n, 5.0));
        float3 rnd = float3(vlPart(h, 0u), vlPart(h, 1u), vlPart(h, 2u));
        // The strings are tied off well above the frame, out of sight even when zoomed out.
        float2 pivot = float2((n + 0.5) * pitch + (rnd.x - 0.5) * 0.05, -0.5);
        if (abs(uv.x - pivot.x) > 0.26) { continue; }
        float len = mix(0.75, 1.25, rnd.y);
        float radius = mix(0.068, 0.100, rnd.z);
        float swing = 0.075 * sin(t * 1.7 / sqrt(len) + rnd.x * VL_TAU);
        float2 axis = float2(sin(swing), cos(swing));
        float2 centre = pivot + axis * len;
        float2 rel = uv - centre;
        float along = dot(rel, axis);
        float across = dot(rel, float2(axis.y, -axis.x));
        float d = length(rel);

        // Neighbours never share a colour: the palette is walked two steps at a time.
        float kind = vlMod(n * 2.0, 5.0);
        float3 base = float3(0.85, 0.05, 0.10);
        if (kind > 0.5) base = float3(0.95, 0.66, 0.14);
        if (kind > 1.5) base = float3(0.05, 0.55, 0.20);
        if (kind > 2.5) base = float3(0.10, 0.30, 0.88);
        if (kind > 3.5) base = float3(0.76, 0.79, 0.86);

        float cord = vlSmooth(0.0034, 0.0012, vlSegment(uv, pivot, centre - axis * radius * 1.2));
        col = mix(col, float3(0.50, 0.40, 0.16), cord);
        col += base * exp(-max(d - radius, 0.0) * 42.0) * 0.20;
        if (d > radius * 1.3) { continue; }

        float cap = step(abs(across), radius * 0.24) * step(-radius * 1.22, along) * step(along, -radius * 0.9);
        float capShade = 0.55 + 0.45 * cos(across / (radius * 0.24) * 1.4);
        col = mix(col, float3(0.95, 0.76, 0.30) * capShade, cap);

        float ball = vlSmooth(radius, radius - 0.0035, d);
        float2 nxy = rel / radius;
        float3 nrm = float3(nxy, sqrt(max(1.0 - dot(nxy, nxy), 0.0)));
        float diffuse = max(dot(nrm, light), 0.0);
        float shine = vlPow(dot(nrm, halfway), 70.0);
        float rim = vlPow(1.0 - nrm.z, 3.0);
        float3 paint = base;
        if (rnd.x > 0.4) {
            // A band around the middle, edged in white. Gold baubles get a red one.
            float v = along / radius;
            float3 bandTint = kind > 0.5 && kind < 1.5 ? float3(0.80, 0.08, 0.10) : float3(1.0, 0.80, 0.30);
            paint = mix(paint, bandTint, vlBand(v, -0.20, 0.20, 0.02));
            paint = mix(paint, float3(1.0, 0.97, 0.90), vlBand(abs(v), 0.20, 0.26, 0.015));
        }
        float3 surface = paint * (0.16 + 0.84 * diffuse) + shine * 0.95 + paint * rim * 0.55;
        col = mix(col, surface, ball);
    }
    return col;
}

// 32. A tree drawn only with light: a turning spiral of bulbs, a ribbon of tinsel and a star.
static float3 vlTinselTree(float2 uv, float t) {
    float3 col = float3(0.0);
    float top = 0.17;
    float bottom = 0.90;
    float halfWidth = 0.37;
    float height = bottom - top;
    float h = (uv.y - top) / height;
    float x = uv.x - 0.5;
    float hc = saturate(h);

    if (h > -0.06 && h < 1.06 && abs(x) < halfWidth * hc + 0.07) {
        float onTree = step(0.0, h) * step(h, 1.0);
        float within = abs(x) / max(hc * halfWidth, 0.001);
        col += float3(0.0, 0.075, 0.030) * vlSmooth(1.05, 0.15, within) * (0.5 + 0.5 * hc) * onTree;

        // Tinsel: a second, slower helix drawn as one continuous thread.
        float phaseG = VL_TAU * 4.5 * hc + t * 0.55 + 1.0;
        float xg = halfWidth * hc * sin(phaseG);
        float slope = (halfWidth * sin(phaseG) + halfWidth * hc * cos(phaseG) * VL_TAU * 4.5) / height;
        float dg = abs(x - xg) / sqrt(1.0 + slope * slope);
        float frontG = vlSmooth(-1.0, 1.0, cos(phaseG));
        float glint = 0.62 + 0.38 * sin(hc * 400.0 + t * 5.0) * sin(hc * 131.0 - t * 3.0);
        col += float3(1.0, 0.80, 0.36) * exp(-dg * 420.0) * mix(0.12, 0.75, frontG) * glint * onTree;

        float bulbs = 84.0;
        float nearest = floor(h * bulbs + 0.5);
        for (int j = -3; j <= 3; j++) {
            float n = nearest + float(j);
            if (n < 1.0 || n > bulbs) { continue; }
            float hn = n / bulbs;
            float phase = VL_TAU * 7.0 * hn - t * 0.9;
            float front = vlSmooth(-1.0, 1.0, cos(phase));
            float2 d = uv - float2(0.5 + halfWidth * hn * sin(phase), top + hn * height);
            float size = mix(0.0060, 0.0105, front);
            float rnd = vlRand(float2(n, 3.0));
            float twinkle = 0.45 + 0.55 * vlSmooth(-0.4, 0.9, sin(t * (1.0 + 2.5 * rnd) + rnd * 50.0));
            float3 tint = vlBulbColor(n);
            float core = exp(-dot(d, d) / (size * size));
            float halo = exp(-length(d) / (size * 1.9)) * 0.32;
            col += (mix(tint, float3(1.0), 0.55) * core + tint * halo) * mix(0.28, 1.0, front) * twinkle;
        }
    }

    float2 sp = uv - float2(0.5, top - 0.032);
    float sr = length(sp);
    if (sr < 0.42) {
        float sd = vlStar(sp, 0.054, 0.023);
        float pulse = 0.85 + 0.15 * sin(t * 2.2);
        col += float3(1.0, 0.86, 0.42) * (vlSmooth(0.002, -0.002, sd) + 0.55 * exp(-max(sd, 0.0) * 42.0) * pulse);
        col += float3(1.0, 0.80, 0.40) * vlPow(abs(cos(vlAngle(sp) * 4.0 + t * 0.3)), 24.0)
            * exp(-sr * 15.0) * 0.5 * pulse;
    }

    float2 skirt = float2(x / 0.30, (uv.y - (bottom + 0.035)) / 0.018);
    col += float3(0.55, 0.36, 0.10) * exp(-dot(skirt, skirt)) * 0.35;
    return col;
}

// 33. One great star with long rays over a field of small twinkling ones.
static float3 vlNorthStar(float2 uv, float t) {
    float3 col = float3(0.0, 0.006, 0.026) * (1.0 - 0.5 * saturate(uv.y));
    for (int i = 0; i < 2; i++) {
        float cells = i == 0 ? 14.0 : 30.0;
        float2 q = uv * cells + float(i) * 19.0;
        float2 cell = floor(q);
        float2 rnd = vlRand2(cell);
        float mag = vlPow(vlRand(cell, 3u), 5.0);
        float d = length(q - cell - (0.15 + 0.7 * rnd));
        float twinkle = 0.6 + 0.4 * sin(t * (1.5 + 3.0 * rnd.x) + rnd.y * 30.0);
        float s = vlSmooth((i == 0 ? 0.11 : 0.15) * (0.4 + 0.6 * mag), 0.0, d);
        col += mix(float3(0.65, 0.80, 1.0), float3(1.0, 0.90, 0.75), rnd.x) * s * s * (0.4 + 0.9 * mag) * twinkle;
    }
    float2 d = uv - float2(0.5, 0.40);
    float breathe = 1.0 + 0.12 * sin(t * 1.1) + 0.05 * sin(t * 2.7 + 1.0);
    float r = length(d);
    float core = exp(-r * r * 2600.0) * 1.6;
    float halo = exp(-r * 13.0) * 0.55 + exp(-r * 4.0) * 0.10;
    float reach = (d.y > 0.0 ? 2.1 : 4.2) / breathe;
    float rayV = (exp(-abs(d.x) * 250.0) + 0.3 * exp(-abs(d.x) * 60.0)) * exp(-abs(d.y) * reach);
    float rayH = (exp(-abs(d.y) * 250.0) + 0.3 * exp(-abs(d.y) * 60.0)) * exp(-abs(d.x) * 5.5 / breathe);
    float2 dd = float2(d.x + d.y, d.x - d.y) * 0.70710678;
    float rayD = exp(-abs(dd.x) * 300.0) * exp(-abs(dd.y) * 13.0) + exp(-abs(dd.y) * 300.0) * exp(-abs(dd.x) * 13.0);
    col += float3(1.0, 0.95, 0.85) * core;
    col += float3(1.0, 0.84, 0.52) * (halo + rayV + 0.9 * rayH + 0.45 * rayD) * breathe;
    return col;
}

static float3 vlSatin(float across, float along, float t) {
    float3 gold = float3(0.98, 0.74, 0.22);
    float fold = 0.70 + 0.30 * cos(across * 2.4);
    float stitch = 1.0 - 0.35 * vlBand(abs(across), 0.74, 0.86, 0.04);
    float sheen = vlPow(0.5 + 0.5 * sin(along * 9.0 - t * 1.1), 8.0);
    return gold * fold * stitch + float3(1.0, 0.95, 0.75) * sheen * 0.30;
}

// Half-width of a bow loop at `a` (0 at the knot, 1 at the tip): pinched in, round at the end.
static float vlLoopWidth(float a, float width) {
    if (a <= 0.0 || a >= 1.0) { return -1.0; }
    return width * 1.5 * vlPow(a, 0.75) * sqrt(1.0 - a * a * a);
}

// 34. Foil-dot wrapping paper tied with a gold ribbon and bow. Made for boxes and cubes.
static float3 vlGiftWrap(float2 uv, float t) {
    float2 q = uv * 9.0;
    q.x += 0.5 * vlMod(floor(q.y), 2.0);
    float2 f = fract(q) - 0.5;
    float sheen = vlPow(0.5 + 0.5 * sin((uv.x + uv.y) * 3.2 - t * 1.3), 6.0);
    float3 paper = float3(0.60, 0.03, 0.07) * (0.92 + 0.08 * sin((uv.x - uv.y) * 150.0));
    float3 foil = mix(float3(0.95, 0.93, 0.88), float3(1.0, 0.85, 0.45), sheen);
    float3 col = mix(paper, foil, vlSmooth(0.26, 0.22, length(f))) * (0.88 + 0.30 * sheen);

    float2 p = uv - 0.5;
    float halfBand = 0.07;
    float bandH = vlSmooth(halfBand, halfBand - 0.004, abs(p.y));
    float bandV = vlSmooth(halfBand, halfBand - 0.004, abs(p.x));
    col *= 1.0 - 0.35 * vlSmooth(halfBand + 0.018, halfBand, abs(p.y)) * (1.0 - bandH);
    col = mix(col, vlSatin(p.y / halfBand, p.x, t), bandH);
    col *= 1.0 - 0.35 * vlSmooth(halfBand + 0.018, halfBand, abs(p.x)) * (1.0 - bandV);
    col = mix(col, vlSatin(p.x / halfBand, p.y, t), bandV);

    if (abs(p.x) > 0.36 || p.y < -0.24 || p.y > 0.34) { return col; }

    // The bow: tails first, then the two loops, then the knot on top.
    float3 gold = float3(1.0, 0.77, 0.24);
    float3 deep = float3(0.50, 0.31, 0.06);
    float side = p.x < 0.0 ? -1.0 : 1.0;
    float2 m = float2(abs(p.x), p.y);

    float2 tailDir = normalize(float2(0.135, 0.245));
    float tailLength = 0.29;
    float2 tr = m - float2(0.012, 0.018);
    float run = dot(tr, tailDir);
    float off = dot(tr, float2(-tailDir.y, tailDir.x));
    float tailHalf = 0.036;
    float notch = tailLength - 0.045 * (1.0 - abs(off) / tailHalf);
    float tail = vlSmooth(tailHalf, tailHalf - 0.004, abs(off)) * step(0.0, run) * vlSmooth(notch, notch - 0.004, run);
    col *= 1.0 - 0.30 * vlSmooth(tailHalf + 0.02, tailHalf, abs(off)) * step(0.0, run) * step(run, notch) * (1.0 - tail);
    float3 tailShade = mix(deep, gold, saturate(0.62 + 0.38 * cos(off / tailHalf * 1.3 + 0.5 * side))) * (0.78 + 0.22 * vlSmooth(0.0, 0.12, run));
    col = mix(col, tailShade, tail);

    float breathe = 1.0 + 0.03 * sin(t * 1.5);
    float2 loopDir = float2(cos(-0.42), sin(-0.42));
    float2 local = float2(dot(m, loopDir), dot(m, float2(-loopDir.y, loopDir.x)));
    float loopReach = 0.29 * breathe;
    float a = local.x / loopReach;
    float w = vlLoopWidth(a, 0.082);
    float loop = vlSmooth(w, w - 0.004, abs(local.y)) * step(0.0, w);
    float shadow = vlSmooth(w + 0.022, w, abs(local.y - 0.008)) * step(0.0, w);
    col *= 1.0 - 0.32 * shadow * (1.0 - loop);
    float edge = w > 0.0 ? saturate(1.0 - abs(local.y) / w) : 0.0;
    float3 loopShade = mix(deep, gold, saturate(0.45 + 0.55 * sin(saturate(a) * VL_PI))) * (0.80 + 0.30 * vlSmooth(0.0, 0.5, edge));
    loopShade += float3(1.0, 0.95, 0.75) * 0.22 * vlSmooth(0.55, 0.95, edge) * step(local.y, 0.0);
    col = mix(col, loopShade, loop);
    // The opening of the loop shows the darker inside of the ribbon.
    float wi = vlLoopWidth((a - 0.36) / 0.50, 0.036);
    float inner = vlSmooth(wi, wi - 0.005, abs(local.y)) * step(0.0, wi);
    col = mix(col, deep * (0.75 + 0.5 * saturate(a)), inner);

    float2 kq = abs(p) - float2(0.036, 0.044);
    float knot = vlSmooth(0.014, 0.010, length(max(kq, 0.0)) + min(max(kq.x, kq.y), 0.0));
    col = mix(col, gold * (0.82 + 0.26 * cos(p.x * 38.0)) , knot);
    return col;
}

// 35. A knitted jumper: snowflakes, zigzags and dots worked stitch by stitch, sliding sideways.
static float3 vlNordicKnit(float2 uv, float t) {
    float2 q = uv * 48.0;
    q.x += t * 1.4;
    float fx = fract(q.x);
    // Each stitch is a V, so its row boundary dips in the middle of the column.
    float rowCoord = q.y - abs(fx - 0.5) * 0.9;
    float sx = floor(q.x);
    float sy = floor(rowCoord);
    float fy = rowCoord - sy;

    float row = vlMod(sy, 28.0);
    float3 red = float3(0.66, 0.05, 0.08);
    float3 cream = float3(0.93, 0.91, 0.86);
    float3 green = float3(0.04, 0.32, 0.16);
    float3 yarn = red;
    if (row < 0.5 || (row > 3.5 && row < 4.5) || (row > 19.5 && row < 20.5) || (row > 23.5 && row < 24.5)) {
        yarn = cream;
    } else if (row < 3.5 || (row > 20.5 && row < 23.5)) {
        float r = row < 3.5 ? row - 1.0 : row - 21.0;
        bool zig = vlMod(sx + r, 4.0) < 0.5 || vlMod(sx - r, 4.0) < 0.5;
        yarn = zig ? cream : green;
    } else if (row < 19.5) {
        float my = abs(row - 12.0);
        float mx = abs(vlMod(sx, 16.0) - 8.0);
        float hi = max(mx, my);
        float lo = min(mx, my);
        bool flake = (lo < 0.5 && hi < 6.5)
            || (abs(hi - lo) < 0.5 && hi > 1.5 && hi < 5.5)
            || (abs(hi - 4.0) < 0.5 && abs(lo - 1.0) < 0.5)
            || (abs(hi - 5.0) < 0.5 && abs(lo - 2.0) < 0.5);
        float gx = abs(vlMod(sx + 8.0, 16.0) - 8.0);
        bool diamond = gx + my < 1.5;
        yarn = (flake || diamond) ? cream : red;
    } else {
        bool speck = abs(row - 26.0) < 0.5 && vlMod(sx, 4.0) > 1.5 && vlMod(sx, 4.0) < 2.5;
        yarn = speck ? cream : red;
    }

    float strand = 0.58 + 0.42 * vlPow(sin(VL_PI * fy), 0.7);
    float groove = 0.80 + 0.20 * vlSmooth(0.0, 0.14, fx) * vlSmooth(1.0, 0.86, fx);
    float fuzz = 0.93 + 0.07 * vlNoise(q * 3.0);
    return yarn * strand * groove * fuzz;
}

// 36. Strands of icicle lights. Bright drops run down each one and burst at the tip.
static float3 vlIcicleDrip(float2 uv, float t) {
    float strands = 14.0;
    float x = uv.x * strands;
    float n = floor(x);
    uint h = vlHash(float2(n, 77.0));
    float3 rnd = float3(vlPart(h, 0u), vlPart(h, 1u), vlPart(h, 2u));
    float dx = (x - n - 0.5 - (rnd.x - 0.5) * 0.4) / strands;
    float len = mix(0.45, 0.95, rnd.y);
    float speed = mix(0.35, 0.65, rnd.z);
    float cycle = len + 0.55;
    float lit = 1.0 - vlSmooth(len - 0.004, len + 0.004, uv.y);
    float bead = 0.70 + 0.30 * vlSmooth(0.5, 0.15, abs(fract(uv.y * 64.0) - 0.5));
    float beam = exp(-abs(dx) * 300.0) * bead + 0.45 * exp(-abs(dx) * 70.0);
    float3 col = float3(0.10, 0.35, 1.0) * 0.11 * lit * beam;
    // Two drops share each strand, half a cycle apart.
    for (int i = 0; i < 2; i++) {
        float head = vlMod(t * speed + rnd.x * 7.0 + float(i) * 0.5 * cycle, cycle) - 0.1;
        float behind = head - uv.y;
        float tail = behind > 0.0 ? exp(-behind * 5.5) : exp(behind * 90.0);
        float3 ice = mix(float3(0.10, 0.35, 1.0), float3(0.85, 0.97, 1.0), saturate(tail * 1.2));
        col += ice * tail * lit * beam;
        float2 drop = float2(dx, uv.y - head);
        col += float3(0.85, 0.97, 1.0) * exp(-dot(drop, drop) * 2400.0) * lit * 0.8;
        float sinceHit = (head - len) / speed;
        float2 tip = float2(dx, uv.y - len);
        col += float3(0.70, 0.92, 1.0) * (sinceHit > 0.0 ? exp(-sinceHit * 5.0) : 0.0) * exp(-dot(tip, tip) * 2200.0);
    }
    return col;
}

// MARK: Studio additions

// 37. A hearth fire: rolling flames with rising sparks.
static float3 vlEmberFire(float2 uv, float t) {
    float height = 1.0 - uv.y;
    float2 q = float2(uv.x * 4.2, uv.y * 1.7 + t * 1.25);
    q.x += (vlNoise(float2(uv.y * 1.6 - t * 0.5, 3.0 + t * 0.1)) - 0.5) * 1.2 * height;
    float flame = vlFbm(q, 4) * 1.2 + vlNoise(q * float2(2.4, 1.9) + float2(11.0, t * 1.3)) * 0.34;
    float falloff = height * (1.05 + 0.5 * vlPow(abs(uv.x - 0.5) * 2.0, 2.0));
    float heat = saturate((flame - 0.27) * 1.45 - falloff * 1.40);
    heat *= 0.93 + 0.07 * sin(t * 11.0 + uv.x * 3.0);
    float3 col = float3(0.90, 0.12, 0.02) * vlSmooth(0.0, 0.35, heat);
    col += float3(0.90, 0.45, 0.05) * vlSmooth(0.20, 0.62, heat);
    col += float3(0.30, 0.50, 0.15) * vlSmooth(0.55, 0.92, heat);
    col += float3(0.20, 0.20, 0.50) * vlSmooth(0.90, 1.0, heat);
    for (int i = 0; i < 2; i++) {
        float cells = i == 0 ? 9.0 : 15.0;
        float2 e = uv * cells;
        e.y += t * (i == 0 ? 0.22 : 0.15) * cells;
        e.x += 0.3 * sin(e.y * 0.7 + t * 0.8 + float(i));
        float2 cell = floor(e);
        uint h = vlHash(cell + float(i) * 40.0);
        if ((h >> 30) != 0u) { continue; }
        float2 rnd = float2(vlPart(h, 0u), vlPart(h, 1u));
        float d = length(e - cell - (0.2 + 0.6 * rnd));
        float flicker = 0.5 + 0.5 * sin(t * 9.0 * (0.5 + rnd.x) + rnd.y * 40.0);
        col += float3(1.0, 0.55, 0.12) * vlSmooth(0.08, 0.0, d) * flicker * vlSmooth(1.0, 0.25, height);
    }
    return col;
}

// 38. Slow wax blobs that meet, merge and part.
static float3 vlLavaLamp(float2 uv, float t) {
    float2 p = 2.0 * uv - 1.0;
    float field = 0.0;
    for (int i = 0; i < 7; i++) {
        float n = float(i);
        float2 rnd = vlRand2(float2(n, 23.0));
        float2 c = float2(0.62 * sin(t * (0.11 + 0.07 * rnd.x) + n * 2.4),
                          0.85 * sin(t * (0.17 + 0.09 * rnd.y) + n * 1.3 + 1.0));
        float radius = 0.20 + 0.12 * rnd.x;
        float2 d = p - c;
        field += radius * radius / (dot(d, d) + 1e-4);
    }
    float surface = vlSmooth(0.95, 1.08, field);
    float3 wax = mix(float3(1.0, 0.20, 0.42), float3(1.0, 0.72, 0.12), vlSmooth(1.0, 2.6, field));
    // The lamp is lit from its base.
    wax *= 0.80 + 0.30 * vlSmooth(-1.0, 1.0, p.y);
    float3 liquid = float3(0.40, 0.05, 0.50) * vlSmooth(0.25, 1.0, field) * 0.5;
    return mix(liquid, wax, surface);
}

// Distances to the nearest and second nearest wandering cell point.
static float2 vlCells(float2 p, float t) {
    float2 cell = floor(p);
    float2 f = p - cell;
    float2 best = float2(64.0);
    for (int j = -1; j <= 1; j++) {
        for (int i = -1; i <= 1; i++) {
            float2 o = float2(float(i), float(j));
            uint h = vlCellSeed(cell + o);
            float2 rnd = float2(vlUnit(h), vlUnit(h * 0x9e3779b1u));
            float2 v = o + 0.5 + 0.38 * sin(t * (0.6 + 0.5 * rnd.yx) + rnd * VL_TAU) - f;
            float d = dot(v, v);
            if (d < best.x) {
                best.y = best.x;
                best.x = d;
            } else if (d < best.y) {
                best.y = d;
            }
        }
    }
    return sqrt(best);
}

// 39. Sunlight on the floor of a pool: two drifting webs of light, bent by the ripples above.
static float3 vlPoolLight(float2 uv, float t) {
    float2 q = uv * 3.8;
    float2 bend = float2(sin(q.y * 1.7 + t * 0.6) + 0.5 * sin(q.y * 3.9 - t * 0.9 + q.x),
                         cos(q.x * 1.9 - t * 0.5) + 0.5 * cos(q.x * 4.3 + t * 0.7 + q.y));
    q += 0.21 * bend;
    float2 a = vlCells(q, t * 0.9);
    float2 b = vlCells(q * 1.7 + 11.0 + 0.25 * bend.yx, t * 1.2 + 4.0);
    float webA = vlPow(saturate(1.0 - (a.y - a.x) * 2.6), 6.0);
    float webB = vlPow(saturate(1.0 - (b.y - b.x) * 2.6), 6.0);
    float light = (webA * 0.9 + webB * 0.40 + webA * webB * 1.3) * (0.80 + 0.20 * bend.x * bend.y);
    float3 water = float3(0.0, 0.09, 0.19) + float3(0.0, 0.03, 0.05) * bend.x;
    return water + float3(0.42, 0.93, 1.0) * light;
}

// 40. Drifting clouds of coloured gas with a scatter of stars.
static float3 vlNebula(float2 uv, float t) {
    float2 q = uv * 2.4;
    float2 warp = float2(vlFbm(q + float2(0.0, t * 0.05), 3), vlFbm(q + float2(5.2, 1.3 - t * 0.04), 3));
    float2 qa = q + 3.2 * warp;
    float cloud = vlFbm(qa + float2(1.7, 9.2 + t * 0.03), 5);
    float veil = vlNoise(qa * 0.9 + float2(8.3, 2.8));
    float3 col = mix(float3(0.10, 0.02, 0.30), float3(0.85, 0.12, 0.55), vlSmooth(0.25, 0.75, veil));
    col = mix(col, float3(0.10, 0.65, 0.85), vlSmooth(0.45, 0.80, warp.y) * 0.8);
    col *= vlSmooth(0.32, 0.78, cloud) * 1.3;
    col += float3(1.0, 0.85, 0.70) * vlPow(cloud, 6.0) * 1.6;
    float2 s = uv * 26.0;
    float2 cell = floor(s);
    uint h = vlHash(cell);
    float2 rnd = float2(vlPart(h, 0u), vlPart(h, 1u));
    float star = vlSmooth(0.09, 0.0, length(s - cell - (0.15 + 0.7 * rnd))) * vlPow(vlPart(h, 2u), 6.0);
    col += float3(0.85, 0.92, 1.0) * star * (0.6 + 0.4 * sin(t * (1.5 + 3.0 * rnd.x) + rnd.y * 30.0));
    return col;
}

// 41. Stars streaking out from the centre.
static float3 vlWarpStars(float2 uv, float t) {
    float2 p = 2.0 * uv - 1.0;
    float r = length(p);
    float a = vlAngle(p);
    float3 col = float3(0.10, 0.22, 0.55) * exp(-r * 3.5) * 0.12;
    for (int i = 0; i < 3; i++) {
        float layer = float(i);
        float sectors = 70.0 + 46.0 * layer;
        float s = min((a / VL_TAU + 0.5) * sectors, sectors - 0.001);
        float sector = floor(s);
        float2 rnd = vlRand2(float2(sector, 50.0 + layer));
        float life = fract(rnd.y + t * (0.25 + 0.35 * rnd.x));
        float head = vlPow(life, 2.3) * 1.55;
        float streak = 0.012 + 0.07 * head;
        float along = head - r;
        float body = along > 0.0 ? exp(-along / streak) : exp(along * 90.0);
        float offset = (vlRand(float2(sector, 9.0 + layer)) - 0.5) * 0.5;
        float across = abs(s - sector - 0.5 - offset) / sectors * VL_TAU * r;
        float width = 0.0022 + 0.006 * head;
        float trace = exp(-across * across / (width * width));
        float bright = vlSmooth(0.0, 0.25, life) * (1.0 - vlSmooth(0.92, 1.0, life));
        col += mix(float3(0.60, 0.80, 1.0), float3(1.0, 0.90, 0.80), rnd.x) * trace * body * bright * 1.3;
    }
    return col;
}

// 42. Columns of falling dot-matrix code.
static float3 vlDataRain(float2 uv, float t) {
    float2 q = uv * 22.0;
    float2 cell = floor(q);
    float2 f = q - cell;
    float2 g = floor(f * float2(4.0, 6.0));
    float2 sf = fract(f * float2(4.0, 6.0)) - 0.5;
    float pip = vlSmooth(0.48, 0.30, max(abs(sf.x), abs(sf.y)));
    float inGlyph = step(g.x, 2.5) * step(g.y, 4.5);
    float3 col = float3(0.0);
    for (int i = 0; i < 2; i++) {
        float stream = float(i);
        float2 rnd = vlRand2(float2(cell.x, 60.0 + stream));
        float speed = mix(5.0, 13.0, rnd.x);
        float span = 22.0 + mix(8.0, 20.0, rnd.y);
        float head = floor(vlMod(t * speed + rnd.y * 97.0, span)) - 4.0;
        float behind = head - cell.y;
        float tailLength = mix(6.0, 14.0, rnd.x);
        float trail = behind >= 0.0 ? max(1.0 - behind / tailLength, 0.0) : 0.0;
        float isHead = behind == 0.0 ? 1.0 : 0.0;
        float tick = floor(t * mix(2.0, 6.0, rnd.y) + rnd.x * 9.0);
        uint bits = vlCellSeed(cell + float2(stream * 131.0 + tick * 17.0, tick * 7.0));
        float on = float((bits >> uint(g.x + g.y * 3.0)) & 1u) * inGlyph;
        float3 tint = mix(float3(0.08, 1.0, 0.78), float3(0.90, 1.0, 0.97), isHead);
        col += tint * on * pip * trail;
    }
    return col;
}

// 43. Tiles that light up at random. Some break into four smaller ones.
static float3 vlMosaic(float2 uv, float t) {
    float2 q = uv * 6.0;
    float2 cell = floor(q);
    float2 f = q - cell;
    float gap = 0.045;
    if (vlRand(cell, 1u) > 0.62) {
        float2 sub = floor(f * 2.0);
        cell = cell * 2.0 + sub + 1000.0;
        f = fract(f * 2.0);
        gap = 0.085;
    }
    float2 rnd = vlRand2(cell);
    float phase = t * mix(0.25, 0.70, rnd.x) + rnd.y * 10.0;
    float cycle = floor(phase);
    float k = phase - cycle;
    float envelope = vlSmooth(0.0, 0.18, k) * (1.0 - vlSmooth(0.55, 0.95, k));
    float pick = vlRand(cell + cycle * 17.0, 4u) * 5.0;
    float3 tint = float3(0.0, 0.85, 0.75);
    if (pick > 1.0) tint = float3(1.0, 0.15, 0.60);
    if (pick > 2.0) tint = float3(1.0, 0.65, 0.10);
    if (pick > 3.0) tint = float3(0.50, 0.30, 1.0);
    if (pick > 4.0) tint = float3(0.92, 0.95, 1.0);
    float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
    float tile = vlSmooth(gap, gap + 0.03, edge);
    float bevel = 0.72 + 0.28 * vlSmooth(gap, 0.5, edge);
    return tint * tile * bevel * (0.045 + 0.955 * envelope);
}

// 44. A maze of neon tubes with light running along every path.
static float3 vlNeonMaze(float2 uv, float t) {
    float2 q = uv * 7.0;
    float2 cell = floor(q);
    float2 f = q - cell;
    bool flip = vlRand(cell, 2u) > 0.5;
    float2 c0 = flip ? float2(1.0, 0.0) : float2(0.0, 0.0);
    float2 c1 = flip ? float2(0.0, 1.0) : float2(1.0, 1.0);
    float e0 = abs(length(f - c0) - 0.5);
    float e1 = abs(length(f - c1) - 0.5);
    float2 centre = e0 < e1 ? c0 : c1;
    float dist = min(e0, e1);
    // Arcs turn one way round even lattice points and the other way round odd ones,
    // which keeps the direction of travel the same from tile to tile.
    float2 lattice = cell + centre;
    float parity = vlMod(lattice.x + lattice.y, 2.0) < 0.5 ? 1.0 : -1.0;
    float2 rel = f - centre;
    float travel = vlAngle(rel) / (VL_PI * 0.5) * parity;
    float dash = fract(travel * 2.0 - t * 0.8);
    float pulse = vlSmooth(0.0, 0.3, dash) * vlSmooth(1.0, 0.6, dash);
    float tube = vlSmooth(0.085, 0.055, dist);
    float glow = exp(-dist * 15.0);
    float3 tint = vlSpectrum((uv.x + uv.y) * 0.35 + t * 0.04);
    return tint * (tube * (0.25 + 0.95 * pulse) + glow * (0.10 + 0.30 * pulse))
        + float3(1.0) * tube * pulse * pulse * 0.25;
}

// 45. A neon grid running to the horizon under a slatted sun.
static float3 vlRetroGrid(float2 uv, float t) {
    float horizon = 0.56;
    float3 col;
    if (uv.y < horizon) {
        float sky = saturate(uv.y / horizon);
        col = mix(float3(0.02, 0.0, 0.08), float3(0.42, 0.04, 0.38), vlPow(sky, 2.2));
        float2 cell = floor(uv * 34.0);
        float2 rnd = vlRand2(cell);
        float star = vlSmooth(0.10, 0.0, length(uv * 34.0 - cell - (0.15 + 0.7 * rnd))) * vlPow(vlRand(cell, 3u), 7.0);
        col += float3(0.9, 0.9, 1.0) * star * (1.0 - sky) * (0.6 + 0.4 * sin(t * 2.0 + rnd.x * 30.0));
        float sunR = 0.21;
        float2 sp = uv - float2(0.5, horizon - 0.16);
        float sr = length(sp);
        float sy = (sp.y + sunR) / (2.0 * sunR);
        float3 sun = mix(float3(1.0, 0.92, 0.25), float3(1.0, 0.18, 0.55), vlSmooth(0.1, 0.9, sy));
        float slat = fract(sy * 9.0 - t * 0.25);
        float cut = vlSmooth(0.45, 0.50, sy) * step(slat, mix(0.10, 0.55, saturate((sy - 0.45) / 0.55)));
        float disc = vlSmooth(sunR, sunR - 0.004, sr) * (1.0 - cut);
        col = mix(col, sun, disc);
        col += float3(1.0, 0.30, 0.50) * exp(-max(sr - sunR, 0.0) * 9.0) * 0.22;
    } else {
        float below = uv.y - horizon;
        float depth = 1.0 / (below + 0.012);
        float2 world = float2((uv.x - 0.5) * depth * 1.6, depth * 0.55 + t * 1.2);
        float2 toLine = 0.5 - abs(fract(world) - 0.5);
        float2 px = float2(depth * 0.0021, depth * depth * 0.00072);
        float lineX = vlSmooth(px.x * 2.5 + 0.012, px.x * 0.8, toLine.x);
        float lineZ = vlSmooth(px.y * 2.5 + 0.012, px.y * 0.8, toLine.y);
        float fade = vlSmooth(0.02, 0.12, below);
        float2 nearLine = exp(-toLine * float2(9.0, 9.0));
        col = float3(0.03, 0.0, 0.07);
        col += float3(1.0, 0.15, 0.75) * max(lineX, lineZ) * fade;
        col += float3(0.25, 0.05, 0.55) * max(nearLine.x, nearLine.y) * fade * 0.35;
    }
    col += float3(1.0, 0.45, 0.75) * exp(-abs(uv.y - horizon) * 90.0) * 0.8;
    return col;
}

// 46. Turning rays around a small sun.
static float3 vlSunburst(float2 uv, float t) {
    float2 p = 2.0 * uv - 1.0;
    float r = length(p);
    float a = vlAngle(p);
    float rays = 14.0;
    float k = abs(fract(a / VL_TAU * rays + t * 0.07 + 0.04 * sin(r * 5.0 - t * 0.8)) - 0.5);
    float aa = rays / (VL_TAU * max(r, 0.03) * 384.0) * 1.5;
    float ray = vlSmooth(0.25 - aa, 0.25 + aa, k);
    float3 bright = mix(float3(1.0, 0.85, 0.25), float3(1.0, 0.36, 0.05), vlSmooth(0.0, 1.2, r));
    float3 col = mix(float3(0.17, 0.01, 0.03), bright, ray);
    col *= 0.93 + 0.07 * sin(r * 14.0 - t * 2.5);
    float disc = vlSmooth(0.17, 0.16, r);
    col = mix(col, float3(1.0, 0.95, 0.70), disc);
    col += float3(1.0, 0.70, 0.25) * exp(-max(r - 0.16, 0.0) * 7.0) * 0.35 * (1.0 - disc);
    return col;
}

static float vlBarLevel(float column, float t) {
    float slow = vlNoise(float2(column * 0.31 + 2.0, t * 1.1));
    float fast = vlNoise(float2(column * 1.7 + 9.0, t * 3.4));
    float beat = vlPow(0.5 + 0.5 * sin(t * 4.2 - column * 0.25), 4.0);
    return saturate(0.08 + 0.62 * slow * (0.55 + 0.45 * fast) + 0.30 * beat * slow);
}

// 47. A bank of level meters with falling peak markers.
static float3 vlPulseBars(float2 uv, float t) {
    float segments = 20.0;
    float x = uv.x * 16.0;
    float column = floor(x);
    float y = 1.0 - uv.y;
    float level = vlBarLevel(column, t);
    float peak = level;
    // The marker hangs at the recent maximum and sinks at a steady rate.
    for (int i = 1; i <= 4; i++) {
        float ago = float(i) * 0.11;
        peak = max(peak, vlBarLevel(column, t - ago) - ago * 0.55);
    }
    float seg = floor(y * segments);
    float segY = (seg + 0.5) / segments;
    float2 f = float2(x - column, fract(y * segments));
    float shape = vlSmooth(0.08, 0.14, f.x) * vlSmooth(0.92, 0.86, f.x)
        * vlSmooth(0.12, 0.22, f.y) * vlSmooth(0.88, 0.78, f.y);
    float3 tint = mix(float3(0.10, 0.85, 1.0), float3(0.60, 0.30, 1.0), vlSmooth(0.0, 0.55, segY));
    tint = mix(tint, float3(1.0, 0.25, 0.65), vlSmooth(0.5, 0.95, segY));
    float3 col = tint * shape * (0.05 + 0.95 * step(segY, level));
    col += float3(1.0) * shape * step(abs(seg - floor(peak * segments)), 0.5) * 0.9;
    return col;
}

// 48. Rockets climb, burst into three shells of sparks and fade as they fall.
static float3 vlFireworks(float2 uv, float t) {
    float3 col = float3(0.0);
    for (int i = 0; i < 4; i++) {
        float slot = float(i);
        float clock = t / 2.6 + slot * 0.25 + 0.63;
        float shot = floor(clock);
        float life = clock - shot;
        uint h = vlHash(float2(shot, 70.0 + slot));
        float3 rnd = float3(vlPart(h, 0u), vlPart(h, 1u), vlPart(h, 2u));
        float2 burst = float2(mix(0.20, 0.80, rnd.x), mix(0.24, 0.50, rnd.y));
        float pick = rnd.z * 5.0;
        float3 tint = float3(1.0, 0.72, 0.25);
        if (pick > 1.0) tint = float3(1.0, 0.18, 0.20);
        if (pick > 2.0) tint = float3(0.25, 1.0, 0.40);
        if (pick > 3.0) tint = float3(0.40, 0.62, 1.0);
        if (pick > 4.0) tint = float3(1.0, 0.25, 0.80);
        float launch = 0.20;
        if (life < launch) {
            float k = life / launch;
            float2 d = uv - float2(burst.x, mix(1.05, burst.y, 1.0 - (1.0 - k) * (1.0 - k)));
            float tail = d.y > 0.0 ? exp(-d.y * 22.0) : exp(d.y * 300.0);
            col += float3(1.0, 0.85, 0.60) * (exp(-abs(d.x) * 420.0) + 0.3 * exp(-abs(d.x) * 110.0)) * tail;
            continue;
        }
        float k = (life - launch) / (1.0 - launch);
        float reach = 0.37 * (1.0 - exp(-k * 4.5)) * mix(0.80, 1.12, rnd.x);
        float2 d = uv - burst - float2(0.0, 0.11 * k * k);
        float r = length(d);
        float fade = 1.0 - vlSmooth(0.50, 1.0, k);
        col += tint * (exp(-k * 22.0) * 1.6 + 0.10 * fade) * exp(-r * 10.0);
        if (r > reach * 1.25 + 0.03) { continue; }
        float a = vlAngle(d);
        for (int shell = 0; shell < 3; shell++) {
            float sh = float(shell);
            float sparks = 14.0 + 6.0 * sh;
            float turn = sh * 0.37 + rnd.y * 3.0;
            float s = fract((a + turn) / VL_TAU) * sparks;
            float id = min(floor(s), sparks - 1.0);
            uint sparkHash = vlHash(float2(id + shot * 31.0, 80.0 + sh + slot * 7.0));
            float2 srnd = float2(vlPart(sparkHash, 0u), vlPart(sparkHash, 1u));
            float sparkAngle = (id + 0.5 + (srnd.x - 0.5) * 0.5) / sparks * VL_TAU - turn;
            float2 dir = float2(cos(sparkAngle), sin(sparkAngle));
            float2 dd = d - dir * reach * mix(0.42, 1.0, (sh + 1.0) / 3.0) * (0.85 + 0.30 * srnd.y);
            float along = dot(dd, dir);
            float across = dot(dd, float2(-dir.y, dir.x));
            float tailLength = 0.045 * (1.0 - k) + 0.006;
            float body = along > 0.0 ? exp(-along * along / (0.005 * 0.005)) : exp(along / tailLength);
            float streak = body * exp(-across * across / (0.0036 * 0.0036));
            float head = exp(-dot(dd, dd) / (0.0085 * 0.0085));
            // Sparks crackle as they burn out.
            float crackle = mix(1.0, 0.5 + 0.5 * sin(t * 37.0 + srnd.x * 60.0), vlSmooth(0.35, 0.9, k));
            float3 sparkTint = mix(tint, float3(1.0, 0.95, 0.85), shell == 0 ? 0.55 : 0.2);
            col += (sparkTint * streak * 1.5 + mix(sparkTint, float3(1.0), 0.5) * head * 1.1) * fade * crackle;
        }
    }
    return col;
}

static float3 vlLibraryPattern(float2 uv, float t, uint id) {
    switch (id) {
        case 25: return vlFirstSnow(uv, t);
        case 26: return vlCandyCane(uv, t);
        case 27: return vlPeppermintSwirl(uv, t);
        case 28: return vlTwinkleLights(uv, t);
        case 29: return vlFrostCrystals(uv, t);
        case 30: return vlHolidayPlaid(uv, t);
        case 31: return vlBaubles(uv, t);
        case 32: return vlTinselTree(uv, t);
        case 33: return vlNorthStar(uv, t);
        case 34: return vlGiftWrap(uv, t);
        case 35: return vlNordicKnit(uv, t);
        case 36: return vlIcicleDrip(uv, t);
        case 37: return vlEmberFire(uv, t);
        case 38: return vlLavaLamp(uv, t);
        case 39: return vlPoolLight(uv, t);
        case 40: return vlNebula(uv, t);
        case 41: return vlWarpStars(uv, t);
        case 42: return vlDataRain(uv, t);
        case 43: return vlMosaic(uv, t);
        case 44: return vlNeonMaze(uv, t);
        case 45: return vlRetroGrid(uv, t);
        case 46: return vlSunburst(uv, t);
        case 47: return vlPulseBars(uv, t);
        case 48: return vlFireworks(uv, t);
        default: return float3(0.0);
    }
}

// Turns a colour about the grey axis, the same way the Hue slider does for every other source.
static float3 vlRotateHue(float3 color, float angle) {
    float3 k = float3(0.57735027);
    float c = cos(angle);
    return saturate(color * c + cross(k, color) * sin(angle) + k * dot(k, color) * (1.0 - c));
}

fragment float4 apex_library_fragment(
    LibraryVertexOut in [[stage_in]],
    constant LibraryUniforms& u [[buffer(0)]]
) {
    float t = u.time * u.paramA.x;
    float density = u.paramB.z > 0.0001 ? u.paramB.z : 1.0;
    float3 rgb = vlLibraryPattern((in.uv - 0.5) * density + 0.5, t, u.shaderIndex);

    if (abs(u.paramB.x) > 0.001) {
        rgb = vlRotateHue(rgb, u.paramB.x * VL_TAU);
    }
    float saturation = max(u.paramB.y, 0.0);
    if (abs(saturation - 1.0) > 0.001) {
        float luma = dot(rgb, float3(0.2126, 0.7152, 0.0722));
        // Written out: `mix` is undefined for a weight above 1, and Saturation runs to 2.
        rgb = saturate(luma + (rgb - luma) * saturation);
    }
    float brightness = u.paramB.w > 0.0001 ? u.paramB.w : 1.0;
    if (abs(brightness - 1.0) > 0.001) {
        rgb = saturate(rgb * brightness);
    }
    return float4(rgb, 1.0);
}
