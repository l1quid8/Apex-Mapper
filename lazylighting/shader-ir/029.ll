; ModuleID = 'air/029.bc'
source_filename = "liquidDraw_sim_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.liquidDraw_SimUniforms = type { <2 x float>, float, float, float, <2 x float>, float, float, float, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <{ <4 x half>, half }> @liquidDraw_sim_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(72) "air-buffer-no-alias" %4) local_unnamed_addr #0 {
  %6 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 4
  %7 = load <2 x float>, ptr addrspace(2) %6, align 8, !alias.scope !27, !noalias !30
  %8 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %7, <2 x float> splat (float 1.000000e+00)) #7
  %9 = fdiv fast <2 x float> splat (float 1.000000e+00), %8
  %10 = extractelement <2 x float> %7, i64 0
  %11 = extractelement <2 x float> %7, i64 1
  %12 = tail call fast float @air.fast_fmax.f32(float %11, float 1.000000e+00) #7
  %13 = fdiv fast float %10, %12
  %14 = insertelement <2 x float> <float poison, float 1.000000e+00>, float %13, i64 0
  %15 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %16 = extractvalue { <4 x float>, i8 } %15, 0
  %17 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %1, <2 x float> noundef %9) #10
  %18 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %19 = tail call fast fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %3, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %1, <2 x float> noundef %9) #10
  %20 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 9
  %21 = load float, ptr addrspace(2) %20, align 8, !tbaa !32, !alias.scope !27, !noalias !30
  %22 = tail call fast float @air.fast_clamp.f32(float %21, float 0.000000e+00, float 1.000000e+00) #7
  %23 = insertelement <4 x float> poison, float %22, i64 0
  %24 = shufflevector <4 x float> %23, <4 x float> poison, <4 x i32> zeroinitializer
  %25 = tail call fast <4 x float> @air.mix.v4f32(<4 x float> %16, <4 x float> %17, <4 x float> %24) #7
  %26 = extractelement <4 x float> %25, i64 3
  %27 = tail call fast float @air.fast_clamp.f32(float %26, float 0.000000e+00, float 1.000000e+00) #7
  %28 = fmul fast <2 x float> %9, splat (float 5.500000e+00)
  %29 = insertelement <2 x float> %28, float 0.000000e+00, i64 1
  %30 = fsub fast <2 x float> %1, %29
  %31 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %30, <2 x float> noundef %9) #10
  %32 = fadd fast <2 x float> %29, %1
  %33 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %32, <2 x float> noundef %9) #10
  %34 = insertelement <2 x float> %28, float 0.000000e+00, i64 0
  %35 = fsub fast <2 x float> %1, %34
  %36 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %35, <2 x float> noundef %9) #10
  %37 = fadd fast <2 x float> %34, %1
  %38 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %37, <2 x float> noundef %9) #10
  %39 = tail call fast fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %3, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %30, <2 x float> noundef %9) #10
  %40 = tail call fast fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %3, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %32, <2 x float> noundef %9) #10
  %41 = tail call fast fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %3, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %35, <2 x float> noundef %9) #10
  %42 = tail call fast fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %3, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %37, <2 x float> noundef %9) #10
  %43 = extractelement <4 x float> %31, i64 3
  %44 = extractelement <4 x float> %33, i64 3
  %45 = extractelement <4 x float> %36, i64 3
  %46 = extractelement <4 x float> %38, i64 3
  %47 = fsub fast float %43, %44
  %48 = fsub fast float %45, %46
  %49 = insertelement <3 x float> undef, float %47, i64 0
  %50 = insertelement <3 x float> %49, float %48, i64 1
  %51 = fmul fast float %27, %27
  %52 = fadd fast float %51, 1.000000e-03
  %53 = insertelement <3 x float> %50, float %52, i64 2
  %54 = tail call fast float @air.dot.v3f32(<3 x float> %53, <3 x float> %53) #7
  %55 = tail call fast float @air.fast_rsqrt.f32(float %54) #7
  %56 = insertelement <3 x float> poison, float %55, i64 0
  %57 = shufflevector <3 x float> %56, <3 x float> poison, <3 x i32> <i32 0, i32 0, i32 poison>
  %58 = fmul fast <3 x float> %57, %53
  %59 = shufflevector <3 x float> %58, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %60 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 10
  %61 = load float, ptr addrspace(2) %60, align 4, !tbaa !37, !alias.scope !27, !noalias !30
  %62 = tail call fast float @air.fast_fmax.f32(float %61, float 0.000000e+00) #7
  %63 = insertelement <2 x float> poison, float %62, i64 0
  %64 = shufflevector <2 x float> %63, <2 x float> poison, <2 x i32> zeroinitializer
  %65 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %66 = fmul fast <2 x float> %65, splat (float 8.000000e-01)
  %67 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 2
  %68 = load float, ptr addrspace(2) %67, align 4, !tbaa !38, !alias.scope !27, !noalias !30
  %69 = fmul fast float %68, 2.000000e-02
  %70 = insertelement <2 x float> undef, float %69, i64 0
  %71 = fmul fast float %68, -1.700000e-02
  %72 = insertelement <2 x float> %70, float %71, i64 1
  %73 = fadd fast <2 x float> %72, %66
  %74 = tail call fast fastcc float @_Z14liquidDraw_fbmDv2_f(<2 x float> noundef %73) #10
  %75 = fmul fast float %74, f0x41490FD0
  %76 = fmul fast float %68, 2.500000e-01
  %77 = fadd fast float %75, %76
  %78 = tail call fast float @air.fast_cos.f32(float %77) #7
  %79 = insertelement <2 x float> undef, float %78, i64 0
  %80 = tail call fast float @air.fast_sin.f32(float %77) #7
  %81 = insertelement <2 x float> %79, float %80, i64 1
  %82 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 11
  %83 = load float, ptr addrspace(2) %82, align 8, !tbaa !39, !alias.scope !27, !noalias !30
  %84 = tail call fast float @air.fast_fmax.f32(float %83, float 0.000000e+00) #7
  %85 = insertelement <2 x float> poison, float %84, i64 0
  %86 = shufflevector <2 x float> %85, <2 x float> poison, <2 x i32> zeroinitializer
  %87 = fmul fast <2 x float> %86, %81
  %88 = fmul fast <2 x float> %59, %64
  %89 = fsub fast <2 x float> %87, %88
  %90 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 14
  %91 = load float, ptr addrspace(2) %90, align 4, !tbaa !40, !alias.scope !27, !noalias !30
  %92 = tail call fast float @air.fast_clamp.f32(float %91, float 0.000000e+00, float 1.000000e+00) #7
  %93 = tail call fast float @air.mix.f32(float 5.200000e+02, float 9.800000e+02, float %92) #7
  %94 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 6
  %95 = load float, ptr addrspace(2) %94, align 4, !tbaa !41, !alias.scope !27, !noalias !30
  %96 = tail call fast float @air.fast_fmax.f32(float %95, float 0.000000e+00) #7
  %97 = fmul fast float %96, 5.000000e-02
  %98 = fdiv fast float %97, %93
  %99 = insertelement <2 x float> poison, float %98, i64 0
  %100 = shufflevector <2 x float> %99, <2 x float> poison, <2 x i32> zeroinitializer
  %101 = fmul fast <2 x float> %100, %89
  %102 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 3
  %103 = load float, ptr addrspace(2) %102, align 8, !tbaa !42, !alias.scope !27, !noalias !30
  %104 = fmul fast float %103, 6.000000e+01
  %105 = insertelement <2 x float> poison, float %104, i64 0
  %106 = shufflevector <2 x float> %105, <2 x float> poison, <2 x i32> zeroinitializer
  %107 = fmul fast <2 x float> %101, %106
  %108 = fdiv fast <2 x float> %107, %14
  %109 = fadd fast <2 x float> %108, %1
  %110 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %109, <2 x float> noundef %9) #10
  %111 = tail call fast fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %3, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %109, <2 x float> noundef %9) #10
  %112 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 7
  %113 = load float, ptr addrspace(2) %112, align 8, !tbaa !43, !alias.scope !27, !noalias !30
  %114 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 8
  %115 = load float, ptr addrspace(2) %114, align 4, !tbaa !44, !alias.scope !27, !noalias !30
  %116 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 5
  %117 = load float, ptr addrspace(2) %116, align 8, !tbaa !45, !alias.scope !27, !noalias !30
  %118 = fcmp fast ogt float %117, 5.000000e-01
  br i1 %118, label %119, label %143

119:                                              ; preds = %5
  %120 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 0
  %121 = load <2 x float>, ptr addrspace(2) %120, align 8, !tbaa !46, !alias.scope !27, !noalias !30
  %122 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 1
  %123 = load float, ptr addrspace(2) %122, align 8, !tbaa !47, !alias.scope !27, !noalias !30
  %124 = tail call fast float @air.fast_fmax.f32(float %123, float 1.000000e-03) #7
  %125 = fsub fast <2 x float> %1, %121
  %126 = fmul fast <2 x float> %125, %7
  %127 = tail call fast float @air.dot.v2f32(<2 x float> %126, <2 x float> %126) #7
  %128 = tail call fast float @air.fast_sqrt.f32(float %127) #7
  %129 = fmul fast float %124, 1.200000e-01
  %130 = fsub fast float %128, %129
  %131 = fmul fast float %124, f0x3F6147AE
  %132 = fdiv fast float %130, %131
  %133 = tail call fast float @air.fast_clamp.f32(float %132, float 0.000000e+00, float 1.000000e+00) #7
  %134 = fmul fast float %133, %133
  %135 = fmul fast float %133, 2.000000e+00
  %136 = fsub fast float 3.000000e+00, %135
  %137 = fmul fast float %134, %136
  %138 = fsub fast float 1.000000e+00, %137
  %139 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 12
  %140 = load float, ptr addrspace(2) %139, align 4, !tbaa !48, !alias.scope !27, !noalias !30
  %141 = tail call fast float @air.fast_fmax.f32(float %140, float 0.000000e+00) #7
  %142 = fmul fast float %138, %141
  br label %143

143:                                              ; preds = %119, %5
  %144 = phi float [ %142, %119 ], [ 0.000000e+00, %5 ]
  %145 = getelementptr inbounds %struct.liquidDraw_SimUniforms, ptr addrspace(2) %4, i64 0, i32 13
  %146 = load float, ptr addrspace(2) %145, align 8, !tbaa !49, !alias.scope !27, !noalias !30
  %147 = tail call fast float @air.fast_fract.f32(float %146) #7
  %148 = fmul fast float %147, 6.000000e+00
  %149 = tail call fast float @air.fast_floor.f32(float %148) #7
  %150 = tail call i32 @air.convert.s.i32.f.f32(float %149) #7
  %151 = tail call fast float @air.convert.f.f32.s.i32(i32 %150) #7
  %152 = fsub fast float %148, %151
  %153 = fsub fast float 1.000000e+00, %152
  %154 = srem i32 %150, 6
  switch i32 %154, label %165 [
    i32 0, label %155
    i32 1, label %157
    i32 2, label %159
    i32 3, label %161
    i32 4, label %163
  ]

155:                                              ; preds = %143
  %156 = insertelement <3 x float> <float 1.000000e+00, float poison, float 0.000000e+00>, float %152, i64 1
  br label %167

157:                                              ; preds = %143
  %158 = insertelement <3 x float> <float poison, float 1.000000e+00, float 0.000000e+00>, float %153, i64 0
  br label %167

159:                                              ; preds = %143
  %160 = insertelement <3 x float> <float 0.000000e+00, float 1.000000e+00, float poison>, float %152, i64 2
  br label %167

161:                                              ; preds = %143
  %162 = insertelement <3 x float> <float 0.000000e+00, float poison, float 1.000000e+00>, float %153, i64 1
  br label %167

163:                                              ; preds = %143
  %164 = insertelement <3 x float> <float poison, float 0.000000e+00, float 1.000000e+00>, float %152, i64 0
  br label %167

165:                                              ; preds = %143
  %166 = insertelement <3 x float> <float 1.000000e+00, float 0.000000e+00, float poison>, float %153, i64 2
  br label %167

167:                                              ; preds = %165, %163, %161, %159, %157, %155
  %168 = phi <3 x float> [ %166, %165 ], [ %164, %163 ], [ %162, %161 ], [ %160, %159 ], [ %158, %157 ], [ %156, %155 ]
  %169 = tail call fast float @air.fast_clamp.f32(float %144, float 0.000000e+00, float 1.000000e+00) #7
  %170 = shufflevector <4 x float> %110, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %171 = extractelement <4 x float> %110, i64 3
  %172 = fcmp fast ogt float %171, f0x3727C5AC
  %173 = tail call fast float @air.fast_fmax.f32(float %113, float 0.000000e+00) #7
  %174 = fmul fast float %173, %103
  %175 = fsub fast float %171, %174
  %176 = tail call fast float @air.fast_fmax.f32(float %175, float 0.000000e+00) #7
  %177 = fdiv fast float %176, %171
  %178 = select fast i1 %172, float %177, float 0.000000e+00
  %179 = insertelement <3 x float> poison, float %178, i64 0
  %180 = shufflevector <3 x float> %179, <3 x float> poison, <3 x i32> zeroinitializer
  %181 = fmul fast <3 x float> %180, %170
  %182 = shufflevector <3 x float> %181, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %183 = insertelement <4 x float> %182, float %176, i64 3
  %184 = fmul fast <4 x float> %25, splat (float -4.000000e+00)
  %185 = fadd fast <4 x float> %31, %184
  %186 = fadd fast <4 x float> %185, %33
  %187 = fadd fast <4 x float> %186, %36
  %188 = fadd fast <4 x float> %187, %38
  %189 = tail call fast float @air.mix.f32(float 1.000000e-01, float 3.400000e-01, float %92) #7
  %190 = insertelement <4 x float> poison, float %189, i64 0
  %191 = shufflevector <4 x float> %190, <4 x float> poison, <4 x i32> zeroinitializer
  %192 = fmul fast <4 x float> %191, %188
  %193 = tail call fast float @air.fast_fmax.f32(float %115, float 0.000000e+00) #7
  %194 = fmul fast float %193, %103
  %195 = fsub fast float %111, %194
  %196 = tail call fast float @air.fast_fmax.f32(float %195, float 0.000000e+00) #7
  %197 = fmul fast float %176, 6.500000e-01
  %198 = tail call fast float @air.fast_fmax.f32(float %196, float %197) #7
  %199 = fadd fast float %40, %39
  %200 = fadd fast float %199, %41
  %201 = fadd fast float %200, %42
  %202 = extractvalue { <4 x float>, i8 } %18, 0
  %203 = extractelement <4 x float> %202, i64 0
  %204 = tail call fast float @air.mix.f32(float %203, float %19, float %22) #7
  %205 = fmul fast float %204, -4.000000e+00
  %206 = fadd fast float %201, %205
  %207 = fmul fast float %206, %189
  %208 = insertelement <3 x float> poison, float %169, i64 0
  %209 = shufflevector <3 x float> %208, <3 x float> poison, <3 x i32> zeroinitializer
  %210 = fmul fast <3 x float> %209, %168
  %211 = shufflevector <3 x float> %210, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %212 = insertelement <4 x float> %211, float %169, i64 3
  %213 = fadd fast <4 x float> %192, %212
  %214 = fadd fast <4 x float> %213, %183
  %215 = fmul fast float %169, 7.500000e-01
  %216 = fadd fast float %198, %215
  %217 = fadd fast float %216, %207
  %218 = tail call fast float @air.fast_clamp.f32(float %217, float 0.000000e+00, float 1.000000e+00) #7
  %219 = extractelement <4 x float> %214, i64 3
  %220 = tail call fast float @air.fast_clamp.f32(float %219, float 0.000000e+00, float 1.000000e+00) #7
  %221 = shufflevector <4 x float> %214, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %222 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %221, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #7
  %223 = insertelement <3 x float> poison, float %220, i64 0
  %224 = shufflevector <3 x float> %223, <3 x float> poison, <3 x i32> zeroinitializer
  %225 = tail call fast <3 x float> @air.fast_fmin.v3f32(<3 x float> %222, <3 x float> %224) #7
  %226 = shufflevector <3 x float> %225, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %227 = insertelement <4 x float> %226, float %220, i64 3
  %228 = tail call fast float @air.mix.f32(float 8.000000e-02, float 1.800000e-01, float %92) #7
  %229 = insertelement <4 x float> poison, float %228, i64 0
  %230 = shufflevector <4 x float> %229, <4 x float> poison, <4 x i32> zeroinitializer
  %231 = tail call fast <4 x float> @air.mix.v4f32(<4 x float> %227, <4 x float> %17, <4 x float> %230) #7
  %232 = tail call fast float @air.mix.f32(float %218, float %19, float %228) #7
  %233 = extractelement <4 x float> %231, i64 3
  %234 = fmul fast float %233, 5.000000e+01
  %235 = tail call fast float @air.fast_clamp.f32(float %234, float 0.000000e+00, float 1.000000e+00) #7
  %236 = fmul fast float %235, %235
  %237 = fmul fast float %235, 2.000000e+00
  %238 = fsub fast float 3.000000e+00, %237
  %239 = fmul fast float %236, %238
  %240 = insertelement <3 x float> poison, float %239, i64 0
  %241 = shufflevector <3 x float> %240, <3 x float> poison, <3 x i32> zeroinitializer
  %242 = shufflevector <4 x float> %231, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %243 = fmul fast <3 x float> %241, %242
  %244 = shufflevector <3 x float> %243, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %245 = shufflevector <4 x float> %244, <4 x float> %231, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  %246 = tail call fast <4 x half> @air.convert.f.v4f16.f.v4f32(<4 x float> %245) #7
  %247 = fptrunc float %232 to half
  %248 = insertvalue <{ <4 x half>, half }> undef, <4 x half> %246, 0
  %249 = insertvalue <{ <4 x half>, half }> %248, half %247, 1
  ret <{ <4 x half>, half }> %249
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x half> @air.convert.f.v4f16.f.v4f32(<4 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.mix.v4f32(<4 x float>, <4 x float>, <4 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmin.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %0, ptr addrspace(2) %1, <2 x float> noundef %2, <2 x float> noundef %3) unnamed_addr #2 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %2, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = extractelement <4 x float> %6, i64 0
  %8 = fmul fast float %7, 3.600000e-01
  %9 = extractelement <2 x float> %3, i64 1
  %10 = insertelement <2 x float> %3, float 0.000000e+00, i64 0
  %11 = fadd fast <2 x float> %10, %2
  %12 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %11, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %13 = extractvalue { <4 x float>, i8 } %12, 0
  %14 = extractelement <4 x float> %13, i64 0
  %15 = fneg fast float %9
  %16 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %15, i64 1
  %17 = fadd fast <2 x float> %16, %2
  %18 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %17, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %19 = extractvalue { <4 x float>, i8 } %18, 0
  %20 = extractelement <4 x float> %19, i64 0
  %21 = extractelement <2 x float> %3, i64 0
  %22 = shufflevector <2 x float> %3, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %23 = insertelement <2 x float> %22, float 0.000000e+00, i64 1
  %24 = fadd fast <2 x float> %23, %2
  %25 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %24, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %26 = extractvalue { <4 x float>, i8 } %25, 0
  %27 = extractelement <4 x float> %26, i64 0
  %28 = fneg fast float %21
  %29 = insertelement <2 x float> undef, float %28, i64 0
  %30 = insertelement <2 x float> %29, float 0.000000e+00, i64 1
  %31 = fadd fast <2 x float> %30, %2
  %32 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %31, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %33 = extractvalue { <4 x float>, i8 } %32, 0
  %34 = extractelement <4 x float> %33, i64 0
  %35 = fadd fast <2 x float> %3, %2
  %36 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %35, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %37 = extractvalue { <4 x float>, i8 } %36, 0
  %38 = extractelement <4 x float> %37, i64 0
  %39 = insertelement <2 x float> %3, float %28, i64 0
  %40 = fadd fast <2 x float> %39, %2
  %41 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %40, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %42 = extractvalue { <4 x float>, i8 } %41, 0
  %43 = extractelement <4 x float> %42, i64 0
  %44 = insertelement <2 x float> %22, float %15, i64 1
  %45 = fadd fast <2 x float> %44, %2
  %46 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %45, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %47 = extractvalue { <4 x float>, i8 } %46, 0
  %48 = extractelement <4 x float> %47, i64 0
  %49 = insertelement <2 x float> %29, float %15, i64 1
  %50 = fadd fast <2 x float> %49, %2
  %51 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %50, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %52 = extractvalue { <4 x float>, i8 } %51, 0
  %53 = extractelement <4 x float> %52, i64 0
  %54 = fadd fast float %43, %38
  %55 = fadd fast float %54, %48
  %56 = fadd fast float %55, %53
  %57 = fmul fast float %56, 6.000000e-02
  %58 = fadd fast float %20, %14
  %59 = fadd fast float %58, %27
  %60 = fadd fast float %59, %34
  %61 = fmul fast float %60, 1.000000e-01
  %62 = fadd fast float %61, %8
  %63 = fadd fast float %62, %57
  %64 = fmul fast <2 x float> %3, splat (float 1.350000e+00)
  %65 = extractelement <2 x float> %64, i64 1
  %66 = insertelement <2 x float> %64, float 0.000000e+00, i64 0
  %67 = fadd fast <2 x float> %66, %2
  %68 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %67, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %69 = extractvalue { <4 x float>, i8 } %68, 0
  %70 = extractelement <4 x float> %69, i64 0
  %71 = fneg fast float %65
  %72 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %71, i64 1
  %73 = fadd fast <2 x float> %72, %2
  %74 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %73, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %75 = extractvalue { <4 x float>, i8 } %74, 0
  %76 = extractelement <4 x float> %75, i64 0
  %77 = extractelement <2 x float> %64, i64 0
  %78 = shufflevector <2 x float> %64, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %79 = insertelement <2 x float> %78, float 0.000000e+00, i64 1
  %80 = fadd fast <2 x float> %79, %2
  %81 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %80, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %82 = extractvalue { <4 x float>, i8 } %81, 0
  %83 = extractelement <4 x float> %82, i64 0
  %84 = fneg fast float %77
  %85 = insertelement <2 x float> undef, float %84, i64 0
  %86 = insertelement <2 x float> %85, float 0.000000e+00, i64 1
  %87 = fadd fast <2 x float> %86, %2
  %88 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %87, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %89 = extractvalue { <4 x float>, i8 } %88, 0
  %90 = extractelement <4 x float> %89, i64 0
  %91 = fadd fast <2 x float> %64, %2
  %92 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %91, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %93 = extractvalue { <4 x float>, i8 } %92, 0
  %94 = extractelement <4 x float> %93, i64 0
  %95 = insertelement <2 x float> %64, float %84, i64 0
  %96 = fadd fast <2 x float> %95, %2
  %97 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %96, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %98 = extractvalue { <4 x float>, i8 } %97, 0
  %99 = extractelement <4 x float> %98, i64 0
  %100 = insertelement <2 x float> %78, float %71, i64 1
  %101 = fadd fast <2 x float> %100, %2
  %102 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %101, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %103 = extractvalue { <4 x float>, i8 } %102, 0
  %104 = extractelement <4 x float> %103, i64 0
  %105 = insertelement <2 x float> %85, float %71, i64 1
  %106 = fadd fast <2 x float> %105, %2
  %107 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %106, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %108 = extractvalue { <4 x float>, i8 } %107, 0
  %109 = extractelement <4 x float> %108, i64 0
  %110 = fadd fast float %99, %94
  %111 = fadd fast float %110, %104
  %112 = fadd fast float %111, %109
  %113 = fmul fast float %112, 6.000000e-02
  %114 = fadd fast float %76, %70
  %115 = fadd fast float %114, %83
  %116 = fadd fast float %115, %90
  %117 = fmul fast float %116, 1.000000e-01
  %118 = fadd fast float %117, %8
  %119 = fadd fast float %118, %113
  %120 = fmul fast float %63, 5.500000e-01
  %121 = fmul fast float %119, 4.500000e-01
  %122 = fadd fast float %121, %120
  ret float %122
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #3

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %0, ptr addrspace(2) %1, <2 x float> noundef %2, <2 x float> noundef %3) unnamed_addr #2 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %2, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = fmul fast <4 x float> %6, splat (float 3.600000e-01)
  %8 = extractelement <2 x float> %3, i64 1
  %9 = insertelement <2 x float> %3, float 0.000000e+00, i64 0
  %10 = fadd fast <2 x float> %9, %2
  %11 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %10, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %12 = extractvalue { <4 x float>, i8 } %11, 0
  %13 = fneg fast float %8
  %14 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %13, i64 1
  %15 = fadd fast <2 x float> %14, %2
  %16 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %15, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %17 = extractvalue { <4 x float>, i8 } %16, 0
  %18 = extractelement <2 x float> %3, i64 0
  %19 = shufflevector <2 x float> %3, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %20 = insertelement <2 x float> %19, float 0.000000e+00, i64 1
  %21 = fadd fast <2 x float> %20, %2
  %22 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %21, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %23 = extractvalue { <4 x float>, i8 } %22, 0
  %24 = fneg fast float %18
  %25 = insertelement <2 x float> undef, float %24, i64 0
  %26 = insertelement <2 x float> %25, float 0.000000e+00, i64 1
  %27 = fadd fast <2 x float> %26, %2
  %28 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %27, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %29 = extractvalue { <4 x float>, i8 } %28, 0
  %30 = fadd fast <2 x float> %3, %2
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %30, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = insertelement <2 x float> %3, float %24, i64 0
  %34 = fadd fast <2 x float> %33, %2
  %35 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %34, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %36 = extractvalue { <4 x float>, i8 } %35, 0
  %37 = insertelement <2 x float> %19, float %13, i64 1
  %38 = fadd fast <2 x float> %37, %2
  %39 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %38, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %40 = extractvalue { <4 x float>, i8 } %39, 0
  %41 = insertelement <2 x float> %25, float %13, i64 1
  %42 = fadd fast <2 x float> %41, %2
  %43 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %42, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %44 = extractvalue { <4 x float>, i8 } %43, 0
  %45 = fadd fast <4 x float> %36, %32
  %46 = fadd fast <4 x float> %45, %40
  %47 = fadd fast <4 x float> %46, %44
  %48 = fmul fast <4 x float> %47, splat (float 6.000000e-02)
  %49 = fadd fast <4 x float> %17, %12
  %50 = fadd fast <4 x float> %49, %23
  %51 = fadd fast <4 x float> %50, %29
  %52 = fmul fast <4 x float> %51, splat (float 1.000000e-01)
  %53 = fadd fast <4 x float> %52, %7
  %54 = fadd fast <4 x float> %53, %48
  %55 = fmul fast <2 x float> %3, splat (float 1.350000e+00)
  %56 = extractelement <2 x float> %55, i64 1
  %57 = insertelement <2 x float> %55, float 0.000000e+00, i64 0
  %58 = fadd fast <2 x float> %57, %2
  %59 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %58, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %60 = extractvalue { <4 x float>, i8 } %59, 0
  %61 = fneg fast float %56
  %62 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %61, i64 1
  %63 = fadd fast <2 x float> %62, %2
  %64 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %63, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %65 = extractvalue { <4 x float>, i8 } %64, 0
  %66 = extractelement <2 x float> %55, i64 0
  %67 = shufflevector <2 x float> %55, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %68 = insertelement <2 x float> %67, float 0.000000e+00, i64 1
  %69 = fadd fast <2 x float> %68, %2
  %70 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %69, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %71 = extractvalue { <4 x float>, i8 } %70, 0
  %72 = fneg fast float %66
  %73 = insertelement <2 x float> undef, float %72, i64 0
  %74 = insertelement <2 x float> %73, float 0.000000e+00, i64 1
  %75 = fadd fast <2 x float> %74, %2
  %76 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %75, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %77 = extractvalue { <4 x float>, i8 } %76, 0
  %78 = fadd fast <2 x float> %55, %2
  %79 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %78, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %80 = extractvalue { <4 x float>, i8 } %79, 0
  %81 = insertelement <2 x float> %55, float %72, i64 0
  %82 = fadd fast <2 x float> %81, %2
  %83 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %82, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %84 = extractvalue { <4 x float>, i8 } %83, 0
  %85 = insertelement <2 x float> %67, float %61, i64 1
  %86 = fadd fast <2 x float> %85, %2
  %87 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %86, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %88 = extractvalue { <4 x float>, i8 } %87, 0
  %89 = insertelement <2 x float> %73, float %61, i64 1
  %90 = fadd fast <2 x float> %89, %2
  %91 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %90, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %92 = extractvalue { <4 x float>, i8 } %91, 0
  %93 = fadd fast <4 x float> %84, %80
  %94 = fadd fast <4 x float> %93, %88
  %95 = fadd fast <4 x float> %94, %92
  %96 = fmul fast <4 x float> %95, splat (float 6.000000e-02)
  %97 = fadd fast <4 x float> %65, %60
  %98 = fadd fast <4 x float> %97, %71
  %99 = fadd fast <4 x float> %98, %77
  %100 = fmul fast <4 x float> %99, splat (float 1.000000e-01)
  %101 = fadd fast <4 x float> %100, %7
  %102 = fadd fast <4 x float> %101, %96
  %103 = fmul fast <4 x float> %54, splat (float 5.500000e-01)
  %104 = fmul fast <4 x float> %102, splat (float 4.500000e-01)
  %105 = fadd fast <4 x float> %104, %103
  ret <4 x float> %105
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_Z14liquidDraw_fbmDv2_f(<2 x float> noundef %0) unnamed_addr #4 {
  br label %3

2:                                                ; preds = %3
  ret float %83

3:                                                ; preds = %3, %1
  %4 = phi i32 [ 0, %1 ], [ %86, %3 ]
  %5 = phi float [ 5.000000e-01, %1 ], [ %85, %3 ]
  %6 = phi float [ 0.000000e+00, %1 ], [ %83, %3 ]
  %7 = phi <2 x float> [ %0, %1 ], [ %84, %3 ]
  %8 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %7) #7
  %9 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %7, i32 0) #11
  %10 = shufflevector <2 x float> %8, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %11 = fmul fast <3 x float> %10, splat (float 1.031000e-01)
  %12 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %11, i32 0) #11
  %13 = fadd fast <3 x float> %12, splat (float 3.333000e+01)
  %14 = shufflevector <3 x float> %13, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %15 = tail call fast float @air.dot.v3f32(<3 x float> %12, <3 x float> %14) #7
  %16 = insertelement <3 x float> poison, float %15, i64 0
  %17 = shufflevector <3 x float> %16, <3 x float> poison, <3 x i32> zeroinitializer
  %18 = fadd fast <3 x float> %17, %12
  %19 = extractelement <3 x float> %18, i64 0
  %20 = extractelement <3 x float> %18, i64 1
  %21 = fadd fast float %19, %20
  %22 = extractelement <3 x float> %18, i64 2
  %23 = fmul fast float %21, %22
  %24 = tail call fast float @air.fast_fract.f32(float %23) #7
  %25 = fadd fast <2 x float> %8, <float 1.000000e+00, float 0.000000e+00>
  %26 = shufflevector <2 x float> %25, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %27 = fmul fast <3 x float> %26, splat (float 1.031000e-01)
  %28 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %27, i32 0) #11
  %29 = fadd fast <3 x float> %28, splat (float 3.333000e+01)
  %30 = shufflevector <3 x float> %29, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %31 = tail call fast float @air.dot.v3f32(<3 x float> %28, <3 x float> %30) #7
  %32 = insertelement <3 x float> poison, float %31, i64 0
  %33 = shufflevector <3 x float> %32, <3 x float> poison, <3 x i32> zeroinitializer
  %34 = fadd fast <3 x float> %33, %28
  %35 = extractelement <3 x float> %34, i64 0
  %36 = extractelement <3 x float> %34, i64 1
  %37 = fadd fast float %35, %36
  %38 = extractelement <3 x float> %34, i64 2
  %39 = fmul fast float %37, %38
  %40 = tail call fast float @air.fast_fract.f32(float %39) #7
  %41 = fadd fast <2 x float> %8, <float 0.000000e+00, float 1.000000e+00>
  %42 = shufflevector <2 x float> %41, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %43 = fmul fast <3 x float> %42, splat (float 1.031000e-01)
  %44 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %43, i32 0) #11
  %45 = fadd fast <3 x float> %44, splat (float 3.333000e+01)
  %46 = shufflevector <3 x float> %45, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %47 = tail call fast float @air.dot.v3f32(<3 x float> %44, <3 x float> %46) #7
  %48 = insertelement <3 x float> poison, float %47, i64 0
  %49 = shufflevector <3 x float> %48, <3 x float> poison, <3 x i32> zeroinitializer
  %50 = fadd fast <3 x float> %49, %44
  %51 = extractelement <3 x float> %50, i64 0
  %52 = extractelement <3 x float> %50, i64 1
  %53 = fadd fast float %51, %52
  %54 = extractelement <3 x float> %50, i64 2
  %55 = fmul fast float %53, %54
  %56 = tail call fast float @air.fast_fract.f32(float %55) #7
  %57 = fadd fast <2 x float> %8, splat (float 1.000000e+00)
  %58 = shufflevector <2 x float> %57, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %59 = fmul fast <3 x float> %58, splat (float 1.031000e-01)
  %60 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %59, i32 0) #11
  %61 = fadd fast <3 x float> %60, splat (float 3.333000e+01)
  %62 = shufflevector <3 x float> %61, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %63 = tail call fast float @air.dot.v3f32(<3 x float> %60, <3 x float> %62) #7
  %64 = insertelement <3 x float> poison, float %63, i64 0
  %65 = shufflevector <3 x float> %64, <3 x float> poison, <3 x i32> zeroinitializer
  %66 = fadd fast <3 x float> %65, %60
  %67 = extractelement <3 x float> %66, i64 0
  %68 = extractelement <3 x float> %66, i64 1
  %69 = fadd fast float %67, %68
  %70 = extractelement <3 x float> %66, i64 2
  %71 = fmul fast float %69, %70
  %72 = tail call fast float @air.fast_fract.f32(float %71) #7
  %73 = fmul fast <2 x float> %9, %9
  %74 = fmul fast <2 x float> %9, splat (float 2.000000e+00)
  %75 = fsub fast <2 x float> splat (float 3.000000e+00), %74
  %76 = fmul fast <2 x float> %73, %75
  %77 = extractelement <2 x float> %76, i64 0
  %78 = tail call fast float @air.mix.f32(float %24, float %40, float %77) #7
  %79 = tail call fast float @air.mix.f32(float %56, float %72, float %77) #7
  %80 = extractelement <2 x float> %76, i64 1
  %81 = tail call fast float @air.mix.f32(float %78, float %79, float %80) #7
  %82 = fmul fast float %81, %5
  %83 = fadd fast float %82, %6
  %84 = fmul fast <2 x float> %7, splat (float 2.030000e+00)
  %85 = fmul fast float %5, 5.000000e-01
  %86 = add nuw nsw i32 %4, 1
  %87 = icmp eq i32 %86, 3
  br i1 %87, label %2, label %3, !llvm.loop !50
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #5 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #5 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #6 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #12
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #7

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #6 {
  %2 = tail call float @air.floor.f32(float %0) #12
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #7

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #6 {
  %2 = tail call float @air.fast_fract.f32(float %0) #12
  ret float %2
}

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #8 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #8 align 2 {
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
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #4 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #5 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { nounwind willreturn memory(none) }
attributes #8 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #9 = { convergent nounwind willreturn memory(argmem: read) }
attributes #10 = { convergent nobuiltin "no-builtins" }
attributes #11 = { nounwind }
attributes #12 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!26}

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
!15 = !{ptr @liquidDraw_sim_fragment, !16, !19}
!16 = !{!17, !18}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4", !"air.arg_name", !"state"}
!18 = !{!"air.render_target", i32 1, i32 0, !"air.arg_type_name", !"half", !"air.arg_name", !"glow"}
!19 = !{!20, !21, !22, !23, !24}
!20 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!21 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!22 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"prevState"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"prevGlow"}
!24 = !{i32 4, !"air.buffer", !"air.buffer_size", i32 72, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !25, !"air.arg_type_size", i32 72, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"liquidDraw_SimUniforms", !"air.arg_name", !"u"}
!25 = !{i32 0, i32 8, i32 0, !"float2", !"touchUV", i32 8, i32 4, i32 0, !"float", !"sizePx", i32 12, i32 4, i32 0, !"float", !"time", i32 16, i32 4, i32 0, !"float", !"dt", i32 24, i32 8, i32 0, !"float2", !"dstSize", i32 32, i32 4, i32 0, !"float", !"isTouchDown", i32 36, i32 4, i32 0, !"float", !"flowSpeedPx", i32 40, i32 4, i32 0, !"float", !"fadePerSec", i32 44, i32 4, i32 0, !"float", !"afterFadePerSec", i32 48, i32 4, i32 0, !"float", !"diffusion", i32 52, i32 4, i32 0, !"float", !"pushStrength", i32 56, i32 4, i32 0, !"float", !"turbulence", i32 60, i32 4, i32 0, !"float", !"injectStrength", i32 64, i32 4, i32 0, !"float", !"drawHue", i32 68, i32 4, i32 0, !"float", !"viscosity"}
!26 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!27 = !{!28}
!28 = distinct !{!28, !29, !"air-alias-scope-arg(4)"}
!29 = distinct !{!29, !"air-alias-scopes(liquidDraw_sim_fragment)"}
!30 = !{!31}
!31 = distinct !{!31, !29, !"air-alias-scope-textures"}
!32 = !{!33, !36, i64 48}
!33 = !{!"_ZTS22liquidDraw_SimUniforms", !34, i64 0, !36, i64 8, !36, i64 12, !36, i64 16, !34, i64 24, !36, i64 32, !36, i64 36, !36, i64 40, !36, i64 44, !36, i64 48, !36, i64 52, !36, i64 56, !36, i64 60, !36, i64 64, !36, i64 68}
!34 = !{!"omnipotent char", !35, i64 0}
!35 = !{!"Simple C++ TBAA"}
!36 = !{!"float", !34, i64 0}
!37 = !{!33, !36, i64 52}
!38 = !{!33, !36, i64 12}
!39 = !{!33, !36, i64 56}
!40 = !{!33, !36, i64 68}
!41 = !{!33, !36, i64 36}
!42 = !{!33, !36, i64 16}
!43 = !{!33, !36, i64 40}
!44 = !{!33, !36, i64 44}
!45 = !{!33, !36, i64 32}
!46 = !{!34, !34, i64 0}
!47 = !{!33, !36, i64 8}
!48 = !{!33, !36, i64 60}
!49 = !{!33, !36, i64 64}
!50 = distinct !{!50, !51}
!51 = !{!"llvm.loop.mustprogress"}
