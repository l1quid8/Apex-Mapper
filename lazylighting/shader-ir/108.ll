; ModuleID = 'air/108.bc'
source_filename = "cloudscape_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @cloudscape_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !alias.scope !23
  %6 = extractelement <2 x float> %5, i64 0
  %7 = tail call fast float @air.fast_fmax.f32(float %6, float 1.000000e+00) #4
  %8 = extractelement <2 x float> %5, i64 1
  %9 = tail call fast float @air.fast_fmax.f32(float %8, float 1.000000e+00) #4
  %10 = fdiv fast float %7, %9
  %11 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %12 = load float, ptr addrspace(2) %11, align 8, !tbaa !26, !alias.scope !23
  %13 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %14 = load float, ptr addrspace(2) %13, align 8, !tbaa !31, !alias.scope !23
  %15 = tail call fast float @air.mix.f32(float 1.150000e+00, float 4.650000e+00, float %14) #4
  %16 = extractelement <2 x float> %1, i64 0
  %17 = fadd fast float %16, -5.000000e-01
  %18 = fmul fast float %10, %17
  %19 = insertelement <2 x float> undef, float %18, i64 0
  %20 = extractelement <2 x float> %1, i64 1
  %21 = fadd fast float %20, -5.000000e-01
  %22 = insertelement <2 x float> %19, float %21, i64 1
  %23 = insertelement <2 x float> poison, float %15, i64 0
  %24 = shufflevector <2 x float> %23, <2 x float> poison, <2 x i32> zeroinitializer
  %25 = fmul fast <2 x float> %24, %22
  %26 = fmul fast <2 x float> %25, splat (float 4.600000e-01)
  %27 = fmul fast float %12, 2.400000e-01
  %28 = insertelement <2 x float> undef, float %27, i64 0
  %29 = fneg fast float %12
  %30 = fmul fast float %12, -8.000000e-02
  %31 = insertelement <2 x float> %28, float %30, i64 1
  %32 = fadd fast <2 x float> %26, %31
  %33 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %34 = load float, ptr addrspace(2) %33, align 4, !tbaa !32, !alias.scope !23
  %35 = tail call fast fastcc float @_ZL9cloud_fbmDv2_fff(<2 x float> noundef %32, float noundef %12, float noundef %34) #7
  %36 = insertelement <2 x float> undef, float %35, i64 0
  %37 = fmul fast <2 x float> %25, splat (float 4.200000e-01)
  %38 = shufflevector <2 x float> %37, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %39 = fmul fast float %12, 1.600000e-01
  %40 = insertelement <2 x float> undef, float %39, i64 0
  %41 = fmul fast float %12, 1.200000e-01
  %42 = insertelement <2 x float> %40, float %41, i64 1
  %43 = fsub fast <2 x float> %38, %42
  %44 = tail call fast fastcc float @_ZL9cloud_fbmDv2_fff(<2 x float> noundef %43, float noundef %29, float noundef %34) #7
  %45 = insertelement <2 x float> %36, float %44, i64 1
  %46 = fadd fast <2 x float> %45, splat (float -5.000000e-01)
  %47 = tail call fast float @air.mix.f32(float 1.200000e-01, float 1.150000e+00, float %34) #4
  %48 = insertelement <2 x float> poison, float %47, i64 0
  %49 = shufflevector <2 x float> %48, <2 x float> poison, <2 x i32> zeroinitializer
  %50 = fmul fast <2 x float> %49, %46
  %51 = fmul fast float %12, 5.500000e-01
  %52 = insertelement <2 x float> undef, float %51, i64 0
  %53 = fmul fast float %12, -1.200000e-01
  %54 = insertelement <2 x float> %52, float %53, i64 1
  %55 = fadd fast <2 x float> %25, %54
  %56 = fadd fast <2 x float> %55, %50
  %57 = tail call fast fastcc float @_ZL9cloud_fbmDv2_fff(<2 x float> noundef %56, float noundef %12, float noundef %34) #7
  %58 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %59 = load float, ptr addrspace(2) %58, align 8, !tbaa !33, !alias.scope !23
  %60 = tail call fast float @air.mix.f32(float f0x3F51EB85, float 1.720000e+00, float %59) #4
  %61 = insertelement <2 x float> poison, float %60, i64 0
  %62 = shufflevector <2 x float> %61, <2 x float> poison, <2 x i32> zeroinitializer
  %63 = fmul fast <2 x float> %56, %62
  %64 = fmul fast <2 x float> %46, splat (float f0x3F333333)
  %65 = fadd fast <2 x float> %63, %64
  %66 = fmul fast float %12, 1.400000e+00
  %67 = fmul fast float %12, f0xBE656041
  %68 = insertelement <2 x float> undef, float %67, i64 0
  %69 = fmul fast float %34, 1.100000e-01
  %70 = fsub fast float -4.600000e-01, %69
  br label %71

71:                                               ; preds = %71, %3
  %72 = phi float [ 0.000000e+00, %3 ], [ %166, %71 ]
  %73 = phi float [ 5.000000e-01, %3 ], [ %184, %71 ]
  %74 = phi i32 [ 0, %3 ], [ %185, %71 ]
  %75 = phi <2 x float> [ %65, %3 ], [ %183, %71 ]
  %76 = phi float [ 0.000000e+00, %3 ], [ %167, %71 ]
  %77 = tail call fast float @air.convert.f.f32.s.i32(i32 %74) #4
  %78 = fmul fast float %77, 5.000000e-02
  %79 = fadd fast float %78, 1.900000e-01
  %80 = fmul fast float %66, %79
  %81 = insertelement <2 x float> %68, float %80, i64 1
  %82 = fadd fast <2 x float> %81, %75
  %83 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %82) #4
  %84 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %82, i32 0) #8
  %85 = fmul fast <2 x float> %84, %84
  %86 = fmul fast <2 x float> %85, %84
  %87 = fmul fast <2 x float> %84, splat (float 6.000000e+00)
  %88 = fadd fast <2 x float> %87, splat (float -1.500000e+01)
  %89 = fmul fast <2 x float> %88, %84
  %90 = fadd fast <2 x float> %89, splat (float 1.000000e+01)
  %91 = fmul fast <2 x float> %86, %90
  %92 = shufflevector <2 x float> %83, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %93 = fmul fast <3 x float> %92, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %94 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %93, i32 0) #8
  %95 = fadd fast <3 x float> %94, splat (float 2.141000e+01)
  %96 = shufflevector <3 x float> %95, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %97 = tail call fast float @air.dot.v3f32(<3 x float> %94, <3 x float> %96) #4
  %98 = insertelement <3 x float> poison, float %97, i64 0
  %99 = shufflevector <3 x float> %98, <3 x float> poison, <3 x i32> zeroinitializer
  %100 = fadd fast <3 x float> %99, %94
  %101 = extractelement <3 x float> %100, i64 0
  %102 = extractelement <3 x float> %100, i64 1
  %103 = fadd fast float %101, %102
  %104 = extractelement <3 x float> %100, i64 2
  %105 = fmul fast float %103, %104
  %106 = tail call fast float @air.fast_fract.f32(float %105) #4
  %107 = fadd fast <2 x float> %83, <float 1.000000e+00, float 0.000000e+00>
  %108 = shufflevector <2 x float> %107, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %109 = fmul fast <3 x float> %108, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %110 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %109, i32 0) #8
  %111 = fadd fast <3 x float> %110, splat (float 2.141000e+01)
  %112 = shufflevector <3 x float> %111, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %113 = tail call fast float @air.dot.v3f32(<3 x float> %110, <3 x float> %112) #4
  %114 = insertelement <3 x float> poison, float %113, i64 0
  %115 = shufflevector <3 x float> %114, <3 x float> poison, <3 x i32> zeroinitializer
  %116 = fadd fast <3 x float> %115, %110
  %117 = extractelement <3 x float> %116, i64 0
  %118 = extractelement <3 x float> %116, i64 1
  %119 = fadd fast float %117, %118
  %120 = extractelement <3 x float> %116, i64 2
  %121 = fmul fast float %119, %120
  %122 = tail call fast float @air.fast_fract.f32(float %121) #4
  %123 = fadd fast <2 x float> %83, <float 0.000000e+00, float 1.000000e+00>
  %124 = shufflevector <2 x float> %123, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %125 = fmul fast <3 x float> %124, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %126 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %125, i32 0) #8
  %127 = fadd fast <3 x float> %126, splat (float 2.141000e+01)
  %128 = shufflevector <3 x float> %127, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %129 = tail call fast float @air.dot.v3f32(<3 x float> %126, <3 x float> %128) #4
  %130 = insertelement <3 x float> poison, float %129, i64 0
  %131 = shufflevector <3 x float> %130, <3 x float> poison, <3 x i32> zeroinitializer
  %132 = fadd fast <3 x float> %131, %126
  %133 = extractelement <3 x float> %132, i64 0
  %134 = extractelement <3 x float> %132, i64 1
  %135 = fadd fast float %133, %134
  %136 = extractelement <3 x float> %132, i64 2
  %137 = fmul fast float %135, %136
  %138 = tail call fast float @air.fast_fract.f32(float %137) #4
  %139 = fadd fast <2 x float> %83, splat (float 1.000000e+00)
  %140 = shufflevector <2 x float> %139, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %141 = fmul fast <3 x float> %140, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %142 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %141, i32 0) #8
  %143 = fadd fast <3 x float> %142, splat (float 2.141000e+01)
  %144 = shufflevector <3 x float> %143, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %145 = tail call fast float @air.dot.v3f32(<3 x float> %142, <3 x float> %144) #4
  %146 = insertelement <3 x float> poison, float %145, i64 0
  %147 = shufflevector <3 x float> %146, <3 x float> poison, <3 x i32> zeroinitializer
  %148 = fadd fast <3 x float> %147, %142
  %149 = extractelement <3 x float> %148, i64 0
  %150 = extractelement <3 x float> %148, i64 1
  %151 = fadd fast float %149, %150
  %152 = extractelement <3 x float> %148, i64 2
  %153 = fmul fast float %151, %152
  %154 = tail call fast float @air.fast_fract.f32(float %153) #4
  %155 = extractelement <2 x float> %91, i64 0
  %156 = tail call fast float @air.mix.f32(float %106, float %122, float %155) #4
  %157 = tail call fast float @air.mix.f32(float %138, float %154, float %155) #4
  %158 = extractelement <2 x float> %91, i64 1
  %159 = tail call fast float @air.mix.f32(float %156, float %157, float %158) #4
  %160 = fmul fast float %159, 2.000000e+00
  %161 = fadd fast float %160, -1.000000e+00
  %162 = tail call fast float @air.fast_fabs.f32(float %161) #4
  %163 = fsub fast float 1.000000e+00, %162
  %164 = fmul fast float %163, %163
  %165 = fmul fast float %164, %73
  %166 = fadd fast float %165, %72
  %167 = fadd fast float %76, %73
  %168 = fadd fast float %78, 1.920000e+00
  %169 = insertelement <2 x float> poison, float %168, i64 0
  %170 = shufflevector <2 x float> %169, <2 x float> poison, <2 x i32> zeroinitializer
  %171 = fmul fast <2 x float> %170, %75
  %172 = tail call fast float @air.fast_sin.f32(float %70) #4
  %173 = tail call fast float @air.fast_cos.f32(float %70) #4
  %174 = extractelement <2 x float> %171, i64 0
  %175 = fmul fast float %173, %174
  %176 = extractelement <2 x float> %171, i64 1
  %177 = fmul fast float %172, %176
  %178 = fsub fast float %175, %177
  %179 = insertelement <2 x float> undef, float %178, i64 0
  %180 = fmul fast float %172, %174
  %181 = fmul fast float %173, %176
  %182 = fadd fast float %181, %180
  %183 = insertelement <2 x float> %179, float %182, i64 1
  %184 = fmul fast float %73, 5.200000e-01
  %185 = add nuw nsw i32 %74, 1
  %186 = icmp eq i32 %185, 5
  br i1 %186, label %187, label %71, !llvm.loop !34

187:                                              ; preds = %71
  %188 = tail call fast float @air.fast_fmax.f32(float %167, float f0x38D1B717) #4
  %189 = fdiv fast float %166, %188
  %190 = tail call fast float @air.mix.f32(float 1.700000e+00, float 3.400000e+00, float %59) #4
  %191 = insertelement <2 x float> poison, float %190, i64 0
  %192 = shufflevector <2 x float> %191, <2 x float> poison, <2 x i32> zeroinitializer
  %193 = fmul fast <2 x float> %192, %56
  %194 = fmul fast <2 x float> %46, splat (float 4.500000e-01)
  %195 = shufflevector <2 x float> %194, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %196 = fsub fast <2 x float> %193, %195
  %197 = fmul fast float %12, f0xBF666666
  %198 = tail call fast fastcc float @_ZL9cloud_fbmDv2_fff(<2 x float> noundef %196, float noundef %197, float noundef %34) #7
  %199 = tail call fast float @air.mix.f32(float 7.200000e-01, float 3.800000e-01, float %59) #4
  %200 = fmul fast float %199, %57
  %201 = tail call fast float @air.mix.f32(float 2.800000e-01, float 5.800000e-01, float %59) #4
  %202 = fmul fast float %201, %189
  %203 = fadd fast float %202, %200
  %204 = fadd fast float %198, -5.000000e-01
  %205 = tail call fast float @air.mix.f32(float 8.000000e-02, float 2.800000e-01, float %34) #4
  %206 = fmul fast float %205, %204
  %207 = fadd fast float %203, %206
  %208 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %209 = load float, ptr addrspace(2) %208, align 4, !tbaa !36, !alias.scope !23
  %210 = tail call fast float @air.mix.f32(float f0x3F333333, float 2.800000e-01, float %209) #4
  %211 = tail call fast float @air.mix.f32(float 2.200000e-01, float 6.500000e-02, float %59) #4
  %212 = fsub fast float %207, %210
  %213 = fadd fast float %212, %211
  %214 = fmul fast float %211, 2.000000e+00
  %215 = fdiv fast float %213, %214
  %216 = tail call fast float @air.fast_clamp.f32(float %215, float 0.000000e+00, float 1.000000e+00) #4
  %217 = fmul fast float %216, %216
  %218 = fmul fast float %216, 2.000000e+00
  %219 = fsub fast float 3.000000e+00, %218
  %220 = fmul fast float %217, %219
  %221 = fmul fast float %211, 2.400000e+00
  %222 = fadd fast float %212, %221
  %223 = fmul fast float %211, f0x40333334
  %224 = fdiv fast float %222, %223
  %225 = tail call fast float @air.fast_clamp.f32(float %224, float 0.000000e+00, float 1.000000e+00) #4
  %226 = fmul fast float %225, 2.000000e+00
  %227 = fsub fast float 3.000000e+00, %226
  %228 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %229 = load float, ptr addrspace(2) %228, align 8, !tbaa !37, !alias.scope !23
  %230 = tail call fast float @air.mix.f32(float 1.800000e-01, float 7.200000e-01, float %229) #4
  %231 = fmul fast float %225, %225
  %232 = fmul fast float %231, 3.400000e-01
  %233 = fmul fast float %232, %227
  %234 = fmul fast float %233, %230
  %235 = fadd fast float %234, %220
  %236 = tail call fast float @air.fast_clamp.f32(float %235, float 0.000000e+00, float 1.000000e+00) #4
  %237 = fsub fast float %189, %57
  %238 = fmul fast float %237, 8.000000e-01
  %239 = fadd fast float %238, 4.200000e-01
  %240 = tail call fast float @air.fast_clamp.f32(float %239, float 0.000000e+00, float 1.000000e+00) #4
  %241 = fmul fast float %189, 4.500000e-01
  %242 = fadd fast float %241, -5.400000e-01
  %243 = fadd fast float %242, %198
  %244 = fmul fast float %243, f0x40186187
  %245 = tail call fast float @air.fast_clamp.f32(float %244, float 0.000000e+00, float 1.000000e+00) #4
  %246 = fmul fast float %245, 2.000000e+00
  %247 = fsub fast float 3.000000e+00, %246
  %248 = fmul fast float %245, %245
  %249 = fmul fast float %248, %229
  %250 = fmul fast float %249, %247
  %251 = tail call fast float @air.fast_clamp.f32(float %20, float 0.000000e+00, float 1.000000e+00) #4
  %252 = fmul fast float %251, %251
  %253 = fmul fast float %251, 2.000000e+00
  %254 = fsub fast float 3.000000e+00, %253
  %255 = fmul fast float %252, %254
  %256 = fmul fast float %255, 2.200000e-01
  %257 = fmul fast float %240, 4.000000e-01
  %258 = fadd fast float %257, 7.200000e-01
  %259 = fmul fast float %250, 3.400000e-01
  %260 = fadd fast float %258, %259
  %261 = fadd fast float %260, %256
  %262 = fmul fast float %261, %236
  %263 = tail call fast float @air.fast_clamp.f32(float %262, float 0.000000e+00, float 1.000000e+00) #4
  %264 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %265 = load float, ptr addrspace(2) %264, align 8, !tbaa !38, !alias.scope !23
  %266 = fadd fast float %265, 5.200000e-01
  %267 = fmul fast float %229, 2.000000e-01
  %268 = fadd fast float %267, 3.200000e-01
  %269 = insertelement <3 x float> poison, float %266, i64 0
  %270 = shufflevector <3 x float> %269, <3 x float> poison, <3 x i32> zeroinitializer
  %271 = fadd fast <3 x float> %270, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %272 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %271, i32 0) #8
  %273 = fmul fast <3 x float> %272, splat (float 6.000000e+00)
  %274 = fadd fast <3 x float> %273, splat (float -3.000000e+00)
  %275 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %274) #4
  %276 = insertelement <3 x float> poison, float %268, i64 0
  %277 = shufflevector <3 x float> %276, <3 x float> poison, <3 x i32> zeroinitializer
  %278 = fadd fast <3 x float> %275, splat (float -1.000000e+00)
  %279 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %278, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %280 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %279, <3 x float> splat (float 4.600000e-01)) #4
  %281 = fmul fast <3 x float> %280, %277
  %282 = fadd fast float %265, 5.800000e-01
  %283 = fmul fast float %229, 1.400000e-01
  %284 = fadd fast float %283, 7.800000e-01
  %285 = insertelement <3 x float> poison, float %282, i64 0
  %286 = shufflevector <3 x float> %285, <3 x float> poison, <3 x i32> zeroinitializer
  %287 = fadd fast <3 x float> %286, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %288 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %287, i32 0) #8
  %289 = fmul fast <3 x float> %288, splat (float 6.000000e+00)
  %290 = fadd fast <3 x float> %289, splat (float -3.000000e+00)
  %291 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %290) #4
  %292 = insertelement <3 x float> poison, float %284, i64 0
  %293 = shufflevector <3 x float> %292, <3 x float> poison, <3 x i32> zeroinitializer
  %294 = fadd fast <3 x float> %291, splat (float -1.000000e+00)
  %295 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %294, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %296 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %295, <3 x float> splat (float 3.200000e-01)) #4
  %297 = fmul fast <3 x float> %296, %293
  %298 = fadd fast float %265, 1.000000e-01
  %299 = fmul fast float %229, 2.200000e-01
  %300 = fadd fast float %299, 9.200000e-01
  %301 = insertelement <3 x float> poison, float %298, i64 0
  %302 = shufflevector <3 x float> %301, <3 x float> poison, <3 x i32> zeroinitializer
  %303 = fadd fast <3 x float> %302, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %304 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %303, i32 0) #8
  %305 = fmul fast <3 x float> %304, splat (float 6.000000e+00)
  %306 = fadd fast <3 x float> %305, splat (float -3.000000e+00)
  %307 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %306) #4
  %308 = insertelement <3 x float> poison, float %300, i64 0
  %309 = shufflevector <3 x float> %308, <3 x float> poison, <3 x i32> zeroinitializer
  %310 = fadd fast <3 x float> %307, splat (float -1.000000e+00)
  %311 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %310, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %312 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %311, <3 x float> splat (float 2.000000e-01)) #4
  %313 = fmul fast <3 x float> %312, %309
  %314 = fadd fast float %265, 5.600000e-01
  %315 = fmul fast float %229, 1.800000e-01
  %316 = fadd fast float %315, 7.600000e-01
  %317 = insertelement <3 x float> poison, float %314, i64 0
  %318 = shufflevector <3 x float> %317, <3 x float> poison, <3 x i32> zeroinitializer
  %319 = fadd fast <3 x float> %318, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %320 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %319, i32 0) #8
  %321 = fmul fast <3 x float> %320, splat (float 6.000000e+00)
  %322 = fadd fast <3 x float> %321, splat (float -3.000000e+00)
  %323 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %322) #4
  %324 = insertelement <3 x float> poison, float %316, i64 0
  %325 = shufflevector <3 x float> %324, <3 x float> poison, <3 x i32> zeroinitializer
  %326 = fadd fast <3 x float> %323, splat (float -1.000000e+00)
  %327 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %326, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %328 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %327, <3 x float> splat (float 1.800000e-01)) #4
  %329 = fmul fast <3 x float> %328, %325
  %330 = insertelement <3 x float> poison, float %255, i64 0
  %331 = shufflevector <3 x float> %330, <3 x float> poison, <3 x i32> zeroinitializer
  %332 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %281, <3 x float> %297, <3 x float> %331) #4
  %333 = fadd fast float %263, -3.400000e-01
  %334 = fmul fast float %333, f0x3FC1F07D
  %335 = tail call fast float @air.fast_clamp.f32(float %334, float 0.000000e+00, float 1.000000e+00) #4
  %336 = fmul fast float %335, %335
  %337 = fmul fast float %335, 2.000000e+00
  %338 = fsub fast float 3.000000e+00, %337
  %339 = fmul fast float %336, %338
  %340 = insertelement <3 x float> poison, float %339, i64 0
  %341 = shufflevector <3 x float> %340, <3 x float> poison, <3 x i32> zeroinitializer
  %342 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %329, <3 x float> %313, <3 x float> %341) #4
  %343 = insertelement <3 x float> poison, float %263, i64 0
  %344 = shufflevector <3 x float> %343, <3 x float> poison, <3 x i32> zeroinitializer
  %345 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %332, <3 x float> %342, <3 x float> %344) #4
  %346 = fadd fast float %265, 7.000000e-02
  %347 = fmul fast float %236, 2.400000e-01
  %348 = fmul fast float %347, %250
  %349 = insertelement <3 x float> poison, float %346, i64 0
  %350 = shufflevector <3 x float> %349, <3 x float> poison, <3 x i32> zeroinitializer
  %351 = fadd fast <3 x float> %350, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %352 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %351, i32 0) #8
  %353 = fmul fast <3 x float> %352, splat (float 6.000000e+00)
  %354 = fadd fast <3 x float> %353, splat (float -3.000000e+00)
  %355 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %354) #4
  %356 = insertelement <3 x float> poison, float %348, i64 0
  %357 = shufflevector <3 x float> %356, <3 x float> poison, <3 x i32> zeroinitializer
  %358 = fadd fast <3 x float> %355, splat (float -1.000000e+00)
  %359 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %358, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %360 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %359, <3 x float> splat (float 3.000000e-01)) #4
  %361 = fmul fast <3 x float> %360, %357
  %362 = fadd fast <3 x float> %361, %345
  %363 = fmul fast <2 x float> %1, splat (float 4.200000e-01)
  %364 = fmul fast <2 x float> %363, %5
  %365 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %364) #4
  %366 = fmul fast float %12, 1.200000e+01
  %367 = tail call fast float @air.fast_floor.f32(float %366) #4
  %368 = insertelement <2 x float> poison, float %367, i64 0
  %369 = shufflevector <2 x float> %368, <2 x float> poison, <2 x i32> zeroinitializer
  %370 = fadd fast <2 x float> %369, %365
  %371 = shufflevector <2 x float> %370, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %372 = fmul fast <3 x float> %371, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %373 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %372, i32 0) #8
  %374 = fadd fast <3 x float> %373, splat (float 2.141000e+01)
  %375 = shufflevector <3 x float> %374, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %376 = tail call fast float @air.dot.v3f32(<3 x float> %373, <3 x float> %375) #4
  %377 = insertelement <3 x float> poison, float %376, i64 0
  %378 = shufflevector <3 x float> %377, <3 x float> poison, <3 x i32> zeroinitializer
  %379 = fadd fast <3 x float> %378, %373
  %380 = extractelement <3 x float> %379, i64 0
  %381 = extractelement <3 x float> %379, i64 1
  %382 = fadd fast float %380, %381
  %383 = extractelement <3 x float> %379, i64 2
  %384 = fmul fast float %382, %383
  %385 = tail call fast float @air.fast_fract.f32(float %384) #4
  %386 = tail call fast float @air.mix.f32(float f0x3F75C28F, float 1.040000e+00, float %385) #4
  %387 = insertelement <3 x float> poison, float %386, i64 0
  %388 = shufflevector <3 x float> %387, <3 x float> poison, <3 x i32> zeroinitializer
  %389 = fmul fast <3 x float> %388, %362
  %390 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %391 = insertelement <2 x float> <float poison, float 1.000000e+00>, float %10, i64 0
  %392 = fmul fast <2 x float> %391, %390
  %393 = tail call fast float @air.dot.v2f32(<2 x float> %392, <2 x float> %392) #4
  %394 = tail call fast float @air.fast_sqrt.f32(float %393) #4
  %395 = fadd fast float %394, -7.200000e-01
  %396 = fmul fast float %395, f0x3FF1826B
  %397 = tail call fast float @air.fast_clamp.f32(float %396, float 0.000000e+00, float 1.000000e+00) #4
  %398 = fmul fast float %397, %397
  %399 = fmul fast float %397, 2.000000e+00
  %400 = fsub fast float 3.000000e+00, %399
  %401 = fmul fast float %398, %400
  %402 = fsub fast float 1.000000e+00, %401
  %403 = tail call fast float @air.mix.f32(float 7.400000e-01, float 1.000000e+00, float %402) #4
  %404 = insertelement <3 x float> poison, float %403, i64 0
  %405 = shufflevector <3 x float> %404, <3 x float> poison, <3 x i32> zeroinitializer
  %406 = fmul fast <3 x float> %389, %405
  %407 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %406, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %408 = shufflevector <3 x float> %407, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %409 = insertelement <4 x float> %408, float 1.000000e+00, i64 3
  ret <4 x float> %409
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_ZL9cloud_fbmDv2_fff(<2 x float> noundef %0, float noundef %1, float noundef %2) unnamed_addr #5 {
  %4 = fmul fast float %1, -1.300000e-01
  %5 = fmul fast float %2, 1.800000e-01
  %6 = fadd fast float %5, 5.300000e-01
  br label %10

7:                                                ; preds = %10
  %8 = tail call fast float @air.fast_fmax.f32(float %102, float f0x38D1B717) #4
  %9 = fdiv fast float %101, %8
  ret float %9

10:                                               ; preds = %10, %3
  %11 = phi i32 [ 0, %3 ], [ %121, %10 ]
  %12 = phi <2 x float> [ %0, %3 ], [ %119, %10 ]
  %13 = phi float [ 0.000000e+00, %3 ], [ %102, %10 ]
  %14 = phi float [ 5.600000e-01, %3 ], [ %120, %10 ]
  %15 = phi float [ 0.000000e+00, %3 ], [ %101, %10 ]
  %16 = tail call fast float @air.convert.f.f32.s.i32(i32 %11) #4
  %17 = fmul fast float %16, 7.000000e-02
  %18 = fadd fast float %17, 2.100000e-01
  %19 = fmul fast float %18, %1
  %20 = insertelement <2 x float> undef, float %19, i64 0
  %21 = insertelement <2 x float> %20, float %4, i64 1
  %22 = fadd fast <2 x float> %21, %12
  %23 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %22) #4
  %24 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %22, i32 0) #8
  %25 = fmul fast <2 x float> %24, %24
  %26 = fmul fast <2 x float> %25, %24
  %27 = fmul fast <2 x float> %24, splat (float 6.000000e+00)
  %28 = fadd fast <2 x float> %27, splat (float -1.500000e+01)
  %29 = fmul fast <2 x float> %28, %24
  %30 = fadd fast <2 x float> %29, splat (float 1.000000e+01)
  %31 = fmul fast <2 x float> %26, %30
  %32 = shufflevector <2 x float> %23, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %33 = fmul fast <3 x float> %32, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %34 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %33, i32 0) #8
  %35 = fadd fast <3 x float> %34, splat (float 2.141000e+01)
  %36 = shufflevector <3 x float> %35, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %37 = tail call fast float @air.dot.v3f32(<3 x float> %34, <3 x float> %36) #4
  %38 = insertelement <3 x float> poison, float %37, i64 0
  %39 = shufflevector <3 x float> %38, <3 x float> poison, <3 x i32> zeroinitializer
  %40 = fadd fast <3 x float> %39, %34
  %41 = extractelement <3 x float> %40, i64 0
  %42 = extractelement <3 x float> %40, i64 1
  %43 = fadd fast float %41, %42
  %44 = extractelement <3 x float> %40, i64 2
  %45 = fmul fast float %43, %44
  %46 = tail call fast float @air.fast_fract.f32(float %45) #4
  %47 = fadd fast <2 x float> %23, <float 1.000000e+00, float 0.000000e+00>
  %48 = shufflevector <2 x float> %47, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %49 = fmul fast <3 x float> %48, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %50 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %49, i32 0) #8
  %51 = fadd fast <3 x float> %50, splat (float 2.141000e+01)
  %52 = shufflevector <3 x float> %51, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %53 = tail call fast float @air.dot.v3f32(<3 x float> %50, <3 x float> %52) #4
  %54 = insertelement <3 x float> poison, float %53, i64 0
  %55 = shufflevector <3 x float> %54, <3 x float> poison, <3 x i32> zeroinitializer
  %56 = fadd fast <3 x float> %55, %50
  %57 = extractelement <3 x float> %56, i64 0
  %58 = extractelement <3 x float> %56, i64 1
  %59 = fadd fast float %57, %58
  %60 = extractelement <3 x float> %56, i64 2
  %61 = fmul fast float %59, %60
  %62 = tail call fast float @air.fast_fract.f32(float %61) #4
  %63 = fadd fast <2 x float> %23, <float 0.000000e+00, float 1.000000e+00>
  %64 = shufflevector <2 x float> %63, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %65 = fmul fast <3 x float> %64, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %66 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %65, i32 0) #8
  %67 = fadd fast <3 x float> %66, splat (float 2.141000e+01)
  %68 = shufflevector <3 x float> %67, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %69 = tail call fast float @air.dot.v3f32(<3 x float> %66, <3 x float> %68) #4
  %70 = insertelement <3 x float> poison, float %69, i64 0
  %71 = shufflevector <3 x float> %70, <3 x float> poison, <3 x i32> zeroinitializer
  %72 = fadd fast <3 x float> %71, %66
  %73 = extractelement <3 x float> %72, i64 0
  %74 = extractelement <3 x float> %72, i64 1
  %75 = fadd fast float %73, %74
  %76 = extractelement <3 x float> %72, i64 2
  %77 = fmul fast float %75, %76
  %78 = tail call fast float @air.fast_fract.f32(float %77) #4
  %79 = fadd fast <2 x float> %23, splat (float 1.000000e+00)
  %80 = shufflevector <2 x float> %79, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %81 = fmul fast <3 x float> %80, <float 1.171000e-01, float f0x3DBFE5C9, float 1.213000e-01>
  %82 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %81, i32 0) #8
  %83 = fadd fast <3 x float> %82, splat (float 2.141000e+01)
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %85 = tail call fast float @air.dot.v3f32(<3 x float> %82, <3 x float> %84) #4
  %86 = insertelement <3 x float> poison, float %85, i64 0
  %87 = shufflevector <3 x float> %86, <3 x float> poison, <3 x i32> zeroinitializer
  %88 = fadd fast <3 x float> %87, %82
  %89 = extractelement <3 x float> %88, i64 0
  %90 = extractelement <3 x float> %88, i64 1
  %91 = fadd fast float %89, %90
  %92 = extractelement <3 x float> %88, i64 2
  %93 = fmul fast float %91, %92
  %94 = tail call fast float @air.fast_fract.f32(float %93) #4
  %95 = extractelement <2 x float> %31, i64 0
  %96 = tail call fast float @air.mix.f32(float %46, float %62, float %95) #4
  %97 = tail call fast float @air.mix.f32(float %78, float %94, float %95) #4
  %98 = extractelement <2 x float> %31, i64 1
  %99 = tail call fast float @air.mix.f32(float %96, float %97, float %98) #4
  %100 = fmul fast float %99, %14
  %101 = fadd fast float %100, %15
  %102 = fadd fast float %14, %13
  %103 = fmul fast float %16, 8.000000e-02
  %104 = fadd fast float %103, 1.780000e+00
  %105 = insertelement <2 x float> poison, float %104, i64 0
  %106 = shufflevector <2 x float> %105, <2 x float> poison, <2 x i32> zeroinitializer
  %107 = fmul fast <2 x float> %106, %12
  %108 = tail call fast float @air.fast_sin.f32(float %6) #4
  %109 = tail call fast float @air.fast_cos.f32(float %6) #4
  %110 = extractelement <2 x float> %107, i64 0
  %111 = fmul fast float %109, %110
  %112 = extractelement <2 x float> %107, i64 1
  %113 = fmul fast float %108, %112
  %114 = fsub fast float %111, %113
  %115 = insertelement <2 x float> undef, float %114, i64 0
  %116 = fmul fast float %108, %110
  %117 = fmul fast float %109, %112
  %118 = fadd fast float %117, %116
  %119 = insertelement <2 x float> %115, float %118, i64 1
  %120 = fmul fast float %14, 4.800000e-01
  %121 = add nuw nsw i32 %11, 1
  %122 = icmp eq i32 %121, 5
  br i1 %122, label %7, label %10, !llvm.loop !39
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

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
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { convergent nobuiltin "no-builtins" }
attributes #8 = { nounwind }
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
!15 = !{ptr @cloudscape_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"CloudscapeUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"speed", i32 24, i32 4, i32 0, !"float", !"scale", i32 28, i32 4, i32 0, !"float", !"coverage", i32 32, i32 4, i32 0, !"float", !"depth", i32 36, i32 4, i32 0, !"float", !"turbulence", i32 40, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(cloudscape_fragment)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"_ZTS18CloudscapeUniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 24}
!32 = !{!27, !28, i64 36}
!33 = !{!27, !28, i64 32}
!34 = distinct !{!34, !35}
!35 = !{!"llvm.loop.mustprogress"}
!36 = !{!27, !28, i64 28}
!37 = !{!27, !28, i64 40}
!38 = !{!27, !28, i64 16}
!39 = distinct !{!39, !35}
