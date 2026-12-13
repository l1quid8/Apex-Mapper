; ModuleID = 'air/147.bc'
source_filename = "psyOil_evolve_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsyOilUniforms = type { <2 x float>, <2 x float>, <2 x float>, float, float, float, float, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @psyOil_evolve_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(72) "air-buffer-no-alias" %2, ptr addrspace(1) %3) local_unnamed_addr #0 {
  %5 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %6 = load <2 x float>, ptr addrspace(2) %5, align 8, !tbaa !25, !alias.scope !28, !noalias !31
  %7 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %6, <2 x float> splat (float 1.000000e+00)) #4
  %8 = fdiv fast <2 x float> splat (float 1.000000e+00), %7
  %9 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %10 = load float, ptr addrspace(2) %9, align 8, !tbaa !33, !alias.scope !28, !noalias !31
  %11 = tail call fast float @air.fast_clamp.f32(float %10, float 0.000000e+00, float 1.000000e+00) #4
  %12 = fmul fast float %11, 1.150000e-03
  %13 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %14 = fsub fast float 1.000000e+00, %12
  %15 = insertelement <2 x float> poison, float %14, i64 0
  %16 = shufflevector <2 x float> %15, <2 x float> poison, <2 x i32> zeroinitializer
  %17 = fmul fast <2 x float> %16, %13
  %18 = fadd fast <2 x float> %17, splat (float 5.000000e-01)
  %19 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %18, <2 x float> splat (float 1.000000e-03), <2 x float> splat (float 9.990000e-01)) #4
  %20 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %19, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %21 = extractvalue { <4 x float>, i8 } %20, 0
  %22 = insertelement <2 x float> %8, float 0.000000e+00, i64 1
  %23 = fsub fast <2 x float> %19, %22
  %24 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %23, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %25 = extractvalue { <4 x float>, i8 } %24, 0
  %26 = extractelement <4 x float> %25, i64 0
  %27 = fadd fast <2 x float> %19, %22
  %28 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %27, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %29 = extractvalue { <4 x float>, i8 } %28, 0
  %30 = extractelement <4 x float> %29, i64 0
  %31 = insertelement <2 x float> %8, float 0.000000e+00, i64 0
  %32 = fsub fast <2 x float> %19, %31
  %33 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %32, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %34 = extractvalue { <4 x float>, i8 } %33, 0
  %35 = extractelement <4 x float> %34, i64 0
  %36 = fadd fast <2 x float> %19, %31
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %36, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %38 = extractvalue { <4 x float>, i8 } %37, 0
  %39 = extractelement <4 x float> %38, i64 0
  %40 = fsub fast float %30, %26
  %41 = fsub fast float %35, %39
  %42 = insertelement <2 x float> undef, float %41, i64 0
  %43 = insertelement <2 x float> %42, float %40, i64 1
  %44 = tail call fast float @air.dot.v2f32(<2 x float> %43, <2 x float> %43) #4
  %45 = tail call fast float @air.fast_sqrt.f32(float %44) #4
  %46 = fcmp fast ogt float %45, f0x38D1B717
  %47 = insertelement <2 x float> poison, float %45, i64 0
  %48 = shufflevector <2 x float> %47, <2 x float> poison, <2 x i32> zeroinitializer
  %49 = fmul fast <2 x float> %1, splat (float 4.200000e+00)
  %50 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %51 = load float, ptr addrspace(2) %50, align 8, !tbaa !36, !alias.scope !28, !noalias !31
  %52 = fmul fast float %51, 2.100000e-02
  %53 = insertelement <2 x float> undef, float %52, i64 0
  %54 = fmul fast float %51, -1.700000e-02
  %55 = insertelement <2 x float> %53, float %54, i64 1
  %56 = fadd fast <2 x float> %55, %49
  %57 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %58 = load float, ptr addrspace(2) %57, align 4, !tbaa !37, !alias.scope !28, !noalias !31
  %59 = insertelement <2 x float> poison, float %58, i64 0
  %60 = shufflevector <2 x float> %59, <2 x float> poison, <2 x i32> zeroinitializer
  %61 = fadd fast <2 x float> %56, %60
  %62 = fadd fast <2 x float> %61, <float 0.000000e+00, float 8.000000e-02>
  %63 = tail call fast fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %62) #9
  %64 = fadd fast <2 x float> %61, <float -0.000000e+00, float -8.000000e-02>
  %65 = tail call fast fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %64) #9
  %66 = fadd fast <2 x float> %61, <float 8.000000e-02, float 0.000000e+00>
  %67 = tail call fast fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %66) #9
  %68 = fadd fast <2 x float> %61, <float -8.000000e-02, float -0.000000e+00>
  %69 = tail call fast fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %68) #9
  %70 = fsub fast float %63, %65
  %71 = insertelement <2 x float> undef, float %70, i64 0
  %72 = fsub fast float %69, %67
  %73 = insertelement <2 x float> %71, float %72, i64 1
  %74 = extractelement <4 x float> %21, i64 0
  %75 = fadd fast float %74, -1.200000e-01
  %76 = fmul fast float %75, f0x3FB6DB6E
  %77 = tail call fast float @air.fast_clamp.f32(float %76, float 0.000000e+00, float 1.000000e+00) #4
  %78 = fmul fast float %77, %77
  %79 = fmul fast float %77, 2.000000e+00
  %80 = fsub fast float 3.000000e+00, %79
  %81 = fmul fast float %78, %80
  %82 = fmul fast float %81, 1.100000e-03
  %83 = fadd fast float %82, 2.500000e-04
  %84 = insertelement <2 x float> poison, float %83, i64 0
  %85 = shufflevector <2 x float> %84, <2 x float> poison, <2 x i32> zeroinitializer
  %86 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %87 = load float, ptr addrspace(2) %86, align 4, !tbaa !38, !alias.scope !28, !noalias !31
  %88 = insertelement <2 x float> poison, float %87, i64 0
  %89 = shufflevector <2 x float> %88, <2 x float> poison, <2 x i32> zeroinitializer
  %90 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %91 = load float, ptr addrspace(2) %90, align 8, !tbaa !39, !alias.scope !28, !noalias !31
  %92 = insertelement <2 x float> poison, float %91, i64 0
  %93 = shufflevector <2 x float> %92, <2 x float> poison, <2 x i32> zeroinitializer
  %94 = insertelement <2 x float> poison, float %81, i64 0
  %95 = shufflevector <2 x float> %94, <2 x float> poison, <2 x i32> zeroinitializer
  %96 = fmul fast <2 x float> %43, splat (float -1.600000e-03)
  %97 = fdiv fast <2 x float> %96, %48
  %98 = select i1 %46, <2 x float> %97, <2 x float> splat (float -0.000000e+00)
  %99 = fmul fast <2 x float> %98, %93
  %100 = fmul fast <2 x float> %99, %95
  %101 = fmul fast <2 x float> %73, splat (float -6.250000e+00)
  %102 = fmul fast <2 x float> %101, %89
  %103 = fmul fast <2 x float> %102, %85
  %104 = fadd fast <2 x float> %100, %19
  %105 = fadd fast <2 x float> %104, %103
  %106 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %105, <2 x float> splat (float 1.000000e-03), <2 x float> splat (float 9.990000e-01)) #4
  %107 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %106, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %108 = extractvalue { <4 x float>, i8 } %107, 0
  %109 = fadd fast float %30, %26
  %110 = fadd fast float %109, %35
  %111 = fadd fast float %110, %39
  %112 = fmul fast float %111, 2.500000e-01
  %113 = extractelement <4 x float> %108, i64 0
  %114 = tail call fast float @air.fast_fmax.f32(float %113, float %112) #4
  %115 = fmul fast float %91, 1.200000e-02
  %116 = fadd fast float %115, %74
  %117 = tail call fast float @air.fast_fmin.f32(float %114, float %116) #4
  %118 = tail call fast float @air.fast_fmax.f32(float %74, float %117) #4
  %119 = fmul fast float %11, 2.200000e-03
  %120 = fsub fast float f0x3F7FFCB9, %119
  %121 = fmul fast float %74, %120
  %122 = fmul fast float %118, %120
  %123 = tail call fast float @air.fast_fmax.f32(float %121, float %122) #4
  %124 = tail call fast float @air.fast_saturate.f32(float %123) #4
  %125 = extractelement <4 x float> %21, i64 1
  %126 = extractelement <4 x float> %108, i64 1
  %127 = tail call fast float @air.mix.f32(float %125, float %126, float 4.500000e-02) #4
  %128 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %129 = load float, ptr addrspace(2) %128, align 8, !tbaa !40, !alias.scope !28, !noalias !31
  %130 = fadd fast float %124, 2.500000e-01
  %131 = fmul fast float %130, 6.000000e-05
  %132 = fmul fast float %131, %129
  %133 = fadd fast float %132, %127
  %134 = tail call fast float @air.fast_fract.f32(float %133) #4
  %135 = extractelement <4 x float> %108, i64 2
  %136 = fmul fast float %135, f0x3F7EF9DB
  %137 = extractelement <4 x float> %21, i64 2
  %138 = fmul fast float %137, 9.940000e-01
  %139 = tail call fast float @air.fast_fmax.f32(float %136, float %138) #4
  %140 = extractelement <4 x float> %108, i64 3
  %141 = fmul fast float %11, 1.800000e-02
  %142 = fsub fast float 9.720000e-01, %141
  %143 = fmul fast float %140, %142
  %144 = extractelement <4 x float> %21, i64 3
  %145 = fmul fast float %11, 2.400000e-02
  %146 = fsub fast float 9.620000e-01, %145
  %147 = fmul fast float %144, %146
  %148 = tail call fast float @air.fast_fmax.f32(float %143, float %147) #4
  %149 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %150 = load float, ptr addrspace(2) %149, align 4, !tbaa !41, !alias.scope !28, !noalias !31
  %151 = fcmp fast ogt float %150, 5.000000e-01
  br i1 %151, label %152, label %388

152:                                              ; preds = %4
  %153 = fmul fast <2 x float> %6, %1
  %154 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %155 = load <2 x float>, ptr addrspace(2) %154, align 8, !tbaa !25, !alias.scope !28, !noalias !31
  %156 = fmul fast <2 x float> %155, %6
  %157 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %158 = load <2 x float>, ptr addrspace(2) %157, align 8, !tbaa !25, !alias.scope !28, !noalias !31
  %159 = fmul fast <2 x float> %158, %6
  %160 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %161 = load float, ptr addrspace(2) %160, align 4, !tbaa !42, !alias.scope !28, !noalias !31
  %162 = tail call fast float @air.fast_fmax.f32(float %161, float 1.000000e+00) #4
  %163 = fsub fast <2 x float> %156, %159
  %164 = fsub fast <2 x float> %153, %159
  %165 = tail call fast float @air.dot.v2f32(<2 x float> %164, <2 x float> %163) #4
  %166 = tail call fast float @air.dot.v2f32(<2 x float> %163, <2 x float> %163) #4
  %167 = tail call fast float @air.fast_fmax.f32(float %166, float f0x38D1B717) #4
  %168 = fdiv fast float %165, %167
  %169 = tail call fast float @air.fast_clamp.f32(float %168, float 0.000000e+00, float 1.000000e+00) #4
  %170 = insertelement <2 x float> poison, float %169, i64 0
  %171 = shufflevector <2 x float> %170, <2 x float> poison, <2 x i32> zeroinitializer
  %172 = fmul fast <2 x float> %163, %171
  %173 = fadd fast <2 x float> %159, %172
  %174 = fsub fast <2 x float> %153, %173
  %175 = tail call fast float @air.dot.v2f32(<2 x float> %174, <2 x float> %174) #4
  %176 = tail call fast float @air.fast_sqrt.f32(float %175) #4
  %177 = fmul fast float %162, 1.000000e-01
  %178 = fsub fast float %176, %177
  %179 = fmul fast float %162, f0x3E75C290
  %180 = fdiv fast float %178, %179
  %181 = tail call fast float @air.fast_clamp.f32(float %180, float 0.000000e+00, float 1.000000e+00) #4
  %182 = fmul fast float %181, %181
  %183 = fmul fast float %181, 2.000000e+00
  %184 = fsub fast float 3.000000e+00, %183
  %185 = fmul fast float %182, %184
  %186 = fsub fast float 1.000000e+00, %185
  %187 = fmul fast float %162, 1.800000e-01
  %188 = fsub fast <2 x float> %153, %156
  %189 = tail call fast float @air.dot.v2f32(<2 x float> %188, <2 x float> %188) #4
  %190 = tail call fast float @air.fast_sqrt.f32(float %189) #4
  %191 = fmul fast float %162, 8.100000e-02
  %192 = tail call fast float @air.fast_fmax.f32(float %191, float 1.000000e-03) #4
  %193 = fsub fast float %190, %192
  %194 = fsub fast float %187, %192
  %195 = fdiv fast float %193, %194
  %196 = tail call fast float @air.fast_clamp.f32(float %195, float 0.000000e+00, float 1.000000e+00) #4
  %197 = fmul fast float %196, %196
  %198 = fmul fast float %196, 2.000000e+00
  %199 = fsub fast float 3.000000e+00, %198
  %200 = fmul fast float %197, %199
  %201 = fsub fast float 1.000000e+00, %200
  %202 = fmul fast float %162, 1.300000e-01
  %203 = tail call fast float @air.dot.v2f32(<2 x float> %164, <2 x float> %164) #4
  %204 = tail call fast float @air.fast_sqrt.f32(float %203) #4
  %205 = fmul fast float %162, f0x3D6F9DB1
  %206 = tail call fast float @air.fast_fmax.f32(float %205, float 1.000000e-03) #4
  %207 = fsub fast float %204, %206
  %208 = fsub fast float %202, %206
  %209 = fdiv fast float %207, %208
  %210 = tail call fast float @air.fast_clamp.f32(float %209, float 0.000000e+00, float 1.000000e+00) #4
  %211 = fmul fast float %210, %210
  %212 = fmul fast float %210, 2.000000e+00
  %213 = fsub fast float 3.000000e+00, %212
  %214 = fmul fast float %211, %213
  %215 = fsub fast float 1.000000e+00, %214
  %216 = tail call fast float @air.fast_fmax.f32(float %201, float %215) #4
  %217 = fmul fast float %162, 1.800000e-02
  %218 = tail call fast float @air.fast_fmax.f32(float 5.500000e-01, float %217) #4
  %219 = fsub fast float %190, %187
  %220 = tail call fast float @air.fast_fabs.f32(float %219) #4
  %221 = fmul fast float %218, 3.500000e-01
  %222 = fsub fast float %220, %221
  %223 = fmul fast float %218, 6.500000e-01
  %224 = fdiv fast float %222, %223
  %225 = tail call fast float @air.fast_clamp.f32(float %224, float 0.000000e+00, float 1.000000e+00) #4
  %226 = fmul fast float %225, %225
  %227 = fmul fast float %225, 2.000000e+00
  %228 = fsub fast float 3.000000e+00, %227
  %229 = fmul fast float %226, %228
  %230 = fsub fast float 1.000000e+00, %229
  %231 = fmul fast float %186, 2.400000e-01
  %232 = fmul fast float %216, 7.800000e-01
  %233 = tail call fast float @air.fast_fmax.f32(float %231, float %232) #4
  %234 = fmul fast float %230, 2.800000e-01
  %235 = fmul fast float %51, 9.000000e+00
  %236 = tail call fast float @air.fast_floor.f32(float %235) #4
  %237 = fmul fast float %58, 1.900000e+01
  %238 = fmul fast float %51, 1.100000e-01
  %239 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %240 = load float, ptr addrspace(2) %239, align 8
  %241 = fsub fast <2 x float> %153, %156
  br label %267

242:                                              ; preds = %267
  %243 = fmul fast float %382, 1.200000e-01
  %244 = tail call fast float @air.fast_fmax.f32(float %365, float %243) #4
  %245 = tail call fast float @air.fast_saturate.f32(float %244) #4
  %246 = tail call fast float @air.fast_fmax.f32(float %124, float %245) #4
  %247 = fmul fast float %382, 6.200000e-01
  %248 = tail call fast float @air.fast_fmax.f32(float %148, float %247) #4
  %249 = fmul fast float %385, 3.800000e-01
  %250 = tail call fast float @air.fast_fmax.f32(float %139, float %249) #4
  %251 = fmul fast <2 x float> %1, splat (float 2.200000e+01)
  %252 = fmul fast float %58, 1.700000e+01
  %253 = insertelement <2 x float> poison, float %252, i64 0
  %254 = shufflevector <2 x float> %253, <2 x float> poison, <2 x i32> zeroinitializer
  %255 = fadd fast <2 x float> %254, %251
  %256 = tail call fast fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %255) #10
  %257 = getelementptr inbounds %struct.PsyOilUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %258 = load float, ptr addrspace(2) %257, align 8, !tbaa !43, !alias.scope !28, !noalias !31
  %259 = fadd fast float %256, -5.000000e-01
  %260 = fmul fast float %129, 1.600000e-01
  %261 = fmul fast float %260, %259
  %262 = fadd fast float %261, %258
  %263 = tail call fast float @air.fast_fract.f32(float %262) #4
  %264 = fmul fast float %245, 9.200000e-01
  %265 = tail call fast float @air.fast_saturate.f32(float %264) #4
  %266 = tail call fast float @air.mix.f32(float %134, float %263, float %265) #4
  br label %388

267:                                              ; preds = %267, %152
  %268 = phi float [ %233, %152 ], [ %365, %267 ]
  %269 = phi float [ %234, %152 ], [ %382, %267 ]
  %270 = phi float [ 0.000000e+00, %152 ], [ %385, %267 ]
  %271 = phi i32 [ 0, %152 ], [ %386, %267 ]
  %272 = tail call fast float @air.convert.f.f32.s.i32(i32 %271) #4
  %273 = fmul fast float %272, 1.317000e+01
  %274 = fadd fast float %273, %236
  %275 = insertelement <2 x float> undef, float %274, i64 0
  %276 = fadd fast float %272, %237
  %277 = insertelement <2 x float> %275, float %276, i64 1
  %278 = fadd fast <2 x float> %277, <float 1.770000e+01, float 4.100000e+00>
  %279 = shufflevector <2 x float> %278, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %280 = fmul fast <3 x float> %279, splat (float 1.031000e-01)
  %281 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %280, i32 0) #11
  %282 = fadd fast <3 x float> %281, splat (float 3.333000e+01)
  %283 = shufflevector <3 x float> %282, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %284 = tail call fast float @air.dot.v3f32(<3 x float> %281, <3 x float> %283) #4
  %285 = insertelement <3 x float> poison, float %284, i64 0
  %286 = shufflevector <3 x float> %285, <3 x float> poison, <3 x i32> zeroinitializer
  %287 = fadd fast <3 x float> %286, %281
  %288 = extractelement <3 x float> %287, i64 0
  %289 = extractelement <3 x float> %287, i64 1
  %290 = fadd fast float %288, %289
  %291 = extractelement <3 x float> %287, i64 2
  %292 = fmul fast float %290, %291
  %293 = tail call fast float @air.fast_fract.f32(float %292) #4
  %294 = insertelement <2 x float> undef, float %293, i64 0
  %295 = fadd fast <2 x float> %277, <float f0x41133333, float 6.150000e+01>
  %296 = shufflevector <2 x float> %295, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %297 = fmul fast <3 x float> %296, splat (float 1.031000e-01)
  %298 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %297, i32 0) #11
  %299 = fadd fast <3 x float> %298, splat (float 3.333000e+01)
  %300 = shufflevector <3 x float> %299, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %301 = tail call fast float @air.dot.v3f32(<3 x float> %298, <3 x float> %300) #4
  %302 = insertelement <3 x float> poison, float %301, i64 0
  %303 = shufflevector <3 x float> %302, <3 x float> poison, <3 x i32> zeroinitializer
  %304 = fadd fast <3 x float> %303, %298
  %305 = extractelement <3 x float> %304, i64 0
  %306 = extractelement <3 x float> %304, i64 1
  %307 = fadd fast float %305, %306
  %308 = extractelement <3 x float> %304, i64 2
  %309 = fmul fast float %307, %308
  %310 = tail call fast float @air.fast_fract.f32(float %309) #4
  %311 = insertelement <2 x float> %294, float %310, i64 1
  %312 = fmul fast float %272, f0x401998FE
  %313 = fmul fast float %293, 1.700000e+00
  %314 = fadd fast float %312, %238
  %315 = fadd fast float %314, %313
  %316 = tail call fast float @air.mix.f32(float 2.400000e-01, float 3.450000e+00, float %310) #4
  %317 = fmul fast float %316, %162
  %318 = tail call fast float @air.fast_fmax.f32(float %240, float 0.000000e+00) #4
  %319 = fmul fast float %317, %318
  %320 = fmul fast <2 x float> %311, splat (float 4.100000e+01)
  %321 = insertelement <2 x float> poison, float %272, i64 0
  %322 = shufflevector <2 x float> %321, <2 x float> poison, <2 x i32> zeroinitializer
  %323 = fadd fast <2 x float> %320, %322
  %324 = shufflevector <2 x float> %323, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %325 = fmul fast <3 x float> %324, splat (float 1.031000e-01)
  %326 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %325, i32 0) #11
  %327 = fadd fast <3 x float> %326, splat (float 3.333000e+01)
  %328 = shufflevector <3 x float> %327, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %329 = tail call fast float @air.dot.v3f32(<3 x float> %326, <3 x float> %328) #4
  %330 = insertelement <3 x float> poison, float %329, i64 0
  %331 = shufflevector <3 x float> %330, <3 x float> poison, <3 x i32> zeroinitializer
  %332 = fadd fast <3 x float> %331, %326
  %333 = extractelement <3 x float> %332, i64 0
  %334 = extractelement <3 x float> %332, i64 1
  %335 = fadd fast float %333, %334
  %336 = extractelement <3 x float> %332, i64 2
  %337 = fmul fast float %335, %336
  %338 = tail call fast float @air.fast_fract.f32(float %337) #4
  %339 = tail call fast float @air.mix.f32(float 5.500000e-02, float 2.000000e-01, float %338) #4
  %340 = fmul fast float %339, %162
  %341 = tail call fast float @air.fast_cos.f32(float %315) #4
  %342 = insertelement <2 x float> undef, float %341, i64 0
  %343 = tail call fast float @air.fast_sin.f32(float %315) #4
  %344 = insertelement <2 x float> %342, float %343, i64 1
  %345 = insertelement <2 x float> poison, float %319, i64 0
  %346 = fmul fast <2 x float> %345, <float -1.000000e+00, float poison>
  %347 = shufflevector <2 x float> %346, <2 x float> poison, <2 x i32> zeroinitializer
  %348 = fmul fast <2 x float> %347, %344
  %349 = fadd fast <2 x float> %241, %348
  %350 = tail call fast float @air.dot.v2f32(<2 x float> %349, <2 x float> %349) #4
  %351 = tail call fast float @air.fast_sqrt.f32(float %350) #4
  %352 = fmul fast float %340, 3.800000e-01
  %353 = tail call fast float @air.fast_fmax.f32(float %352, float 1.000000e-03) #4
  %354 = fsub fast float %351, %353
  %355 = fsub fast float %340, %353
  %356 = fdiv fast float %354, %355
  %357 = tail call fast float @air.fast_clamp.f32(float %356, float 0.000000e+00, float 1.000000e+00) #4
  %358 = fmul fast float %357, %357
  %359 = fmul fast float %357, 2.000000e+00
  %360 = fsub fast float 3.000000e+00, %359
  %361 = fmul fast float %358, %360
  %362 = fsub fast float 1.000000e+00, %361
  %363 = tail call fast float @air.mix.f32(float 6.800000e-01, float 1.000000e+00, float %293) #4
  %364 = fmul fast float %362, %363
  %365 = tail call fast float @air.fast_fmax.f32(float %268, float %364) #4
  %366 = fmul fast float %340, f0x3F570A3D
  %367 = fmul fast float %340, 7.000000e-02
  %368 = tail call fast float @air.fast_fmax.f32(float 5.500000e-01, float %367) #4
  %369 = fsub fast float %351, %366
  %370 = tail call fast float @air.fast_fabs.f32(float %369) #4
  %371 = fmul fast float %368, 3.500000e-01
  %372 = fsub fast float %370, %371
  %373 = fmul fast float %368, 6.500000e-01
  %374 = fdiv fast float %372, %373
  %375 = tail call fast float @air.fast_clamp.f32(float %374, float 0.000000e+00, float 1.000000e+00) #4
  %376 = fmul fast float %375, %375
  %377 = fmul fast float %375, 2.000000e+00
  %378 = fsub fast float 3.000000e+00, %377
  %379 = fmul fast float %376, %378
  %380 = fsub fast float 1.000000e+00, %379
  %381 = fmul fast float %380, 5.800000e-01
  %382 = tail call fast float @air.fast_fmax.f32(float %269, float %381) #4
  %383 = tail call fast float @air.mix.f32(float 2.500000e-01, float 7.200000e-01, float %293) #4
  %384 = fmul fast float %383, %362
  %385 = tail call fast float @air.fast_fmax.f32(float %270, float %384) #4
  %386 = add nuw nsw i32 %271, 1
  %387 = icmp eq i32 %386, 34
  br i1 %387, label %242, label %267, !llvm.loop !44

388:                                              ; preds = %242, %4
  %389 = phi float [ %248, %242 ], [ %148, %4 ]
  %390 = phi float [ %250, %242 ], [ %139, %4 ]
  %391 = phi float [ %266, %242 ], [ %134, %4 ]
  %392 = phi float [ %246, %242 ], [ %124, %4 ]
  %393 = tail call fast float @air.fast_saturate.f32(float %392) #4
  %394 = tail call fast float @air.fast_saturate.f32(float %390) #4
  %395 = fadd fast float %393, -4.500000e-02
  %396 = fmul fast float %395, f0x40A41A42
  %397 = tail call fast float @air.fast_clamp.f32(float %396, float 0.000000e+00, float 1.000000e+00) #4
  %398 = fmul fast float %397, 2.000000e+00
  %399 = fsub fast float 3.000000e+00, %398
  %400 = fmul fast float %397, %397
  %401 = fmul fast float %400, %389
  %402 = fmul fast float %401, %399
  %403 = tail call fast float @air.fast_saturate.f32(float %402) #4
  %404 = insertelement <4 x float> undef, float %393, i64 0
  %405 = insertelement <4 x float> %404, float %391, i64 1
  %406 = insertelement <4 x float> %405, float %394, i64 2
  %407 = insertelement <4 x float> %406, float %403, i64 3
  ret <4 x float> %407
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_saturate.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #12
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #12
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #12
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %0) unnamed_addr #5 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #4
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #11
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = shufflevector <2 x float> %2, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %9 = fmul fast <3 x float> %8, splat (float 1.031000e-01)
  %10 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %9, i32 0) #11
  %11 = fadd fast <3 x float> %10, splat (float 3.333000e+01)
  %12 = shufflevector <3 x float> %11, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %13 = tail call fast float @air.dot.v3f32(<3 x float> %10, <3 x float> %12) #4
  %14 = insertelement <3 x float> poison, float %13, i64 0
  %15 = shufflevector <3 x float> %14, <3 x float> poison, <3 x i32> zeroinitializer
  %16 = fadd fast <3 x float> %15, %10
  %17 = extractelement <3 x float> %16, i64 0
  %18 = extractelement <3 x float> %16, i64 1
  %19 = fadd fast float %17, %18
  %20 = extractelement <3 x float> %16, i64 2
  %21 = fmul fast float %19, %20
  %22 = tail call fast float @air.fast_fract.f32(float %21) #4
  %23 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %24 = shufflevector <2 x float> %23, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %25 = fmul fast <3 x float> %24, splat (float 1.031000e-01)
  %26 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %25, i32 0) #11
  %27 = fadd fast <3 x float> %26, splat (float 3.333000e+01)
  %28 = shufflevector <3 x float> %27, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %29 = tail call fast float @air.dot.v3f32(<3 x float> %26, <3 x float> %28) #4
  %30 = insertelement <3 x float> poison, float %29, i64 0
  %31 = shufflevector <3 x float> %30, <3 x float> poison, <3 x i32> zeroinitializer
  %32 = fadd fast <3 x float> %31, %26
  %33 = extractelement <3 x float> %32, i64 0
  %34 = extractelement <3 x float> %32, i64 1
  %35 = fadd fast float %33, %34
  %36 = extractelement <3 x float> %32, i64 2
  %37 = fmul fast float %35, %36
  %38 = tail call fast float @air.fast_fract.f32(float %37) #4
  %39 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %40 = shufflevector <2 x float> %39, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %41 = fmul fast <3 x float> %40, splat (float 1.031000e-01)
  %42 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %41, i32 0) #11
  %43 = fadd fast <3 x float> %42, splat (float 3.333000e+01)
  %44 = shufflevector <3 x float> %43, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %45 = tail call fast float @air.dot.v3f32(<3 x float> %42, <3 x float> %44) #4
  %46 = insertelement <3 x float> poison, float %45, i64 0
  %47 = shufflevector <3 x float> %46, <3 x float> poison, <3 x i32> zeroinitializer
  %48 = fadd fast <3 x float> %47, %42
  %49 = extractelement <3 x float> %48, i64 0
  %50 = extractelement <3 x float> %48, i64 1
  %51 = fadd fast float %49, %50
  %52 = extractelement <3 x float> %48, i64 2
  %53 = fmul fast float %51, %52
  %54 = tail call fast float @air.fast_fract.f32(float %53) #4
  %55 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %56 = shufflevector <2 x float> %55, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %57 = fmul fast <3 x float> %56, splat (float 1.031000e-01)
  %58 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %57, i32 0) #11
  %59 = fadd fast <3 x float> %58, splat (float 3.333000e+01)
  %60 = shufflevector <3 x float> %59, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %61 = tail call fast float @air.dot.v3f32(<3 x float> %58, <3 x float> %60) #4
  %62 = insertelement <3 x float> poison, float %61, i64 0
  %63 = shufflevector <3 x float> %62, <3 x float> poison, <3 x i32> zeroinitializer
  %64 = fadd fast <3 x float> %63, %58
  %65 = extractelement <3 x float> %64, i64 0
  %66 = extractelement <3 x float> %64, i64 1
  %67 = fadd fast float %65, %66
  %68 = extractelement <3 x float> %64, i64 2
  %69 = fmul fast float %67, %68
  %70 = tail call fast float @air.fast_fract.f32(float %69) #4
  %71 = extractelement <2 x float> %7, i64 0
  %72 = tail call fast float @air.mix.f32(float %22, float %38, float %71) #4
  %73 = tail call fast float @air.mix.f32(float %54, float %70, float %71) #4
  %74 = extractelement <2 x float> %7, i64 1
  %75 = tail call fast float @air.mix.f32(float %72, float %73, float %74) #4
  ret float %75
}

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
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #7

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_clamp.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #8 = { convergent nounwind willreturn memory(argmem: read) }
attributes #9 = { convergent nobuiltin nounwind "no-builtins" }
attributes #10 = { convergent nobuiltin "no-builtins" }
attributes #11 = { nounwind }
attributes #12 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!24}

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
!15 = !{ptr @psyOil_evolve_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 72, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 72, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PsyOilUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 8, i32 0, !"float2", !"touchUV", i32 8, i32 8, i32 0, !"float2", !"previousTouchUV", i32 16, i32 8, i32 0, !"float2", !"plateSize", i32 24, i32 4, i32 0, !"float", !"time", i32 28, i32 4, i32 0, !"float", !"brushRadius", i32 32, i32 4, i32 0, !"float", !"hue", i32 36, i32 4, i32 0, !"float", !"flow", i32 40, i32 4, i32 0, !"float", !"surfacePull", i32 44, i32 4, i32 0, !"float", !"touchActive", i32 48, i32 4, i32 0, !"float", !"splatter", i32 52, i32 4, i32 0, !"float", !"bubbleContrast", i32 56, i32 4, i32 0, !"float", !"colorDrift", i32 60, i32 4, i32 0, !"float", !"seed", i32 64, i32 4, i32 0, !"float", !"fade"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"oldPlate"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26, !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(psyOil_evolve_fragment)"}
!31 = !{!32}
!32 = distinct !{!32, !30, !"air-alias-scope-textures"}
!33 = !{!34, !35, i64 64}
!34 = !{!"_ZTS14PsyOilUniforms", !26, i64 0, !26, i64 8, !26, i64 16, !35, i64 24, !35, i64 28, !35, i64 32, !35, i64 36, !35, i64 40, !35, i64 44, !35, i64 48, !35, i64 52, !35, i64 56, !35, i64 60, !35, i64 64}
!35 = !{!"float", !26, i64 0}
!36 = !{!34, !35, i64 24}
!37 = !{!34, !35, i64 60}
!38 = !{!34, !35, i64 36}
!39 = !{!34, !35, i64 40}
!40 = !{!34, !35, i64 56}
!41 = !{!34, !35, i64 44}
!42 = !{!34, !35, i64 28}
!43 = !{!34, !35, i64 32}
!44 = distinct !{!44, !45}
!45 = !{!"llvm.loop.mustprogress"}
