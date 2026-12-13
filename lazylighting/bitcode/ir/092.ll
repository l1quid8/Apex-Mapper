; ModuleID = 'air/092.bc'
source_filename = "pixel_square_tunnel_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PixelShaderUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pixel_square_tunnel_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(112) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = extractelement <2 x float> %6, i64 0
  %8 = extractelement <2 x float> %6, i64 1
  %9 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %10 = fadd fast <2 x float> %9, splat (float -1.000000e+00)
  %11 = extractelement <2 x float> %10, i64 0
  %12 = fmul fast float %7, %11
  %13 = fdiv fast float %12, %8
  %14 = extractelement <2 x float> %10, i64 1
  %15 = insertelement <2 x float> %10, float %13, i64 0
  %16 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %17 = load float, ptr addrspace(2) %16, align 8, !tbaa !29, !alias.scope !26
  %18 = tail call fast float @air.fast_saturate.f32(float %17) #4
  %19 = tail call fast float @air.fast_fabs.f32(float %13) #4
  %20 = tail call fast float @air.fast_fabs.f32(float %14) #4
  %21 = tail call fast float @air.fast_fmax.f32(float %19, float %20) #4
  %22 = tail call fast float @air.fast_fmax.f32(float %21, float 4.000000e-03) #4
  %23 = tail call fast float @air.fast_log2.f32(float %22) #4
  %24 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %25 = load float, ptr addrspace(2) %24, align 8, !tbaa !32, !alias.scope !26
  %26 = fmul fast float %25, 4.800000e-01
  %27 = fmul fast float %23, 6.800000e-01
  %28 = fsub fast float %26, %27
  %29 = tail call fast float @air.fast_sin.f32(float %28) #4
  %30 = fmul fast float %23, -1.310000e+00
  %31 = fmul fast float %25, f0x3E8C154C
  %32 = fsub fast float %30, %31
  %33 = tail call fast float @air.fast_sin.f32(float %32) #4
  %34 = fmul fast float %33, 4.200000e-01
  %35 = fadd fast float %34, %29
  %36 = insertelement <2 x float> undef, float %35, i64 0
  %37 = fmul fast float %23, -5.700000e-01
  %38 = fmul fast float %25, f0x3ECBFB15
  %39 = fsub fast float %37, %38
  %40 = tail call fast float @air.fast_cos.f32(float %39) #4
  %41 = fmul fast float %23, 1.070000e+00
  %42 = fmul fast float %25, 2.112000e-01
  %43 = fsub fast float %42, %41
  %44 = tail call fast float @air.fast_sin.f32(float %43) #4
  %45 = fmul fast float %44, 3.800000e-01
  %46 = fadd fast float %45, %40
  %47 = insertelement <2 x float> %36, float %46, i64 1
  %48 = fmul fast float %23, f0xBE2AAAAB
  %49 = tail call fast float @air.fast_saturate.f32(float %48) #4
  %50 = tail call fast float @air.mix.f32(float 2.800000e-01, float 1.000000e+00, float %49) #4
  %51 = fmul fast float %18, 8.500000e-02
  %52 = fmul fast float %51, %50
  %53 = insertelement <2 x float> poison, float %52, i64 0
  %54 = shufflevector <2 x float> %53, <2 x float> poison, <2 x i32> zeroinitializer
  %55 = fmul fast <2 x float> %54, %47
  %56 = fsub fast <2 x float> %15, %55
  %57 = fmul fast float %23, -6.100000e-01
  %58 = fmul fast float %25, 3.456000e-01
  %59 = fsub fast float %57, %58
  %60 = tail call fast float @air.fast_sin.f32(float %59) #4
  %61 = fmul fast float %18, 1.800000e-01
  %62 = fmul fast float %61, %60
  %63 = tail call fast float @air.fast_sin.f32(float %62) #4
  %64 = tail call fast float @air.fast_cos.f32(float %62) #4
  %65 = extractelement <2 x float> %56, i64 0
  %66 = fmul fast float %65, %64
  %67 = extractelement <2 x float> %56, i64 1
  %68 = fmul fast float %67, %63
  %69 = fsub fast float %66, %68
  %70 = fmul fast float %65, %63
  %71 = fmul fast float %67, %64
  %72 = fadd fast float %70, %71
  %73 = tail call fast float @air.fast_fabs.f32(float %69) #4
  %74 = tail call fast float @air.fast_fabs.f32(float %72) #4
  %75 = tail call fast float @air.fast_fmax.f32(float %73, float %74) #4
  %76 = tail call fast float @air.fast_fmax.f32(float %75, float 4.000000e-03) #4
  %77 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %78 = load float, ptr addrspace(2) %77, align 4, !tbaa !33, !alias.scope !26
  %79 = fadd fast float %78, -3.500000e-01
  %80 = fmul fast float %79, f0x3EC13521
  %81 = tail call fast float @air.fast_saturate.f32(float %80) #4
  %82 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %83 = load float, ptr addrspace(2) %82, align 4, !tbaa !34, !alias.scope !26
  %84 = tail call fast float @air.fast_saturate.f32(float %83) #4
  %85 = tail call fast float @air.mix.f32(float 1.000000e+00, float 2.600000e+00, float %84) #4
  %86 = tail call fast float @air.mix.f32(float 5.400000e+00, float 2.200000e+00, float %81) #4
  %87 = fmul fast float %86, %85
  %88 = tail call fast float @air.mix.f32(float 1.500000e+01, float 5.000000e+00, float %81) #4
  %89 = tail call fast float @air.fast_log2.f32(float %76) #4
  %90 = fmul fast float %25, 1.050000e+00
  %91 = fmul fast float %87, %89
  %92 = fsub fast float %90, %91
  %93 = fcmp fast ogt float %73, %74
  %94 = select i1 %93, float %72, float %69
  %95 = fmul fast float %94, 5.000000e-01
  %96 = fdiv fast float %95, %76
  %97 = fadd fast float %96, 5.000000e-01
  %98 = fmul fast float %97, %85
  %99 = fmul fast float %98, %88
  %100 = insertelement <2 x float> undef, float %99, i64 0
  %101 = insertelement <2 x float> %100, float %92, i64 1
  %102 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %101, i32 0) #7
  %103 = extractelement <2 x float> %102, i64 0
  %104 = fsub fast float 1.000000e+00, %103
  %105 = tail call fast float @air.fast_fmin.f32(float %103, float %104) #4
  %106 = extractelement <2 x float> %102, i64 1
  %107 = fsub fast float 1.000000e+00, %106
  %108 = tail call fast float @air.fast_fmin.f32(float %106, float %107) #4
  %109 = tail call fast float @air.fast_fmin.f32(float %105, float %108) #4
  %110 = tail call fast float @air.fwidth.f32(float %109) #8
  %111 = fcmp fast oge float %69, 0.000000e+00
  %112 = select fast i1 %111, float 0.000000e+00, float 2.000000e+00
  %113 = fcmp fast oge float %72, 0.000000e+00
  %114 = select fast i1 %113, float 1.000000e+00, float 3.000000e+00
  %115 = select i1 %93, float %112, float %114
  %116 = tail call fast float @air.fast_floor.f32(float %92) #4
  %117 = tail call fast float @air.fast_floor.f32(float %99) #4
  %118 = fmul fast float %115, 3.100000e+01
  %119 = fadd fast float %117, %118
  %120 = insertelement <2 x float> undef, float %119, i64 0
  %121 = insertelement <2 x float> %120, float %116, i64 1
  %122 = shufflevector <2 x float> %121, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %123 = fmul fast <3 x float> %122, splat (float 1.031000e-01)
  %124 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %123, i32 0) #7
  %125 = fadd fast <3 x float> %124, splat (float 3.333000e+01)
  %126 = shufflevector <3 x float> %125, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %127 = tail call fast float @air.dot.v3f32(<3 x float> %124, <3 x float> %126) #4
  %128 = insertelement <3 x float> poison, float %127, i64 0
  %129 = shufflevector <3 x float> %128, <3 x float> poison, <3 x i32> zeroinitializer
  %130 = fadd fast <3 x float> %129, %124
  %131 = extractelement <3 x float> %130, i64 0
  %132 = extractelement <3 x float> %130, i64 1
  %133 = fadd fast float %131, %132
  %134 = extractelement <3 x float> %130, i64 2
  %135 = fmul fast float %133, %134
  %136 = tail call fast float @air.fast_fract.f32(float %135) #4
  %137 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %138 = load float, ptr addrspace(2) %137, align 8, !tbaa !35, !alias.scope !26
  %139 = tail call fast float @air.fast_saturate.f32(float %138) #4
  %140 = tail call fast float @air.mix.f32(float 1.200000e-01, float 7.200000e-01, float %139) #4
  %141 = fmul fast float %115, 4.700000e+01
  %142 = fadd fast float %117, %141
  %143 = insertelement <2 x float> undef, float %142, i64 0
  %144 = fmul fast float %115, 1.900000e+01
  %145 = fadd fast float %116, %144
  %146 = insertelement <2 x float> %143, float %145, i64 1
  %147 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %148 = load float, ptr addrspace(2) %147, align 8, !tbaa !36, !alias.scope !26
  %149 = fmul fast float %148, %140
  %150 = fmul fast float %136, 1.700000e+01
  %151 = fadd fast float %149, %150
  %152 = tail call fast float @air.fast_floor.f32(float %151) #4
  %153 = tail call fast float @air.fast_fract.f32(float %151) #4
  %154 = fadd fast float %153, -4.800000e-01
  %155 = fmul fast float %154, f0x400B2164
  %156 = tail call fast float @air.fast_clamp.f32(float %155, float 0.000000e+00, float 1.000000e+00) #4
  %157 = fmul fast float %156, %156
  %158 = fmul fast float %156, 2.000000e+00
  %159 = fsub fast float 3.000000e+00, %158
  %160 = fmul fast float %157, %159
  %161 = insertelement <2 x float> poison, float %152, i64 0
  %162 = shufflevector <2 x float> %161, <2 x float> poison, <2 x i32> zeroinitializer
  %163 = fmul fast <2 x float> %162, <float 1.700000e+01, float 2.900000e+01>
  %164 = fadd fast <2 x float> %163, %146
  %165 = shufflevector <2 x float> %164, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %166 = fmul fast <3 x float> %165, splat (float 1.031000e-01)
  %167 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %166, i32 0) #7
  %168 = fadd fast <3 x float> %167, splat (float 3.333000e+01)
  %169 = shufflevector <3 x float> %168, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %170 = tail call fast float @air.dot.v3f32(<3 x float> %167, <3 x float> %169) #4
  %171 = insertelement <3 x float> poison, float %170, i64 0
  %172 = shufflevector <3 x float> %171, <3 x float> poison, <3 x i32> zeroinitializer
  %173 = fadd fast <3 x float> %172, %167
  %174 = extractelement <3 x float> %173, i64 0
  %175 = extractelement <3 x float> %173, i64 1
  %176 = fadd fast float %174, %175
  %177 = extractelement <3 x float> %173, i64 2
  %178 = fmul fast float %176, %177
  %179 = tail call fast float @air.fast_fract.f32(float %178) #4
  %180 = fadd fast float %152, 1.000000e+00
  %181 = insertelement <2 x float> poison, float %180, i64 0
  %182 = shufflevector <2 x float> %181, <2 x float> poison, <2 x i32> zeroinitializer
  %183 = fmul fast <2 x float> %182, <float 1.700000e+01, float 2.900000e+01>
  %184 = fadd fast <2 x float> %183, %146
  %185 = shufflevector <2 x float> %184, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %186 = fmul fast <3 x float> %185, splat (float 1.031000e-01)
  %187 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %186, i32 0) #7
  %188 = fadd fast <3 x float> %187, splat (float 3.333000e+01)
  %189 = shufflevector <3 x float> %188, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %190 = tail call fast float @air.dot.v3f32(<3 x float> %187, <3 x float> %189) #4
  %191 = insertelement <3 x float> poison, float %190, i64 0
  %192 = shufflevector <3 x float> %191, <3 x float> poison, <3 x i32> zeroinitializer
  %193 = fadd fast <3 x float> %192, %187
  %194 = extractelement <3 x float> %193, i64 0
  %195 = extractelement <3 x float> %193, i64 1
  %196 = fadd fast float %194, %195
  %197 = extractelement <3 x float> %193, i64 2
  %198 = fmul fast float %196, %197
  %199 = tail call fast float @air.fast_fract.f32(float %198) #4
  %200 = tail call fast float @air.mix.f32(float %179, float %199, float %160) #4
  %201 = fmul fast float %116, 7.100000e-02
  %202 = fmul fast float %117, 3.700000e-02
  %203 = fmul fast float %115, 1.700000e-01
  %204 = fadd fast float %200, -5.000000e-01
  %205 = fmul fast float %204, %139
  %206 = fmul fast float %205, 1.600000e-01
  %207 = fmul fast float %25, -2.800000e-02
  %208 = fadd fast float %203, %207
  %209 = fadd fast float %208, %201
  %210 = fadd fast float %209, %202
  %211 = fadd fast float %210, %206
  %212 = tail call fast float @air.fast_fract.f32(float %211) #4
  %213 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %214 = load float, ptr addrspace(2) %213, align 8, !tbaa !37, !alias.scope !26
  %215 = tail call fast float @air.fast_saturate.f32(float %214) #4
  %216 = fmul fast float %215, f0x3FA41A42
  %217 = tail call fast float @air.fast_fract.f32(float %216) #4
  %218 = fmul fast float %205, 5.500000e-02
  %219 = fadd fast float %217, %218
  %220 = insertelement <3 x float> poison, float %219, i64 0
  %221 = shufflevector <3 x float> %220, <3 x float> poison, <3 x i32> zeroinitializer
  %222 = fadd fast <3 x float> %221, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %223 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %222, i32 0) #7
  %224 = insertelement <3 x float> poison, float %212, i64 0
  %225 = shufflevector <3 x float> %224, <3 x float> poison, <3 x i32> zeroinitializer
  %226 = fadd fast <3 x float> %225, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %227 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %226, i32 0) #7
  br i1 %93, label %228, label %231

228:                                              ; preds = %3
  %229 = tail call fast float @air.convert.f.f32.u.i1(i1 %111) #4
  %230 = tail call fast float @air.mix.f32(float 7.800000e-01, float 1.000000e+00, float %229) #4
  br label %234

231:                                              ; preds = %3
  %232 = tail call fast float @air.convert.f.f32.u.i1(i1 %113) #4
  %233 = tail call fast float @air.mix.f32(float f0x3F333333, float 9.200000e-01, float %232) #4
  br label %234

234:                                              ; preds = %231, %228
  %235 = phi fast float [ %230, %228 ], [ %233, %231 ]
  %236 = fmul fast <3 x float> %227, splat (float 6.000000e+00)
  %237 = fadd fast <3 x float> %236, splat (float -3.000000e+00)
  %238 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %237) #4
  %239 = fadd fast <3 x float> %238, splat (float -1.000000e+00)
  %240 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %239, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %241 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %240, <3 x float> splat (float f0x3F70A3D7)) #4
  %242 = fadd fast float %116, %115
  %243 = fadd fast float %242, %117
  %244 = fmul fast float %243, 5.000000e-01
  %245 = tail call fast float @air.fast_fract.f32(float %244) #4
  %246 = fcmp fast oge float %245, 5.000000e-01
  %247 = tail call fast float @air.convert.f.f32.u.i1(i1 %246) #4
  %248 = tail call fast float @air.mix.f32(float 4.800000e-01, float 1.000000e+00, float %247) #4
  %249 = fmul fast float %116, 7.300000e-01
  %250 = fmul fast float %25, 4.200000e-01
  %251 = fsub fast float %249, %250
  %252 = tail call fast float @air.fast_sin.f32(float %251) #4
  %253 = fmul fast float %252, 5.000000e-01
  %254 = fadd fast float %253, 5.000000e-01
  %255 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.080000e+00, float %254) #4
  %256 = fmul fast float %255, %248
  %257 = tail call fast float @air.mix.f32(float f0x3F666666, float 1.080000e+00, float %136) #4
  %258 = fmul fast float %256, %257
  %259 = tail call fast float @air.mix.f32(float 5.800000e-01, float 1.100000e+00, float %200) #4
  %260 = tail call fast float @air.mix.f32(float 1.000000e+00, float %259, float %139) #4
  %261 = fmul fast float %258, %260
  %262 = tail call fast float @air.fast_saturate.f32(float %261) #4
  %263 = insertelement <3 x float> undef, float %262, i64 0
  %264 = shufflevector <3 x float> %263, <3 x float> poison, <3 x i32> zeroinitializer
  %265 = fmul fast <3 x float> %264, %241
  %266 = fmul fast <3 x float> %223, splat (float 6.000000e+00)
  %267 = fadd fast <3 x float> %266, splat (float -3.000000e+00)
  %268 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %267) #4
  %269 = fadd fast <3 x float> %268, splat (float -1.000000e+00)
  %270 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %269, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %271 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %270, <3 x float> splat (float f0x3F666666)) #4
  %272 = fmul fast <3 x float> %271, %264
  %273 = fadd fast float %215, -7.800000e-01
  %274 = fmul fast float %273, f0x4091745C
  %275 = tail call fast float @air.fast_clamp.f32(float %274, float 0.000000e+00, float 1.000000e+00) #4
  %276 = fmul fast float %275, %275
  %277 = fmul fast float %275, 2.000000e+00
  %278 = fsub fast float 3.000000e+00, %277
  %279 = fmul fast float %276, %278
  %280 = insertelement <3 x float> poison, float %279, i64 0
  %281 = shufflevector <3 x float> %280, <3 x float> poison, <3 x i32> zeroinitializer
  %282 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %272, <3 x float> %265, <3 x float> %281) #4
  %283 = fadd fast float %109, -1.250000e-01
  %284 = fmul fast float %110, 8.500000e-01
  %285 = tail call fast float @air.fast_fmax.f32(float %284, float 1.500000e-03) #4
  %286 = fdiv fast float %283, %285
  %287 = tail call fast float @air.fast_clamp.f32(float %286, float 0.000000e+00, float 1.000000e+00) #4
  %288 = fmul fast float %287, 2.000000e+00
  %289 = fsub fast float 3.000000e+00, %288
  %290 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %291 = load float, ptr addrspace(2) %290, align 8, !tbaa !38, !alias.scope !26
  %292 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %291) #4
  %293 = fmul fast float %292, %235
  %294 = insertelement <3 x float> poison, float %293, i64 0
  %295 = shufflevector <3 x float> %294, <3 x float> poison, <3 x i32> zeroinitializer
  %296 = fmul fast <3 x float> %295, %282
  %297 = fadd fast <3 x float> %296, splat (float -5.000000e-01)
  %298 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %299 = load float, ptr addrspace(2) %298, align 4, !tbaa !39, !alias.scope !26
  %300 = tail call fast float @air.fast_clamp.f32(float %299, float 0.000000e+00, float 3.000000e+00) #4
  %301 = insertelement <3 x float> poison, float %300, i64 0
  %302 = shufflevector <3 x float> %301, <3 x float> poison, <3 x i32> zeroinitializer
  %303 = fmul fast <3 x float> %297, %302
  %304 = fadd fast <3 x float> %303, splat (float 5.000000e-01)
  %305 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %304) #4
  %306 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %307 = load float, ptr addrspace(2) %306, align 4, !tbaa !40, !alias.scope !26
  %308 = tail call fast float @air.fast_saturate.f32(float %307) #4
  %309 = tail call fast float @air.mix.f32(float 3.000000e-01, float 2.500000e-02, float %308) #4
  %310 = tail call fast float @air.fast_pow.f32(float %308, float 1.150000e+00) #4
  %311 = tail call fast float @air.mix.f32(float 1.600000e-01, float 7.200000e-01, float %310) #4
  %312 = fadd fast float %75, -1.800000e-02
  %313 = fadd fast float %311, -1.800000e-02
  %314 = fdiv fast float %312, %313
  %315 = tail call fast float @air.fast_clamp.f32(float %314, float 0.000000e+00, float 1.000000e+00) #4
  %316 = fmul fast float %315, %315
  %317 = fmul fast float %315, 2.000000e+00
  %318 = fsub fast float 3.000000e+00, %317
  %319 = fmul fast float %316, %318
  %320 = tail call fast float @air.mix.f32(float %309, float 1.000000e+00, float %319) #4
  %321 = fadd fast float %75, -6.000000e-03
  %322 = fmul fast float %321, f0x427A0001
  %323 = tail call fast float @air.fast_clamp.f32(float %322, float 0.000000e+00, float 1.000000e+00) #4
  %324 = fmul fast float %323, 2.000000e+00
  %325 = fsub fast float 3.000000e+00, %324
  %326 = tail call fast float @air.dot.v2f32(<2 x float> %10, <2 x float> %10) #4
  %327 = tail call fast float @air.fast_sqrt.f32(float %326) #4
  %328 = fadd fast float %327, f0xBF6147AE
  %329 = fmul fast float %328, f0x3FBF0B77
  %330 = tail call fast float @air.fast_clamp.f32(float %329, float 0.000000e+00, float 1.000000e+00) #4
  %331 = fmul fast float %330, %330
  %332 = fmul fast float %330, 2.000000e+00
  %333 = fsub fast float 3.000000e+00, %332
  %334 = fmul fast float %331, %333
  %335 = fsub fast float 1.000000e+00, %334
  %336 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.000000e+00, float %200) #4
  %337 = tail call fast float @air.mix.f32(float 1.000000e+00, float %336, float %139) #4
  %338 = tail call fast float @air.mix.f32(float 7.800000e-01, float 1.000000e+00, float %335) #4
  %339 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %340 = load float, ptr addrspace(2) %339, align 4, !tbaa !41, !alias.scope !26
  %341 = tail call fast float @air.fast_saturate.f32(float %340) #4
  %342 = fmul fast float %323, %287
  %343 = fmul fast float %320, %289
  %344 = fmul fast float %342, %342
  %345 = fmul fast float %344, %343
  %346 = fmul fast float %345, %325
  %347 = fmul fast float %346, %337
  %348 = fmul fast float %347, %338
  %349 = fmul fast float %348, %341
  %350 = shufflevector <3 x float> %305, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %351 = tail call fast float @air.fast_saturate.f32(float %349) #4
  %352 = insertelement <4 x float> %350, float %351, i64 3
  ret <4 x float> %352
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_saturate.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_saturate.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #2 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #2 align 2 {
  %3 = extractelement <3 x float> %0, i64 0
  %4 = icmp eq i32 %1, 0
  br i1 %4, label %5, label %7

5:                                                ; preds = %2
  %6 = tail call fastcc float @_Z18_target_fast_fractf(float %3)
  br label %20

7:                                                ; preds = %2
  %8 = bitcast float %3 to i32
  %9 = and i32 %8, 2147483647
  %10 = icmp eq i32 %9, 2139095040
  br i1 %10, label %11, label %14

11:                                               ; preds = %7
  %12 = and i32 %8, -2147483648
  %13 = bitcast i32 %12 to float
  br label %20

14:                                               ; preds = %7
  %15 = icmp ugt i32 %9, 2139095040
  br i1 %15, label %20, label %16

16:                                               ; preds = %14
  %17 = tail call fastcc float @_Z13_target_floorf(float %3)
  %18 = fsub float %3, %17
  %19 = tail call fastcc float @_Z11_target_minff(float %18, float f0x3F7FFFFF)
  br label %20

20:                                               ; preds = %16, %14, %11, %5
  %21 = phi float [ %6, %5 ], [ %13, %11 ], [ %19, %16 ], [ %3, %14 ]
  %22 = extractelement <3 x float> %0, i64 1
  br i1 %4, label %23, label %25

23:                                               ; preds = %20
  %24 = tail call fastcc float @_Z18_target_fast_fractf(float %22)
  br label %38

25:                                               ; preds = %20
  %26 = bitcast float %22 to i32
  %27 = and i32 %26, 2147483647
  %28 = icmp eq i32 %27, 2139095040
  br i1 %28, label %29, label %32

29:                                               ; preds = %25
  %30 = and i32 %26, -2147483648
  %31 = bitcast i32 %30 to float
  br label %38

32:                                               ; preds = %25
  %33 = icmp ugt i32 %27, 2139095040
  br i1 %33, label %38, label %34

34:                                               ; preds = %32
  %35 = tail call fastcc float @_Z13_target_floorf(float %22)
  %36 = fsub float %22, %35
  %37 = tail call fastcc float @_Z11_target_minff(float %36, float f0x3F7FFFFF)
  br label %38

38:                                               ; preds = %34, %32, %29, %23
  %39 = phi float [ %24, %23 ], [ %31, %29 ], [ %37, %34 ], [ %22, %32 ]
  %40 = extractelement <3 x float> %0, i64 2
  br i1 %4, label %41, label %43

41:                                               ; preds = %38
  %42 = tail call fastcc float @_Z18_target_fast_fractf(float %40)
  br label %56

43:                                               ; preds = %38
  %44 = bitcast float %40 to i32
  %45 = and i32 %44, 2147483647
  %46 = icmp eq i32 %45, 2139095040
  br i1 %46, label %47, label %50

47:                                               ; preds = %43
  %48 = and i32 %44, -2147483648
  %49 = bitcast i32 %48 to float
  br label %56

50:                                               ; preds = %43
  %51 = icmp ugt i32 %45, 2139095040
  br i1 %51, label %56, label %52

52:                                               ; preds = %50
  %53 = tail call fastcc float @_Z13_target_floorf(float %40)
  %54 = fsub float %40, %53
  %55 = tail call fastcc float @_Z11_target_minff(float %54, float f0x3F7FFFFF)
  br label %56

56:                                               ; preds = %52, %50, %47, %41
  %57 = phi float [ %42, %41 ], [ %49, %47 ], [ %55, %52 ], [ %40, %50 ]
  %58 = insertelement <3 x float> undef, float %21, i64 0
  %59 = insertelement <3 x float> %58, float %39, i64 1
  %60 = insertelement <3 x float> %59, float %57, i64 2
  ret <3 x float> %60
}

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #3 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #9
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #9
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #9
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #6 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #6 align 2 {
  %3 = extractelement <2 x float> %0, i64 0
  %4 = icmp eq i32 %1, 0
  br i1 %4, label %5, label %7

5:                                                ; preds = %2
  %6 = tail call fastcc float @_Z18_target_fast_fractf(float %3)
  br label %20

7:                                                ; preds = %2
  %8 = bitcast float %3 to i32
  %9 = and i32 %8, 2147483647
  %10 = icmp eq i32 %9, 2139095040
  br i1 %10, label %11, label %14

11:                                               ; preds = %7
  %12 = and i32 %8, -2147483648
  %13 = bitcast i32 %12 to float
  br label %20

14:                                               ; preds = %7
  %15 = icmp ugt i32 %9, 2139095040
  br i1 %15, label %20, label %16

16:                                               ; preds = %14
  %17 = tail call fastcc float @_Z13_target_floorf(float %3)
  %18 = fsub float %3, %17
  %19 = tail call fastcc float @_Z11_target_minff(float %18, float f0x3F7FFFFF)
  br label %20

20:                                               ; preds = %16, %14, %11, %5
  %21 = phi float [ %6, %5 ], [ %13, %11 ], [ %19, %16 ], [ %3, %14 ]
  %22 = extractelement <2 x float> %0, i64 1
  br i1 %4, label %23, label %25

23:                                               ; preds = %20
  %24 = tail call fastcc float @_Z18_target_fast_fractf(float %22)
  br label %38

25:                                               ; preds = %20
  %26 = bitcast float %22 to i32
  %27 = and i32 %26, 2147483647
  %28 = icmp eq i32 %27, 2139095040
  br i1 %28, label %29, label %32

29:                                               ; preds = %25
  %30 = and i32 %26, -2147483648
  %31 = bitcast i32 %30 to float
  br label %38

32:                                               ; preds = %25
  %33 = icmp ugt i32 %27, 2139095040
  br i1 %33, label %38, label %34

34:                                               ; preds = %32
  %35 = tail call fastcc float @_Z13_target_floorf(float %22)
  %36 = fsub float %22, %35
  %37 = tail call fastcc float @_Z11_target_minff(float %36, float f0x3F7FFFFF)
  br label %38

38:                                               ; preds = %34, %32, %29, %23
  %39 = phi float [ %24, %23 ], [ %31, %29 ], [ %37, %34 ], [ %22, %32 ]
  %40 = insertelement <2 x float> undef, float %21, i64 0
  %41 = insertelement <2 x float> %40, float %39, i64 1
  ret <2 x float> %41
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_log2.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { nounwind }
attributes #8 = { convergent nounwind willreturn }
attributes #9 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}

!0 = !{i32 2, !"SDK Version", [2 x i32] [i32 27, i32 2]}
!1 = !{i32 1, !"wchar_size", i32 4}
!2 = !{i32 7, !"frame-pointer", i32 2}
!3 = !{i32 7, !"air.max_device_buffers", i32 31}
!4 = !{i32 7, !"air.max_constant_buffers", i32 31}
!5 = !{i32 7, !"air.max_threadgroup_buffers", i32 31}
!6 = !{i32 7, !"air.max_textures", i32 128}
!7 = !{i32 7, !"air.max_read_write_textures", i32 8}
!8 = !{i32 7, !"air.max_samplers", i32 16}
!9 = !{!"Apple metal version 32023.922 (metalfe-32023.922.4)"}
!10 = !{i32 2, i32 6, i32 0}
!11 = !{!"Metal", i32 3, i32 1, i32 0}
!12 = !{!"air.compile.denorms_disable"}
!13 = !{!"air.compile.fast_math_enable"}
!14 = !{!"air.compile.framebuffer_fetch_enable"}
!15 = !{ptr @pixel_square_tunnel_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 112, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 112, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PixelShaderUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"scale", i32 24, i32 4, i32 0, !"float", !"intensity", i32 28, i32 4, i32 0, !"float", !"contrast", i32 32, i32 4, i32 0, !"float", !"motion", i32 36, i32 4, i32 0, !"float", !"fade", i32 40, i32 4, i32 0, !"float", !"pixelChange", i32 44, i32 4, i32 0, !"float", !"opacity", i32 48, i32 4, i32 0, !"float", !"motionPhase", i32 52, i32 4, i32 0, !"float", !"pixelCount", i32 56, i32 4, i32 0, !"float", !"warp", i32 60, i32 4, i32 0, !"float", !"orbit", i32 64, i32 4, i32 0, !"float", !"ripple", i32 68, i32 4, i32 0, !"float", !"melt", i32 72, i32 4, i32 0, !"float", !"rainbow", i32 76, i32 4, i32 0, !"float", !"spin", i32 80, i32 4, i32 0, !"float", !"shatter", i32 84, i32 4, i32 0, !"float", !"pulse", i32 88, i32 4, i32 0, !"float", !"corona", i32 92, i32 4, i32 0, !"float", !"embers", i32 96, i32 4, i32 0, !"float", !"eruption", i32 100, i32 4, i32 0, !"float", !"liquify", i32 104, i32 4, i32 0, !"float", !"phase", i32 108, i32 4, i32 0, !"float", !"charge"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(pixel_square_tunnel_fragment)"}
!29 = !{!30, !31, i64 56}
!30 = !{!"_ZTS19PixelShaderUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60, !31, i64 64, !31, i64 68, !31, i64 72, !31, i64 76, !31, i64 80, !31, i64 84, !31, i64 88, !31, i64 92, !31, i64 96, !31, i64 100, !31, i64 104, !31, i64 108}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 0}
!33 = !{!30, !31, i64 20}
!34 = !{!30, !31, i64 52}
!35 = !{!30, !31, i64 40}
!36 = !{!30, !31, i64 48}
!37 = !{!30, !31, i64 16}
!38 = !{!30, !31, i64 24}
!39 = !{!30, !31, i64 28}
!40 = !{!30, !31, i64 36}
!41 = !{!30, !31, i64 44}
