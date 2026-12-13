; ModuleID = 'air/143.bc'
source_filename = "osw_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.NeonGridUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @osw_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(56) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %8 = fmul fast <2 x float> %7, splat (float 2.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %8, float %13, i64 0
  %15 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %18 = load float, ptr addrspace(2) %17, align 4, !tbaa !32, !alias.scope !26
  %19 = tail call fast float @air.fast_fmax.f32(float 5.000000e-02, float %18) #4
  %20 = insertelement <2 x float> poison, float %19, i64 0
  %21 = shufflevector <2 x float> %20, <2 x float> poison, <2 x i32> zeroinitializer
  %22 = fdiv fast <2 x float> %14, %21
  %23 = tail call fast float @air.dot.v2f32(<2 x float> %22, <2 x float> %22) #4
  %24 = tail call fast float @air.fast_sqrt.f32(float %23) #4
  %25 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %26 = load float, ptr addrspace(2) %25, align 8, !tbaa !33, !alias.scope !26
  %27 = fmul fast float %26, %24
  %28 = fmul fast float %16, 3.500000e-01
  %29 = fadd fast float %27, %28
  %30 = tail call fast float @air.fast_sin.f32(float %29) #4
  %31 = tail call fast float @air.fast_cos.f32(float %29) #4
  %32 = extractelement <2 x float> %22, i64 0
  %33 = fmul fast float %31, %32
  %34 = extractelement <2 x float> %22, i64 1
  %35 = fmul fast float %30, %34
  %36 = fsub fast float %33, %35
  %37 = insertelement <2 x float> undef, float %36, i64 0
  %38 = fmul fast float %30, %32
  %39 = fmul fast float %31, %34
  %40 = fadd fast float %39, %38
  %41 = insertelement <2 x float> %37, float %40, i64 1
  %42 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %43 = load float, ptr addrspace(2) %42, align 4, !tbaa !34, !alias.scope !26
  %44 = fmul fast <2 x float> %41, splat (float 1.700000e+00)
  %45 = insertelement <2 x float> undef, float %16, i64 0
  %46 = fneg fast float %16
  %47 = insertelement <2 x float> %45, float %46, i64 1
  %48 = fadd fast <2 x float> %44, %47
  %49 = tail call fast float @air.dot.v2f32(<2 x float> %48, <2 x float> <float 1.298980e+01, float 7.823300e+01>) #4
  %50 = tail call fast float @air.fast_sin.f32(float %49) #4
  %51 = fmul fast float %50, f0x472AEE8C
  %52 = tail call fast float @air.fast_fract.f32(float %51) #4
  %53 = fmul fast <2 x float> %41, splat (float 3.100000e+00)
  %54 = insertelement <2 x float> undef, float %46, i64 0
  %55 = insertelement <2 x float> %54, float %16, i64 1
  %56 = fadd fast <2 x float> %53, %55
  %57 = tail call fast float @air.dot.v2f32(<2 x float> %56, <2 x float> <float 1.298980e+01, float 7.823300e+01>) #4
  %58 = tail call fast float @air.fast_sin.f32(float %57) #4
  %59 = fmul fast float %58, f0x472AEE8C
  %60 = tail call fast float @air.fast_fract.f32(float %59) #4
  %61 = fmul fast float %43, 2.000000e-01
  %62 = insertelement <2 x float> poison, float %61, i64 0
  %63 = shufflevector <2 x float> %62, <2 x float> poison, <2 x i32> zeroinitializer
  %64 = fmul fast float %40, 1.800000e+00
  %65 = fmul fast float %16, 2.100000e+00
  %66 = fadd fast float %64, %65
  %67 = fmul fast float %52, 6.000000e+00
  %68 = fadd fast float %66, %67
  %69 = tail call fast float @air.fast_sin.f32(float %68) #4
  %70 = insertelement <2 x float> undef, float %69, i64 0
  %71 = fmul fast float %36, 1.500000e+00
  %72 = fmul fast float %16, -1.700000e+00
  %73 = fadd fast float %71, %72
  %74 = fmul fast float %60, 6.000000e+00
  %75 = fadd fast float %73, %74
  %76 = tail call fast float @air.fast_sin.f32(float %75) #4
  %77 = insertelement <2 x float> %70, float %76, i64 1
  %78 = fmul fast <2 x float> %77, %63
  %79 = fadd fast <2 x float> %78, %41
  %80 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %81 = load float, ptr addrspace(2) %80, align 8, !tbaa !35, !alias.scope !26
  %82 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %81) #4
  %83 = extractelement <2 x float> %79, i64 0
  %84 = extractelement <2 x float> %79, i64 1
  %85 = fmul fast float %84, 3.500000e-01
  %86 = fadd fast float %85, %83
  %87 = fmul fast float %86, %82
  %88 = fmul fast float %16, 1.200000e+00
  %89 = fadd fast float %87, %88
  %90 = tail call fast float @air.fast_sin.f32(float %89) #4
  %91 = fmul fast float %83, 3.000000e-01
  %92 = fsub fast float %84, %91
  %93 = fmul fast float %92, %82
  %94 = fmul fast float %16, f0x3F666666
  %95 = fsub fast float %93, %94
  %96 = tail call fast float @air.fast_sin.f32(float %95) #4
  %97 = fmul fast float %90, 5.500000e-01
  %98 = fmul fast float %96, 4.500000e-01
  %99 = fadd fast float %98, %97
  %100 = tail call fast float @air.fast_fabs.f32(float %99) #4
  %101 = fmul fast float %100, -2.600000e+00
  %102 = tail call fast float @air.fast_exp.f32(float %101) #4
  %103 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %104 = load float, ptr addrspace(2) %103, align 8, !tbaa !36, !alias.scope !26
  %105 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %104) #4
  %106 = fmul fast float %16, 1.200000e-01
  %107 = fmul fast float %99, 1.800000e-01
  %108 = fadd fast float %107, %106
  %109 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %110 = load float, ptr addrspace(2) %109, align 4, !tbaa !37, !alias.scope !26
  %111 = fmul fast float %110, f0x3E22F983
  %112 = fadd fast float %108, %111
  %113 = tail call fast float @air.fast_fract.f32(float %112) #4
  %114 = insertelement <3 x float> poison, float %113, i64 0
  %115 = shufflevector <3 x float> %114, <3 x float> poison, <3 x i32> zeroinitializer
  %116 = fadd fast <3 x float> %115, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %117 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %116, i32 0) #5
  %118 = fmul fast <3 x float> %117, splat (float 6.000000e+00)
  %119 = fadd fast <3 x float> %118, splat (float -3.000000e+00)
  %120 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %119) #4
  %121 = fadd fast <3 x float> %120, splat (float -1.000000e+00)
  %122 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %121, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %123 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %122, <3 x float> splat (float f0x3F666666)) #4
  %124 = fmul fast float %99, f0x3F200001
  %125 = fadd fast float %124, f0x3F000001
  %126 = tail call fast float @air.fast_clamp.f32(float %125, float 0.000000e+00, float 1.000000e+00) #4
  %127 = fmul fast float %126, 2.000000e+00
  %128 = fsub fast float 3.000000e+00, %127
  %129 = fmul fast float %126, %126
  %130 = fmul fast float %129, 6.500000e-01
  %131 = fmul fast float %130, %128
  %132 = fadd fast float %131, 3.500000e-01
  %133 = insertelement <3 x float> poison, float %132, i64 0
  %134 = fmul fast float %102, 3.500000e-01
  %135 = fmul fast float %134, %105
  %136 = insertelement <3 x float> poison, float %135, i64 0
  %137 = fadd fast <3 x float> %133, %136
  %138 = shufflevector <3 x float> %137, <3 x float> poison, <3 x i32> zeroinitializer
  %139 = fmul fast <3 x float> %138, %123
  %140 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %141 = load float, ptr addrspace(2) %140, align 8, !tbaa !38, !alias.scope !26
  %142 = tail call fast float @air.fast_clamp.f32(float %141, float 0.000000e+00, float 1.000000e+00) #4
  %143 = tail call fast float @air.dot.v3f32(<3 x float> %139, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %144 = insertelement <3 x float> poison, float %143, i64 0
  %145 = shufflevector <3 x float> %144, <3 x float> poison, <3 x i32> zeroinitializer
  %146 = fmul fast float %142, 5.500000e-01
  %147 = insertelement <3 x float> poison, float %146, i64 0
  %148 = shufflevector <3 x float> %147, <3 x float> poison, <3 x i32> zeroinitializer
  %149 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %139, <3 x float> %145, <3 x float> %148) #4
  %150 = fmul fast float %142, 6.500000e-01
  %151 = fsub fast float 1.000000e+00, %150
  %152 = insertelement <3 x float> poison, float %151, i64 0
  %153 = shufflevector <3 x float> %152, <3 x float> poison, <3 x i32> zeroinitializer
  %154 = fmul fast <3 x float> %153, %149
  %155 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %156 = load float, ptr addrspace(2) %155, align 4, !tbaa !39, !alias.scope !26
  %157 = tail call fast float @air.fast_clamp.f32(float %156, float 0.000000e+00, float 3.000000e+00) #4
  %158 = fadd fast <3 x float> %154, splat (float -5.000000e-01)
  %159 = insertelement <3 x float> poison, float %157, i64 0
  %160 = shufflevector <3 x float> %159, <3 x float> poison, <3 x i32> zeroinitializer
  %161 = fmul fast <3 x float> %160, %158
  %162 = fadd fast <3 x float> %161, splat (float 5.000000e-01)
  %163 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %162, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %164 = shufflevector <3 x float> %163, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %165 = insertelement <4 x float> %164, float 1.000000e+00, i64 3
  ret <4 x float> %165
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @osw_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 56, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 56, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"OilSwirlUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"speed", i32 20, i32 4, i32 0, !"float", !"zoom", i32 24, i32 4, i32 0, !"float", !"swirl", i32 28, i32 4, i32 0, !"float", !"warp", i32 32, i32 4, i32 0, !"float", !"bands", i32 36, i32 4, i32 0, !"float", !"colorShift", i32 40, i32 4, i32 0, !"float", !"glow", i32 44, i32 4, i32 0, !"float", !"contrast", i32 48, i32 4, i32 0, !"float", !"darkness"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(osw_fragment)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS16OilSwirlUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 20}
!33 = !{!30, !31, i64 24}
!34 = !{!30, !31, i64 28}
!35 = !{!30, !31, i64 32}
!36 = !{!30, !31, i64 40}
!37 = !{!30, !31, i64 36}
!38 = !{!30, !31, i64 48}
!39 = !{!30, !31, i64 44}
