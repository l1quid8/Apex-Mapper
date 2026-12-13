; ModuleID = 'air/053.bc'
source_filename = "bj_blob_jello_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BJ_Uniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @bj_blob_jello_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %5 = fadd fast <2 x float> %4, splat (float -1.000000e+00)
  %6 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %7 = load <2 x float>, ptr addrspace(2) %6, align 8, !alias.scope !23
  %8 = extractelement <2 x float> %7, i64 0
  %9 = extractelement <2 x float> %7, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e+00) #5
  %11 = extractelement <2 x float> %5, i64 0
  %12 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 0
  %13 = load float, ptr addrspace(2) %12, align 8, !tbaa !26, !alias.scope !23
  %14 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !31, !alias.scope !23
  %16 = fsub fast float %11, %15
  %17 = fmul fast float %16, %8
  %18 = fdiv fast float %17, %10
  %19 = extractelement <2 x float> %5, i64 1
  %20 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %21 = load float, ptr addrspace(2) %20, align 4, !tbaa !32, !alias.scope !23
  %22 = fsub fast float %19, %21
  %23 = insertelement <3 x float> <float poison, float poison, float 2.400000e+00>, float %18, i64 0
  %24 = insertelement <3 x float> %23, float %22, i64 1
  %25 = tail call fast float @air.dot.v3f32(<3 x float> %24, <3 x float> %24) #5
  %26 = tail call fast float @air.fast_rsqrt.f32(float %25) #5
  %27 = insertelement <3 x float> poison, float %26, i64 0
  %28 = shufflevector <3 x float> %27, <3 x float> poison, <3 x i32> zeroinitializer
  %29 = fmul fast <3 x float> %24, %28
  %30 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 4
  %31 = load float, ptr addrspace(2) %30, align 8, !tbaa !33, !alias.scope !23
  %32 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 11
  %33 = load float, ptr addrspace(2) %32, align 4, !tbaa !34, !alias.scope !23
  %34 = fadd fast float %33, %31
  %35 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 5
  %36 = load float, ptr addrspace(2) %35, align 4, !tbaa !35, !alias.scope !23
  %37 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 12
  %38 = load float, ptr addrspace(2) %37, align 8, !tbaa !36, !alias.scope !23
  %39 = fadd fast float %38, %36
  %40 = fneg fast float %34
  %41 = tail call fast float @air.fast_sin.f32(float %40) #5
  %42 = tail call fast float @air.fast_cos.f32(float %40) #5
  %43 = fmul fast float %41, -4.500000e+00
  %44 = insertelement <3 x float> poison, float %43, i64 0
  %45 = fmul fast float %42, -4.500000e+00
  %46 = fneg fast float %39
  %47 = tail call fast float @air.fast_sin.f32(float %46) #5
  %48 = tail call fast float @air.fast_cos.f32(float %46) #5
  %49 = fneg fast float %47
  %50 = fmul fast float %45, %49
  %51 = insertelement <3 x float> %44, float %50, i64 1
  %52 = fmul fast float %48, %45
  %53 = insertelement <3 x float> %51, float %52, i64 2
  %54 = extractelement <3 x float> %29, i64 0
  %55 = fmul fast float %42, %54
  %56 = extractelement <3 x float> %29, i64 2
  %57 = fmul fast float %41, %56
  %58 = fadd fast float %55, %57
  %59 = insertelement <3 x float> undef, float %58, i64 0
  %60 = extractelement <3 x float> %29, i64 1
  %61 = fmul fast float %42, %56
  %62 = fmul fast float %41, %54
  %63 = fsub fast float %61, %62
  %64 = fmul fast float %48, %60
  %65 = fmul fast float %63, %47
  %66 = fsub fast float %64, %65
  %67 = insertelement <3 x float> %59, float %66, i64 1
  %68 = fmul fast float %47, %60
  %69 = fmul fast float %48, %63
  %70 = fadd fast float %69, %68
  %71 = insertelement <3 x float> %67, float %70, i64 2
  %72 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %73 = load float, ptr addrspace(2) %72, align 8, !tbaa !37, !alias.scope !23
  %74 = tail call fast float @air.fast_fmax.f32(float %73, float 5.000000e-02) #5
  %75 = fmul fast float %13, 1.300000e+00
  %76 = fmul fast float %13, 1.100000e+00
  %77 = fmul fast float %13, 1.700000e+00
  %78 = fmul fast float %13, 3.500000e-01
  %79 = insertelement <3 x float> <float 0.000000e+00, float poison, float poison>, float %78, i64 1
  %80 = fmul fast float %13, 2.500000e-01
  %81 = insertelement <3 x float> %79, float %80, i64 2
  %82 = fmul fast float %74, 8.000000e-02
  br label %86

83:                                               ; preds = %86
  %84 = add nuw nsw i32 %89, 1
  %85 = icmp eq i32 %84, 24
  br i1 %85, label %133, label %86, !llvm.loop !38

86:                                               ; preds = %83, %3
  %87 = phi float [ undef, %3 ], [ %128, %83 ]
  %88 = phi float [ 0.000000e+00, %3 ], [ %125, %83 ]
  %89 = phi i32 [ 0, %3 ], [ %84, %83 ]
  %90 = insertelement <3 x float> poison, float %88, i64 0
  %91 = shufflevector <3 x float> %90, <3 x float> poison, <3 x i32> zeroinitializer
  %92 = fmul fast <3 x float> %91, %71
  %93 = fadd fast <3 x float> %92, %53
  %94 = extractelement <3 x float> %93, i64 0
  %95 = fmul fast float %94, 1.700000e+00
  %96 = fadd fast float %95, %75
  %97 = tail call fast float @air.fast_sin.f32(float %96) #5
  %98 = fmul fast float %97, 8.000000e-02
  %99 = extractelement <3 x float> %93, i64 1
  %100 = fmul fast float %99, 2.100000e+00
  %101 = fsub fast float %100, %76
  %102 = tail call fast float @air.fast_sin.f32(float %101) #5
  %103 = fmul fast float %102, 7.000000e-02
  %104 = extractelement <3 x float> %93, i64 2
  %105 = fmul fast float %104, 1.900000e+00
  %106 = fadd fast float %105, %77
  %107 = tail call fast float @air.fast_sin.f32(float %106) #5
  %108 = fmul fast float %107, 6.000000e-02
  %109 = fmul fast <3 x float> %93, splat (float 1.200000e+00)
  %110 = fadd fast <3 x float> %109, %81
  %111 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %110) #6
  %112 = fmul fast float %111, %82
  %113 = fadd fast float %112, -5.000000e-01
  %114 = fmul fast float %113, 1.400000e-01
  %115 = tail call fast float @air.dot.v3f32(<3 x float> %93, <3 x float> %93) #5
  %116 = tail call fast float @air.fast_sqrt.f32(float %115) #5
  %117 = fadd fast float %98, 1.150000e+00
  %118 = fadd fast float %117, %103
  %119 = fadd fast float %118, %108
  %120 = fadd fast float %119, %114
  %121 = fmul fast float %120, %74
  %122 = fsub fast float %116, %121
  %123 = fcmp fast olt float %122, 2.000000e-02
  %124 = fmul fast float %122, f0x3F666666
  %125 = fadd fast float %124, %88
  %126 = fcmp fast ogt float %125, 1.200000e+01
  %127 = select i1 %123, i1 true, i1 %126
  %128 = select i1 %123, float %88, float %87
  br i1 %127, label %129, label %83

129:                                              ; preds = %86
  %130 = xor i1 %123, true
  %131 = select i1 %130, i1 %126, i1 false
  %132 = select i1 %131, float 1.200000e+01, float %128
  br label %133

133:                                              ; preds = %129, %83
  %134 = phi float [ %132, %129 ], [ 1.200000e+01, %83 ]
  %135 = fcmp fast ult float %134, 1.199000e+01
  br i1 %135, label %136, label %436

136:                                              ; preds = %133
  %137 = insertelement <3 x float> poison, float %134, i64 0
  %138 = shufflevector <3 x float> %137, <3 x float> poison, <3 x i32> zeroinitializer
  %139 = fmul fast <3 x float> %138, %71
  %140 = fadd fast <3 x float> %139, %53
  %141 = fadd fast <3 x float> %140, <float f0x3C23D70A, float 0.000000e+00, float 0.000000e+00>
  %142 = extractelement <3 x float> %141, i64 0
  %143 = fmul fast float %142, 1.700000e+00
  %144 = fadd fast float %143, %75
  %145 = tail call fast float @air.fast_sin.f32(float %144) #5
  %146 = extractelement <3 x float> %141, i64 1
  %147 = fmul fast float %146, 2.100000e+00
  %148 = fsub fast float %147, %76
  %149 = tail call fast float @air.fast_sin.f32(float %148) #5
  %150 = extractelement <3 x float> %141, i64 2
  %151 = fmul fast float %150, 1.900000e+00
  %152 = fadd fast float %151, %77
  %153 = tail call fast float @air.fast_sin.f32(float %152) #5
  %154 = fmul fast <3 x float> %141, splat (float 1.200000e+00)
  %155 = fadd fast <3 x float> %154, %81
  %156 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %155) #6
  %157 = tail call fast float @air.dot.v3f32(<3 x float> %141, <3 x float> %141) #5
  %158 = tail call fast float @air.fast_sqrt.f32(float %157) #5
  %159 = fadd fast <3 x float> %140, <float f0xBC23D70A, float -0.000000e+00, float -0.000000e+00>
  %160 = extractelement <3 x float> %159, i64 0
  %161 = fmul fast float %160, 1.700000e+00
  %162 = fadd fast float %161, %75
  %163 = tail call fast float @air.fast_sin.f32(float %162) #5
  %164 = extractelement <3 x float> %159, i64 1
  %165 = fmul fast float %164, 2.100000e+00
  %166 = fsub fast float %165, %76
  %167 = tail call fast float @air.fast_sin.f32(float %166) #5
  %168 = extractelement <3 x float> %159, i64 2
  %169 = fmul fast float %168, 1.900000e+00
  %170 = fadd fast float %169, %77
  %171 = tail call fast float @air.fast_sin.f32(float %170) #5
  %172 = fmul fast <3 x float> %159, splat (float 1.200000e+00)
  %173 = fadd fast <3 x float> %172, %81
  %174 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %173) #6
  %175 = tail call fast float @air.dot.v3f32(<3 x float> %159, <3 x float> %159) #5
  %176 = tail call fast float @air.fast_sqrt.f32(float %175) #5
  %177 = fsub fast float %174, %156
  %178 = fmul fast float %177, %82
  %179 = fmul fast float %178, 1.400000e-01
  %180 = fsub fast float %171, %153
  %181 = fmul fast float %180, 6.000000e-02
  %182 = fsub fast float %167, %149
  %183 = fmul fast float %182, 7.000000e-02
  %184 = fsub fast float %163, %145
  %185 = fmul fast float %184, 8.000000e-02
  %186 = fadd fast float %185, %183
  %187 = fadd fast float %186, %181
  %188 = fadd fast float %187, %179
  %189 = fmul fast float %188, %74
  %190 = fsub fast float %158, %176
  %191 = fadd fast float %190, %189
  %192 = fadd fast <3 x float> %140, <float 0.000000e+00, float f0x3C23D70A, float 0.000000e+00>
  %193 = extractelement <3 x float> %192, i64 0
  %194 = fmul fast float %193, 1.700000e+00
  %195 = fadd fast float %194, %75
  %196 = tail call fast float @air.fast_sin.f32(float %195) #5
  %197 = extractelement <3 x float> %192, i64 1
  %198 = fmul fast float %197, 2.100000e+00
  %199 = fsub fast float %198, %76
  %200 = tail call fast float @air.fast_sin.f32(float %199) #5
  %201 = extractelement <3 x float> %192, i64 2
  %202 = fmul fast float %201, 1.900000e+00
  %203 = fadd fast float %202, %77
  %204 = tail call fast float @air.fast_sin.f32(float %203) #5
  %205 = fmul fast <3 x float> %192, splat (float 1.200000e+00)
  %206 = fadd fast <3 x float> %205, %81
  %207 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %206) #6
  %208 = tail call fast float @air.dot.v3f32(<3 x float> %192, <3 x float> %192) #5
  %209 = tail call fast float @air.fast_sqrt.f32(float %208) #5
  %210 = fadd fast <3 x float> %140, <float -0.000000e+00, float f0xBC23D70A, float -0.000000e+00>
  %211 = extractelement <3 x float> %210, i64 0
  %212 = fmul fast float %211, 1.700000e+00
  %213 = fadd fast float %212, %75
  %214 = tail call fast float @air.fast_sin.f32(float %213) #5
  %215 = extractelement <3 x float> %210, i64 1
  %216 = fmul fast float %215, 2.100000e+00
  %217 = fsub fast float %216, %76
  %218 = tail call fast float @air.fast_sin.f32(float %217) #5
  %219 = extractelement <3 x float> %210, i64 2
  %220 = fmul fast float %219, 1.900000e+00
  %221 = fadd fast float %220, %77
  %222 = tail call fast float @air.fast_sin.f32(float %221) #5
  %223 = fmul fast <3 x float> %210, splat (float 1.200000e+00)
  %224 = fadd fast <3 x float> %223, %81
  %225 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %224) #6
  %226 = tail call fast float @air.dot.v3f32(<3 x float> %210, <3 x float> %210) #5
  %227 = tail call fast float @air.fast_sqrt.f32(float %226) #5
  %228 = fsub fast float %225, %207
  %229 = fmul fast float %228, %82
  %230 = fmul fast float %229, 1.400000e-01
  %231 = fsub fast float %222, %204
  %232 = fmul fast float %231, 6.000000e-02
  %233 = fsub fast float %218, %200
  %234 = fmul fast float %233, 7.000000e-02
  %235 = fsub fast float %214, %196
  %236 = fmul fast float %235, 8.000000e-02
  %237 = fadd fast float %236, %234
  %238 = fadd fast float %237, %232
  %239 = fadd fast float %238, %230
  %240 = fmul fast float %239, %74
  %241 = fsub fast float %209, %227
  %242 = fadd fast float %241, %240
  %243 = fadd fast <3 x float> %140, <float 0.000000e+00, float 0.000000e+00, float f0x3C23D70A>
  %244 = extractelement <3 x float> %243, i64 0
  %245 = fmul fast float %244, 1.700000e+00
  %246 = fadd fast float %245, %75
  %247 = tail call fast float @air.fast_sin.f32(float %246) #5
  %248 = extractelement <3 x float> %243, i64 1
  %249 = fmul fast float %248, 2.100000e+00
  %250 = fsub fast float %249, %76
  %251 = tail call fast float @air.fast_sin.f32(float %250) #5
  %252 = extractelement <3 x float> %243, i64 2
  %253 = fmul fast float %252, 1.900000e+00
  %254 = fadd fast float %253, %77
  %255 = tail call fast float @air.fast_sin.f32(float %254) #5
  %256 = fmul fast <3 x float> %243, splat (float 1.200000e+00)
  %257 = fadd fast <3 x float> %256, %81
  %258 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %257) #6
  %259 = tail call fast float @air.dot.v3f32(<3 x float> %243, <3 x float> %243) #5
  %260 = tail call fast float @air.fast_sqrt.f32(float %259) #5
  %261 = fadd fast <3 x float> %140, <float -0.000000e+00, float -0.000000e+00, float f0xBC23D70A>
  %262 = extractelement <3 x float> %261, i64 0
  %263 = fmul fast float %262, 1.700000e+00
  %264 = fadd fast float %263, %75
  %265 = tail call fast float @air.fast_sin.f32(float %264) #5
  %266 = extractelement <3 x float> %261, i64 1
  %267 = fmul fast float %266, 2.100000e+00
  %268 = fsub fast float %267, %76
  %269 = tail call fast float @air.fast_sin.f32(float %268) #5
  %270 = extractelement <3 x float> %261, i64 2
  %271 = fmul fast float %270, 1.900000e+00
  %272 = fadd fast float %271, %77
  %273 = tail call fast float @air.fast_sin.f32(float %272) #5
  %274 = fmul fast <3 x float> %261, splat (float 1.200000e+00)
  %275 = fadd fast <3 x float> %274, %81
  %276 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %275) #6
  %277 = tail call fast float @air.dot.v3f32(<3 x float> %261, <3 x float> %261) #5
  %278 = tail call fast float @air.fast_sqrt.f32(float %277) #5
  %279 = fsub fast float %276, %258
  %280 = fmul fast float %279, %82
  %281 = fmul fast float %280, 1.400000e-01
  %282 = fsub fast float %273, %255
  %283 = fmul fast float %282, 6.000000e-02
  %284 = fsub fast float %269, %251
  %285 = fmul fast float %284, 7.000000e-02
  %286 = fsub fast float %265, %247
  %287 = fmul fast float %286, 8.000000e-02
  %288 = fadd fast float %287, %285
  %289 = fadd fast float %288, %283
  %290 = fadd fast float %289, %281
  %291 = fmul fast float %290, %74
  %292 = fsub fast float %260, %278
  %293 = fadd fast float %292, %291
  %294 = insertelement <3 x float> undef, float %191, i64 0
  %295 = insertelement <3 x float> %294, float %242, i64 1
  %296 = insertelement <3 x float> %295, float %293, i64 2
  %297 = tail call fast float @air.dot.v3f32(<3 x float> %296, <3 x float> %296) #5
  %298 = tail call fast float @air.fast_rsqrt.f32(float %297) #5
  %299 = insertelement <3 x float> poison, float %298, i64 0
  %300 = shufflevector <3 x float> %299, <3 x float> poison, <3 x i32> zeroinitializer
  %301 = fmul fast <3 x float> %296, %300
  %302 = fsub fast <3 x float> <float 2.200000e+00, float 2.800000e+00, float -2.000000e+00>, %140
  %303 = tail call fast float @air.dot.v3f32(<3 x float> %302, <3 x float> %302) #5
  %304 = tail call fast float @air.fast_rsqrt.f32(float %303) #5
  %305 = insertelement <3 x float> poison, float %304, i64 0
  %306 = shufflevector <3 x float> %305, <3 x float> poison, <3 x i32> zeroinitializer
  %307 = fmul fast <3 x float> %306, %302
  %308 = tail call fast float @air.dot.v3f32(<3 x float> %301, <3 x float> %307) #5
  %309 = tail call fast float @air.fast_clamp.f32(float %308, float 0.000000e+00, float 1.000000e+00) #5
  %310 = fneg fast <3 x float> %71
  %311 = tail call fast float @air.dot.v3f32(<3 x float> %310, <3 x float> %310) #5
  %312 = tail call fast float @air.fast_rsqrt.f32(float %311) #5
  %313 = insertelement <3 x float> poison, float %312, i64 0
  %314 = shufflevector <3 x float> %313, <3 x float> poison, <3 x i32> zeroinitializer
  %315 = fmul fast <3 x float> %314, %310
  %316 = fadd fast <3 x float> %315, %307
  %317 = tail call fast float @air.dot.v3f32(<3 x float> %316, <3 x float> %316) #5
  %318 = tail call fast float @air.fast_rsqrt.f32(float %317) #5
  %319 = insertelement <3 x float> poison, float %318, i64 0
  %320 = shufflevector <3 x float> %319, <3 x float> poison, <3 x i32> zeroinitializer
  %321 = fmul fast <3 x float> %316, %320
  %322 = tail call fast float @air.dot.v3f32(<3 x float> %301, <3 x float> %321) #5
  %323 = tail call fast float @air.fast_clamp.f32(float %322, float 0.000000e+00, float 1.000000e+00) #5
  %324 = tail call fast float @air.fast_pow.f32(float %323, float 6.400000e+01) #5
  %325 = fmul fast float %324, f0x3F666666
  %326 = tail call fast float @air.dot.v3f32(<3 x float> %301, <3 x float> %315) #5
  %327 = fsub fast float 1.000000e+00, %326
  %328 = tail call fast float @air.fast_clamp.f32(float %327, float 0.000000e+00, float 1.000000e+00) #5
  %329 = tail call fast float @air.fast_pow.f32(float %328, float 2.200000e+00) #5
  %330 = insertelement <3 x float> poison, float %74, i64 0
  %331 = fmul fast <3 x float> %330, <float 8.000000e-02, float poison, float poison>
  %332 = shufflevector <3 x float> %331, <3 x float> poison, <3 x i32> zeroinitializer
  %333 = fmul fast <3 x float> %332, %301
  %334 = fsub fast <3 x float> %140, %333
  %335 = extractelement <3 x float> %334, i64 0
  %336 = fmul fast float %335, 1.700000e+00
  %337 = fadd fast float %336, %75
  %338 = tail call fast float @air.fast_sin.f32(float %337) #5
  %339 = fmul fast float %338, 8.000000e-02
  %340 = extractelement <3 x float> %334, i64 1
  %341 = fmul fast float %340, 2.100000e+00
  %342 = fsub fast float %341, %76
  %343 = tail call fast float @air.fast_sin.f32(float %342) #5
  %344 = fmul fast float %343, 7.000000e-02
  %345 = extractelement <3 x float> %334, i64 2
  %346 = fmul fast float %345, 1.900000e+00
  %347 = fadd fast float %346, %77
  %348 = tail call fast float @air.fast_sin.f32(float %347) #5
  %349 = fmul fast float %348, 6.000000e-02
  %350 = fmul fast <3 x float> %334, splat (float 1.200000e+00)
  %351 = fadd fast <3 x float> %350, %81
  %352 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %351) #6
  %353 = fmul fast float %352, %82
  %354 = fadd fast float %353, -5.000000e-01
  %355 = fmul fast float %354, 1.400000e-01
  %356 = tail call fast float @air.dot.v3f32(<3 x float> %334, <3 x float> %334) #5
  %357 = tail call fast float @air.fast_sqrt.f32(float %356) #5
  %358 = fadd fast float %339, 1.150000e+00
  %359 = fadd fast float %358, %344
  %360 = fadd fast float %359, %349
  %361 = fadd fast float %360, %355
  %362 = fmul fast float %361, %74
  %363 = fsub fast float %357, %362
  %364 = tail call fast float @air.fast_fmax.f32(float %74, float 2.000000e-01) #5
  %365 = fmul fast float %363, 8.000000e+00
  %366 = fdiv fast float %365, %364
  %367 = fsub fast float 1.000000e+00, %366
  %368 = tail call fast float @air.fast_clamp.f32(float %367, float 0.000000e+00, float 1.000000e+00) #5
  %369 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 9
  %370 = load float, ptr addrspace(2) %369, align 4, !tbaa !40, !alias.scope !23
  %371 = tail call fast float @air.fast_fract.f32(float %370) #5
  %372 = insertelement <3 x float> poison, float %371, i64 0
  %373 = shufflevector <3 x float> %372, <3 x float> poison, <3 x i32> zeroinitializer
  %374 = fadd fast <3 x float> %373, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %375 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %374, i32 0) #7
  %376 = fmul fast <3 x float> %375, splat (float 6.000000e+00)
  %377 = fadd fast <3 x float> %376, splat (float -3.000000e+00)
  %378 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %377) #5
  %379 = fadd fast <3 x float> %378, splat (float -1.000000e+00)
  %380 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %379, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %381 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %380, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 1.200000e-01)) #5
  %382 = fmul fast <3 x float> %140, splat (float 1.300000e+00)
  %383 = fmul fast float %13, 4.000000e-01
  %384 = fmul fast float %13, 2.000000e-01
  %385 = insertelement <3 x float> <float poison, float poison, float 0.000000e+00>, float %383, i64 0
  %386 = insertelement <3 x float> %385, float %384, i64 1
  %387 = fadd fast <3 x float> %382, %386
  %388 = tail call fast fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %387) #8
  %389 = fmul fast float %388, 3.000000e-01
  %390 = fadd fast float %389, f0x3F51EB85
  %391 = insertelement <3 x float> poison, float %390, i64 0
  %392 = shufflevector <3 x float> %391, <3 x float> poison, <3 x i32> zeroinitializer
  %393 = fmul fast <3 x float> %392, %381
  %394 = fneg fast <3 x float> %301
  %395 = tail call fast float @air.dot.v3f32(<3 x float> %394, <3 x float> %307) #5
  %396 = tail call fast float @air.fast_clamp.f32(float %395, float 0.000000e+00, float 1.000000e+00) #5
  %397 = fmul fast float %396, 7.500000e-01
  %398 = fadd fast float %397, 2.500000e-01
  %399 = fmul fast float %309, 7.500000e-01
  %400 = fadd fast float %399, 1.800000e-01
  %401 = insertelement <3 x float> poison, float %400, i64 0
  %402 = fmul fast float %368, 5.500000e-01
  %403 = fmul fast float %402, %398
  %404 = insertelement <3 x float> poison, float %403, i64 0
  %405 = fadd fast <3 x float> %404, %401
  %406 = shufflevector <3 x float> %405, <3 x float> poison, <3 x i32> zeroinitializer
  %407 = fmul fast <3 x float> %406, %393
  %408 = fadd fast <3 x float> %393, splat (float 2.500000e-01)
  %409 = insertelement <3 x float> poison, float %329, i64 0
  %410 = fmul fast <3 x float> %409, <float 5.500000e-01, float poison, float poison>
  %411 = shufflevector <3 x float> %410, <3 x float> poison, <3 x i32> zeroinitializer
  %412 = fmul fast <3 x float> %411, %408
  %413 = insertelement <3 x float> poison, float %325, i64 0
  %414 = shufflevector <3 x float> %413, <3 x float> poison, <3 x i32> zeroinitializer
  %415 = fadd fast <3 x float> %412, %414
  %416 = fadd fast <3 x float> %415, %407
  %417 = fmul fast float %329, 5.500000e-01
  %418 = fadd fast float %417, 1.200000e-01
  %419 = fmul fast float %368, 3.300000e-01
  %420 = fadd fast float %418, %419
  %421 = tail call fast float @air.fast_clamp.f32(float %420, float 0.000000e+00, float 1.000000e+00) #5
  %422 = tail call fast float @air.fast_clamp.f32(float %421, float 0.000000e+00, float 1.000000e+00) #5
  %423 = fmul fast float %422, %422
  %424 = fmul fast float %422, 2.000000e+00
  %425 = fsub fast float 3.000000e+00, %424
  %426 = fmul fast float %423, %425
  %427 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %428 = load float, ptr addrspace(2) %427, align 8, !tbaa !41, !alias.scope !23
  %429 = tail call fast float @air.fast_clamp.f32(float %428, float 0.000000e+00, float 1.000000e+00) #5
  %430 = tail call fast float @air.mix.f32(float 1.000000e+00, float %426, float %429) #5
  %431 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %416, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %432 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %431) #5
  %433 = shufflevector <3 x half> %432, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %434 = fptrunc float %430 to half
  %435 = insertelement <4 x half> %433, half %434, i64 3
  br label %436

436:                                              ; preds = %136, %133
  %437 = phi <4 x half> [ %435, %136 ], [ zeroinitializer, %133 ]
  ret <4 x half> %437
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_ZL9bj_noise3Dv3_f(<3 x float> noundef %0) unnamed_addr #2 {
  %2 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %0) #5
  %3 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 0) #7
  %4 = fmul fast <3 x float> %3, %3
  %5 = fmul fast <3 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <3 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <3 x float> %4, %6
  %8 = tail call fast float @air.dot.v3f32(<3 x float> %2, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %9 = fmul fast float %8, 1.271000e+02
  %10 = tail call fast float @air.fast_sin.f32(float %9) #5
  %11 = fmul fast float %10, f0x472AEE8C
  %12 = tail call fast float @air.fast_fract.f32(float %11) #5
  %13 = fadd fast <3 x float> %2, <float 1.000000e+00, float 0.000000e+00, float 0.000000e+00>
  %14 = tail call fast float @air.dot.v3f32(<3 x float> %13, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %15 = fmul fast float %14, 1.271000e+02
  %16 = tail call fast float @air.fast_sin.f32(float %15) #5
  %17 = fmul fast float %16, f0x472AEE8C
  %18 = tail call fast float @air.fast_fract.f32(float %17) #5
  %19 = fadd fast <3 x float> %2, <float 0.000000e+00, float 1.000000e+00, float 0.000000e+00>
  %20 = tail call fast float @air.dot.v3f32(<3 x float> %19, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %21 = fmul fast float %20, 1.271000e+02
  %22 = tail call fast float @air.fast_sin.f32(float %21) #5
  %23 = fmul fast float %22, f0x472AEE8C
  %24 = tail call fast float @air.fast_fract.f32(float %23) #5
  %25 = fadd fast <3 x float> %2, <float 1.000000e+00, float 1.000000e+00, float 0.000000e+00>
  %26 = tail call fast float @air.dot.v3f32(<3 x float> %25, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %27 = fmul fast float %26, 1.271000e+02
  %28 = tail call fast float @air.fast_sin.f32(float %27) #5
  %29 = fmul fast float %28, f0x472AEE8C
  %30 = tail call fast float @air.fast_fract.f32(float %29) #5
  %31 = fadd fast <3 x float> %2, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %32 = tail call fast float @air.dot.v3f32(<3 x float> %31, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %33 = fmul fast float %32, 1.271000e+02
  %34 = tail call fast float @air.fast_sin.f32(float %33) #5
  %35 = fmul fast float %34, f0x472AEE8C
  %36 = tail call fast float @air.fast_fract.f32(float %35) #5
  %37 = fadd fast <3 x float> %2, <float 1.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %38 = tail call fast float @air.dot.v3f32(<3 x float> %37, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %39 = fmul fast float %38, 1.271000e+02
  %40 = tail call fast float @air.fast_sin.f32(float %39) #5
  %41 = fmul fast float %40, f0x472AEE8C
  %42 = tail call fast float @air.fast_fract.f32(float %41) #5
  %43 = fadd fast <3 x float> %2, <float 0.000000e+00, float 1.000000e+00, float 1.000000e+00>
  %44 = tail call fast float @air.dot.v3f32(<3 x float> %43, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %45 = fmul fast float %44, 1.271000e+02
  %46 = tail call fast float @air.fast_sin.f32(float %45) #5
  %47 = fmul fast float %46, f0x472AEE8C
  %48 = tail call fast float @air.fast_fract.f32(float %47) #5
  %49 = fadd fast <3 x float> %2, splat (float 1.000000e+00)
  %50 = tail call fast float @air.dot.v3f32(<3 x float> %49, <3 x float> <float 1.000000e+00, float 5.700000e+01, float 1.130000e+02>) #5
  %51 = fmul fast float %50, 1.271000e+02
  %52 = tail call fast float @air.fast_sin.f32(float %51) #5
  %53 = fmul fast float %52, f0x472AEE8C
  %54 = tail call fast float @air.fast_fract.f32(float %53) #5
  %55 = extractelement <3 x float> %7, i64 0
  %56 = tail call fast float @air.mix.f32(float %12, float %18, float %55) #5
  %57 = tail call fast float @air.mix.f32(float %24, float %30, float %55) #5
  %58 = tail call fast float @air.mix.f32(float %36, float %42, float %55) #5
  %59 = tail call fast float @air.mix.f32(float %48, float %54, float %55) #5
  %60 = extractelement <3 x float> %7, i64 1
  %61 = tail call fast float @air.mix.f32(float %56, float %57, float %60) #5
  %62 = tail call fast float @air.mix.f32(float %58, float %59, float %60) #5
  %63 = extractelement <3 x float> %7, i64 2
  %64 = tail call fast float @air.mix.f32(float %61, float %62, float %63) #5
  ret float %64
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #3 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #3 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #4 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #9
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #9
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #9
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_floor.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent nobuiltin nounwind "no-builtins" }
attributes #7 = { nounwind }
attributes #8 = { convergent nobuiltin "no-builtins" }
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
!15 = !{ptr @bj_blob_jello_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"BJ_Uniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"rotYSpeed", i32 20, i32 4, i32 0, !"float", !"rotXSpeed", i32 24, i32 4, i32 0, !"float", !"rotYBase", i32 28, i32 4, i32 0, !"float", !"rotXBase", i32 32, i32 4, i32 0, !"float", !"posX", i32 36, i32 4, i32 0, !"float", !"posY", i32 40, i32 4, i32 0, !"float", !"size", i32 44, i32 4, i32 0, !"float", !"hue", i32 48, i32 4, i32 0, !"float", !"translucency", i32 52, i32 4, i32 0, !"float", !"rotYPhase", i32 56, i32 4, i32 0, !"float", !"rotXPhase"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(bj_blob_jello_frag)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"_ZTS11BJ_Uniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40, !28, i64 44, !28, i64 48, !28, i64 52, !28, i64 56}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 32}
!32 = !{!27, !28, i64 36}
!33 = !{!27, !28, i64 24}
!34 = !{!27, !28, i64 52}
!35 = !{!27, !28, i64 28}
!36 = !{!27, !28, i64 56}
!37 = !{!27, !28, i64 40}
!38 = distinct !{!38, !39}
!39 = !{!"llvm.loop.mustprogress"}
!40 = !{!27, !28, i64 44}
!41 = !{!27, !28, i64 48}
