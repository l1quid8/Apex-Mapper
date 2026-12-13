; ModuleID = 'air/021.bc'
source_filename = "k2_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.Kaleido2Uniforms = type { float, float, float, float, <2 x float>, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @k2_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 4
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %7 = fadd fast <2 x float> %6, splat (float -1.000000e+00)
  %8 = extractelement <2 x float> %5, i64 0
  %9 = extractelement <2 x float> %5, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %9) #4
  %11 = extractelement <2 x float> %7, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %7, float %13, i64 0
  %15 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 0
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = fmul fast float %16, 2.500000e-01
  %18 = tail call fast float @air.dot.v2f32(<2 x float> %14, <2 x float> %14) #4
  %19 = tail call fast float @air.fast_sqrt.f32(float %18) #4
  %20 = fmul fast float %19, 5.000000e-01
  %21 = fadd fast float %20, -1.000000e+00
  %22 = fmul fast <2 x float> %14, splat (float 5.000000e-01)
  %23 = tail call fast float @air.dot.v2f32(<2 x float> %22, <2 x float> %22) #4
  %24 = tail call fast float @air.fast_sqrt.f32(float %23) #4
  %25 = tail call fast float @air.fast_tanh.f32(float %24) #4
  %26 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %27 = load float, ptr addrspace(2) %26, align 4, !tbaa !32, !alias.scope !26
  %28 = tail call fast float @air.fast_round.f32(float %27) #4
  %29 = tail call i32 @air.convert.s.i32.f.f32(float %28) #4
  %30 = tail call i32 @air.clamp.s.i32(i32 %29, i32 1, i32 8) #4
  %31 = icmp sgt i32 %30, 0
  br i1 %31, label %32, label %268

32:                                               ; preds = %3
  %33 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 5
  %34 = load float, ptr addrspace(2) %33, align 8, !tbaa !33, !alias.scope !26
  %35 = tail call fast float @air.convert.f.f32.s.i32(i32 %30) #4
  %36 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %35) #4
  %37 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %38 = load float, ptr addrspace(2) %37, align 8, !tbaa !34, !alias.scope !26
  %39 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %40 = load float, ptr addrspace(2) %39, align 4, !tbaa !35, !alias.scope !26
  %41 = tail call fast float @air.fast_fmax.f32(float 5.000000e-02, float %40) #4
  %42 = fmul fast float %41, 3.000000e+00
  %43 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 2
  %44 = load float, ptr addrspace(2) %43, align 8, !tbaa !36, !alias.scope !26
  %45 = tail call fast float @air.fast_cos.f32(float %44) #4
  %46 = tail call fast float @air.fast_sin.f32(float %44) #4
  %47 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %48 = load float, ptr addrspace(2) %47, align 4, !tbaa !37, !alias.scope !26
  %49 = insertelement <2 x float> poison, float %48, i64 0
  %50 = shufflevector <2 x float> %49, <2 x float> poison, <2 x i32> zeroinitializer
  %51 = fdiv fast float 2.000000e+00, %10
  %52 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 3
  %53 = load float, ptr addrspace(2) %52, align 4, !tbaa !38, !alias.scope !26
  %54 = add nsw i32 %30, -1
  %55 = call i32 @llvm.umin.i32(i32 %54, i32 7)
  br label %56

56:                                               ; preds = %215, %32
  %57 = phi <2 x float> [ %14, %32 ], [ %77, %215 ]
  %58 = phi float [ 1.000000e+00, %32 ], [ %265, %215 ]
  %59 = phi <3 x float> [ zeroinitializer, %32 ], [ %264, %215 ]
  %60 = phi i32 [ 0, %32 ], [ %266, %215 ]
  %61 = tail call fast float @air.convert.f.f32.s.i32(i32 %60) #4
  %62 = fmul fast float %61, 1.000000e-01
  %63 = tail call fast float @air.fast_sqrt.f32(float %62) #4
  %64 = fmul fast float %63, %17
  %65 = fsub fast float %64, %25
  %66 = tail call fast float @air.fast_cos.f32(float %65) #4
  %67 = tail call fast float @air.fast_sin.f32(float %65) #4
  %68 = extractelement <2 x float> %57, i64 0
  %69 = fmul fast float %66, %68
  %70 = extractelement <2 x float> %57, i64 1
  %71 = fmul fast float %67, %70
  %72 = fsub fast float %69, %71
  %73 = insertelement <2 x float> undef, float %72, i64 0
  %74 = fmul fast float %67, %68
  %75 = fmul fast float %66, %70
  %76 = fadd fast float %74, %75
  %77 = insertelement <2 x float> %73, float %76, i64 1
  %78 = fmul fast float %61, %34
  %79 = fdiv fast float %78, %36
  %80 = fsub fast float %34, %79
  %81 = tail call fast float @air.fast_fmax.f32(float 2.000000e+00, float %80) #4
  %82 = insertelement <3 x float> poison, float %58, i64 0
  %83 = shufflevector <3 x float> %82, <3 x float> poison, <3 x i32> zeroinitializer
  %84 = fadd fast float %61, %17
  %85 = tail call fast float @air.dot.v2f32(<2 x float> %77, <2 x float> %77) #4
  %86 = tail call fast float @air.fast_sqrt.f32(float %85) #4
  %87 = tail call fast float @air.fast_atan2.f32(float %76, float %72) #4
  %88 = fadd fast float %86, 1.000000e+00
  %89 = fdiv fast float %86, %88
  %90 = insertelement <2 x float> poison, float %89, i64 0
  %91 = shufflevector <2 x float> %90, <2 x float> poison, <2 x i32> zeroinitializer
  %92 = tail call fast float @air.fast_cos.f32(float %87) #4
  %93 = insertelement <2 x float> undef, float %92, i64 0
  %94 = tail call fast float @air.fast_sin.f32(float %87) #4
  %95 = insertelement <2 x float> %93, float %94, i64 1
  %96 = fmul fast <2 x float> %95, %91
  %97 = fdiv fast float %42, %81
  %98 = tail call fast float @air.dot.v2f32(<2 x float> %96, <2 x float> %96) #4
  %99 = tail call fast float @air.fast_sqrt.f32(float %98) #4
  %100 = insertelement <2 x float> undef, float %99, i64 0
  %101 = extractelement <2 x float> %96, i64 1
  %102 = extractelement <2 x float> %96, i64 0
  %103 = tail call fast float @air.fast_atan2.f32(float %101, float %102) #4
  %104 = fdiv fast float f0x40C90FDB, %81
  %105 = fmul fast float %104, 5.000000e-01
  %106 = fadd fast float %103, %105
  %107 = fdiv fast float %106, %104
  %108 = tail call fast float @air.fast_floor.f32(float %107) #4
  %109 = tail call fast float @air.fast_fmod.f32(float %106, float %104) #4
  %110 = fsub fast float %109, %105
  %111 = tail call fast float @air.fast_fmod.f32(float %108, float 2.000000e+00) #4
  %112 = fmul fast float %111, 2.000000e+00
  %113 = fadd fast float %112, -1.000000e+00
  %114 = fmul fast float %113, %110
  %115 = fdiv fast float f0x40490FDB, %81
  %116 = tail call fast float @air.fast_fabs.f32(float %114) #4
  %117 = fsub fast float %115, %116
  %118 = tail call fast float @air.fast_fabs.f32(float %117) #4
  %119 = tail call fast float @air.fast_fmax.f32(float f0x358637BD, float %97) #4
  %120 = fmul fast float %117, %117
  %121 = fmul fast float %120, 5.000000e-01
  %122 = fdiv fast float %121, %119
  %123 = fmul fast float %97, 5.000000e-01
  %124 = fadd fast float %122, %123
  %125 = fsub fast float %118, %97
  %126 = fcmp fast oge float %125, 0.000000e+00
  %127 = tail call fast float @air.convert.f.f32.u.i1(i1 %126) #4
  %128 = tail call fast float @air.mix.f32(float %124, float %118, float %127) #4
  %129 = fsub fast float %115, %128
  %130 = tail call fast float @air.sign.f32(float %114) #4
  %131 = fmul fast float %130, %129
  %132 = shufflevector <2 x float> %100, <2 x float> poison, <2 x i32> zeroinitializer
  %133 = tail call fast float @air.fast_cos.f32(float %131) #4
  %134 = insertelement <2 x float> undef, float %133, i64 0
  %135 = tail call fast float @air.fast_sin.f32(float %131) #4
  %136 = insertelement <2 x float> %134, float %135, i64 1
  %137 = fmul fast <2 x float> %136, %132
  %138 = extractelement <2 x float> %137, i64 0
  %139 = fmul fast float %138, %45
  %140 = extractelement <2 x float> %137, i64 1
  %141 = fmul fast float %140, %46
  %142 = fsub fast float %139, %141
  %143 = insertelement <2 x float> undef, float %142, i64 0
  %144 = fmul fast float %138, %46
  %145 = fmul fast float %140, %45
  %146 = fadd fast float %144, %145
  %147 = insertelement <2 x float> %143, float %146, i64 1
  %148 = fsub fast <2 x float> %147, %50
  %149 = fmul fast <2 x float> %148, splat (float 1.000000e+01)
  %150 = fadd fast <2 x float> %149, splat (float 5.000000e-01)
  %151 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %150) #4
  %152 = extractelement <2 x float> %150, i64 0
  %153 = tail call fast float @air.fast_floor.f32(float %152) #4
  %154 = fsub fast float %152, %153
  %155 = insertelement <2 x float> undef, float %154, i64 0
  %156 = extractelement <2 x float> %150, i64 1
  %157 = tail call fast float @air.fast_floor.f32(float %156) #4
  %158 = fsub fast float %156, %157
  %159 = insertelement <2 x float> %155, float %158, i64 1
  %160 = fadd fast <2 x float> %159, splat (float -5.000000e-01)
  %161 = fadd fast <2 x float> %151, splat (float 1.237000e+03)
  %162 = tail call fast float @air.dot.v2f32(<2 x float> %161, <2 x float> <float 1.298980e+01, float 4.141400e+00>) #4
  %163 = tail call fast float @air.fast_sin.f32(float %162) #4
  %164 = fmul fast float %163, f0x472AEE8C
  %165 = tail call fast float @air.fast_floor.f32(float %164) #4
  %166 = fsub fast float %164, %165
  %167 = fmul fast float %166, 4.000000e+00
  %168 = tail call fast float @air.fast_floor.f32(float %167) #4
  %169 = tail call i32 @air.convert.s.i32.f.f32(float %168) #4
  %170 = and i32 %169, 3
  switch i32 %170, label %183 [
    i32 0, label %189
    i32 1, label %171
    i32 2, label %176
  ]

171:                                              ; preds = %56
  %172 = extractelement <2 x float> %160, i64 1
  %173 = fneg fast float %172
  %174 = insertelement <2 x float> undef, float %173, i64 0
  %175 = shufflevector <2 x float> %174, <2 x float> %160, <2 x i32> <i32 0, i32 2>
  br label %189

176:                                              ; preds = %56
  %177 = extractelement <2 x float> %160, i64 0
  %178 = fneg fast float %177
  %179 = insertelement <2 x float> undef, float %178, i64 0
  %180 = extractelement <2 x float> %160, i64 1
  %181 = fneg fast float %180
  %182 = insertelement <2 x float> %179, float %181, i64 1
  br label %189

183:                                              ; preds = %56
  %184 = extractelement <2 x float> %160, i64 1
  %185 = insertelement <2 x float> undef, float %184, i64 0
  %186 = extractelement <2 x float> %160, i64 0
  %187 = fneg fast float %186
  %188 = insertelement <2 x float> %185, float %187, i64 1
  br label %189

189:                                              ; preds = %183, %176, %171, %56
  %190 = phi <2 x float> [ %188, %183 ], [ %182, %176 ], [ %175, %171 ], [ %160, %56 ]
  %191 = fmul fast float %166, 1.300000e+01
  %192 = tail call fast float @air.fast_floor.f32(float %191) #4
  %193 = fsub fast float %191, %192
  %194 = fcmp fast ogt float %193, 2.500000e-01
  br i1 %194, label %195, label %205

195:                                              ; preds = %189
  %196 = fadd fast <2 x float> %190, splat (float 5.000000e-01)
  %197 = tail call fast float @air.dot.v2f32(<2 x float> %196, <2 x float> %196) #4
  %198 = tail call fast float @air.fast_sqrt.f32(float %197) #4
  %199 = fadd fast float %198, -5.000000e-01
  %200 = fadd fast <2 x float> %190, splat (float -5.000000e-01)
  %201 = tail call fast float @air.dot.v2f32(<2 x float> %200, <2 x float> %200) #4
  %202 = tail call fast float @air.fast_sqrt.f32(float %201) #4
  %203 = fadd fast float %202, -5.000000e-01
  %204 = tail call fast float @air.fast_fmin.f32(float %199, float %203) #4
  br label %215

205:                                              ; preds = %189
  %206 = extractelement <2 x float> %190, i64 0
  %207 = tail call fast float @air.fast_fabs.f32(float %206) #4
  %208 = extractelement <2 x float> %190, i64 1
  %209 = tail call fast float @air.fast_fabs.f32(float %208) #4
  %210 = tail call fast float @air.dot.v2f32(<2 x float> %190, <2 x float> %190) #4
  %211 = tail call fast float @air.fast_sqrt.f32(float %210) #4
  %212 = fadd fast float %211, -2.500000e-01
  %213 = tail call fast float @air.fast_fmin.f32(float %207, float %209) #4
  %214 = tail call fast float @air.fast_fmin.f32(float %213, float %212) #4
  br label %215

215:                                              ; preds = %205, %195
  %216 = phi fast float [ %204, %195 ], [ %214, %205 ]
  %217 = fmul fast float %84, -2.000000e+00
  %218 = extractelement <2 x float> %148, i64 0
  %219 = fmul fast float %218, 5.000000e+00
  %220 = fadd fast float %219, %217
  %221 = fmul fast float %81, 5.000000e-01
  %222 = extractelement <2 x float> %148, i64 1
  %223 = fmul fast float %221, %222
  %224 = fadd fast float %220, %223
  %225 = tail call fast float @air.fast_sin.f32(float %224) #4
  %226 = fmul fast float %225, 5.000000e-01
  %227 = fadd fast float %226, 5.000000e-01
  %228 = tail call fast float @air.mix.f32(float 2.500000e-01, float 2.000000e+00, float %227) #4
  %229 = fmul fast float %228, %38
  %230 = tail call fast float @air.fast_fabs.f32(float %216) #4
  %231 = fsub fast float %230, %229
  %232 = fmul fast float %231, 1.000000e-01
  %233 = fmul fast float %231, 5.500000e-01
  %234 = tail call fast float @air.fast_sin.f32(float %233) #4
  %235 = fsub fast float %234, %53
  %236 = tail call fast float @air.fast_tanh.f32(float %86) #4
  %237 = insertelement <3 x float> poison, float %235, i64 0
  %238 = shufflevector <3 x float> %237, <3 x float> poison, <3 x i32> zeroinitializer
  %239 = fadd fast <3 x float> %238, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %240 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %239, i32 0) #6
  %241 = fmul fast <3 x float> %240, splat (float 6.000000e+00)
  %242 = fadd fast <3 x float> %241, splat (float -3.000000e+00)
  %243 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %242) #4
  %244 = fadd fast <3 x float> %243, splat (float -1.000000e+00)
  %245 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %244, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %246 = insertelement <3 x float> undef, float %236, i64 0
  %247 = shufflevector <3 x float> %246, <3 x float> poison, <3 x i32> zeroinitializer
  %248 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %245, <3 x float> %247) #4
  %249 = fsub fast float %51, %232
  %250 = fmul fast float %249, 5.000000e-01
  %251 = fdiv fast float %250, %51
  %252 = tail call fast float @air.fast_clamp.f32(float %251, float 0.000000e+00, float 1.000000e+00) #4
  %253 = fmul fast float %252, %252
  %254 = fmul fast float %252, 2.000000e+00
  %255 = fsub fast float 3.000000e+00, %254
  %256 = fmul fast float %253, %255
  %257 = insertelement <3 x float> poison, float %256, i64 0
  %258 = shufflevector <3 x float> %257, <3 x float> poison, <3 x i32> zeroinitializer
  %259 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> zeroinitializer, <3 x float> %248, <3 x float> %258) #4
  %260 = fmul fast <3 x float> %259, splat (float 5.000000e-01)
  %261 = shufflevector <3 x float> %260, <3 x float> poison, <3 x i32> <i32 2, i32 0, i32 1>
  %262 = fadd fast <3 x float> %261, %248
  %263 = fmul fast <3 x float> %262, %83
  %264 = fadd fast <3 x float> %263, %59
  %265 = fmul fast float %58, %21
  %266 = add nuw nsw i32 %60, 1
  %267 = icmp eq i32 %60, %55
  br i1 %267, label %268, label %56, !llvm.loop !39

268:                                              ; preds = %215, %3
  %269 = phi <3 x float> [ zeroinitializer, %3 ], [ %264, %215 ]
  %270 = phi <2 x float> [ %14, %3 ], [ %77, %215 ]
  %271 = tail call fast <3 x float> @air.fast_tanh.v3f32(<3 x float> %269) #4
  %272 = shufflevector <2 x float> %270, <2 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %273 = fsub fast <3 x float> %272, %271
  %274 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %273) #4
  %275 = fsub fast <3 x float> splat (float 1.000000e+00), %274
  %276 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %275, <3 x float> zeroinitializer) #4
  %277 = insertelement <3 x float> poison, float %19, i64 0
  %278 = shufflevector <3 x float> %277, <3 x float> poison, <3 x i32> zeroinitializer
  %279 = fmul fast <3 x float> %278, <float 1.000000e+00, float 1.500000e+00, float 3.000000e+00>
  %280 = tail call fast <3 x float> @air.fast_tanh.v3f32(<3 x float> %279) #4
  %281 = tail call fast <3 x float> @air.fast_pow.v3f32(<3 x float> %276, <3 x float> %280) #4
  %282 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %281, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %283 = tail call fast <3 x float> @air.fast_pow.v3f32(<3 x float> %282, <3 x float> splat (float 7.500000e-01)) #4
  %284 = fmul fast <3 x float> %283, splat (float 2.000000e+00)
  %285 = fsub fast <3 x float> splat (float 3.000000e+00), %284
  %286 = fmul fast <3 x float> %283, splat (float 4.000000e-01)
  %287 = fmul fast <3 x float> %286, %285
  %288 = fadd fast <3 x float> %287, splat (float 6.000000e-01)
  %289 = fmul fast <3 x float> %288, %283
  %290 = tail call fast float @air.dot.v3f32(<3 x float> %289, <3 x float> splat (float 3.300000e-01)) #4
  %291 = insertelement <3 x float> poison, float %290, i64 0
  %292 = shufflevector <3 x float> %291, <3 x float> poison, <3 x i32> zeroinitializer
  %293 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %289, <3 x float> %292, <3 x float> splat (float -4.000000e-01)) #4
  %294 = extractelement <2 x float> %1, i64 0
  %295 = fmul fast float %294, 1.900000e+01
  %296 = extractelement <2 x float> %1, i64 1
  %297 = fmul fast float %295, %296
  %298 = fsub fast float 1.000000e+00, %294
  %299 = fmul fast float %297, %298
  %300 = fsub fast float 1.000000e+00, %296
  %301 = fmul fast float %299, %300
  %302 = tail call fast float @air.fast_pow.f32(float %301, float f0x3F333333) #4
  %303 = fmul fast float %302, 5.000000e-01
  %304 = fadd fast float %303, 5.000000e-01
  %305 = insertelement <3 x float> poison, float %304, i64 0
  %306 = shufflevector <3 x float> %305, <3 x float> poison, <3 x i32> zeroinitializer
  %307 = fmul fast <3 x float> %306, %293
  %308 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 9
  %309 = load float, ptr addrspace(2) %308, align 8, !tbaa !41, !alias.scope !26
  %310 = tail call fast float @air.fast_clamp.f32(float %309, float 0.000000e+00, float 1.000000e+00) #4
  %311 = insertelement <3 x float> poison, float %310, i64 0
  %312 = shufflevector <3 x float> %311, <3 x float> poison, <3 x i32> zeroinitializer
  %313 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %281, <3 x float> %307, <3 x float> %312) #4
  %314 = fadd fast <3 x float> %313, splat (float -5.000000e-01)
  %315 = getelementptr inbounds %struct.Kaleido2Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %316 = load float, ptr addrspace(2) %315, align 4, !tbaa !42, !alias.scope !26
  %317 = tail call fast float @air.fast_clamp.f32(float %316, float 0.000000e+00, float 3.000000e+00) #4
  %318 = insertelement <3 x float> poison, float %317, i64 0
  %319 = shufflevector <3 x float> %318, <3 x float> poison, <3 x i32> zeroinitializer
  %320 = fmul fast <3 x float> %319, %314
  %321 = fadd fast <3 x float> %320, splat (float 5.000000e-01)
  %322 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %321, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %323 = shufflevector <3 x float> %322, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %324 = insertelement <4 x float> %323, float 1.000000e+00, i64 3
  ret <4 x float> %324
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_pow.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_tanh.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #7
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #7
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #7
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_tanh.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.sign.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmod.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.clamp.s.i32(i32, i32, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind }
attributes #7 = { nounwind memory(none) }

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
!15 = !{ptr @k2_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"Kaleido2Uniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"timeFlow", i32 4, i32 4, i32 0, !"float", !"driftOffset", i32 8, i32 4, i32 0, !"float", !"twistAngle", i32 12, i32 4, i32 0, !"float", !"huePhase", i32 16, i32 8, i32 0, !"float2", !"resolution", i32 24, i32 4, i32 0, !"float", !"reps", i32 28, i32 4, i32 0, !"float", !"layers", i32 32, i32 4, i32 0, !"float", !"lineWidth", i32 36, i32 4, i32 0, !"float", !"smoothness", i32 40, i32 4, i32 0, !"float", !"post", i32 44, i32 4, i32 0, !"float", !"contrast"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(k2_fragment)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS16Kaleido2Uniforms", !31, i64 0, !31, i64 4, !31, i64 8, !31, i64 12, !24, i64 16, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 28}
!33 = !{!30, !31, i64 24}
!34 = !{!30, !31, i64 32}
!35 = !{!30, !31, i64 36}
!36 = !{!30, !31, i64 8}
!37 = !{!30, !31, i64 4}
!38 = !{!30, !31, i64 12}
!39 = distinct !{!39, !40}
!40 = !{!"llvm.loop.mustprogress"}
!41 = !{!30, !31, i64 40}
!42 = !{!30, !31, i64 44}
