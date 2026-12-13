#include <metal_stdlib>
using namespace metal;

struct FullscreenVertexOut {
    float4 position [[position]];
    float2 uv;
};

struct WarpUniforms {
    float3x3 homographyInverse;
    float4 cropRect;
    float2 renderSize;
    float opacity;
    float borderGlow;
    float4 tintColor;
};

struct ProceduralUniforms {
    float time;
    uint shaderIndex;
    float2 resolution;
    float4 paramA; // speed, scale, warp, intensity
    float4 paramB; // hueShift, saturation, gridDensity, unused
};

struct CropUniforms {
    float4 cropRect; // x, y, w, h
};

struct FXUniforms {
    uint effectKind;
    float time;
    float intensity;
    float param1;
    float4 aux;
};

struct TestPatternUniforms {
    float2 resolution;
    float time;
    float padding;
};

vertex FullscreenVertexOut apex_fullscreen_vertex(uint vid [[vertex_id]]) {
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
    FullscreenVertexOut out;
    out.position = float4(positions[vid], 0.0, 1.0);
    out.uv = uvs[vid];
    return out;
}

static float3 cosinePalette(float t, float3 a, float3 b, float3 c, float3 d) {
    return a + b * cos(6.2831853 * (c * t + d));
}

static float3 evalDiscoPrism(float2 uv, float t, float scale, float warpAmt, float intensity) {
    float2 p = (uv - 0.5) * 2.0;
    float angle = t * 0.25;
    float ca = cos(angle);
    float sa = sin(angle);
    p = float2(p.x * ca - p.y * sa, p.x * sa + p.y * ca);

    float2 cell = p * scale;
    float2 warped = cell + warpAmt * float2(
        sin(cell.y * 1.3 + t * 1.1),
        cos(cell.x * 1.3 - t * 0.9)
    );

    float2 f = fract(warped) - 0.5;
    float2 id = floor(warped);
    float facet = abs(f.x) + abs(f.y);
    float sparkle = smoothstep(0.48, 0.08, facet);
    float rim = smoothstep(0.42, 0.50, max(abs(f.x), abs(f.y)));

    float hue = fract(0.11 * id.x + 0.17 * id.y + 0.14 * t + 0.25 * length(p));
    float3 base = cosinePalette(
        hue,
        float3(0.52, 0.48, 0.58),
        float3(0.45, 0.42, 0.48),
        float3(1.0, 1.0, 1.0),
        float3(0.00, 0.33, 0.67)
    );

    float3 col = base * (0.45 + 0.85 * sparkle) + float3(0.95, 0.98, 1.0) * rim * 0.22;
    return saturate(col * intensity);
}

static float3 evalFlowGradient(float2 uv, float t, float scale, float swirl, float intensity) {
    float2 p = uv * scale;
    float w1 = sin(p.x * 1.7 + t * 0.9 + swirl * sin(p.y * 1.3 - t * 0.6));
    float w2 = cos(p.y * 1.9 - t * 0.8 + swirl * cos(p.x * 1.1 + t * 0.5));
    float band = 0.5 + 0.5 * sin((w1 + w2) * 1.4 + t * 0.4);

    float3 col = cosinePalette(
        band * 0.7 + uv.x * 0.25 + t * 0.05,
        float3(0.45, 0.42, 0.55),
        float3(0.48, 0.42, 0.45),
        float3(1.0, 0.9, 1.0),
        float3(0.05, 0.25, 0.55)
    );
    return saturate(col * intensity);
}

static float3 evalCalibrationGrid(float2 uv, float t, float divisions, float crosshair, float intensity) {
    float divs = max(round(divisions), 2.0);
    float2 g = uv * divs;
    float2 gridDist = abs(fract(g - 0.5) - 0.5);
    float lineMask = 1.0 - smoothstep(0.025, 0.055, min(gridDist.x, gridDist.y));

    float2 centerDist = abs(uv - 0.5);
    float axisMask = (1.0 - smoothstep(0.004, 0.010, min(centerDist.x, centerDist.y))) * crosshair;
    float circle = abs(length(uv - 0.5) - 0.28);
    float ringMask = (1.0 - smoothstep(0.005, 0.012, circle)) * crosshair;

    float edgeDist = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
    float borderMask = 1.0 - smoothstep(0.015, 0.028, edgeDist);

    float pulse = 0.85 + 0.15 * sin(t * 2.5);
    float3 bg = mix(float3(0.04, 0.06, 0.09), float3(0.08, 0.12, 0.18), uv.y);
    float3 col = bg;
    col = mix(col, float3(0.22, 0.68, 0.92), lineMask * 0.55);
    col = mix(col, float3(0.98, 0.78, 0.24) * pulse, max(axisMask, ringMask));
    col = mix(col, float3(0.25, 0.95, 0.70), borderMask);
    return saturate(col * intensity);
}

static float3 rotateHue(float3 color, float angleRadians) {
    float3 k = float3(0.57735027);
    float cosA = cos(angleRadians);
    float sinA = sin(angleRadians);
    return saturate(color * cosA + cross(k, color) * sinA + k * dot(k, color) * (1.0 - cosA));
}

fragment float4 apex_procedural_fragment(
    FullscreenVertexOut in [[stage_in]],
    constant ProceduralUniforms& u [[buffer(0)]]
) {
    float t = u.time * u.paramA.x;
    float scale = u.paramA.y;
    float warpAmt = u.paramA.z;
    float intensity = u.paramA.w;

    float3 rgb;
    if (u.shaderIndex == 1) {
        rgb = evalFlowGradient(in.uv, t, scale, warpAmt, intensity);
    } else if (u.shaderIndex == 2) {
        rgb = evalCalibrationGrid(in.uv, t, scale, warpAmt, intensity);
    } else {
        rgb = evalDiscoPrism(in.uv, t, scale, warpAmt, intensity);
    }
    return float4(rgb, 1.0);
}

fragment float4 apex_crop_fragment(
    FullscreenVertexOut in [[stage_in]],
    texture2d<float, access::sample> sourceTex [[texture(0)]],
    constant CropUniforms& u [[buffer(0)]]
) {
    constexpr sampler linearSampler(mag_filter::linear, min_filter::linear, address::clamp_to_edge);
    float2 croppedUV = u.cropRect.xy + in.uv * u.cropRect.zw;
    return sourceTex.sample(linearSampler, croppedUV);
}

fragment float4 apex_post_fx_fragment(
    FullscreenVertexOut in [[stage_in]],
    texture2d<float, access::sample> sourceTex [[texture(0)]],
    constant FXUniforms& u [[buffer(0)]]
) {
    constexpr sampler linearSampler(mag_filter::linear, min_filter::linear, address::clamp_to_edge);
    float amt = saturate(u.intensity);
    float2 uv = in.uv;
    float4 base = sourceTex.sample(linearSampler, uv);
    if (amt <= 0.0) {
        return base;
    }

    switch (u.effectKind) {
        case 1: { // blackAndWhite
            float luma = dot(base.rgb, float3(0.2126, 0.7152, 0.0722));
            return float4(mix(base.rgb, float3(luma), amt), base.a);
        }
        case 2: { // invert
            return float4(mix(base.rgb, 1.0 - base.rgb, amt), base.a);
        }
        case 3: { // colorCycle
            float speed = max(u.param1, 0.05);
            float angle = (u.time * speed + 0.25) * 6.2831853;
            float3 cycled = rotateHue(base.rgb, angle);
            return float4(mix(base.rgb, cycled, amt), base.a);
        }
        case 4: { // kaleido
            float slices = clamp(round(u.param1), 2.0, 16.0);
            float2 centered = uv - 0.5;
            float r = length(centered);
            float theta = atan2(centered.y, centered.x);
            float sector = 6.2831853 / slices;
            theta = fmod(theta + 6.2831853, sector);
            if (theta > sector * 0.5) {
                theta = sector - theta;
            }
            float2 kUV = clamp(float2(cos(theta), sin(theta)) * r + 0.5, 0.0, 1.0);
            float4 fxColor = sourceTex.sample(linearSampler, kUV);
            return mix(base, fxColor, amt);
        }
        case 5: { // tile
            float tiles = clamp(u.param1, 1.0, 8.0);
            float2 safeUV = clamp(uv, 0.0, 1.0 - 1e-5);
            float2 tiledUV = fract(safeUV * tiles);
            float4 fxColor = sourceTex.sample(linearSampler, tiledUV);
            return mix(base, fxColor, amt);
        }
        case 6: { // zoom
            float factor = clamp(u.param1, 0.5, 4.0);
            float2 zoomedUV = clamp((uv - 0.5) / factor + 0.5, 0.0, 1.0);
            float4 fxColor = sourceTex.sample(linearSampler, zoomedUV);
            return mix(base, fxColor, amt);
        }
        case 7: { // crt
            float2 centered = uv * 2.0 - 1.0;
            float r2 = dot(centered, centered);
            float2 curved = centered * (1.0 + 0.14 * amt * r2);
            float2 crtUV = curved * 0.5 + 0.5;
            if (crtUV.x < 0.0 || crtUV.x > 1.0 || crtUV.y < 0.0 || crtUV.y > 1.0) {
                return mix(base, float4(0.0, 0.0, 0.0, 1.0), amt);
            }
            float chroma = 0.006 * amt;
            float rCh = sourceTex.sample(linearSampler, crtUV + float2(chroma, 0.0)).r;
            float gCh = sourceTex.sample(linearSampler, crtUV).g;
            float bCh = sourceTex.sample(linearSampler, crtUV - float2(chroma, 0.0)).b;
            float scanFreq = max(u.param1, 0.5) * 140.0;
            float scanline = 0.78 + 0.22 * sin(crtUV.y * scanFreq * 3.14159265);
            float vignette = saturate(1.0 - 0.35 * r2);
            float3 crtRGB = float3(rCh, gCh, bCh) * scanline * vignette;
            return float4(mix(base.rgb, crtRGB, amt), base.a);
        }
        case 8: { // fisheye
            float2 centered = uv * 2.0 - 1.0;
            float r = length(centered);
            float strength = clamp(u.param1, 0.2, 3.0);
            float nr = pow(min(r, 1.4142), 1.0 + strength * 0.65 * amt);
            float2 dir = (r > 1e-5) ? (centered / r) : float2(0.0);
            float2 fishUV = clamp(dir * nr * 0.5 + 0.5, 0.0, 1.0);
            float4 fxColor = sourceTex.sample(linearSampler, fishUV);
            return mix(base, fxColor, amt);
        }
        case 9: { // vintage
            float3 sepia = float3(
                dot(base.rgb, float3(0.393, 0.769, 0.189)),
                dot(base.rgb, float3(0.349, 0.686, 0.168)),
                dot(base.rgb, float3(0.272, 0.534, 0.131))
            );
            float2 c = uv - 0.5;
            float vig = saturate(1.0 - dot(c, c) * 1.15);
            float grain = fract(sin(dot(uv * 180.0 + u.time * 13.0, float2(12.9898, 78.233))) * 43758.5453);
            float3 retro = saturate(sepia * vig + (grain - 0.5) * 0.08);
            return float4(mix(base.rgb, retro, amt), base.a);
        }
        case 10: { // rotate
            float speed = u.param1;
            float angle = u.time * speed * 6.2831853;
            float ca = cos(angle);
            float sa = sin(angle);
            float2 centered = uv - 0.5;
            float2 rotUV = clamp(float2(centered.x * ca - centered.y * sa, centered.x * sa + centered.y * ca) + 0.5, 0.0, 1.0);
            float4 fxColor = sourceTex.sample(linearSampler, rotUV);
            return mix(base, fxColor, amt);
        }
        case 11: { // slide
            float speed = u.param1;
            constexpr sampler repeatSampler(mag_filter::linear, min_filter::linear, address::repeat);
            float2 shifted = uv + float2(u.time * speed, 0.0);
            float4 fxColor = sourceTex.sample(repeatSampler, shifted);
            return mix(base, fxColor, amt);
        }
        case 12: { // gaussianBlur
            float2 texel = float2(1.0 / max(float(sourceTex.get_width()), 1.0),
                                  1.0 / max(float(sourceTex.get_height()), 1.0));
            float radius = clamp(u.param1, 0.5, 8.0) * amt;
            float2 dx = float2(texel.x * radius, 0.0);
            float2 dy = float2(0.0, texel.y * radius);
            float4 sum = base * 0.25;
            sum += sourceTex.sample(linearSampler, uv + dx) * 0.125;
            sum += sourceTex.sample(linearSampler, uv - dx) * 0.125;
            sum += sourceTex.sample(linearSampler, uv + dy) * 0.125;
            sum += sourceTex.sample(linearSampler, uv - dy) * 0.125;
            sum += sourceTex.sample(linearSampler, uv + dx + dy) * 0.0625;
            sum += sourceTex.sample(linearSampler, uv - dx + dy) * 0.0625;
            sum += sourceTex.sample(linearSampler, uv + dx - dy) * 0.0625;
            sum += sourceTex.sample(linearSampler, uv - dx - dy) * 0.0625;
            return sum;
        }
        default:
            return base;
    }
}

fragment float4 apex_quad_warp_fragment(
    FullscreenVertexOut in [[stage_in]],
    texture2d<float, access::sample> sourceTex [[texture(0)]],
    constant WarpUniforms& u [[buffer(0)]]
) {
    float3 projected = u.homographyInverse * float3(in.uv, 1.0);
    if (projected.z <= 1e-5) {
        discard_fragment();
    }

    float2 quadUV = projected.xy / projected.z;
    if (quadUV.x < 0.0 || quadUV.x > 1.0 || quadUV.y < 0.0 || quadUV.y > 1.0) {
        discard_fragment();
    }

    constexpr sampler linearSampler(mag_filter::linear, min_filter::linear, address::clamp_to_edge);
    float2 croppedUV = u.cropRect.xy + quadUV * u.cropRect.zw;
    float4 color = sourceTex.sample(linearSampler, croppedUV);

    // Optional soft interior border glow matching borderGlowEnabled
    if (u.borderGlow > 0.01) {
        float edge = min(min(quadUV.x, 1.0 - quadUV.x), min(quadUV.y, 1.0 - quadUV.y));
        float glow = exp(-edge * 34.0) * u.borderGlow;
        color.rgb += float3(0.55, 0.85, 1.0) * glow * 0.65;
    }

    // Subtle selection tint if requested
    if (u.tintColor.a > 0.001) {
        color.rgb = mix(color.rgb, u.tintColor.rgb, u.tintColor.a);
    }

    float alpha = saturate(color.a * u.opacity);
    return float4(color.rgb, alpha);
}

fragment void apex_quad_mask_fragment(
    FullscreenVertexOut in [[stage_in]],
    constant WarpUniforms& u [[buffer(0)]]
) {
    float3 projected = u.homographyInverse * float3(in.uv, 1.0);
    if (projected.z <= 1e-5) {
        discard_fragment();
    }
    float2 quadUV = projected.xy / projected.z;
    if (quadUV.x < 0.0 || quadUV.x > 1.0 || quadUV.y < 0.0 || quadUV.y > 1.0) {
        discard_fragment();
    }
}

/// Aspect-aware wall-alignment calibration pattern drawn inside the projected viewport.
/// Features square grid cells, a crisp outer framing border, corner L-ticks, and center crosshair + ring.
fragment float4 apex_test_pattern_fragment(
    FullscreenVertexOut in [[stage_in]],
    constant TestPatternUniforms& u [[buffer(0)]]
) {
    float2 res = max(u.resolution, float2(1.0));
    float2 px = in.uv * res;
    float minDim = min(res.x, res.y);

    // Aspect-correct square grid cells (12 cells vertically).
    float cellPx = max(minDim / 12.0, 8.0);
    float2 centeredPx = px - res * 0.5;
    float2 gridDist = abs(fract((centeredPx / cellPx) + 0.5) - 0.5) * cellPx;
    float minorLine = 1.0 - smoothstep(0.6, 1.4, min(gridDist.x, gridDist.y));

    // Major grid lines every 3 cells.
    float majorCellPx = cellPx * 3.0;
    float2 majorDist = abs(fract((centeredPx / majorCellPx) + 0.5) - 0.5) * majorCellPx;
    float majorLine = 1.0 - smoothstep(0.8, 1.8, min(majorDist.x, majorDist.y));

    // Center crosshair and registration circle.
    float2 axisDist = abs(centeredPx);
    float crosshair = 1.0 - smoothstep(1.0, 2.2, min(axisDist.x, axisDist.y));
    float radius = minDim * 0.28;
    float ringDist = abs(length(centeredPx) - radius);
    float ring = 1.0 - smoothstep(1.0, 2.4, ringDist);

    // Crisp outer framing border right at the exact projection edges.
    float edgeDist = min(min(px.x, res.x - px.x), min(px.y, res.y - px.y));
    float borderThickness = max(2.0, minDim * 0.004);
    float border = 1.0 - smoothstep(borderThickness, borderThickness + 1.2, edgeDist);

    // Corner L-brackets inset slightly from the border.
    float cornerLen = minDim * 0.08;
    float2 nearCorner = min(px, res - px);
    float inCornerBand = step(nearCorner.x, cornerLen) * step(nearCorner.y, cornerLen);
    float cornerBracket = inCornerBand * (1.0 - smoothstep(borderThickness * 1.8, borderThickness * 1.8 + 1.2, min(nearCorner.x, nearCorner.y)));

    float3 col = float3(0.035, 0.04, 0.05);
    col = mix(col, float3(0.22, 0.26, 0.32), minorLine * 0.55);
    col = mix(col, float3(0.45, 0.52, 0.62), majorLine * 0.75);
    col = mix(col, float3(0.95, 0.96, 0.98), max(crosshair * 0.85, ring * 0.9));
    // High-visibility lime/beam outer edge & corner brackets so wall boundaries read clearly in a dark room.
    col = mix(col, float3(0.843, 1.0, 0.243), max(border, cornerBracket));
    return float4(saturate(col), 1.0);
}
