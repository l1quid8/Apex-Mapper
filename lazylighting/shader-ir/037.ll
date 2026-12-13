; ModuleID = 'air/037.bc'
source_filename = "pl_sketch_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_sketch_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %11 = load <4 x float>, ptr addrspace(2) %10, align 16, !alias.scope !31, !noalias !34
  %12 = extractelement <4 x float> %11, i64 0
  %13 = extractelement <4 x float> %11, i64 1
  %14 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %15 = load <4 x float>, ptr addrspace(2) %14, align 16, !alias.scope !31, !noalias !34
  %16 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %17 = load <4 x float>, ptr addrspace(2) %16, align 16, !alias.scope !31, !noalias !34
  %18 = fmul fast float %12, 8.000000e+00
  %19 = tail call fast float @air.fast_floor.f32(float %18) #8
  %20 = fcmp fast ult float %13, 1.000000e+00
  br i1 %20, label %25, label %21

21:                                               ; preds = %9
  %22 = extractelement <2 x float> %1, i64 1
  %23 = fdiv fast float %22, %13
  %24 = insertelement <2 x float> %1, float %23, i64 1
  br label %29

25:                                               ; preds = %9
  %26 = extractelement <2 x float> %1, i64 0
  %27 = fmul fast float %13, %26
  %28 = insertelement <2 x float> %1, float %27, i64 0
  br label %29

29:                                               ; preds = %25, %21
  %30 = phi fast <2 x float> [ %24, %21 ], [ %28, %25 ]
  %31 = fmul fast <2 x float> %30, splat (float 3.800000e+01)
  %32 = fmul fast float %19, 1.370000e+00
  %33 = insertelement <2 x float> poison, float %32, i64 0
  %34 = shufflevector <2 x float> %33, <2 x float> poison, <2 x i32> zeroinitializer
  %35 = fadd fast <2 x float> %31, %34
  %36 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %35) #9
  %37 = insertelement <2 x float> undef, float %36, i64 0
  %38 = fmul fast float %19, 2.110000e+00
  %39 = insertelement <2 x float> poison, float %38, i64 0
  %40 = fadd fast <2 x float> %39, <float 1.700000e+01, float poison>
  %41 = shufflevector <2 x float> %40, <2 x float> poison, <2 x i32> zeroinitializer
  %42 = fadd fast <2 x float> %41, %31
  %43 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %42) #9
  %44 = insertelement <2 x float> %37, float %43, i64 1
  %45 = fadd fast <2 x float> %44, splat (float -5.000000e-01)
  %46 = shufflevector <4 x float> %17, <4 x float> undef, <2 x i32> <i32 1, i32 1>
  %47 = fmul fast <2 x float> %46, splat (float 6.000000e-03)
  %48 = fmul fast <2 x float> %47, %45
  br i1 %20, label %53, label %49

49:                                               ; preds = %29
  %50 = extractelement <2 x float> %48, i64 1
  %51 = fmul fast float %50, %13
  %52 = insertelement <2 x float> %48, float %51, i64 1
  br label %57

53:                                               ; preds = %29
  %54 = extractelement <2 x float> %48, i64 0
  %55 = fdiv fast float %54, %13
  %56 = insertelement <2 x float> %48, float %55, i64 0
  br label %57

57:                                               ; preds = %53, %49
  %58 = phi fast <2 x float> [ %52, %49 ], [ %56, %53 ]
  %59 = fadd fast <2 x float> %58, %1
  %60 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %59, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #9
  %61 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %62 = extractvalue { <4 x float>, i8 } %61, 0
  %63 = extractelement <4 x float> %62, i64 3
  %64 = fcmp fast olt float %63, 4.000000e-03
  br i1 %64, label %177, label %65

65:                                               ; preds = %57
  %66 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %60, 6
  %67 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %60, 5
  %68 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %60, 4
  %69 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %60, 2
  %70 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %60, 1
  %71 = extractelement <4 x float> %17, i64 0
  %72 = extractelement <4 x float> %15, i64 3
  %73 = extractelement <4 x float> %15, i64 2
  %74 = fmul fast float %73, 3.500000e-03
  %75 = extractelement <4 x float> %15, i64 1
  %76 = fmul fast float %12, 7.000000e-02
  %77 = tail call fast float @air.fast_fract.f32(float %76) #8
  %78 = fsub fast float 1.000000e+00, %71
  %79 = fmul fast float %78, f0x3F333333
  %80 = tail call fast float @air.mix.f32(float 1.000000e+00, float 3.000000e-01, float %75) #8
  %81 = fmul fast float %80, %79
  %82 = tail call fast float @air.fast_fmax.f32(float %81, float 1.000000e-03) #8
  %83 = fsub fast float 1.000000e+00, %67
  %84 = tail call fast float @air.mix.f32(float %66, float %83, float f0x3F333333) #8
  %85 = fsub fast float %79, %82
  %86 = fmul fast float %84, %85
  %87 = fsub fast float %77, %86
  %88 = fdiv fast float %87, %82
  %89 = tail call fast float @air.fast_clamp.f32(float %88, float 0.000000e+00, float 1.000000e+00) #8
  %90 = fsub fast float %68, %89
  %91 = fmul fast float %90, 1.000000e+02
  %92 = tail call fast float @air.fast_clamp.f32(float %91, float 0.000000e+00, float 1.000000e+00) #8
  %93 = fmul fast float %92, %92
  %94 = fmul fast float %92, 2.000000e+00
  %95 = fsub fast float 3.000000e+00, %94
  %96 = fmul fast float %93, %95
  %97 = fsub fast float 1.000000e+00, %96
  %98 = fcmp fast oge float %89, f0x38D1B717
  %99 = tail call fast float @air.convert.f.f32.u.i1(i1 %98) #8
  %100 = fmul fast float %97, %99
  %101 = fadd fast float %79, %71
  %102 = fsub fast float %77, %101
  %103 = fsub fast float 1.000000e+00, %101
  %104 = fdiv fast float %102, %103
  %105 = tail call fast float @air.fast_clamp.f32(float %104, float 0.000000e+00, float 1.000000e+00) #8
  %106 = fmul fast float %105, %105
  %107 = fmul fast float %105, 2.000000e+00
  %108 = fsub fast float 3.000000e+00, %107
  %109 = fmul fast float %106, %108
  %110 = fsub fast float 1.000000e+00, %109
  %111 = tail call fast float @air.fast_fabs.f32(float %90) #8
  %112 = fmul fast float %111, -5.000000e+01
  %113 = tail call fast float @air.fast_exp.f32(float %112) #8
  %114 = fcmp fast ole float %89, 9.990000e-01
  %115 = tail call fast float @air.convert.f.f32.u.i1(i1 %114) #8
  %116 = fadd fast float %67, -8.000000e-02
  %117 = fmul fast float %116, 1.250000e+01
  %118 = tail call fast float @air.fast_clamp.f32(float %117, float 0.000000e+00, float 1.000000e+00) #8
  %119 = fmul fast float %118, %118
  %120 = fmul fast float %118, 2.000000e+00
  %121 = fsub fast float 3.000000e+00, %120
  %122 = fmul fast float %119, %121
  %123 = tail call fast float @air.fwidth.f32(float %69) #11
  %124 = tail call fast float @air.fast_fmax.f32(float %123, float 4.000000e-04) #8
  %125 = fmul fast float %124, 1.500000e+00
  %126 = fsub fast float %69, %74
  %127 = fdiv fast float %126, %125
  %128 = tail call fast float @air.fast_clamp.f32(float %127, float 0.000000e+00, float 1.000000e+00) #8
  %129 = fmul fast float %128, %128
  %130 = fmul fast float %128, 2.000000e+00
  %131 = fsub fast float 3.000000e+00, %130
  %132 = fmul fast float %129, %131
  %133 = fsub fast float 1.000000e+00, %132
  %134 = fmul fast float %69, f0xC2F9FFFF
  %135 = tail call fast float @air.fast_exp.f32(float %134) #8
  %136 = fmul fast float %99, %72
  %137 = fmul fast float %136, %113
  %138 = fmul fast float %137, %115
  %139 = fmul fast float %138, %135
  %140 = tail call fast float @air.dot.v3f32(<3 x float> %70, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #8
  %141 = insertelement <3 x float> poison, float %140, i64 0
  %142 = shufflevector <3 x float> %141, <3 x float> poison, <3 x i32> zeroinitializer
  %143 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %142, <3 x float> %70, <3 x float> splat (float 1.400000e+00)) #8
  %144 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %143, <3 x float> zeroinitializer) #8
  %145 = fmul fast <3 x float> %144, splat (float 1.200000e+00)
  %146 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %145, <3 x float> splat (float 1.000000e-01)) #8
  %147 = shufflevector <4 x float> %17, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %148 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float f0x3F733333, float 9.700000e-01, float 1.000000e+00>, <3 x float> %146, <3 x float> %147) #8
  %149 = insertelement <3 x float> poison, float %133, i64 0
  %150 = insertelement <3 x float> poison, float %100, i64 0
  %151 = fmul fast <3 x float> %149, %150
  %152 = shufflevector <3 x float> %151, <3 x float> poison, <3 x i32> zeroinitializer
  %153 = fmul fast <3 x float> %152, %148
  %154 = insertelement <3 x float> poison, float %139, i64 0
  %155 = shufflevector <3 x float> %154, <3 x float> poison, <3 x i32> zeroinitializer
  %156 = fmul fast <3 x float> %155, <float 1.000000e+00, float 8.500000e-01, float 5.500000e-01>
  %157 = fadd fast <3 x float> %153, %156
  %158 = insertelement <3 x float> poison, float %110, i64 0
  %159 = insertelement <3 x float> poison, float %122, i64 0
  %160 = fmul fast <3 x float> %159, %158
  %161 = shufflevector <3 x float> %160, <3 x float> poison, <3 x i32> zeroinitializer
  %162 = fmul fast <3 x float> %161, %157
  %163 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %162, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #8
  %164 = tail call fast float @air.fast_clamp.f32(float %63, float 0.000000e+00, float 1.000000e+00) #8
  %165 = insertelement <3 x float> poison, float %164, i64 0
  %166 = shufflevector <3 x float> %165, <3 x float> poison, <3 x i32> zeroinitializer
  %167 = shufflevector <4 x float> %11, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %168 = fmul fast <3 x float> %163, %167
  %169 = fmul fast <3 x float> %168, %166
  %170 = shufflevector <3 x float> %169, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %171 = extractelement <3 x float> %169, i64 0
  %172 = extractelement <3 x float> %169, i64 1
  %173 = extractelement <3 x float> %169, i64 2
  %174 = tail call fast float @air.fast_fmax.f32(float %172, float %173) #8
  %175 = tail call fast float @air.fast_fmax.f32(float %171, float %174) #8
  %176 = insertelement <4 x float> %170, float %175, i64 3
  br label %177

177:                                              ; preds = %65, %57
  %178 = phi <4 x float> [ %176, %65 ], [ zeroinitializer, %57 ]
  ret <4 x float> %178
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #3

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #4 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = extractelement <4 x float> %9, i64 3
  %11 = fcmp fast ogt float %10, f0x3C23D70A
  br i1 %11, label %12, label %17

12:                                               ; preds = %6
  %13 = shufflevector <4 x float> %9, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %14 = shufflevector <4 x float> %9, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %15 = fdiv fast <3 x float> %13, %14
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #8
  br label %17

17:                                               ; preds = %12, %6
  %18 = phi fast <3 x float> [ %16, %12 ], [ zeroinitializer, %6 ]
  %19 = extractvalue { <4 x float>, i8 } %7, 0
  %20 = extractelement <4 x float> %19, i64 3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %38 = extractvalue { <4 x float>, i8 } %37, 0
  %39 = extractelement <4 x float> %38, i64 2
  %40 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } undef, float %20, 0
  %41 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %40, <3 x float> %18, 1
  %42 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %41, float %24, 2
  %43 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %42, float %26, 3
  %44 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %43, float %27, 4
  %45 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %44, float %28, 5
  %46 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %45, float %33, 6
  %47 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %46, float %34, 7
  %48 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %47, float %35, 8
  %49 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %48, float %36, 9
  %50 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %49, float %39, 10
  ret { float, <3 x float>, float, float, float, float, float, float, float, float, float } %50
}

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %0) unnamed_addr #5 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #8
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #12
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = fmul fast <2 x float> %2, <float 1.233400e+02, float 4.562100e+02>
  %9 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %8, i32 0) #12
  %10 = fadd fast <2 x float> %9, splat (float 4.532000e+01)
  %11 = tail call fast float @air.dot.v2f32(<2 x float> %9, <2 x float> %10) #8
  %12 = insertelement <2 x float> poison, float %11, i64 0
  %13 = shufflevector <2 x float> %12, <2 x float> poison, <2 x i32> zeroinitializer
  %14 = fadd fast <2 x float> %13, %9
  %15 = extractelement <2 x float> %14, i64 0
  %16 = extractelement <2 x float> %14, i64 1
  %17 = fmul fast float %15, %16
  %18 = tail call fast float @air.fast_fract.f32(float %17) #8
  %19 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %20 = fmul fast <2 x float> %19, <float 1.233400e+02, float 4.562100e+02>
  %21 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %20, i32 0) #12
  %22 = fadd fast <2 x float> %21, splat (float 4.532000e+01)
  %23 = tail call fast float @air.dot.v2f32(<2 x float> %21, <2 x float> %22) #8
  %24 = insertelement <2 x float> poison, float %23, i64 0
  %25 = shufflevector <2 x float> %24, <2 x float> poison, <2 x i32> zeroinitializer
  %26 = fadd fast <2 x float> %25, %21
  %27 = extractelement <2 x float> %26, i64 0
  %28 = extractelement <2 x float> %26, i64 1
  %29 = fmul fast float %27, %28
  %30 = tail call fast float @air.fast_fract.f32(float %29) #8
  %31 = extractelement <2 x float> %7, i64 0
  %32 = tail call fast float @air.mix.f32(float %18, float %30, float %31) #8
  %33 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %34 = fmul fast <2 x float> %33, <float 1.233400e+02, float 4.562100e+02>
  %35 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %34, i32 0) #12
  %36 = fadd fast <2 x float> %35, splat (float 4.532000e+01)
  %37 = tail call fast float @air.dot.v2f32(<2 x float> %35, <2 x float> %36) #8
  %38 = insertelement <2 x float> poison, float %37, i64 0
  %39 = shufflevector <2 x float> %38, <2 x float> poison, <2 x i32> zeroinitializer
  %40 = fadd fast <2 x float> %39, %35
  %41 = extractelement <2 x float> %40, i64 0
  %42 = extractelement <2 x float> %40, i64 1
  %43 = fmul fast float %41, %42
  %44 = tail call fast float @air.fast_fract.f32(float %43) #8
  %45 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %46 = fmul fast <2 x float> %45, <float 1.233400e+02, float 4.562100e+02>
  %47 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %46, i32 0) #12
  %48 = fadd fast <2 x float> %47, splat (float 4.532000e+01)
  %49 = tail call fast float @air.dot.v2f32(<2 x float> %47, <2 x float> %48) #8
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fadd fast <2 x float> %51, %47
  %53 = extractelement <2 x float> %52, i64 0
  %54 = extractelement <2 x float> %52, i64 1
  %55 = fmul fast float %53, %54
  %56 = tail call fast float @air.fast_fract.f32(float %55) #8
  %57 = tail call fast float @air.mix.f32(float %44, float %56, float %31) #8
  %58 = extractelement <2 x float> %7, i64 1
  %59 = tail call fast float @air.mix.f32(float %32, float %57, float %58) #8
  ret float %59
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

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

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #7 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #13
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #8

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #7 {
  %2 = tail call float @air.floor.f32(float %0) #13
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #8

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #7 {
  %2 = tail call float @air.fast_fract.f32(float %0) #13
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind willreturn }
attributes #3 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #4 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #5 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #8 = { nounwind willreturn memory(none) }
attributes #9 = { convergent nobuiltin "no-builtins" }
attributes #10 = { convergent nounwind willreturn memory(argmem: read) }
attributes #11 = { convergent nounwind willreturn }
attributes #12 = { nounwind }
attributes #13 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!29, !30}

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
!15 = !{ptr @pl_sketch_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22, !23, !24, !25, !26, !27}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"depthMap"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"photo"}
!23 = !{i32 4, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"fieldMap"}
!24 = !{i32 5, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"infoMap"}
!25 = !{i32 6, !"air.texture", !"air.location_index", i32 4, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"flowMap"}
!26 = !{i32 7, !"air.texture", !"air.location_index", i32 5, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"cornerMap", !"air.arg_unused"}
!27 = !{i32 8, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !28, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pl_Uniforms", !"air.arg_name", !"u"}
!28 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB", i32 48, i32 16, i32 0, !"float4", !"field"}
!29 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!30 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!31 = !{!32}
!32 = distinct !{!32, !33, !"air-alias-scope-arg(8)"}
!33 = distinct !{!33, !"air-alias-scopes(pl_sketch_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
