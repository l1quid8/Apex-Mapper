; ModuleID = 'air/152.bc'
source_filename = "gb_glow_border_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SCUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @gb_glow_border_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %8 = load float, ptr addrspace(2) %7, align 8, !tbaa !29, !alias.scope !26
  %9 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %10 = load float, ptr addrspace(2) %9, align 8, !tbaa !32, !alias.scope !26
  %11 = tail call fast float @air.fast_fmax.f32(float %10, float 5.000000e-04) #4
  %12 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %13 = load float, ptr addrspace(2) %12, align 4, !tbaa !33, !alias.scope !26
  %14 = tail call fast float @air.fast_fmax.f32(float %13, float 0.000000e+00) #4
  %15 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !34, !alias.scope !26
  %17 = tail call fast float @air.fast_fmax.f32(float %16, float 1.000000e-01) #4
  %18 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %19 = load float, ptr addrspace(2) %18, align 8, !tbaa !35, !alias.scope !26
  %20 = tail call fast float @air.fast_clamp.f32(float %19, float 0.000000e+00, float 1.000000e+00) #4
  %21 = tail call fast float @air.fast_clamp.f32(float %20, float 0.000000e+00, float 1.000000e+00) #4
  %22 = fmul fast float %21, %21
  %23 = fmul fast float %21, 2.000000e+00
  %24 = fsub fast float 3.000000e+00, %23
  %25 = fmul fast float %22, %24
  %26 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %27 = fadd fast <2 x float> %26, splat (float -1.000000e+00)
  %28 = extractelement <2 x float> %6, i64 0
  %29 = extractelement <2 x float> %6, i64 1
  %30 = fdiv fast float %28, %29
  %31 = extractelement <2 x float> %27, i64 0
  %32 = fmul fast float %30, %31
  %33 = insertelement <2 x float> %27, float %32, i64 0
  %34 = insertelement <2 x float> <float poison, float 1.000000e+00>, float %30, i64 0
  %35 = tail call fast <2 x float> @air.fast_fabs.v2f32(<2 x float> %33) #4
  %36 = fsub fast <2 x float> %35, %34
  %37 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %36, <2 x float> zeroinitializer) #4
  %38 = tail call fast float @air.dot.v2f32(<2 x float> %37, <2 x float> %37) #4
  %39 = tail call fast float @air.fast_sqrt.f32(float %38) #4
  %40 = extractelement <2 x float> %36, i64 0
  %41 = extractelement <2 x float> %36, i64 1
  %42 = tail call fast float @air.fast_fmax.f32(float %40, float %41) #4
  %43 = tail call fast float @air.fast_fmin.f32(float %42, float 0.000000e+00) #4
  %44 = fadd fast float %43, %39
  %45 = tail call fast float @air.fast_fabs.f32(float %44) #4
  %46 = fsub fast float %45, %11
  %47 = tail call fast float @air.fast_fmin.f32(float %28, float %29) #4
  %48 = fmul fast float %46, 5.000000e-01
  %49 = fmul fast float %48, %47
  %50 = tail call fast float @air.fast_clamp.f32(float %49, float 0.000000e+00, float 1.000000e+00) #4
  %51 = fmul fast float %50, %50
  %52 = fmul fast float %50, 2.000000e+00
  %53 = fsub fast float 3.000000e+00, %52
  %54 = fmul fast float %51, %53
  %55 = fsub fast float 1.000000e+00, %54
  %56 = fneg fast float %17
  %57 = fmul fast float %45, %56
  %58 = fmul fast float %57, 1.200000e+00
  %59 = tail call fast float @air.fast_exp.f32(float %58) #4
  %60 = fmul fast float %57, 3.500000e-01
  %61 = tail call fast float @air.fast_exp.f32(float %60) #4
  %62 = fmul fast float %57, 1.000000e-01
  %63 = tail call fast float @air.fast_exp.f32(float %62) #4
  %64 = fmul fast float %61, 1.200000e+00
  %65 = fadd fast float %64, %59
  %66 = fmul fast float %63, f0x3F666666
  %67 = fadd fast float %65, %66
  %68 = fmul fast float %67, %14
  %69 = fmul fast float %8, 2.000000e+00
  %70 = tail call fast float @air.fast_sin.f32(float %69) #4
  %71 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %72 = load float, ptr addrspace(2) %71, align 8, !tbaa !36, !alias.scope !26
  %73 = fmul fast float %72, %70
  %74 = fadd fast float %73, 1.000000e+00
  %75 = tail call fast float @air.fast_fabs.f32(float %32) #4
  %76 = tail call fast float @air.fast_fmax.f32(float %30, float f0x358637BD) #4
  %77 = fdiv fast float %75, %76
  %78 = extractelement <2 x float> %27, i64 1
  %79 = tail call fast float @air.fast_fabs.f32(float %78) #4
  %80 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float f0x358637BD) #4
  %81 = fdiv fast float %79, %80
  %82 = fneg fast float %30
  %83 = tail call fast float @air.fast_clamp.f32(float %32, float %82, float %30) #4
  %84 = tail call fast float @air.fast_clamp.f32(float %78, float -1.000000e+00, float 1.000000e+00) #4
  %85 = fadd fast float %30, 1.000000e+00
  %86 = fmul fast float %85, 4.000000e+00
  %87 = fcmp fast oge float %81, %77
  %88 = fcmp fast oge float %78, 0.000000e+00
  %89 = select i1 %87, i1 %88, i1 false
  br i1 %89, label %90, label %92

90:                                               ; preds = %3
  %91 = fsub fast float %30, %83
  br label %111

92:                                               ; preds = %3
  %93 = fcmp fast ogt float %77, %81
  %94 = fcmp fast ole float %32, 0.000000e+00
  %95 = select i1 %93, i1 %94, i1 false
  br i1 %95, label %96, label %100

96:                                               ; preds = %92
  %97 = fmul fast float %30, 2.000000e+00
  %98 = fadd fast float %97, 1.000000e+00
  %99 = fsub fast float %98, %84
  br label %111

100:                                              ; preds = %92
  %101 = fcmp fast olt float %78, 0.000000e+00
  %102 = select i1 %87, i1 %101, i1 false
  br i1 %102, label %103, label %107

103:                                              ; preds = %100
  %104 = fmul fast float %30, 3.000000e+00
  %105 = fadd fast float %104, 2.000000e+00
  %106 = fadd fast float %105, %83
  br label %111

107:                                              ; preds = %100
  %108 = fmul fast float %30, 4.000000e+00
  %109 = fadd fast float %108, 3.000000e+00
  %110 = fadd fast float %109, %84
  br label %111

111:                                              ; preds = %107, %103, %96, %90
  %112 = phi float [ %91, %90 ], [ %99, %96 ], [ %106, %103 ], [ %110, %107 ]
  %113 = tail call fast float @air.fast_fmax.f32(float %86, float f0x358637BD) #4
  %114 = fdiv fast float %112, %113
  %115 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %116 = load float, ptr addrspace(2) %115, align 4, !tbaa !37, !alias.scope !26
  %117 = tail call fast float @air.fast_fract.f32(float %116) #4
  %118 = fadd fast float %117, %114
  %119 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %120 = load float, ptr addrspace(2) %119, align 4, !tbaa !38, !alias.scope !26
  %121 = fadd fast float %118, %120
  %122 = tail call fast float @air.fast_fract.f32(float %121) #4
  %123 = insertelement <3 x float> poison, float %117, i64 0
  %124 = shufflevector <3 x float> %123, <3 x float> poison, <3 x i32> zeroinitializer
  %125 = fadd fast <3 x float> %124, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %126 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %125, i32 0) #5
  %127 = insertelement <3 x float> poison, float %122, i64 0
  %128 = shufflevector <3 x float> %127, <3 x float> poison, <3 x i32> zeroinitializer
  %129 = fadd fast <3 x float> %128, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %130 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %129, i32 0) #5
  %131 = fmul fast float %68, f0x3F666666
  %132 = fadd fast float %131, %55
  %133 = tail call fast float @air.fast_clamp.f32(float %132, float 0.000000e+00, float 1.000000e+00) #4
  %134 = fcmp fast olt float %133, 5.000000e-05
  br i1 %134, label %170, label %135

135:                                              ; preds = %111
  %136 = fmul fast <3 x float> %130, splat (float 6.000000e+00)
  %137 = fadd fast <3 x float> %136, splat (float -3.000000e+00)
  %138 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %137) #4
  %139 = fadd fast <3 x float> %138, splat (float -1.000000e+00)
  %140 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %139, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %141 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %140, <3 x float> splat (float f0x3F733333)) #4
  %142 = fmul fast <3 x float> %126, splat (float 6.000000e+00)
  %143 = fadd fast <3 x float> %142, splat (float -3.000000e+00)
  %144 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %143) #4
  %145 = fadd fast <3 x float> %144, splat (float -1.000000e+00)
  %146 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %145, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %147 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %146, <3 x float> splat (float f0x3F733333)) #4
  %148 = insertelement <3 x float> poison, float %25, i64 0
  %149 = shufflevector <3 x float> %148, <3 x float> poison, <3 x i32> zeroinitializer
  %150 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %147, <3 x float> %141, <3 x float> %149) #4
  %151 = fmul fast float %55, 3.000000e+00
  %152 = fmul fast float %68, 3.800000e+00
  %153 = fadd fast float %152, %151
  %154 = insertelement <3 x float> poison, float %153, i64 0
  %155 = insertelement <3 x float> poison, float %74, i64 0
  %156 = fmul fast <3 x float> %154, %155
  %157 = shufflevector <3 x float> %156, <3 x float> poison, <3 x i32> zeroinitializer
  %158 = fmul fast <3 x float> %157, %150
  %159 = extractelement <3 x float> %158, i64 0
  %160 = fptrunc float %159 to half
  %161 = insertelement <4 x half> undef, half %160, i64 0
  %162 = extractelement <3 x float> %158, i64 1
  %163 = fptrunc float %162 to half
  %164 = insertelement <4 x half> %161, half %163, i64 1
  %165 = extractelement <3 x float> %158, i64 2
  %166 = fptrunc float %165 to half
  %167 = insertelement <4 x half> %164, half %166, i64 2
  %168 = fptrunc float %133 to half
  %169 = insertelement <4 x half> %167, half %168, i64 3
  br label %170

170:                                              ; preds = %135, %111
  %171 = phi <4 x half> [ %169, %135 ], [ zeroinitializer, %111 ]
  ret <4 x half> %171
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fabs.v2f32(<2 x float>) local_unnamed_addr #1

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
!15 = !{ptr @gb_glow_border_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"GBUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"thickness", i32 20, i32 4, i32 0, !"float", !"glowAmount", i32 24, i32 4, i32 0, !"float", !"glowFalloff", i32 28, i32 4, i32 0, !"float", !"hue", i32 32, i32 4, i32 0, !"float", !"rainbowMode", i32 36, i32 4, i32 0, !"float", !"rainbowSpeed", i32 40, i32 4, i32 0, !"float", !"pulseAmount", i32 44, i32 4, i32 0, !"float", !"rainbowPhase"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(gb_glow_border_frag)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS10GBUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 16}
!33 = !{!30, !31, i64 20}
!34 = !{!30, !31, i64 24}
!35 = !{!30, !31, i64 32}
!36 = !{!30, !31, i64 40}
!37 = !{!30, !31, i64 28}
!38 = !{!30, !31, i64 44}
