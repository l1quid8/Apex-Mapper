; ModuleID = 'air/039.bc'
source_filename = "pl_palette_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind willreturn
define <4 x float> @pl_palette_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #5
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = fcmp fast olt float %11, 4.000000e-03
  br i1 %12, label %166, label %13

13:                                               ; preds = %9
  %14 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 7
  %15 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 5
  %16 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 2
  %17 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %18 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %19 = load <4 x float>, ptr addrspace(2) %18, align 16, !alias.scope !31, !noalias !34
  %20 = extractelement <4 x float> %19, i64 0
  %21 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %22 = load <4 x float>, ptr addrspace(2) %21, align 16, !alias.scope !31, !noalias !34
  %23 = extractelement <4 x float> %22, i64 1
  %24 = extractelement <4 x float> %22, i64 2
  %25 = extractelement <4 x float> %22, i64 3
  %26 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %27 = load <4 x float>, ptr addrspace(2) %26, align 16, !alias.scope !31, !noalias !34
  %28 = extractelement <4 x float> %27, i64 1
  %29 = extractelement <4 x float> %27, i64 2
  %30 = fmul fast float %20, 8.000000e-02
  %31 = fmul fast float %24, %14
  %32 = fadd fast float %31, %30
  %33 = fmul fast float %16, 6.000000e+00
  %34 = fmul fast float %33, %25
  %35 = fadd fast float %32, %34
  %36 = fmul fast float %23, 3.141590e+00
  %37 = fmul fast float %35, 6.283200e+00
  %38 = tail call fast float @air.fast_sin.f32(float %37) #6
  %39 = fmul fast float %36, %38
  %40 = tail call fast float @air.dot.v3f32(<3 x float> %17, <3 x float> <float 2.990000e-01, float 5.870000e-01, float 1.140000e-01>) #6
  %41 = tail call fast float @air.dot.v3f32(<3 x float> %17, <3 x float> <float 5.960000e-01, float -2.740000e-01, float -3.220000e-01>) #6
  %42 = tail call fast float @air.dot.v3f32(<3 x float> %17, <3 x float> <float 2.110000e-01, float -5.230000e-01, float 3.120000e-01>) #6
  %43 = tail call fast float @air.fast_cos.f32(float %39) #6
  %44 = tail call fast float @air.fast_sin.f32(float %39) #6
  %45 = fmul fast float %43, %41
  %46 = fmul fast float %44, %42
  %47 = fsub fast float %45, %46
  %48 = fmul fast float %44, %41
  %49 = fmul fast float %43, %42
  %50 = fadd fast float %48, %49
  %51 = fmul fast float %47, f0x3F74BC6A
  %52 = fadd fast float %51, %40
  %53 = fmul fast float %50, f0x3F1EF9DB
  %54 = fadd fast float %52, %53
  %55 = insertelement <3 x float> undef, float %54, i64 0
  %56 = fmul fast float %47, -2.720000e-01
  %57 = fmul fast float %50, -6.470000e-01
  %58 = fadd fast float %57, %40
  %59 = fadd fast float %58, %56
  %60 = insertelement <3 x float> %55, float %59, i64 1
  %61 = fmul fast float %47, -1.106000e+00
  %62 = fadd fast float %61, %40
  %63 = fmul fast float %50, 1.703000e+00
  %64 = fadd fast float %62, %63
  %65 = insertelement <3 x float> %60, float %64, i64 2
  %66 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %65, <3 x float> zeroinitializer) #6
  %67 = tail call fast float @air.dot.v3f32(<3 x float> %66, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #6
  %68 = insertelement <3 x float> poison, float %67, i64 0
  %69 = shufflevector <3 x float> %68, <3 x float> poison, <3 x i32> zeroinitializer
  %70 = shufflevector <4 x float> %27, <4 x float> undef, <3 x i32> zeroinitializer
  %71 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %69, <3 x float> %66, <3 x float> %70) #6
  %72 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %71, <3 x float> zeroinitializer) #6
  %73 = fmul fast float %29, 4.500000e-01
  %74 = fmul fast float %20, 1.100000e-01
  %75 = fmul fast float %14, 1.700000e+00
  %76 = fadd fast float %74, %75
  %77 = fmul fast float %76, 6.283200e+00
  %78 = tail call fast float @air.fast_sin.f32(float %77) #6
  %79 = fmul fast float %78, 5.000000e-01
  %80 = fadd fast float %79, 5.000000e-01
  %81 = fmul fast float %73, %80
  %82 = fsub fast float 1.000000e+00, %81
  %83 = insertelement <3 x float> poison, float %82, i64 0
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> zeroinitializer
  %85 = fmul fast <3 x float> %84, %72
  %86 = tail call fast float @air.fwidth.f32(float %16) #7
  %87 = tail call fast float @air.fast_fmax.f32(float %86, float 4.000000e-04) #6
  %88 = fmul fast float %87, 1.500000e+00
  %89 = fadd fast float %16, -1.500000e-03
  %90 = fdiv fast float %89, %88
  %91 = tail call fast float @air.fast_clamp.f32(float %90, float 0.000000e+00, float 1.000000e+00) #6
  %92 = fmul fast float %91, %91
  %93 = fmul fast float %91, 2.000000e+00
  %94 = fsub fast float 3.000000e+00, %93
  %95 = fmul fast float %92, %94
  %96 = fsub fast float 1.000000e+00, %95
  %97 = fadd fast float %15, -2.000000e-01
  %98 = fmul fast float %97, 5.000000e+00
  %99 = tail call fast float @air.fast_clamp.f32(float %98, float 0.000000e+00, float 1.000000e+00) #6
  %100 = fmul fast float %99, 2.000000e+00
  %101 = fsub fast float 3.000000e+00, %100
  %102 = tail call fast float @air.dot.v3f32(<3 x float> %17, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #6
  %103 = insertelement <3 x float> poison, float %102, i64 0
  %104 = shufflevector <3 x float> %103, <3 x float> poison, <3 x i32> zeroinitializer
  %105 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %104, <3 x float> %17, <3 x float> splat (float 2.000000e+00)) #6
  %106 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %105, <3 x float> zeroinitializer) #6
  %107 = fadd fast float %39, 3.141590e+00
  %108 = tail call fast float @air.dot.v3f32(<3 x float> %106, <3 x float> <float 2.990000e-01, float 5.870000e-01, float 1.140000e-01>) #6
  %109 = tail call fast float @air.dot.v3f32(<3 x float> %106, <3 x float> <float 5.960000e-01, float -2.740000e-01, float -3.220000e-01>) #6
  %110 = tail call fast float @air.dot.v3f32(<3 x float> %106, <3 x float> <float 2.110000e-01, float -5.230000e-01, float 3.120000e-01>) #6
  %111 = tail call fast float @air.fast_cos.f32(float %107) #6
  %112 = tail call fast float @air.fast_sin.f32(float %107) #6
  %113 = fmul fast float %111, %109
  %114 = fmul fast float %112, %110
  %115 = fsub fast float %113, %114
  %116 = fmul fast float %112, %109
  %117 = fmul fast float %111, %110
  %118 = fadd fast float %116, %117
  %119 = fmul fast float %115, f0x3F74BC6A
  %120 = fadd fast float %119, %108
  %121 = fmul fast float %118, f0x3F1EF9DB
  %122 = fadd fast float %120, %121
  %123 = insertelement <3 x float> undef, float %122, i64 0
  %124 = fmul fast float %115, -2.720000e-01
  %125 = fmul fast float %118, -6.470000e-01
  %126 = fadd fast float %125, %108
  %127 = fadd fast float %126, %124
  %128 = insertelement <3 x float> %123, float %127, i64 1
  %129 = fmul fast float %115, -1.106000e+00
  %130 = fadd fast float %129, %108
  %131 = fmul fast float %118, 1.703000e+00
  %132 = fadd fast float %130, %131
  %133 = insertelement <3 x float> %128, float %132, i64 2
  %134 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %133, <3 x float> zeroinitializer) #6
  %135 = fmul fast <3 x float> %134, splat (float 1.200000e+00)
  %136 = fadd fast <3 x float> %135, splat (float 1.500000e-01)
  %137 = fmul fast float %99, %99
  %138 = fmul fast float %137, %28
  %139 = fmul fast float %138, %101
  %140 = fmul fast float %139, %96
  %141 = insertelement <3 x float> poison, float %140, i64 0
  %142 = shufflevector <3 x float> %141, <3 x float> poison, <3 x i32> zeroinitializer
  %143 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %85, <3 x float> %136, <3 x float> %142) #6
  %144 = fmul fast float %16, f0xC326AAAB
  %145 = tail call fast float @air.fast_exp.f32(float %144) #6
  %146 = fmul fast float %28, 1.500000e-01
  %147 = fmul fast float %146, %145
  %148 = insertelement <3 x float> poison, float %147, i64 0
  %149 = shufflevector <3 x float> %148, <3 x float> poison, <3 x i32> zeroinitializer
  %150 = fmul fast <3 x float> %149, %136
  %151 = fadd fast <3 x float> %150, %143
  %152 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %151, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %153 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #6
  %154 = insertelement <3 x float> poison, float %153, i64 0
  %155 = shufflevector <3 x float> %154, <3 x float> poison, <3 x i32> zeroinitializer
  %156 = shufflevector <4 x float> %19, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %157 = fmul fast <3 x float> %152, %156
  %158 = fmul fast <3 x float> %157, %155
  %159 = shufflevector <3 x float> %158, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %160 = extractelement <3 x float> %158, i64 0
  %161 = extractelement <3 x float> %158, i64 1
  %162 = extractelement <3 x float> %158, i64 2
  %163 = tail call fast float @air.fast_fmax.f32(float %161, float %162) #6
  %164 = tail call fast float @air.fast_fmax.f32(float %160, float %163) #6
  %165 = insertelement <4 x float> %159, float %164, i64 3
  br label %166

166:                                              ; preds = %13, %9
  %167 = phi <4 x float> [ %165, %13 ], [ zeroinitializer, %9 ]
  ret <4 x float> %167
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #2

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #3 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = extractelement <4 x float> %9, i64 3
  %11 = fcmp fast ogt float %10, f0x3C23D70A
  br i1 %11, label %12, label %17

12:                                               ; preds = %6
  %13 = shufflevector <4 x float> %9, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %14 = shufflevector <4 x float> %9, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %15 = fdiv fast <3 x float> %13, %14
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  br label %17

17:                                               ; preds = %12, %6
  %18 = phi fast <3 x float> [ %16, %12 ], [ zeroinitializer, %6 ]
  %19 = extractvalue { <4 x float>, i8 } %7, 0
  %20 = extractelement <4 x float> %19, i64 3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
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

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #4

attributes #0 = { convergent mustprogress nounwind willreturn "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind willreturn }
attributes #3 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #4 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #5 = { convergent nobuiltin "no-builtins" }
attributes #6 = { nounwind willreturn memory(none) }
attributes #7 = { convergent nounwind willreturn }
attributes #8 = { convergent nounwind willreturn memory(argmem: read) }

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
!15 = !{ptr @pl_palette_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_palette_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
