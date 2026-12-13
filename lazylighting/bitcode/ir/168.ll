; ModuleID = 'air/168.bc'
source_filename = "sqseq_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @sqseq_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = extractelement <2 x float> %6, i64 0
  %8 = extractelement <2 x float> %6, i64 1
  %9 = fdiv fast float %7, %8
  %10 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %11 = fadd fast <2 x float> %10, splat (float -1.000000e+00)
  %12 = extractelement <2 x float> %11, i64 0
  %13 = fmul fast float %9, %12
  %14 = insertelement <2 x float> %11, float %13, i64 0
  %15 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = tail call fast float @air.fast_clamp.f32(float %16, float 0.000000e+00, float 1.000000e+00) #4
  %18 = tail call fast float @air.mix.f32(float 6.000000e+00, float 1.600000e+01, float %17) #4
  %19 = fdiv fast float 2.000000e+00, %18
  %20 = insertelement <2 x float> poison, float %19, i64 0
  %21 = shufflevector <2 x float> %20, <2 x float> poison, <2 x i32> zeroinitializer
  %22 = fdiv fast <2 x float> %14, %21
  %23 = fadd fast <2 x float> %22, splat (float 5.000000e-01)
  %24 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %23) #4
  %25 = extractelement <2 x float> %5, i64 0
  %26 = extractelement <2 x float> %5, i64 1
  %27 = tail call fast float @air.fast_fmin.f32(float %25, float %26) #4
  %28 = fmul fast float %27, %19
  %29 = fdiv fast float 1.150000e+00, %28
  %30 = tail call fast float @air.fast_fmax.f32(float %29, float 1.400000e-03) #4
  %31 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %32 = load float, ptr addrspace(2) %31, align 4, !tbaa !32, !alias.scope !26
  %33 = tail call fast float @air.fast_clamp.f32(float %32, float 0.000000e+00, float 1.000000e+00) #4
  %34 = tail call fast float @air.mix.f32(float 2.600000e-02, float 1.050000e-01, float %33) #4
  %35 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %36 = load float, ptr addrspace(2) %35, align 8, !tbaa !33, !alias.scope !26
  %37 = tail call fast float @air.fast_clamp.f32(float %36, float 0.000000e+00, float 1.000000e+00) #4
  %38 = tail call fast float @air.mix.f32(float 4.500000e-02, float 1.800000e-01, float %37) #4
  %39 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %40 = load float, ptr addrspace(2) %39, align 4, !tbaa !34, !alias.scope !26
  %41 = tail call fast float @air.fast_clamp.f32(float %40, float 0.000000e+00, float 1.000000e+00) #4
  %42 = tail call fast float @air.mix.f32(float 5.800000e-01, float 1.150000e+00, float %36) #4
  %43 = tail call fast float @air.mix.f32(float 3.800000e-01, float 5.000000e-02, float %36) #4
  %44 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %45 = load float, ptr addrspace(2) %44, align 8, !alias.scope !26
  %46 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %47 = load float, ptr addrspace(2) %46, align 8, !alias.scope !26
  %48 = fmul fast float %41, 8.000000e-02
  %49 = fmul fast float %47, 2.200000e-01
  br label %50

50:                                               ; preds = %56, %3
  %51 = phi float [ 0.000000e+00, %3 ], [ %199, %56 ]
  %52 = phi float [ 0.000000e+00, %3 ], [ %200, %56 ]
  %53 = phi float [ 0.000000e+00, %3 ], [ %204, %56 ]
  %54 = phi i32 [ -1, %3 ], [ %57, %56 ]
  %55 = tail call fast float @air.convert.f.f32.s.i32(i32 %54) #4
  br label %59

56:                                               ; preds = %59
  %57 = add nsw i32 %54, 1
  %58 = icmp eq i32 %57, 2
  br i1 %58, label %207, label %50, !llvm.loop !35

59:                                               ; preds = %59, %50
  %60 = phi float [ %51, %50 ], [ %199, %59 ]
  %61 = phi float [ %52, %50 ], [ %200, %59 ]
  %62 = phi float [ %53, %50 ], [ %204, %59 ]
  %63 = phi i32 [ -1, %50 ], [ %205, %59 ]
  %64 = tail call fast float @air.convert.f.f32.s.i32(i32 %63) #4
  %65 = insertelement <2 x float> undef, float %64, i64 0
  %66 = insertelement <2 x float> %65, float %55, i64 1
  %67 = fadd fast <2 x float> %66, %24
  %68 = fmul fast <2 x float> %67, %21
  %69 = fsub fast <2 x float> %14, %68
  %70 = fdiv fast <2 x float> %69, %21
  %71 = tail call fast float @air.dot.v2f32(<2 x float> %67, <2 x float> %67) #4
  %72 = tail call fast float @air.fast_sqrt.f32(float %71) #4
  %73 = fmul fast float %72, %42
  %74 = extractelement <2 x float> %67, i64 0
  %75 = tail call fast float @air.fast_fabs.f32(float %74) #4
  %76 = extractelement <2 x float> %67, i64 1
  %77 = tail call fast float @air.fast_fabs.f32(float %76) #4
  %78 = fadd fast float %77, %75
  %79 = fmul fast float %78, %43
  %80 = fadd fast float %79, %73
  %81 = fadd fast <2 x float> %67, splat (float 4.210000e+00)
  %82 = shufflevector <2 x float> %81, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %83 = fmul fast <3 x float> %82, splat (float 1.031000e-01)
  %84 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %83, i32 0) #5
  %85 = fadd fast <3 x float> %84, splat (float 3.333000e+01)
  %86 = shufflevector <3 x float> %85, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %87 = tail call fast float @air.dot.v3f32(<3 x float> %84, <3 x float> %86) #4
  %88 = insertelement <3 x float> poison, float %87, i64 0
  %89 = shufflevector <3 x float> %88, <3 x float> poison, <3 x i32> zeroinitializer
  %90 = fadd fast <3 x float> %89, %84
  %91 = extractelement <3 x float> %90, i64 0
  %92 = extractelement <3 x float> %90, i64 1
  %93 = fadd fast float %91, %92
  %94 = extractelement <3 x float> %90, i64 2
  %95 = fmul fast float %93, %94
  %96 = tail call fast float @air.fast_fract.f32(float %95) #4
  %97 = fadd fast float %96, -5.000000e-01
  %98 = fmul fast float %48, %97
  %99 = tail call fast float @air.mix.f32(float 4.200000e-01, float 1.060000e+00, float %36) #4
  %100 = fmul fast float %99, %45
  %101 = fmul fast float %80, %38
  %102 = fsub fast float %100, %101
  %103 = fadd fast float %102, %98
  %104 = tail call fast float @air.fast_fract.f32(float %103) #4
  %105 = fadd fast float %104, -2.000000e-02
  %106 = fmul fast float %105, f0x40C7FFFF
  %107 = tail call fast float @air.fast_clamp.f32(float %106, float 0.000000e+00, float 1.000000e+00) #4
  %108 = fmul fast float %107, %107
  %109 = fmul fast float %107, 2.000000e+00
  %110 = fsub fast float 3.000000e+00, %109
  %111 = fmul fast float %108, %110
  %112 = fadd fast float %104, -7.600000e-01
  %113 = fmul fast float %112, f0x40855555
  %114 = tail call fast float @air.fast_clamp.f32(float %113, float 0.000000e+00, float 1.000000e+00) #4
  %115 = fmul fast float %114, %114
  %116 = fmul fast float %114, 2.000000e+00
  %117 = fsub fast float 3.000000e+00, %116
  %118 = fmul fast float %115, %117
  %119 = fsub fast float 1.000000e+00, %118
  %120 = fmul fast float %111, %119
  %121 = tail call fast float @air.fast_clamp.f32(float %104, float 0.000000e+00, float 1.000000e+00) #4
  %122 = fmul fast float %121, %121
  %123 = fmul fast float %121, 2.000000e+00
  %124 = fsub fast float 3.000000e+00, %123
  %125 = fmul fast float %122, %124
  %126 = tail call fast float @air.mix.f32(float 8.000000e-02, float 5.400000e-01, float %125) #4
  %127 = extractelement <2 x float> %70, i64 0
  %128 = tail call fast float @air.fast_fabs.f32(float %127) #4
  %129 = extractelement <2 x float> %70, i64 1
  %130 = tail call fast float @air.fast_fabs.f32(float %129) #4
  %131 = tail call fast float @air.fast_fmax.f32(float %128, float %130) #4
  %132 = fsub fast float %131, %126
  %133 = tail call fast float @air.fast_fabs.f32(float %132) #4
  %134 = fsub fast float %133, %34
  %135 = fdiv fast float %134, %30
  %136 = tail call fast float @air.fast_clamp.f32(float %135, float 0.000000e+00, float 1.000000e+00) #4
  %137 = fmul fast float %136, %136
  %138 = fmul fast float %136, 2.000000e+00
  %139 = fsub fast float 3.000000e+00, %138
  %140 = fmul fast float %137, %139
  %141 = fsub fast float 1.000000e+00, %140
  %142 = fmul fast float %141, %120
  %143 = tail call fast float @air.mix.f32(float 2.800000e-01, float 6.400000e-01, float %41) #4
  %144 = fmul fast float %143, %126
  %145 = tail call fast float @air.mix.f32(float 5.500000e-01, float 8.600000e-01, float %41) #4
  %146 = fmul fast float %145, %34
  %147 = fsub fast float %131, %144
  %148 = tail call fast float @air.fast_fabs.f32(float %147) #4
  %149 = fsub fast float %148, %146
  %150 = fdiv fast float %149, %30
  %151 = tail call fast float @air.fast_clamp.f32(float %150, float 0.000000e+00, float 1.000000e+00) #4
  %152 = fmul fast float %151, %151
  %153 = fmul fast float %151, 2.000000e+00
  %154 = fsub fast float 3.000000e+00, %153
  %155 = fmul fast float %152, %154
  %156 = fsub fast float 1.000000e+00, %155
  %157 = fmul fast float %120, %41
  %158 = fmul fast float %157, %156
  %159 = tail call fast float @air.mix.f32(float 1.800000e-02, float 5.500000e-02, float %41) #4
  %160 = fsub fast float %131, %159
  %161 = fdiv fast float %160, %30
  %162 = tail call fast float @air.fast_clamp.f32(float %161, float 0.000000e+00, float 1.000000e+00) #4
  %163 = fmul fast float %162, %162
  %164 = fmul fast float %162, 2.000000e+00
  %165 = fsub fast float 3.000000e+00, %164
  %166 = fmul fast float %163, %165
  %167 = fsub fast float 1.000000e+00, %166
  %168 = fadd fast float %104, -1.000000e-01
  %169 = fmul fast float %168, 3.125000e+00
  %170 = tail call fast float @air.fast_clamp.f32(float %169, float 0.000000e+00, float 1.000000e+00) #4
  %171 = fmul fast float %170, %170
  %172 = fmul fast float %170, 2.000000e+00
  %173 = fsub fast float 3.000000e+00, %172
  %174 = fmul fast float %171, %173
  %175 = fsub fast float 1.000000e+00, %174
  %176 = fmul fast float %126, 9.200000e-01
  %177 = fsub fast float %131, %176
  %178 = fdiv fast float %177, %30
  %179 = tail call fast float @air.fast_clamp.f32(float %178, float 0.000000e+00, float 1.000000e+00) #4
  %180 = fmul fast float %179, %179
  %181 = fmul fast float %179, 2.000000e+00
  %182 = fsub fast float 3.000000e+00, %181
  %183 = fmul fast float %180, %182
  %184 = fsub fast float 1.000000e+00, %183
  %185 = tail call fast float @air.mix.f32(float 4.000000e-02, float 2.400000e-01, float %41) #4
  %186 = fmul fast float %185, %120
  %187 = fmul fast float %186, %184
  %188 = fneg fast float %133
  %189 = tail call fast float @air.mix.f32(float 9.000000e+00, float 2.400000e+01, float %47) #4
  %190 = fmul fast float %189, %188
  %191 = tail call fast float @air.fast_exp.f32(float %190) #4
  %192 = fmul fast float %49, %120
  %193 = fmul fast float %192, %191
  %194 = tail call fast float @air.fast_fmax.f32(float %142, float %158) #4
  %195 = fmul fast float %167, f0x3F570A3D
  %196 = fmul fast float %195, %175
  %197 = tail call fast float @air.fast_fmax.f32(float %194, float %196) #4
  %198 = fadd fast float %197, %193
  %199 = tail call fast float @air.fast_fmax.f32(float %60, float %198) #4
  %200 = tail call fast float @air.fast_fmax.f32(float %61, float %187) #4
  %201 = fmul fast float %80, 3.500000e-02
  %202 = fadd fast float %104, %201
  %203 = fmul fast float %197, %202
  %204 = fadd fast float %203, %62
  %205 = add nsw i32 %63, 1
  %206 = icmp eq i32 %205, 2
  br i1 %206, label %56, label %59, !llvm.loop !37

207:                                              ; preds = %56
  %208 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e-03) #4
  %209 = fdiv fast float %13, %208
  %210 = fmul fast float %209, %9
  %211 = insertelement <2 x float> %11, float %210, i64 0
  %212 = tail call fast float @air.dot.v2f32(<2 x float> %211, <2 x float> %211) #4
  %213 = tail call fast float @air.fast_sqrt.f32(float %212) #4
  %214 = fadd fast float %213, -7.800000e-01
  %215 = fmul fast float %214, f0x3FBC3C3B
  %216 = tail call fast float @air.fast_clamp.f32(float %215, float 0.000000e+00, float 1.000000e+00) #4
  %217 = fmul fast float %216, %216
  %218 = fmul fast float %216, 2.000000e+00
  %219 = fsub fast float 3.000000e+00, %218
  %220 = fmul fast float %217, %219
  %221 = fsub fast float 1.000000e+00, %220
  %222 = tail call fast float @air.fast_fabs.f32(float %209) #4
  %223 = extractelement <2 x float> %11, i64 1
  %224 = tail call fast float @air.fast_fabs.f32(float %223) #4
  %225 = tail call fast float @air.fast_fmax.f32(float %222, float %224) #4
  %226 = fadd fast float %225, -5.000000e-02
  %227 = fmul fast float %226, f0x3F6F4098
  %228 = tail call fast float @air.fast_clamp.f32(float %227, float 0.000000e+00, float 1.000000e+00) #4
  %229 = fmul fast float %228, %228
  %230 = fmul fast float %228, 2.000000e+00
  %231 = fsub fast float 3.000000e+00, %230
  %232 = fmul fast float %229, %231
  %233 = fsub fast float 1.000000e+00, %232
  %234 = tail call fast float @air.fast_clamp.f32(float %199, float 0.000000e+00, float 1.000000e+00) #4
  %235 = insertelement <2 x float> undef, float %234, i64 0
  %236 = fmul fast float %204, 5.000000e-02
  %237 = fadd fast float %236, %200
  %238 = tail call fast float @air.fast_clamp.f32(float %237, float 0.000000e+00, float 1.000000e+00) #4
  %239 = fmul fast float %238, 2.400000e-01
  %240 = fmul fast float %233, 4.500000e-02
  %241 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %242 = load float, ptr addrspace(2) %241, align 8, !tbaa !38, !alias.scope !26
  %243 = fadd fast float %242, %239
  %244 = fadd fast float %243, %240
  %245 = tail call fast float @air.fast_fract.f32(float %244) #4
  %246 = fadd fast float %245, 5.200000e-01
  %247 = fmul fast float %47, 1.200000e-01
  %248 = fadd fast float %247, 4.800000e-01
  %249 = insertelement <3 x float> poison, float %246, i64 0
  %250 = shufflevector <3 x float> %249, <3 x float> poison, <3 x i32> zeroinitializer
  %251 = fadd fast <3 x float> %250, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %252 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %251, i32 0) #5
  %253 = fmul fast <3 x float> %252, splat (float 6.000000e+00)
  %254 = fadd fast <3 x float> %253, splat (float -3.000000e+00)
  %255 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %254) #4
  %256 = insertelement <3 x float> poison, float %248, i64 0
  %257 = shufflevector <3 x float> %256, <3 x float> poison, <3 x i32> zeroinitializer
  %258 = fadd fast <3 x float> %255, splat (float -1.000000e+00)
  %259 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %258, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %260 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %259, <3 x float> splat (float 5.800000e-01)) #4
  %261 = fmul fast <3 x float> %260, %257
  %262 = fadd fast float %245, 5.500000e-01
  %263 = fadd fast float %247, f0x3F51EB85
  %264 = insertelement <3 x float> poison, float %262, i64 0
  %265 = shufflevector <3 x float> %264, <3 x float> poison, <3 x i32> zeroinitializer
  %266 = fadd fast <3 x float> %265, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %267 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %266, i32 0) #5
  %268 = fmul fast <3 x float> %267, splat (float 6.000000e+00)
  %269 = fadd fast <3 x float> %268, splat (float -3.000000e+00)
  %270 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %269) #4
  %271 = insertelement <3 x float> poison, float %263, i64 0
  %272 = shufflevector <3 x float> %271, <3 x float> poison, <3 x i32> zeroinitializer
  %273 = fadd fast <3 x float> %270, splat (float -1.000000e+00)
  %274 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %273, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %275 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %274, <3 x float> splat (float 4.400000e-01)) #4
  %276 = fmul fast <3 x float> %275, %272
  %277 = fadd fast float %223, 1.000000e+00
  %278 = fmul fast float %277, 5.000000e-01
  %279 = tail call fast float @air.fast_clamp.f32(float %278, float 0.000000e+00, float 1.000000e+00) #4
  %280 = fmul fast float %279, %279
  %281 = fmul fast float %279, 2.000000e+00
  %282 = fsub fast float 3.000000e+00, %281
  %283 = fmul fast float %280, %282
  %284 = insertelement <3 x float> poison, float %283, i64 0
  %285 = shufflevector <3 x float> %284, <3 x float> poison, <3 x i32> zeroinitializer
  %286 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %261, <3 x float> %276, <3 x float> %285) #4
  %287 = fadd fast float %245, 5.400000e-01
  %288 = fmul fast float %47, 2.800000e-01
  %289 = fmul fast float %288, %233
  %290 = insertelement <3 x float> poison, float %287, i64 0
  %291 = shufflevector <3 x float> %290, <3 x float> poison, <3 x i32> zeroinitializer
  %292 = fadd fast <3 x float> %291, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %293 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %292, i32 0) #5
  %294 = fmul fast <3 x float> %293, splat (float 6.000000e+00)
  %295 = fadd fast <3 x float> %294, splat (float -3.000000e+00)
  %296 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %295) #4
  %297 = insertelement <3 x float> poison, float %289, i64 0
  %298 = shufflevector <3 x float> %297, <3 x float> poison, <3 x i32> zeroinitializer
  %299 = fadd fast <3 x float> %296, splat (float -1.000000e+00)
  %300 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %299, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %301 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %300, <3 x float> splat (float 5.000000e-01)) #4
  %302 = fmul fast <3 x float> %301, %298
  %303 = fadd fast <3 x float> %302, %286
  %304 = tail call fast float @air.mix.f32(float 7.400000e-01, float 1.000000e+00, float %221) #4
  %305 = insertelement <3 x float> poison, float %304, i64 0
  %306 = shufflevector <3 x float> %305, <3 x float> poison, <3 x i32> zeroinitializer
  %307 = fmul fast <3 x float> %306, %303
  %308 = shufflevector <2 x float> %235, <2 x float> undef, <3 x i32> zeroinitializer
  %309 = fmul fast float %234, 1.600000e-01
  %310 = insertelement <3 x float> undef, float %309, i64 0
  %311 = fmul fast float %234, 3.500000e-01
  %312 = insertelement <3 x float> %310, float %311, i64 1
  %313 = fmul fast float %234, 9.200000e-01
  %314 = insertelement <3 x float> %312, float %313, i64 2
  %315 = fadd fast float %245, 5.600000e-01
  %316 = fmul fast float %47, 5.400000e-01
  %317 = fmul fast float %234, %234
  %318 = fmul fast float %317, %316
  %319 = insertelement <3 x float> poison, float %315, i64 0
  %320 = shufflevector <3 x float> %319, <3 x float> poison, <3 x i32> zeroinitializer
  %321 = fadd fast <3 x float> %320, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %322 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %321, i32 0) #5
  %323 = fmul fast <3 x float> %322, splat (float 6.000000e+00)
  %324 = fadd fast <3 x float> %323, splat (float -3.000000e+00)
  %325 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %324) #4
  %326 = insertelement <3 x float> poison, float %318, i64 0
  %327 = shufflevector <3 x float> %326, <3 x float> poison, <3 x i32> zeroinitializer
  %328 = fadd fast <3 x float> %325, splat (float -1.000000e+00)
  %329 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %328, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %330 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %329, <3 x float> splat (float f0x3F333333)) #4
  %331 = fmul fast <3 x float> %330, %327
  %332 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %266, i32 0) #5
  %333 = fmul fast <3 x float> %332, splat (float 6.000000e+00)
  %334 = fadd fast <3 x float> %333, splat (float -3.000000e+00)
  %335 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %334) #4
  %336 = insertelement <3 x float> poison, float %239, i64 0
  %337 = shufflevector <3 x float> %336, <3 x float> poison, <3 x i32> zeroinitializer
  %338 = fadd fast <3 x float> %335, splat (float -1.000000e+00)
  %339 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %338, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %340 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %339, <3 x float> splat (float 4.800000e-01)) #4
  %341 = fmul fast <3 x float> %340, %337
  %342 = fmul fast <3 x float> %308, <float 8.740000e-01, float f0x3F66CF43, float 9.200000e-01>
  %343 = fmul fast <3 x float> %314, splat (float 5.500000e-01)
  %344 = fadd fast <3 x float> %343, %342
  %345 = fadd fast <3 x float> %344, %307
  %346 = fadd fast <3 x float> %345, %331
  %347 = fadd fast <3 x float> %346, %341
  %348 = extractelement <2 x float> %1, i64 1
  %349 = fmul fast float %348, 1.800000e+02
  %350 = fmul fast float %45, 2.000000e+00
  %351 = fadd fast float %350, %349
  %352 = tail call fast float @air.fast_fract.f32(float %351) #4
  %353 = fadd fast float %352, -1.000000e-01
  %354 = fmul fast float %353, f0x3FA00001
  %355 = tail call fast float @air.fast_clamp.f32(float %354, float 0.000000e+00, float 1.000000e+00) #4
  %356 = fmul fast float %355, 2.000000e+00
  %357 = fsub fast float 3.000000e+00, %356
  %358 = fmul fast float %355, %355
  %359 = fmul fast float %358, 6.000000e-02
  %360 = fmul fast float %359, %357
  %361 = fadd fast float %360, f0x3F70A3D7
  %362 = insertelement <3 x float> poison, float %361, i64 0
  %363 = shufflevector <3 x float> %362, <3 x float> poison, <3 x i32> zeroinitializer
  %364 = fmul fast <3 x float> %363, %347
  %365 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %364, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %366 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %365) #4
  %367 = shufflevector <3 x half> %366, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %368 = insertelement <4 x half> %367, half 1.000000e+00, i64 3
  ret <4 x half> %368
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #6
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #6
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #6
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { nounwind }
attributes #6 = { nounwind memory(none) }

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
!15 = !{ptr @sqseq_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SqSeqUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"speed", i32 24, i32 4, i32 0, !"float", !"tiles", i32 28, i32 4, i32 0, !"float", !"ringWidth", i32 32, i32 4, i32 0, !"float", !"wave", i32 36, i32 4, i32 0, !"float", !"echo", i32 40, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(sqseq_fragment)"}
!29 = !{!30, !31, i64 24}
!30 = !{!"_ZTS13SqSeqUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 28}
!33 = !{!30, !31, i64 32}
!34 = !{!30, !31, i64 36}
!35 = distinct !{!35, !36}
!36 = !{!"llvm.loop.mustprogress"}
!37 = distinct !{!37, !36}
!38 = !{!30, !31, i64 16}
