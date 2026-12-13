; ModuleID = 'air/094.bc'
source_filename = "gs_strata_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pc_Uniforms = type { <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @gs_strata_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = extractelement <4 x float> %6, i64 3
  %8 = fcmp fast olt float %7, 5.000000e-03
  br i1 %8, label %144, label %9

9:                                                ; preds = %4
  %10 = extractelement <4 x float> %6, i64 0
  %11 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e-03) #5
  %12 = fdiv fast float %10, %11
  %13 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #5
  %14 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %15 = load <4 x float>, ptr addrspace(2) %14, align 16, !alias.scope !25, !noalias !28
  %16 = extractelement <4 x float> %15, i64 1
  %17 = fmul fast float %16, %13
  %18 = tail call fast float @air.fast_floor.f32(float %17) #5
  %19 = tail call fast float @air.fast_fract.f32(float %17) #5
  %20 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %21 = load <4 x float>, ptr addrspace(2) %20, align 16, !alias.scope !25, !noalias !28
  %22 = extractelement <4 x float> %21, i64 1
  %23 = fmul fast float %18, 8.500000e-02
  %24 = fadd fast float %22, %23
  %25 = insertelement <3 x float> poison, float %24, i64 0
  %26 = shufflevector <3 x float> %25, <3 x float> poison, <3 x i32> zeroinitializer
  %27 = fadd fast <3 x float> %26, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %28 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %27, i32 0) #8
  %29 = fmul fast <3 x float> %28, splat (float 6.000000e+00)
  %30 = fadd fast <3 x float> %29, splat (float -3.000000e+00)
  %31 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %30) #5
  %32 = fadd fast <3 x float> %31, splat (float -1.000000e+00)
  %33 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %32, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %34 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 0
  %35 = load <4 x float>, ptr addrspace(2) %34, align 16, !alias.scope !25, !noalias !28
  %36 = extractelement <4 x float> %35, i64 0
  %37 = fmul fast float %36, 5.500000e-01
  %38 = fmul fast float %18, f0x3F35C28F
  %39 = fadd fast float %37, %38
  %40 = tail call fast float @air.fast_sin.f32(float %39) #5
  %41 = insertelement <2 x float> undef, float %40, i64 0
  %42 = fmul fast float %36, 4.300000e-01
  %43 = fmul fast float %18, 5.200000e-01
  %44 = fsub fast float %42, %43
  %45 = tail call fast float @air.fast_cos.f32(float %44) #5
  %46 = insertelement <2 x float> %41, float %45, i64 1
  %47 = shufflevector <4 x float> %15, <4 x float> undef, <2 x i32> <i32 2, i32 2>
  %48 = shufflevector <4 x float> %15, <4 x float> undef, <2 x i32> <i32 3, i32 3>
  %49 = fmul fast float %13, 1.400000e-02
  %50 = fadd fast float %49, 4.000000e-03
  %51 = insertelement <2 x float> poison, float %50, i64 0
  %52 = shufflevector <2 x float> %51, <2 x float> poison, <2 x i32> zeroinitializer
  %53 = fmul fast <2 x float> %48, %47
  %54 = fmul fast <2 x float> %53, %52
  %55 = fmul fast <2 x float> %54, %46
  %56 = fadd fast <2 x float> %55, %1
  %57 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %56, <2 x float> zeroinitializer, <2 x float> splat (float 1.000000e+00)) #5
  %58 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %57, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %59 = extractvalue { <4 x float>, i8 } %58, 0
  %60 = extractelement <4 x float> %59, i64 3
  %61 = fcmp fast ogt float %60, 1.200000e-01
  br i1 %61, label %62, label %66

62:                                               ; preds = %9
  %63 = extractelement <4 x float> %59, i64 0
  %64 = fdiv fast float %63, %60
  %65 = tail call fast float @air.fast_clamp.f32(float %64, float 0.000000e+00, float 1.000000e+00) #5
  br label %66

66:                                               ; preds = %62, %9
  %67 = phi fast float [ %65, %62 ], [ %13, %9 ]
  %68 = fsub fast float %67, %13
  %69 = tail call fast float @air.fast_fabs.f32(float %68) #5
  %70 = extractelement <4 x float> %15, i64 3
  %71 = fmul fast float %69, %70
  %72 = fmul fast float %71, 7.000000e+00
  %73 = fmul fast float %67, 6.800000e-01
  %74 = fadd fast float %73, %22
  %75 = fmul fast float %71, f0x3F570A3D
  %76 = fadd fast float %74, %75
  %77 = insertelement <3 x float> poison, float %76, i64 0
  %78 = shufflevector <3 x float> %77, <3 x float> poison, <3 x i32> zeroinitializer
  %79 = fadd fast <3 x float> %78, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %80 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %79, i32 0) #8
  %81 = fmul fast <3 x float> %80, splat (float 6.000000e+00)
  %82 = fadd fast <3 x float> %81, splat (float -3.000000e+00)
  %83 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %82) #5
  %84 = fadd fast <3 x float> %83, splat (float -1.000000e+00)
  %85 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %84, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %86 = fsub fast float 1.000000e+00, %19
  %87 = tail call fast float @air.fast_fmin.f32(float %19, float %86) #5
  %88 = tail call fast float @air.fwidth.f32(float %17) #9
  %89 = tail call fast float @air.fast_fmax.f32(float %88, float 2.500000e-02) #5
  %90 = fadd fast float %89, 7.000000e-02
  %91 = fdiv fast float %87, %90
  %92 = tail call fast float @air.fast_clamp.f32(float %91, float 0.000000e+00, float 1.000000e+00) #5
  %93 = fmul fast float %92, %92
  %94 = fmul fast float %92, 2.000000e+00
  %95 = fsub fast float 3.000000e+00, %94
  %96 = fmul fast float %93, %95
  %97 = fsub fast float 1.000000e+00, %96
  %98 = fmul fast float %13, 5.000000e-01
  %99 = fadd fast float %98, 3.000000e-01
  %100 = insertelement <3 x float> poison, float %99, i64 0
  %101 = shufflevector <3 x float> %100, <3 x float> poison, <3 x i32> zeroinitializer
  %102 = fmul fast <3 x float> %33, %101
  %103 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %102, <3 x float> %85, <3 x float> splat (float 4.200000e-01)) #5
  %104 = insertelement <3 x float> poison, float %72, i64 0
  %105 = fmul fast <3 x float> %104, <float 2.800000e-01, float poison, float poison>
  %106 = insertelement <3 x float> poison, float %97, i64 0
  %107 = shufflevector <3 x float> %106, <3 x float> poison, <3 x i32> zeroinitializer
  %108 = shufflevector <4 x float> %21, <4 x float> undef, <3 x i32> zeroinitializer
  %109 = fmul fast <3 x float> %108, <float 4.500000e-01, float 4.800000e-01, float 5.000000e-01>
  %110 = fmul fast <3 x float> %109, %107
  %111 = fmul fast float %36, f0x3F666666
  %112 = fmul fast float %18, 1.400000e+00
  %113 = fadd fast float %111, %112
  %114 = tail call fast float @air.fast_sin.f32(float %113) #5
  %115 = fmul fast float %114, 8.000000e-02
  %116 = fadd fast float %115, 1.200000e-01
  %117 = insertelement <3 x float> poison, float %116, i64 0
  %118 = fadd fast <3 x float> %117, %105
  %119 = shufflevector <3 x float> %118, <3 x float> poison, <3 x i32> zeroinitializer
  %120 = fmul fast <3 x float> %119, %33
  %121 = fadd fast <3 x float> %110, %103
  %122 = fadd fast <3 x float> %121, %120
  %123 = shufflevector <4 x float> %21, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %124 = fmul fast <3 x float> %122, %123
  %125 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %124, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %126 = extractelement <3 x float> %125, i64 0
  %127 = extractelement <3 x float> %125, i64 1
  %128 = extractelement <3 x float> %125, i64 2
  %129 = tail call fast float @air.fast_fmax.f32(float %127, float %128) #5
  %130 = tail call fast float @air.fast_fmax.f32(float %126, float %129) #5
  %131 = fadd fast float %130, -5.000000e-03
  %132 = fmul fast float %131, f0x3FEADCC5
  %133 = tail call fast float @air.fast_clamp.f32(float %132, float 0.000000e+00, float 1.000000e+00) #5
  %134 = fmul fast float %133, 2.000000e+00
  %135 = fsub fast float 3.000000e+00, %134
  %136 = fmul fast float %133, %133
  %137 = fmul fast float %136, %7
  %138 = fmul fast float %137, %135
  %139 = insertelement <3 x float> poison, float %138, i64 0
  %140 = shufflevector <3 x float> %139, <3 x float> poison, <3 x i32> zeroinitializer
  %141 = fmul fast <3 x float> %140, %125
  %142 = shufflevector <3 x float> %141, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %143 = insertelement <4 x float> %142, float %138, i64 3
  br label %144

144:                                              ; preds = %66, %4
  %145 = phi <4 x float> [ %143, %66 ], [ zeroinitializer, %4 ]
  ret <4 x float> %145
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #10
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #10
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #10
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_clamp.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind willreturn }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent nounwind willreturn memory(argmem: read) }
attributes #8 = { nounwind }
attributes #9 = { convergent nounwind willreturn }
attributes #10 = { nounwind memory(none) }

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
!15 = !{ptr @gs_strata_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"map"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"gs_Uniforms", !"air.arg_name", !"u"}
!23 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26}
!26 = distinct !{!26, !27, !"air-alias-scope-arg(3)"}
!27 = distinct !{!27, !"air-alias-scopes(gs_strata_fragment)"}
!28 = !{!29}
!29 = distinct !{!29, !27, !"air-alias-scope-textures"}
