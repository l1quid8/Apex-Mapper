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
    float4 shapeParams; // x=cornerRadius, y=shapeMode(0=quad,1=circle,2=sphere)
    float4 cornerMask;  // x=TL, y=TR, z=BR, w=BL (1=rounded, 0=sharp)
};

struct WatermarkUniforms {
    float4 rect;    // x, y, w, h in shape UV
    float opacity;
    float enabled;  // 0 = off
    float lod;      // mip level for the mark's size on the target
    float pad;
};

struct MeshWarpVertexIn {
    float2 position;
    float2 uv;
    float2 shape; // x = outline distance (cutout only), y = 1 for planar cutout vertices
};

struct MeshWarpVertexOut {
    float4 position [[position]];
    float2 uv;
    float2 shape;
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

// Analytic source patterns. The gallery and both live surfaces run the same shader.
// IDs follow StarterShaderID.shaderIndex. All animation is a function of show time.
static float3 spectral(float phase) {
    return 0.54 + 0.46 * cos(6.2831853 * (phase + float3(0.0, 0.35, 0.67)));
}

static float beam(float distance) {
    float d = abs(distance);
    return exp(-d * 190.0) + 0.25 * exp(-d * 35.0);
}

static float3 studioPattern(float2 uv, float t, uint id) {
    float2 p = 2.0 * uv - 1.0;
    float r = length(p);
    float a = atan2(p.y, p.x + 1e-6);
    if (id == 3) {
        float3 light = float3(0.118, 0.114, 0.141);
        for (int i = 0; i < 4; i++) {
            float n = float(i);
            float y = p.y - 0.34 * (n - 1.5) - 0.12 * sin(4.2*p.x + t + 0.8*n);
            float x = fract(uv.x*4.0 + n*0.37 - t*0.18) - 0.5;
            float3 hue = mix(float3(0.55,0.72,1.0), float3(1.0,0.88,0.45), n/3.0);
            light += hue * (0.35*beam(y) + 1.5*exp(-length(float2(x,y))*38.0));
        }
        return light;
    }
    if (id == 4) {
        float h = p.y + 0.10*sin(3.8*p.x+t) + 0.04*sin(16.0*p.x+6.0*p.y-t*2.0);
        float3 hue = mix(float3(0.12,0.28,0.58), float3(0.96,0.18,0.48), smoothstep(-0.92,0.12,h));
        hue = mix(hue, float3(0.98,0.74,0.14), smoothstep(0.15,0.90,h));
        return hue * (0.70 + 0.30*sin(110.0*h+4.5*cos(8.0*p.x+t)));
    }
    if (id == 5) {
        float3 col = float3(0.14, 0.13, 0.21);
        float w1 = -0.45 + 0.11 * sin(p.x * 2.6 + t * 0.35);
        float w2 = -0.18 + 0.14 * sin(p.x * 3.1 - t * 0.4 + 0.8);
        float w3 =  0.08 + 0.14 * sin(p.x * 3.1 - t * 0.4 + 0.8);
        float w4 =  0.42 + 0.10 * sin(p.x * 2.4 + t * 0.3 + 2.1);
        float w5 =  0.66 + 0.09 * sin(p.x * 2.8 - t * 0.25 + 1.3);
        if (p.y > w1) col = float3(0.19, 0.17, 0.27);
        if (p.y > w2) col = float3(0.76, 0.37, 0.60);
        if (p.y > w3) col = float3(0.18, 0.15, 0.20);
        if (p.y > w4) col = float3(0.24, 0.18, 0.15);
        if (p.y > w5) col = float3(0.32, 0.24, 0.14);
        return col;
    }
    if (id == 6) {
        float wave = sin(9*p.x+t) * cos(5*p.y-t);
        float h = abs(fract(12*p.y+wave)-0.5);
        return float3(0.6,0.85,1) * exp(-h*12.0) * (0.8+0.35*wave);
    }
    if (id >= 7 && id <= 14) {
        if (id == 7) {
            float arcY = -0.22 - 0.38 * cos(p.x * 1.65) + 0.07 * sin(p.x * 6.0 + t * 1.6);
            float dist = p.y - arcY;
            float env = smoothstep(0.92, 0.68, abs(p.x));
            return float3(0.24, 0.94, 0.98) * beam(dist) * env * 1.15;
        }
        float2 op = p / 0.88;
        float orad = length(op);
        float z = sqrt(max(0.0, 1.0 - orad * orad));
        float clip = 1.0 - smoothstep(0.95, 0.99, orad);
        float w = op.x*cos(t*0.4)+op.y*sin(t*0.4);
        float k = z+0.32*sin(w*5.0+t+sin(op.y*4.0)) + 0.14*cos(7.0*op.y-t);
        float3 topLight = float3(pow(max(0.0,dot(float3(op,z),float3(-0.4,-0.65,0.7))),20.0));
        if (id == 11) {
            float angle = 0.34 + 0.14 * sin(t * 0.7);
            float cA = cos(angle), sA = sin(angle);
            float2 q = float2(op.x * cA + op.y * sA, -op.x * sA + op.y * cA);
            float wobble = 0.06 * sin(t * 1.2 + q.y * 2.4);
            float d1 = length((q - float2(-0.34 + wobble, -0.02)) * float2(2.3, 1.25));
            float d2 = length((q - float2( 0.26 - wobble,  0.08)) * float2(2.1, 1.15));
            float coreMask = smoothstep(0.24, 0.96, min(d1, d2));
            float rim = smoothstep(0.58, 0.96, orad);
            float gMix = clamp(max(coreMask, rim), 0.0, 1.0);
            float3 blueCore = float3(0.14, 0.10, 0.92);
            float3 cyanMid = float3(0.02, 0.80, 0.86);
            float3 limeOuter = float3(0.22, 0.88, 0.24);
            float3 col = mix(blueCore, cyanMid, smoothstep(0.16, 0.56, gMix));
            col = mix(col, limeOuter, smoothstep(0.56, 0.90, gMix));
            return clip * col * (0.72 + 0.28 * z);
        }
        if (id == 13) {
            float diag = op.x * 0.78 + op.y * 0.62;
            float bands = pow(0.5 + 0.5 * cos(8.6 * diag + 1.4 * z - t * 0.6), 2.4);
            float grain = 0.92 + 0.08 * sin(46.0 * op.x) * cos(46.0 * op.y);
            float centerGlow = exp(-dot(op, op) * 1.15);
            float3 darkMetal = float3(0.14, 0.15, 0.17);
            float3 warmSilver = float3(0.68, 0.64, 0.56);
            float3 steel = mix(darkMetal, warmSilver, bands * (0.45 + 0.55 * centerGlow)) * grain;
            return clip * (steel * (0.36 + 0.64 * z) + topLight * 0.22);
        }
        if (id == 14) {
            float sheen = 0.5 + 0.5 * sin(6.5 * (op.x * 0.76 + op.y * 0.52) + 1.4 * z + t * 0.5);
            float3 pearl = mix(float3(0.32, 0.42, 0.76), float3(0.62, 0.95, 0.82), sheen);
            return clip * (pearl * (0.58 + 0.42 * z) + topLight * 0.35);
        }
        float n = id == 9 ? 16.0 : 10.0;
        if (id == 10) k = orad+0.16*cos(6.0*a+t)*orad;
        float d = abs(fract(k*n - 0.36*t) - 0.5);
        float3 hue = id == 8 ? float3(0.88,0.48,0.10) : id == 9 ? float3(0.30,0.60,0.90)
                   : id == 10 ? float3(0.92,0.14,0.48) : spectral(k*0.25+0.15) * 0.82;
        return clip * hue * (exp(-d*14.5)*1.05 + 0.55*beam(orad-0.96));
    }
    float box = max(abs(p.x),abs(p.y));
    if (id == 15) return spectral(uv.x*0.3+t*0.1) * (beam(box-0.96) + beam(box-fract(t*0.3)));
    if (id == 16) {
        float2 q = abs(p+0.14*sin(4.0*p.yx+t));
        return spectral(p.y*0.35+t*0.18) * (beam(q.x-0.55)+beam(q.y-0.7));
    }
    if (id == 17) return spectral(r*0.5-t*0.12)*exp(-abs(fract(r*6.0-t*0.5)-0.5)*9.0);
    if (id == 18) return spectral(r*0.4+t*0.07) * smoothstep(0.0,1.0,cos(a*16+r*15-t*2)) * smoothstep(0.05,0.22,r);
    if (id == 19) {
        float2 q = float2(5,5)*p;
        float2 cell = float2(1,1.73205);
        float2 b = (fract(q/cell)-0.5)*cell;
        float2 c = (fract(q/cell+0.5)-0.5)*cell;
        float2 d = abs(dot(b,b)<dot(c,c) ? b : c);
        float h = max(d.x,dot(d,float2(0.5,0.866025)));
        return spectral(r*0.55-t*0.15) * (0.12+exp(-abs(h-0.45)*32.0));
    }
    if (id == 20) return spectral(abs(sin(5*a+t))*r + 0.6*r + 0.12*t);
    if (id == 21) return spectral(0.5*sin(4*p.x+t+cos(5*p.y+t))+0.5*cos(3*p.y-t));
    if (id == 22) return spectral(0.26*sin(10*r-t*2) + 0.5*cos(4*p.y-t) + 0.12*sin(7*a)*r);
    if (id == 23) {
        float depth = log(max(r,0.01)) - t*0.5;
        float g = abs(fract(4*depth) - 0.5);
        return spectral(depth*0.2) * (exp(-g*16.0) + pow(abs(cos(12*a+t)),48.0)) * smoothstep(0.01,0.32,r);
    }
    float y = p.y + 0.42*sin(3*p.x+t) + 0.07*sin(16*p.x-t*2);
    return mix(float3(0,1,0.74), float3(0.56,0.16,1), smoothstep(-0.25,0.44,y)) * exp(-abs(y)*2.5);
}

fragment float4 apex_procedural_fragment(
    FullscreenVertexOut in [[stage_in]],
    constant ProceduralUniforms& u [[buffer(0)]]
) {
    if (u.shaderIndex == 999) {
        return float4(saturate(u.paramB.rgb), 1.0);
    }

    float t = u.time * u.paramA.x;
    float scale = u.paramA.y;
    float warpAmt = u.paramA.z;
    float intensity = u.paramA.w;
    float hueShift = u.paramB.x;
    float satMult = u.paramB.y > 0.0001 ? u.paramB.y : 1.0;
    float densityScale = u.paramB.z > 0.0001 ? u.paramB.z : 1.0;
    float brightnessMult = u.paramB.w > 0.0001 ? u.paramB.w : 1.0;

    float2 scaledUV = (in.uv - 0.5) * densityScale + 0.5;
    float3 rgb;
    if (u.shaderIndex >= 3) {
        rgb = studioPattern(scaledUV, t, u.shaderIndex);
    } else if (u.shaderIndex == 1) {
        rgb = evalFlowGradient(scaledUV, t, scale, warpAmt, intensity);
    } else if (u.shaderIndex == 2) {
        rgb = evalCalibrationGrid(scaledUV, t, scale, warpAmt, intensity);
    } else {
        rgb = evalDiscoPrism(scaledUV, t, scale, warpAmt, intensity);
    }

    if (abs(hueShift) > 0.001) {
        rgb = rotateHue(rgb, hueShift * 6.2831853);
    }
    if (abs(satMult - 1.0) > 0.001) {
        float luma = dot(rgb, float3(0.2126, 0.7152, 0.0722));
        rgb = saturate(mix(float3(luma), rgb, satMult));
    }
    if (abs(brightnessMult - 1.0) > 0.001) {
        rgb = saturate(rgb * brightnessMult);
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
            float2 shifted = uv + float2(u.time * speed, u.time * u.aux.x);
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

static float roundedRectCornerSDF(float2 quadUV, float radius, float4 cornerMask) {
    float r;
    if (quadUV.x < 0.5) {
        r = (quadUV.y < 0.5) ? (radius * cornerMask.x) : (radius * cornerMask.w);
    } else {
        r = (quadUV.y < 0.5) ? (radius * cornerMask.y) : (radius * cornerMask.z);
    }
    if (r <= 0.002) {
        return -1.0;
    }
    float2 q = abs(quadUV - 0.5) - (0.5 - r);
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

/// `outlineDistance` < 0 means "derive edge distance and corner rounding from quadUV" (quads and
/// Coons patches). Planar cutouts pass the interpolated distance to their polygon outline instead,
/// because their UVs span the bounding box, whose edges and corners are not the shape's.
static float4 shadeWarpedQuadUV(
    float2 quadUV,
    texture2d<float, access::sample> sourceTex,
    constant WarpUniforms& u,
    texture2d<float, access::sample> markTex,
    constant WatermarkUniforms& wm,
    thread bool& shouldDiscard,
    float outlineDistance = -1.0
) {
    bool isCutout = outlineDistance >= 0.0;
    shouldDiscard = false;
    float shapeAlpha = 1.0;
    float2 sampleUV = quadUV;
    if (u.shapeParams.y >= 0.5) {
        // Circle (1) or Sphere-warped circle (2)
        float2 c = (quadUV - 0.5) * 2.0;
        float dist = length(c);
        if (dist > 1.0) {
            shouldDiscard = true;
            return float4(0.0);
        }
        shapeAlpha = 1.0 - smoothstep(0.98, 1.0, dist);
        if (u.shapeParams.y >= 1.5) {
            float z = sqrt(max(1.0 - dist * dist, 0.001));
            float2 sphered = c / (0.55 + 0.45 * z);
            sampleUV = clamp(sphered * 0.5 + 0.5, 0.0, 1.0);
        }
    } else if (u.shapeParams.x > 0.002 && !isCutout) {
        float r = clamp(u.shapeParams.x, 0.0, 0.5);
        float sdf = roundedRectCornerSDF(quadUV, r, u.cornerMask);
        if (sdf > 0.005) {
            shouldDiscard = true;
            return float4(0.0);
        }
        if (sdf > -0.5) {
            shapeAlpha = 1.0 - smoothstep(-0.004, 0.005, sdf);
        }
    }

    constexpr sampler linearSampler(mag_filter::linear, min_filter::linear, address::clamp_to_edge);
    float2 croppedUV = u.cropRect.xy + sampleUV * u.cropRect.zw;
    float4 color = sourceTex.sample(linearSampler, croppedUV);

    // Optional soft interior border glow matching borderGlowEnabled / Glow slider
    if (u.borderGlow > 0.01) {
        float edge = isCutout
            ? outlineDistance
            : min(min(quadUV.x, 1.0 - quadUV.x), min(quadUV.y, 1.0 - quadUV.y));
        float glow = exp(-edge * 34.0) * u.borderGlow;
        color.rgb += float3(0.55, 0.85, 1.0) * glow * 0.65;
    }

    // Subtle selection tint if requested
    if (u.tintColor.a > 0.001) {
        color.rgb = mix(color.rgb, u.tintColor.rgb, u.tintColor.a);
    }

    // Free-tier watermark in the shape's own UV space. The mark is premultiplied.
    // The mip level comes from the CPU, so the edge of the rect needs no derivatives.
    if (wm.enabled > 0.5) {
        float2 markUV = (quadUV - wm.rect.xy) / wm.rect.zw;
        if (all(markUV >= 0.0) && all(markUV <= 1.0)) {
            constexpr sampler markSampler(mag_filter::linear, min_filter::linear, mip_filter::linear, address::clamp_to_edge);
            float4 mark = markTex.sample(markSampler, markUV, level(wm.lod));
            // Same as mix(color, mark.rgb / mark.a, mark.a * opacity), without the divide.
            color.rgb = color.rgb * (1.0 - mark.a * wm.opacity) + mark.rgb * wm.opacity;
        }
    }

    float alpha = saturate(color.a * u.opacity * shapeAlpha);
    return float4(color.rgb, alpha);
}

fragment float4 apex_quad_warp_fragment(
    FullscreenVertexOut in [[stage_in]],
    texture2d<float, access::sample> sourceTex [[texture(0)]],
    texture2d<float, access::sample> markTex [[texture(1)]],
    constant WarpUniforms& u [[buffer(0)]],
    constant WatermarkUniforms& wm [[buffer(1)]]
) {
    float3 projected = u.homographyInverse * float3(in.uv, 1.0);
    if (projected.z <= 1e-5) {
        discard_fragment();
    }

    float2 quadUV = projected.xy / projected.z;
    if (quadUV.x < 0.0 || quadUV.x > 1.0 || quadUV.y < 0.0 || quadUV.y > 1.0) {
        discard_fragment();
    }

    bool shouldDiscard = false;
    float4 out = shadeWarpedQuadUV(quadUV, sourceTex, u, markTex, wm, shouldDiscard);
    if (shouldDiscard) {
        discard_fragment();
    }
    return out;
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
    if (u.shapeParams.y >= 0.5) {
        if (length((quadUV - 0.5) * 2.0) > 1.0) { discard_fragment(); }
    } else if (u.shapeParams.x > 0.002) {
        float r = clamp(u.shapeParams.x, 0.0, 0.5);
        if (roundedRectCornerSDF(quadUV, r, u.cornerMask) > 0.0) { discard_fragment(); }
    }
}

vertex MeshWarpVertexOut apex_mesh_warp_vertex(
    uint vid [[vertex_id]],
    const device MeshWarpVertexIn* vertices [[buffer(0)]]
) {
    MeshWarpVertexIn v = vertices[vid];
    MeshWarpVertexOut out;
    out.position = float4(v.position.x * 2.0 - 1.0, 1.0 - v.position.y * 2.0, 0.0, 1.0);
    out.uv = v.uv;
    out.shape = v.shape;
    return out;
}

fragment float4 apex_mesh_warp_fragment(
    MeshWarpVertexOut in [[stage_in]],
    texture2d<float, access::sample> sourceTex [[texture(0)]],
    texture2d<float, access::sample> markTex [[texture(1)]],
    constant WarpUniforms& u [[buffer(0)]],
    constant WatermarkUniforms& wm [[buffer(1)]]
) {
    bool shouldDiscard = false;
    float outlineDistance = in.shape.y > 0.5 ? max(in.shape.x, 0.0) : -1.0;
    float4 out = shadeWarpedQuadUV(in.uv, sourceTex, u, markTex, wm, shouldDiscard, outlineDistance);
    if (shouldDiscard) {
        discard_fragment();
    }
    return out;
}

fragment void apex_mesh_mask_fragment(
    MeshWarpVertexOut in [[stage_in]],
    constant WarpUniforms& u [[buffer(0)]]
) {
    float2 quadUV = in.uv;
    if (u.shapeParams.y >= 0.5) {
        if (length((quadUV - 0.5) * 2.0) > 1.0) { discard_fragment(); }
    } else if (u.shapeParams.x > 0.002 && in.shape.y <= 0.5) {
        float r = clamp(u.shapeParams.x, 0.0, 0.5);
        if (roundedRectCornerSDF(quadUV, r, u.cornerMask) > 0.0) { discard_fragment(); }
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
