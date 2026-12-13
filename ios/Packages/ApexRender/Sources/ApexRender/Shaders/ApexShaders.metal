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
