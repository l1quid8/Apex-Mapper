; ModuleID = 'air/030.bc'
source_filename = "liquidDraw_display_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.liquidDraw_DisplayUniforms = type { <2 x float>, float, float, float, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @liquidDraw_display_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %4) local_unnamed_addr #0 {
  %6 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 0
  %7 = load <2 x float>, ptr addrspace(2) %6, align 8, !tbaa !26, !alias.scope !29, !noalias !32
  %8 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %7, <2 x float> splat (float 1.000000e+00)) #4
  %9 = fdiv fast <2 x float> splat (float 1.000000e+00), %8
  %10 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %1, <2 x float> noundef %9) #7
  %11 = tail call fast fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %3, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %1, <2 x float> noundef %9) #7
  %12 = extractelement <4 x float> %10, i64 3
  %13 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #4
  %14 = fcmp fast ogt float %13, f0x3727C5AC
  br i1 %14, label %15, label %21

15:                                               ; preds = %5
  %16 = shufflevector <4 x float> %10, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %17 = insertelement <3 x float> poison, float %13, i64 0
  %18 = shufflevector <3 x float> %17, <3 x float> poison, <3 x i32> zeroinitializer
  %19 = fdiv fast <3 x float> %16, %18
  %20 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %19, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  br label %21

21:                                               ; preds = %15, %5
  %22 = phi fast <3 x float> [ %20, %15 ], [ zeroinitializer, %5 ]
  %23 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 1
  %24 = load float, ptr addrspace(2) %23, align 8, !tbaa !34, !alias.scope !29, !noalias !32
  %25 = tail call fast float @air.fast_fract.f32(float %24) #4
  %26 = fmul fast float %25, 6.000000e+00
  %27 = tail call fast float @air.fast_floor.f32(float %26) #4
  %28 = tail call i32 @air.convert.s.i32.f.f32(float %27) #4
  %29 = tail call fast float @air.convert.f.f32.s.i32(i32 %28) #4
  %30 = fsub fast float %26, %29
  %31 = fsub fast float 1.000000e+00, %30
  %32 = srem i32 %28, 6
  switch i32 %32, label %43 [
    i32 0, label %33
    i32 1, label %35
    i32 2, label %37
    i32 3, label %39
    i32 4, label %41
  ]

33:                                               ; preds = %21
  %34 = insertelement <3 x float> <float 1.000000e+00, float poison, float 0.000000e+00>, float %30, i64 1
  br label %45

35:                                               ; preds = %21
  %36 = insertelement <3 x float> <float poison, float 1.000000e+00, float 0.000000e+00>, float %31, i64 0
  br label %45

37:                                               ; preds = %21
  %38 = insertelement <3 x float> <float 0.000000e+00, float 1.000000e+00, float poison>, float %30, i64 2
  br label %45

39:                                               ; preds = %21
  %40 = insertelement <3 x float> <float 0.000000e+00, float poison, float 1.000000e+00>, float %31, i64 1
  br label %45

41:                                               ; preds = %21
  %42 = insertelement <3 x float> <float poison, float 0.000000e+00, float 1.000000e+00>, float %30, i64 0
  br label %45

43:                                               ; preds = %21
  %44 = insertelement <3 x float> <float 1.000000e+00, float 0.000000e+00, float poison>, float %31, i64 2
  br label %45

45:                                               ; preds = %43, %41, %39, %37, %35, %33
  %46 = phi <3 x float> [ %44, %43 ], [ %42, %41 ], [ %40, %39 ], [ %38, %37 ], [ %36, %35 ], [ %34, %33 ]
  %47 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %48 = fmul fast <2 x float> %9, splat (float 5.500000e+00)
  %49 = insertelement <2 x float> %48, float 0.000000e+00, i64 1
  %50 = fsub fast <2 x float> %1, %49
  %51 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %50, <2 x float> noundef %9) #7
  %52 = extractelement <4 x float> %51, i64 3
  %53 = fadd fast <2 x float> %49, %1
  %54 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %53, <2 x float> noundef %9) #7
  %55 = extractelement <4 x float> %54, i64 3
  %56 = insertelement <2 x float> %48, float 0.000000e+00, i64 0
  %57 = fsub fast <2 x float> %1, %56
  %58 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %57, <2 x float> noundef %9) #7
  %59 = extractelement <4 x float> %58, i64 3
  %60 = fadd fast <2 x float> %56, %1
  %61 = tail call fast fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %2, ptr addrspace(2) @__air_sampler_state, <2 x float> noundef %60, <2 x float> noundef %9) #7
  %62 = extractelement <4 x float> %61, i64 3
  %63 = fsub fast float %52, %55
  %64 = fsub fast float %59, %62
  %65 = insertelement <3 x float> undef, float %63, i64 0
  %66 = insertelement <3 x float> %65, float %64, i64 1
  %67 = fmul fast float %13, %13
  %68 = fadd fast float %67, 2.000000e-02
  %69 = insertelement <3 x float> %66, float %68, i64 2
  %70 = tail call fast float @air.dot.v3f32(<3 x float> %69, <3 x float> %69) #4
  %71 = tail call fast float @air.fast_rsqrt.f32(float %70) #4
  %72 = insertelement <3 x float> poison, float %71, i64 0
  %73 = shufflevector <3 x float> %72, <3 x float> poison, <3 x i32> zeroinitializer
  %74 = fmul fast <3 x float> %69, %73
  %75 = tail call fast float @air.dot.v3f32(<3 x float> <float 0.000000e+00, float 7.500000e-01, float 2.200000e+00>, <3 x float> <float 0.000000e+00, float 7.500000e-01, float 2.200000e+00>) #4
  %76 = tail call fast float @air.fast_rsqrt.f32(float %75) #4
  %77 = insertelement <3 x float> poison, float %76, i64 0
  %78 = shufflevector <3 x float> %77, <3 x float> poison, <3 x i32> zeroinitializer
  %79 = fmul fast <3 x float> %78, <float 0.000000e+00, float 7.500000e-01, float 2.200000e+00>
  %80 = tail call fast float @air.dot.v3f32(<3 x float> %74, <3 x float> <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>) #4
  %81 = tail call fast float @air.fast_fabs.f32(float %80) #4
  %82 = fsub fast float 1.000000e+00, %81
  %83 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 8
  %84 = load float, ptr addrspace(2) %83, align 4, !tbaa !37, !alias.scope !29, !noalias !32
  %85 = tail call fast float @air.fast_clamp.f32(float %84, float 5.000000e+00, float 6.000000e+01) #4
  %86 = tail call fast float @air.dot.v3f32(<3 x float> %74, <3 x float> %79) #4
  %87 = fmul fast float %86, 5.000000e-01
  %88 = fadd fast float %87, 5.000000e-01
  %89 = tail call fast float @air.fast_clamp.f32(float %88, float 0.000000e+00, float 1.000000e+00) #4
  %90 = tail call fast float @air.fast_pow.f32(float %89, float %85) #4
  %91 = tail call fast float @air.fast_fmax.f32(float %13, float %47) #4
  %92 = fadd fast float %13, -3.000000e-02
  %93 = fmul fast float %92, f0x406D097B
  %94 = tail call fast float @air.fast_clamp.f32(float %93, float 0.000000e+00, float 1.000000e+00) #4
  %95 = fmul fast float %94, %94
  %96 = fmul fast float %94, 2.000000e+00
  %97 = fsub fast float 3.000000e+00, %96
  %98 = fmul fast float %95, %97
  %99 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 6
  %100 = load float, ptr addrspace(2) %99, align 4, !tbaa !38, !alias.scope !29, !noalias !32
  %101 = tail call fast float @air.fast_clamp.f32(float %100, float 0.000000e+00, float 1.000000e+00) #4
  %102 = tail call fast float @air.mix.f32(float 4.000000e-02, float 2.800000e-01, float %101) #4
  %103 = fadd fast float %91, -1.000000e-01
  %104 = fadd fast float %103, %102
  %105 = fdiv fast float %104, %102
  %106 = tail call fast float @air.fast_clamp.f32(float %105, float 0.000000e+00, float 1.000000e+00) #4
  %107 = fmul fast float %106, %106
  %108 = fmul fast float %106, 2.000000e+00
  %109 = fsub fast float 3.000000e+00, %108
  %110 = fmul fast float %107, %109
  %111 = fdiv fast float %103, %102
  %112 = tail call fast float @air.fast_clamp.f32(float %111, float 0.000000e+00, float 1.000000e+00) #4
  %113 = fmul fast float %112, %112
  %114 = fmul fast float %112, 2.000000e+00
  %115 = fsub fast float 3.000000e+00, %114
  %116 = fmul fast float %113, %115
  %117 = fsub fast float 1.000000e+00, %116
  %118 = fmul fast float %110, %117
  %119 = insertelement <3 x float> poison, float %98, i64 0
  %120 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 3
  %121 = load float, ptr addrspace(2) %120, align 8, !tbaa !39, !alias.scope !29, !noalias !32
  %122 = tail call fast float @air.fast_clamp.f32(float %121, float 0.000000e+00, float 3.000000e+00) #4
  %123 = insertelement <3 x float> poison, float %122, i64 0
  %124 = fmul fast <3 x float> %123, %119
  %125 = insertelement <3 x float> poison, float %118, i64 0
  %126 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 4
  %127 = load float, ptr addrspace(2) %126, align 4, !tbaa !40, !alias.scope !29, !noalias !32
  %128 = tail call fast float @air.fast_clamp.f32(float %127, float 0.000000e+00, float 3.000000e+00) #4
  %129 = insertelement <3 x float> poison, float %128, i64 0
  %130 = fmul fast <3 x float> %125, %129
  %131 = fadd fast float %47, f0xBC23D70A
  %132 = fmul fast float %131, f0x40A86BCA
  %133 = tail call fast float @air.fast_clamp.f32(float %132, float 0.000000e+00, float 1.000000e+00) #4
  %134 = fmul fast float %133, %133
  %135 = fmul fast float %133, 2.000000e+00
  %136 = fsub fast float 3.000000e+00, %135
  %137 = fmul fast float %134, %136
  %138 = insertelement <3 x float> poison, float %137, i64 0
  %139 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 5
  %140 = load float, ptr addrspace(2) %139, align 8, !tbaa !41, !alias.scope !29, !noalias !32
  %141 = tail call fast float @air.fast_clamp.f32(float %140, float 0.000000e+00, float 3.000000e+00) #4
  %142 = insertelement <3 x float> poison, float %141, i64 0
  %143 = fmul fast <3 x float> %138, %142
  %144 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 9
  %145 = load float, ptr addrspace(2) %144, align 8, !tbaa !42, !alias.scope !29, !noalias !32
  %146 = tail call fast float @air.fast_clamp.f32(float %145, float 0.000000e+00, float 2.000000e+00) #4
  %147 = fmul fast float %146, %82
  %148 = insertelement <3 x float> poison, float %147, i64 0
  %149 = fadd fast float %90, -2.000000e-01
  %150 = fmul fast float %149, 1.250000e+00
  %151 = tail call fast float @air.fast_clamp.f32(float %150, float 0.000000e+00, float 1.000000e+00) #4
  %152 = fmul fast float %151, %151
  %153 = fmul fast float %151, 2.000000e+00
  %154 = fsub fast float 3.000000e+00, %153
  %155 = fmul fast float %152, %154
  %156 = insertelement <3 x float> poison, float %155, i64 0
  %157 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 7
  %158 = load float, ptr addrspace(2) %157, align 8, !tbaa !43, !alias.scope !29, !noalias !32
  %159 = tail call fast float @air.fast_clamp.f32(float %158, float 0.000000e+00, float 3.000000e+00) #4
  %160 = insertelement <3 x float> poison, float %159, i64 0
  %161 = fmul fast <3 x float> %156, %160
  %162 = shufflevector <3 x float> %161, <3 x float> poison, <3 x i32> zeroinitializer
  %163 = fmul fast <2 x float> %7, %1
  %164 = fmul fast float %24, 1.000000e+02
  %165 = insertelement <2 x float> poison, float %164, i64 0
  %166 = shufflevector <2 x float> %165, <2 x float> poison, <2 x i32> zeroinitializer
  %167 = fadd fast <2 x float> %166, %163
  %168 = shufflevector <2 x float> %167, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %169 = fmul fast <3 x float> %168, splat (float 1.031000e-01)
  %170 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %169, i32 0) #8
  %171 = fadd fast <3 x float> %170, splat (float 3.333000e+01)
  %172 = shufflevector <3 x float> %171, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %173 = tail call fast float @air.dot.v3f32(<3 x float> %170, <3 x float> %172) #4
  %174 = insertelement <3 x float> poison, float %173, i64 0
  %175 = shufflevector <3 x float> %174, <3 x float> poison, <3 x i32> zeroinitializer
  %176 = fadd fast <3 x float> %175, %170
  %177 = extractelement <3 x float> %176, i64 0
  %178 = extractelement <3 x float> %176, i64 1
  %179 = fadd fast float %177, %178
  %180 = extractelement <3 x float> %176, i64 2
  %181 = fmul fast float %179, %180
  %182 = tail call fast float @air.fast_fract.f32(float %181) #4
  %183 = fadd fast float %182, -5.000000e-01
  %184 = fmul fast float %183, f0x3C23D70A
  %185 = insertelement <3 x float> poison, float %184, i64 0
  %186 = shufflevector <3 x float> %185, <3 x float> poison, <3 x i32> zeroinitializer
  %187 = fadd fast <3 x float> %143, %130
  %188 = shufflevector <3 x float> %187, <3 x float> poison, <3 x i32> zeroinitializer
  %189 = fmul fast <3 x float> %188, %46
  %190 = fadd fast <3 x float> %148, %124
  %191 = shufflevector <3 x float> %190, <3 x float> poison, <3 x i32> zeroinitializer
  %192 = fmul fast <3 x float> %191, %22
  %193 = fadd fast <3 x float> %192, %189
  %194 = fadd fast <3 x float> %193, %162
  %195 = fadd fast <3 x float> %194, %186
  %196 = fadd fast float %91, f0xBC23D70A
  %197 = fmul fast float %196, f0x41649249
  %198 = tail call fast float @air.fast_clamp.f32(float %197, float 0.000000e+00, float 1.000000e+00) #4
  %199 = fmul fast float %198, %198
  %200 = fmul fast float %198, 2.000000e+00
  %201 = fsub fast float 3.000000e+00, %200
  %202 = fmul fast float %199, %201
  %203 = insertelement <3 x float> poison, float %202, i64 0
  %204 = shufflevector <3 x float> %203, <3 x float> poison, <3 x i32> zeroinitializer
  %205 = fmul fast <3 x float> %204, %195
  %206 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %205, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %207 = getelementptr inbounds %struct.liquidDraw_DisplayUniforms, ptr addrspace(2) %4, i64 0, i32 10
  %208 = load float, ptr addrspace(2) %207, align 4, !tbaa !44, !alias.scope !29, !noalias !32
  %209 = tail call fast float @air.fast_clamp.f32(float %208, float 8.000000e-01, float 2.200000e+00) #4
  %210 = fdiv fast float 1.000000e+00, %209
  %211 = insertelement <3 x float> poison, float %210, i64 0
  %212 = shufflevector <3 x float> %211, <3 x float> poison, <3 x i32> zeroinitializer
  %213 = tail call fast <3 x float> @air.fast_pow.v3f32(<3 x float> %206, <3 x float> %212) #4
  %214 = shufflevector <3 x float> %213, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %215 = insertelement <4 x float> %214, float 1.000000e+00, i64 3
  ret <4 x float> %215
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_pow.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_Z21liquidDraw_soft_stateN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %0, ptr addrspace(2) %1, <2 x float> noundef %2, <2 x float> noundef %3) unnamed_addr #5 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %2, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = fmul fast <4 x float> %6, splat (float 3.600000e-01)
  %8 = extractelement <2 x float> %3, i64 1
  %9 = insertelement <2 x float> %3, float 0.000000e+00, i64 0
  %10 = fadd fast <2 x float> %9, %2
  %11 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %10, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %12 = extractvalue { <4 x float>, i8 } %11, 0
  %13 = fneg fast float %8
  %14 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %13, i64 1
  %15 = fadd fast <2 x float> %14, %2
  %16 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %15, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %17 = extractvalue { <4 x float>, i8 } %16, 0
  %18 = extractelement <2 x float> %3, i64 0
  %19 = shufflevector <2 x float> %3, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %20 = insertelement <2 x float> %19, float 0.000000e+00, i64 1
  %21 = fadd fast <2 x float> %20, %2
  %22 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %21, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %23 = extractvalue { <4 x float>, i8 } %22, 0
  %24 = fneg fast float %18
  %25 = insertelement <2 x float> undef, float %24, i64 0
  %26 = insertelement <2 x float> %25, float 0.000000e+00, i64 1
  %27 = fadd fast <2 x float> %26, %2
  %28 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %27, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %29 = extractvalue { <4 x float>, i8 } %28, 0
  %30 = fadd fast <2 x float> %3, %2
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %30, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = insertelement <2 x float> %3, float %24, i64 0
  %34 = fadd fast <2 x float> %33, %2
  %35 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %34, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %36 = extractvalue { <4 x float>, i8 } %35, 0
  %37 = insertelement <2 x float> %19, float %13, i64 1
  %38 = fadd fast <2 x float> %37, %2
  %39 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %38, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %40 = extractvalue { <4 x float>, i8 } %39, 0
  %41 = insertelement <2 x float> %25, float %13, i64 1
  %42 = fadd fast <2 x float> %41, %2
  %43 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %42, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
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
  %59 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %58, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %60 = extractvalue { <4 x float>, i8 } %59, 0
  %61 = fneg fast float %56
  %62 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %61, i64 1
  %63 = fadd fast <2 x float> %62, %2
  %64 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %63, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %65 = extractvalue { <4 x float>, i8 } %64, 0
  %66 = extractelement <2 x float> %55, i64 0
  %67 = shufflevector <2 x float> %55, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %68 = insertelement <2 x float> %67, float 0.000000e+00, i64 1
  %69 = fadd fast <2 x float> %68, %2
  %70 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %69, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %71 = extractvalue { <4 x float>, i8 } %70, 0
  %72 = fneg fast float %66
  %73 = insertelement <2 x float> undef, float %72, i64 0
  %74 = insertelement <2 x float> %73, float 0.000000e+00, i64 1
  %75 = fadd fast <2 x float> %74, %2
  %76 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %75, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %77 = extractvalue { <4 x float>, i8 } %76, 0
  %78 = fadd fast <2 x float> %55, %2
  %79 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %78, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %80 = extractvalue { <4 x float>, i8 } %79, 0
  %81 = insertelement <2 x float> %55, float %72, i64 0
  %82 = fadd fast <2 x float> %81, %2
  %83 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %82, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %84 = extractvalue { <4 x float>, i8 } %83, 0
  %85 = insertelement <2 x float> %67, float %61, i64 1
  %86 = fadd fast <2 x float> %85, %2
  %87 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %86, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %88 = extractvalue { <4 x float>, i8 } %87, 0
  %89 = insertelement <2 x float> %73, float %61, i64 1
  %90 = fadd fast <2 x float> %89, %2
  %91 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %90, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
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

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_Z20liquidDraw_soft_glowN5metal9texture2dIfLNS_6accessE0EvEENS_7samplerEDv2_fS4_(ptr addrspace(1) %0, ptr addrspace(2) %1, <2 x float> noundef %2, <2 x float> noundef %3) unnamed_addr #5 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %2, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = extractelement <4 x float> %6, i64 0
  %8 = fmul fast float %7, 3.600000e-01
  %9 = extractelement <2 x float> %3, i64 1
  %10 = insertelement <2 x float> %3, float 0.000000e+00, i64 0
  %11 = fadd fast <2 x float> %10, %2
  %12 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %11, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %13 = extractvalue { <4 x float>, i8 } %12, 0
  %14 = extractelement <4 x float> %13, i64 0
  %15 = fneg fast float %9
  %16 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %15, i64 1
  %17 = fadd fast <2 x float> %16, %2
  %18 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %17, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %19 = extractvalue { <4 x float>, i8 } %18, 0
  %20 = extractelement <4 x float> %19, i64 0
  %21 = extractelement <2 x float> %3, i64 0
  %22 = shufflevector <2 x float> %3, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %23 = insertelement <2 x float> %22, float 0.000000e+00, i64 1
  %24 = fadd fast <2 x float> %23, %2
  %25 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %24, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %26 = extractvalue { <4 x float>, i8 } %25, 0
  %27 = extractelement <4 x float> %26, i64 0
  %28 = fneg fast float %21
  %29 = insertelement <2 x float> undef, float %28, i64 0
  %30 = insertelement <2 x float> %29, float 0.000000e+00, i64 1
  %31 = fadd fast <2 x float> %30, %2
  %32 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %31, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %33 = extractvalue { <4 x float>, i8 } %32, 0
  %34 = extractelement <4 x float> %33, i64 0
  %35 = fadd fast <2 x float> %3, %2
  %36 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %35, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %37 = extractvalue { <4 x float>, i8 } %36, 0
  %38 = extractelement <4 x float> %37, i64 0
  %39 = insertelement <2 x float> %3, float %28, i64 0
  %40 = fadd fast <2 x float> %39, %2
  %41 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %40, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %42 = extractvalue { <4 x float>, i8 } %41, 0
  %43 = extractelement <4 x float> %42, i64 0
  %44 = insertelement <2 x float> %22, float %15, i64 1
  %45 = fadd fast <2 x float> %44, %2
  %46 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %45, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %47 = extractvalue { <4 x float>, i8 } %46, 0
  %48 = extractelement <4 x float> %47, i64 0
  %49 = insertelement <2 x float> %29, float %15, i64 1
  %50 = fadd fast <2 x float> %49, %2
  %51 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %50, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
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
  %68 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %67, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %69 = extractvalue { <4 x float>, i8 } %68, 0
  %70 = extractelement <4 x float> %69, i64 0
  %71 = fneg fast float %65
  %72 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %71, i64 1
  %73 = fadd fast <2 x float> %72, %2
  %74 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %73, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %75 = extractvalue { <4 x float>, i8 } %74, 0
  %76 = extractelement <4 x float> %75, i64 0
  %77 = extractelement <2 x float> %64, i64 0
  %78 = shufflevector <2 x float> %64, <2 x float> undef, <2 x i32> <i32 0, i32 poison>
  %79 = insertelement <2 x float> %78, float 0.000000e+00, i64 1
  %80 = fadd fast <2 x float> %79, %2
  %81 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %80, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %82 = extractvalue { <4 x float>, i8 } %81, 0
  %83 = extractelement <4 x float> %82, i64 0
  %84 = fneg fast float %77
  %85 = insertelement <2 x float> undef, float %84, i64 0
  %86 = insertelement <2 x float> %85, float 0.000000e+00, i64 1
  %87 = fadd fast <2 x float> %86, %2
  %88 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %87, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %89 = extractvalue { <4 x float>, i8 } %88, 0
  %90 = extractelement <4 x float> %89, i64 0
  %91 = fadd fast <2 x float> %64, %2
  %92 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %91, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %93 = extractvalue { <4 x float>, i8 } %92, 0
  %94 = extractelement <4 x float> %93, i64 0
  %95 = insertelement <2 x float> %64, float %84, i64 0
  %96 = fadd fast <2 x float> %95, %2
  %97 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %96, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %98 = extractvalue { <4 x float>, i8 } %97, 0
  %99 = extractelement <4 x float> %98, i64 0
  %100 = insertelement <2 x float> %78, float %71, i64 1
  %101 = fadd fast <2 x float> %100, %2
  %102 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %101, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %103 = extractvalue { <4 x float>, i8 } %102, 0
  %104 = extractelement <4 x float> %103, i64 0
  %105 = insertelement <2 x float> %85, float %71, i64 1
  %106 = fadd fast <2 x float> %105, %2
  %107 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %0, ptr addrspace(2) readonly captures(none) %1, <2 x float> %106, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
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

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent nobuiltin "no-builtins" }
attributes #8 = { nounwind }
attributes #9 = { nounwind memory(none) }
attributes #10 = { convergent nounwind willreturn memory(argmem: read) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!25}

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
!15 = !{ptr @liquidDraw_display_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"stateTex"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"glowTex"}
!23 = !{i32 4, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !24, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"liquidDraw_DisplayUniforms", !"air.arg_name", !"u"}
!24 = !{i32 0, i32 8, i32 0, !"float2", !"dstSize", i32 8, i32 4, i32 0, !"float", !"edgeHue", i32 12, i32 4, i32 0, !"float", !"pad0", i32 16, i32 4, i32 0, !"float", !"blobStrength", i32 20, i32 4, i32 0, !"float", !"glowStrength", i32 24, i32 4, i32 0, !"float", !"afterGlowStrength", i32 28, i32 4, i32 0, !"float", !"edgeWidth", i32 32, i32 4, i32 0, !"float", !"specStrength", i32 36, i32 4, i32 0, !"float", !"specPower", i32 40, i32 4, i32 0, !"float", !"backlight", i32 44, i32 4, i32 0, !"float", !"gamma"}
!25 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!26 = !{!27, !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C++ TBAA"}
!29 = !{!30}
!30 = distinct !{!30, !31, !"air-alias-scope-arg(4)"}
!31 = distinct !{!31, !"air-alias-scopes(liquidDraw_display_fragment)"}
!32 = !{!33}
!33 = distinct !{!33, !31, !"air-alias-scope-textures"}
!34 = !{!35, !36, i64 8}
!35 = !{!"_ZTS26liquidDraw_DisplayUniforms", !27, i64 0, !36, i64 8, !36, i64 12, !36, i64 16, !36, i64 20, !36, i64 24, !36, i64 28, !36, i64 32, !36, i64 36, !36, i64 40, !36, i64 44}
!36 = !{!"float", !27, i64 0}
!37 = !{!35, !36, i64 36}
!38 = !{!35, !36, i64 28}
!39 = !{!35, !36, i64 16}
!40 = !{!35, !36, i64 20}
!41 = !{!35, !36, i64 24}
!42 = !{!35, !36, i64 40}
!43 = !{!35, !36, i64 32}
!44 = !{!35, !36, i64 44}
