; ModuleID = 'air/035.bc'
source_filename = "pl_topo_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind willreturn
define <4 x float> @pl_topo_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #5
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = fcmp fast olt float %11, 4.000000e-03
  br i1 %12, label %147, label %13

13:                                               ; preds = %9
  %14 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 9
  %15 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 8
  %16 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %17 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %18 = load <4 x float>, ptr addrspace(2) %17, align 16, !alias.scope !31, !noalias !34
  %19 = extractelement <4 x float> %18, i64 0
  %20 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %21 = load <4 x float>, ptr addrspace(2) %20, align 16, !alias.scope !31, !noalias !34
  %22 = extractelement <4 x float> %21, i64 1
  %23 = extractelement <4 x float> %21, i64 2
  %24 = extractelement <4 x float> %21, i64 3
  %25 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %26 = load <4 x float>, ptr addrspace(2) %25, align 16, !alias.scope !31, !noalias !34
  %27 = extractelement <4 x float> %26, i64 0
  %28 = extractelement <4 x float> %26, i64 2
  %29 = tail call fast float @air.mix.f32(float %15, float %14, float %24) #6
  %30 = fmul fast float %29, %22
  %31 = fmul fast float %19, 3.000000e-01
  %32 = fsub fast float %30, %31
  %33 = tail call fast float @air.fast_fract.f32(float %32) #6
  %34 = tail call fast float @air.fwidth.f32(float %32) #7
  %35 = tail call fast float @air.fast_fmax.f32(float %34, float f0x38D1B717) #6
  %36 = fadd fast float %32, 5.000000e-01
  %37 = tail call fast float @air.fast_floor.f32(float %36) #6
  %38 = fmul fast float %37, 2.000000e-01
  %39 = tail call fast float @air.fast_floor.f32(float %38) #6
  %40 = fmul fast float %39, 5.000000e+00
  %41 = fsub fast float %37, %40
  %42 = fcmp fast olt float %41, 5.000000e-01
  %43 = fmul fast float %27, 1.200000e+00
  %44 = fadd fast float %43, 1.000000e+00
  %45 = select fast i1 %42, float %44, float 1.000000e+00
  %46 = fmul fast float %23, 5.000000e-01
  %47 = fmul fast float %46, %45
  %48 = fsub fast float 1.000000e+00, %33
  %49 = tail call fast float @air.fast_fmin.f32(float %33, float %48) #6
  %50 = fdiv fast float %49, %35
  %51 = fsub fast float %50, %47
  %52 = tail call fast float @air.fast_clamp.f32(float %51, float 0.000000e+00, float 1.000000e+00) #6
  %53 = fmul fast float %52, %52
  %54 = fmul fast float %52, 2.000000e+00
  %55 = fsub fast float 3.000000e+00, %54
  %56 = fmul fast float %53, %55
  %57 = fsub fast float 1.000000e+00, %56
  %58 = fadd fast float %35, -2.500000e-01
  %59 = fmul fast float %58, 4.000000e+00
  %60 = tail call fast float @air.fast_clamp.f32(float %59, float 0.000000e+00, float 1.000000e+00) #6
  %61 = fmul fast float %60, %60
  %62 = fmul fast float %60, 2.000000e+00
  %63 = fsub fast float 3.000000e+00, %62
  %64 = fmul fast float %61, %63
  %65 = fsub fast float 1.000000e+00, %64
  %66 = tail call fast float @air.dot.v3f32(<3 x float> %16, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #6
  %67 = insertelement <3 x float> poison, float %66, i64 0
  %68 = shufflevector <3 x float> %67, <3 x float> poison, <3 x i32> zeroinitializer
  %69 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %68, <3 x float> %16, <3 x float> splat (float 1.300000e+00)) #6
  %70 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %69, <3 x float> zeroinitializer) #6
  %71 = fmul fast <3 x float> %70, splat (float 1.200000e+00)
  %72 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %71, <3 x float> splat (float 8.000000e-02)) #6
  %73 = tail call fast float @air.fast_clamp.f32(float %29, float 0.000000e+00, float 1.000000e+00) #6
  %74 = fmul fast float %73, f0x40555555
  %75 = tail call fast float @air.fast_clamp.f32(float %74, float 0.000000e+00, float 1.000000e+00) #6
  %76 = fmul fast float %75, %75
  %77 = fmul fast float %75, 2.000000e+00
  %78 = fsub fast float 3.000000e+00, %77
  %79 = fmul fast float %76, %78
  %80 = insertelement <3 x float> poison, float %79, i64 0
  %81 = shufflevector <3 x float> %80, <3 x float> poison, <3 x i32> zeroinitializer
  %82 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 2.000000e-02, float 0.000000e+00, float 8.000000e-02>, <3 x float> <float 4.200000e-01, float 5.000000e-02, float 6.200000e-01>, <3 x float> %81) #6
  %83 = fadd fast float %73, -2.500000e-01
  %84 = fmul fast float %83, f0x40555555
  %85 = tail call fast float @air.fast_clamp.f32(float %84, float 0.000000e+00, float 1.000000e+00) #6
  %86 = fmul fast float %85, %85
  %87 = fmul fast float %85, 2.000000e+00
  %88 = fsub fast float 3.000000e+00, %87
  %89 = fmul fast float %86, %88
  %90 = insertelement <3 x float> poison, float %89, i64 0
  %91 = shufflevector <3 x float> %90, <3 x float> poison, <3 x i32> zeroinitializer
  %92 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %82, <3 x float> <float f0x3F733333, float 1.500000e-01, float 2.000000e-01>, <3 x float> %91) #6
  %93 = fadd fast float %73, -5.000000e-01
  %94 = fmul fast float %93, f0x40555555
  %95 = tail call fast float @air.fast_clamp.f32(float %94, float 0.000000e+00, float 1.000000e+00) #6
  %96 = fmul fast float %95, %95
  %97 = fmul fast float %95, 2.000000e+00
  %98 = fsub fast float 3.000000e+00, %97
  %99 = fmul fast float %96, %98
  %100 = insertelement <3 x float> poison, float %99, i64 0
  %101 = shufflevector <3 x float> %100, <3 x float> poison, <3 x i32> zeroinitializer
  %102 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %92, <3 x float> <float 1.000000e+00, float 6.500000e-01, float 1.000000e-01>, <3 x float> %101) #6
  %103 = fadd fast float %73, -7.800000e-01
  %104 = fmul fast float %103, f0x4091745C
  %105 = tail call fast float @air.fast_clamp.f32(float %104, float 0.000000e+00, float 1.000000e+00) #6
  %106 = fmul fast float %105, %105
  %107 = fmul fast float %105, 2.000000e+00
  %108 = fsub fast float 3.000000e+00, %107
  %109 = fmul fast float %106, %108
  %110 = insertelement <3 x float> poison, float %109, i64 0
  %111 = shufflevector <3 x float> %110, <3 x float> poison, <3 x i32> zeroinitializer
  %112 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %102, <3 x float> <float 1.000000e+00, float 9.700000e-01, float 8.500000e-01>, <3 x float> %111) #6
  %113 = shufflevector <4 x float> %26, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %114 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %72, <3 x float> %112, <3 x float> %113) #6
  %115 = fmul fast float %27, 6.000000e-01
  %116 = fadd fast float %115, 1.200000e+00
  %117 = select fast i1 %42, float %116, float 1.000000e+00
  %118 = fmul fast float %29, 7.500000e-01
  %119 = fadd fast float %118, 2.500000e-01
  %120 = fmul fast float %37, f0x3F1E353F
  %121 = tail call fast float @air.fast_fract.f32(float %120) #6
  %122 = fmul fast float %121, 4.000000e-01
  %123 = fadd fast float %122, 6.000000e-01
  %124 = fmul fast float %28, 4.000000e-01
  %125 = fmul fast float %124, %119
  %126 = fmul fast float %125, %123
  %127 = fmul fast float %57, %117
  %128 = fmul fast float %127, %65
  %129 = fadd fast float %126, %128
  %130 = insertelement <3 x float> poison, float %129, i64 0
  %131 = shufflevector <3 x float> %130, <3 x float> poison, <3 x i32> zeroinitializer
  %132 = fmul fast <3 x float> %131, %114
  %133 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %132, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %134 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #6
  %135 = insertelement <3 x float> poison, float %134, i64 0
  %136 = shufflevector <3 x float> %135, <3 x float> poison, <3 x i32> zeroinitializer
  %137 = shufflevector <4 x float> %18, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %138 = fmul fast <3 x float> %133, %137
  %139 = fmul fast <3 x float> %138, %136
  %140 = shufflevector <3 x float> %139, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %141 = extractelement <3 x float> %139, i64 0
  %142 = extractelement <3 x float> %139, i64 1
  %143 = extractelement <3 x float> %139, i64 2
  %144 = tail call fast float @air.fast_fmax.f32(float %142, float %143) #6
  %145 = tail call fast float @air.fast_fmax.f32(float %141, float %144) #6
  %146 = insertelement <4 x float> %140, float %145, i64 3
  br label %147

147:                                              ; preds = %13, %9
  %148 = phi <4 x float> [ %146, %13 ], [ zeroinitializer, %9 ]
  ret <4 x float> %148
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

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
!15 = !{ptr @pl_topo_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_topo_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
