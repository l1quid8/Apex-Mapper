; ModuleID = 'air/083.bc'
source_filename = "cseq_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.CSeqUniforms = type { float, <2 x float>, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @cseq_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(40) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %8 = fadd fast <2 x float> %7, splat (float -1.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %8, float %13, i64 0
  %15 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %16 = load float, ptr addrspace(2) %15, align 4, !tbaa !29, !alias.scope !26
  %17 = tail call fast float @air.fast_clamp.f32(float %16, float 0.000000e+00, float 1.000000e+00) #4
  %18 = tail call fast float @air.mix.f32(float 1.700000e-01, float 3.400000e-01, float %17) #4
  %19 = insertelement <2 x float> poison, float %18, i64 0
  %20 = shufflevector <2 x float> %19, <2 x float> poison, <2 x i32> zeroinitializer
  %21 = fdiv fast <2 x float> %14, %20
  %22 = fadd fast <2 x float> %21, splat (float 5.000000e-01)
  %23 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %22) #4
  %24 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %25 = load float, ptr addrspace(2) %24, align 8, !tbaa !32, !alias.scope !26
  %26 = tail call fast float @air.fast_clamp.f32(float %25, float 0.000000e+00, float 1.000000e+00) #4
  %27 = tail call fast float @air.mix.f32(float 1.800000e-02, float 7.000000e-02, float %26) #4
  %28 = fmul fast float %27, %18
  %29 = extractelement <2 x float> %5, i64 0
  %30 = extractelement <2 x float> %5, i64 1
  %31 = tail call fast float @air.fast_fmin.f32(float %29, float %30) #4
  %32 = fdiv fast float 1.350000e+00, %31
  %33 = tail call fast float @air.fast_fmax.f32(float %32, float 1.200000e-03) #4
  %34 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %35 = load float, ptr addrspace(2) %34, align 4, !tbaa !33, !alias.scope !26
  %36 = tail call fast float @air.fast_clamp.f32(float %35, float 0.000000e+00, float 1.000000e+00) #4
  %37 = tail call fast float @air.mix.f32(float 2.500000e-02, float 1.600000e-01, float %36) #4
  %38 = tail call fast float @air.mix.f32(float 4.800000e-01, float f0x3F51EB85, float %36) #4
  %39 = fmul fast float %36, 4.500000e-01
  %40 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %41 = load float, ptr addrspace(2) %40, align 8, !tbaa !34, !alias.scope !26
  %42 = fmul fast float %41, %38
  %43 = fmul fast float %18, 7.000000e-02
  %44 = fmul fast float %18, 4.900000e-01
  br label %45

45:                                               ; preds = %51, %3
  %46 = phi float [ 0.000000e+00, %3 ], [ %108, %51 ]
  %47 = phi float [ 0.000000e+00, %3 ], [ %116, %51 ]
  %48 = phi float [ 0.000000e+00, %3 ], [ %117, %51 ]
  %49 = phi i32 [ -1, %3 ], [ %52, %51 ]
  %50 = tail call fast float @air.convert.f.f32.s.i32(i32 %49) #4
  br label %54

51:                                               ; preds = %54
  %52 = add nsw i32 %49, 1
  %53 = icmp eq i32 %52, 2
  br i1 %53, label %120, label %45, !llvm.loop !35

54:                                               ; preds = %54, %45
  %55 = phi float [ %46, %45 ], [ %108, %54 ]
  %56 = phi float [ %47, %45 ], [ %116, %54 ]
  %57 = phi float [ %48, %45 ], [ %117, %54 ]
  %58 = phi i32 [ -1, %45 ], [ %118, %54 ]
  %59 = tail call fast float @air.convert.f.f32.s.i32(i32 %58) #4
  %60 = insertelement <2 x float> undef, float %59, i64 0
  %61 = insertelement <2 x float> %60, float %50, i64 1
  %62 = fadd fast <2 x float> %61, %23
  %63 = fmul fast <2 x float> %62, %20
  %64 = tail call fast float @air.dot.v2f32(<2 x float> %62, <2 x float> %62) #4
  %65 = tail call fast float @air.fast_sqrt.f32(float %64) #4
  %66 = extractelement <2 x float> %62, i64 0
  %67 = tail call fast float @air.fast_fabs.f32(float %66) #4
  %68 = extractelement <2 x float> %62, i64 1
  %69 = tail call fast float @air.fast_fabs.f32(float %68) #4
  %70 = fadd fast float %69, %67
  %71 = fmul fast float %70, 5.800000e-01
  %72 = tail call fast float @air.mix.f32(float %65, float %71, float %39) #4
  %73 = fmul fast float %72, %37
  %74 = fsub fast float %42, %73
  %75 = tail call fast float @air.fast_fract.f32(float %74) #4
  %76 = fmul fast float %75, f0x40C90FDB
  %77 = tail call fast float @air.fast_cos.f32(float %76) #4
  %78 = fmul fast float %77, 5.000000e-01
  %79 = fsub fast float 5.000000e-01, %78
  %80 = fmul fast float %79, %79
  %81 = fmul fast float %79, 2.000000e+00
  %82 = fsub fast float 3.000000e+00, %81
  %83 = fmul fast float %80, %82
  %84 = fmul fast float %77, f0x40762761
  %85 = fsub fast float f0x405D89D7, %84
  %86 = tail call fast float @air.fast_clamp.f32(float %85, float 0.000000e+00, float 1.000000e+00) #4
  %87 = fmul fast float %86, %86
  %88 = fmul fast float %86, 2.000000e+00
  %89 = fsub fast float 3.000000e+00, %88
  %90 = fmul fast float %87, %89
  %91 = tail call fast float @air.mix.f32(float %43, float %44, float %83) #4
  %92 = fsub fast <2 x float> %14, %63
  %93 = tail call fast float @air.dot.v2f32(<2 x float> %92, <2 x float> %92) #4
  %94 = tail call fast float @air.fast_sqrt.f32(float %93) #4
  %95 = fsub fast float %94, %91
  %96 = tail call fast float @air.fast_fabs.f32(float %95) #4
  %97 = fsub fast float %96, %28
  %98 = fdiv fast float %97, %33
  %99 = tail call fast float @air.fast_clamp.f32(float %98, float 0.000000e+00, float 1.000000e+00) #4
  %100 = fmul fast float %99, %99
  %101 = fmul fast float %99, 2.000000e+00
  %102 = fsub fast float 3.000000e+00, %101
  %103 = fmul fast float %100, %102
  %104 = fsub fast float 1.000000e+00, %103
  %105 = fmul fast float %90, %104
  %106 = fadd fast float %105, %55
  %107 = fmul fast float %105, %55
  %108 = fsub fast float %106, %107
  %109 = fmul fast float %66, 1.370000e-01
  %110 = fmul fast float %68, 1.730000e-01
  %111 = fadd fast float %109, %110
  %112 = fmul fast float %75, 1.800000e-01
  %113 = fadd fast float %111, %112
  %114 = tail call fast float @air.fast_fract.f32(float %113) #4
  %115 = fmul fast float %105, %114
  %116 = fadd fast float %115, %56
  %117 = fadd fast float %105, %57
  %118 = add nsw i32 %58, 1
  %119 = icmp eq i32 %118, 2
  br i1 %119, label %51, label %54, !llvm.loop !37

120:                                              ; preds = %51
  %121 = fcmp fast ogt float %117, f0x38D1B717
  %122 = fdiv fast float %116, %117
  %123 = select fast i1 %121, float %122, float 0.000000e+00
  %124 = tail call fast float @air.fast_clamp.f32(float %108, float 0.000000e+00, float 1.000000e+00) #4
  %125 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %126 = load float, ptr addrspace(2) %125, align 4, !tbaa !38, !alias.scope !26
  %127 = tail call fast float @air.fast_clamp.f32(float %126, float 0.000000e+00, float 1.000000e+00) #4
  %128 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %129 = load float, ptr addrspace(2) %128, align 8, !tbaa !39, !alias.scope !26
  %130 = fmul fast float %127, %123
  %131 = fadd fast float %129, %130
  %132 = tail call fast float @air.fast_fract.f32(float %131) #4
  %133 = insertelement <3 x float> poison, float %132, i64 0
  %134 = shufflevector <3 x float> %133, <3 x float> poison, <3 x i32> zeroinitializer
  %135 = fadd fast <3 x float> %134, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %136 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %135, i32 0) #5
  %137 = fmul fast float %124, 1.040000e+00
  %138 = tail call fast float @air.fast_clamp.f32(float %137, float 0.000000e+00, float 1.000000e+00) #4
  %139 = fcmp fast ugt float %138, 5.000000e-05
  br i1 %139, label %140, label %163

140:                                              ; preds = %120
  %141 = fptrunc float %138 to half
  %142 = fmul fast <3 x float> %136, splat (float 6.000000e+00)
  %143 = fadd fast <3 x float> %142, splat (float -3.000000e+00)
  %144 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %143) #4
  %145 = fadd fast <3 x float> %144, splat (float -1.000000e+00)
  %146 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %145, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %147 = tail call fast float @air.mix.f32(float 9.200000e-01, float 7.800000e-01, float %127) #4
  %148 = insertelement <3 x float> poison, float %147, i64 0
  %149 = shufflevector <3 x float> %148, <3 x float> poison, <3 x i32> zeroinitializer
  %150 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %146, <3 x float> %149) #4
  %151 = insertelement <3 x float> poison, float %124, i64 0
  %152 = shufflevector <3 x float> %151, <3 x float> poison, <3 x i32> zeroinitializer
  %153 = fmul fast <3 x float> %150, %152
  %154 = fmul fast float %124, %124
  %155 = fmul fast float %154, 1.200000e-01
  %156 = insertelement <3 x float> poison, float %155, i64 0
  %157 = shufflevector <3 x float> %156, <3 x float> poison, <3 x i32> zeroinitializer
  %158 = fadd fast <3 x float> %153, %157
  %159 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %158, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %160 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %159) #4
  %161 = shufflevector <3 x half> %160, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %162 = insertelement <4 x half> %161, half %141, i64 3
  br label %163

163:                                              ; preds = %140, %120
  %164 = phi <4 x half> [ %162, %140 ], [ zeroinitializer, %120 ]
  ret <4 x half> %164
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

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
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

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
!15 = !{ptr @cseq_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 40, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 40, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"CSeqUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"rainbow", i32 24, i32 4, i32 0, !"float", !"speed", i32 28, i32 4, i32 0, !"float", !"cellSize", i32 32, i32 4, i32 0, !"float", !"ringWidth", i32 36, i32 4, i32 0, !"float", !"sequence"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(cseq_fragment)"}
!29 = !{!30, !31, i64 28}
!30 = !{!"_ZTS12CSeqUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 32}
!33 = !{!30, !31, i64 36}
!34 = !{!30, !31, i64 0}
!35 = distinct !{!35, !36}
!36 = !{!"llvm.loop.mustprogress"}
!37 = distinct !{!37, !36}
!38 = !{!30, !31, i64 20}
!39 = !{!30, !31, i64 16}
