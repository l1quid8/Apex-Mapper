; ModuleID = 'air/104.bc'
source_filename = "tl_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BJ_Uniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @tl_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 5
  %5 = load float, ptr addrspace(2) %4, align 4, !tbaa !23, !alias.scope !28
  %6 = tail call fast float @air.fast_round.f32(float %5) #4
  %7 = tail call fast float @air.fast_clamp.f32(float %6, float 1.000000e+00, float 8.000000e+00) #4
  %8 = tail call i32 @air.convert.s.i32.f.f32(float %7) #4
  %9 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %10 = load float, ptr addrspace(2) %9, align 8, !tbaa !31, !alias.scope !28
  %11 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %10) #4
  %12 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 0
  %13 = load float, ptr addrspace(2) %12, align 8, !tbaa !32, !alias.scope !28
  %14 = icmp sgt i32 %8, 0
  br i1 %14, label %15, label %103

15:                                               ; preds = %3
  %16 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %17 = load float, ptr addrspace(2) %16, align 4, !tbaa !33, !alias.scope !28
  %18 = tail call fast float @air.fast_fmax.f32(float f0x38D1B717, float %17) #4
  %19 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %20 = load float, ptr addrspace(2) %19, align 8, !tbaa !34, !alias.scope !28
  %21 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %20) #4
  %22 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 4
  %23 = load float, ptr addrspace(2) %22, align 8, !tbaa !35, !alias.scope !28
  %24 = fmul fast float %23, f0x40C90FDB
  %25 = tail call fast float @air.fast_cos.f32(float %24) #4
  %26 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %27 = load <2 x float>, ptr addrspace(2) %26, align 8, !tbaa !36, !alias.scope !28
  %28 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %27, <2 x float> splat (float 1.000000e+00)) #4
  %29 = extractelement <2 x float> %28, i64 0
  %30 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %31 = fmul fast <2 x float> %30, splat (float 2.000000e+00)
  %32 = extractelement <2 x float> %31, i64 0
  %33 = fmul fast float %29, %32
  %34 = extractelement <2 x float> %28, i64 1
  %35 = fdiv fast float %33, %34
  %36 = fmul fast float %35, %25
  %37 = tail call fast float @air.fast_sin.f32(float %24) #4
  %38 = extractelement <2 x float> %31, i64 1
  %39 = fmul fast float %37, %38
  %40 = fsub fast float %36, %39
  %41 = insertelement <2 x float> undef, float %40, i64 0
  %42 = fmul fast float %25, %38
  %43 = fmul fast float %35, %37
  %44 = fadd fast float %43, %42
  %45 = insertelement <2 x float> %41, float %44, i64 1
  %46 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 3
  %47 = load float, ptr addrspace(2) %46, align 4, !tbaa !37, !alias.scope !28
  %48 = tail call fast float @air.fast_fmax.f32(float 5.000000e-02, float %47) #4
  %49 = insertelement <2 x float> poison, float %48, i64 0
  %50 = shufflevector <2 x float> %49, <2 x float> poison, <2 x i32> zeroinitializer
  %51 = fdiv fast <2 x float> %45, %50
  %52 = extractelement <2 x float> %51, i64 0
  %53 = extractelement <2 x float> %51, i64 1
  %54 = insertelement <2 x float> poison, float %21, i64 0
  %55 = shufflevector <2 x float> %54, <2 x float> poison, <2 x i32> zeroinitializer
  %56 = add nsw i32 %8, -1
  %57 = call i32 @llvm.umin.i32(i32 %56, i32 7)
  br label %58

58:                                               ; preds = %58, %15
  %59 = phi <2 x float> [ <float 6.000000e-01, float 8.000000e-01>, %15 ], [ %91, %58 ]
  %60 = phi <2 x float> [ <float -8.000000e-01, float 6.000000e-01>, %15 ], [ %99, %58 ]
  %61 = phi <2 x float> [ zeroinitializer, %15 ], [ %83, %58 ]
  %62 = phi float [ %18, %15 ], [ %100, %58 ]
  %63 = phi i32 [ 0, %15 ], [ %101, %58 ]
  %64 = extractelement <2 x float> %59, i64 0
  %65 = extractelement <2 x float> %60, i64 0
  %66 = extractelement <2 x float> %59, i64 1
  %67 = fmul fast float %66, %52
  %68 = extractelement <2 x float> %60, i64 1
  %69 = fmul fast float %68, %53
  %70 = fadd fast float %69, %67
  %71 = fmul fast float %70, %62
  %72 = fadd fast float %71, %13
  %73 = tail call fast float @air.convert.f.f32.s.i32(i32 %63) #4
  %74 = fadd fast float %72, %73
  %75 = fmul fast <2 x float> %59, %55
  %76 = tail call fast float @air.fast_sin.f32(float %74) #4
  %77 = insertelement <2 x float> poison, float %76, i64 0
  %78 = shufflevector <2 x float> %77, <2 x float> poison, <2 x i32> zeroinitializer
  %79 = fmul fast <2 x float> %75, %78
  %80 = insertelement <2 x float> poison, float %62, i64 0
  %81 = shufflevector <2 x float> %80, <2 x float> poison, <2 x i32> zeroinitializer
  %82 = fdiv fast <2 x float> %79, %81
  %83 = fadd fast <2 x float> %82, %61
  %84 = fmul fast float %64, 6.000000e-01
  %85 = fmul fast float %66, 8.000000e-01
  %86 = fsub fast float %84, %85
  %87 = insertelement <2 x float> undef, float %86, i64 0
  %88 = fmul fast float %64, 8.000000e-01
  %89 = fmul fast float %66, 6.000000e-01
  %90 = fadd fast float %89, %88
  %91 = insertelement <2 x float> %87, float %90, i64 1
  %92 = fmul fast float %65, 6.000000e-01
  %93 = fmul fast float %68, 8.000000e-01
  %94 = fsub fast float %92, %93
  %95 = insertelement <2 x float> undef, float %94, i64 0
  %96 = fmul fast float %65, 8.000000e-01
  %97 = fmul fast float %68, 6.000000e-01
  %98 = fadd fast float %97, %96
  %99 = insertelement <2 x float> %95, float %98, i64 1
  %100 = fmul fast float %62, %11
  %101 = add nuw nsw i32 %63, 1
  %102 = icmp eq i32 %63, %57
  br i1 %102, label %103, label %58, !llvm.loop !38

103:                                              ; preds = %58, %3
  %104 = phi <2 x float> [ zeroinitializer, %3 ], [ %83, %58 ]
  %105 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 9
  %106 = load float, ptr addrspace(2) %105, align 4, !tbaa !40, !alias.scope !28
  %107 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %106) #4
  %108 = insertelement <3 x float> poison, float %13, i64 0
  %109 = shufflevector <3 x float> %108, <3 x float> poison, <3 x i32> zeroinitializer
  %110 = extractelement <2 x float> %104, i64 0
  %111 = insertelement <3 x float> undef, float %110, i64 0
  %112 = extractelement <2 x float> %104, i64 1
  %113 = insertelement <3 x float> %111, float %112, i64 1
  %114 = fadd fast float %110, %112
  %115 = insertelement <3 x float> %113, float %114, i64 2
  %116 = fmul fast float %107, 8.000000e-02
  %117 = fadd fast float %116, 2.000000e-02
  %118 = insertelement <3 x float> poison, float %117, i64 0
  %119 = shufflevector <3 x float> %118, <3 x float> poison, <3 x i32> zeroinitializer
  %120 = fmul fast <3 x float> %119, %115
  %121 = fadd fast <3 x float> %109, <float 0.000000e+00, float 2.000000e+00, float 4.000000e+00>
  %122 = fadd fast <3 x float> %121, %120
  %123 = tail call fast <3 x float> @air.fast_cos.v3f32(<3 x float> %122) #4
  %124 = fmul fast <3 x float> %123, splat (float 5.000000e-01)
  %125 = fadd fast <3 x float> %124, splat (float 5.000000e-01)
  %126 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %127 = load float, ptr addrspace(2) %126, align 8, !tbaa !41, !alias.scope !28
  %128 = fsub fast float %110, %112
  %129 = fmul fast float %128, 1.500000e-01
  %130 = fmul fast float %107, 6.000000e-02
  %131 = fadd fast float %130, f0x3C23D70A
  %132 = fmul fast float %129, %131
  %133 = fmul fast float %13, 8.000000e-02
  %134 = fadd fast float %127, %133
  %135 = fadd fast float %134, %132
  %136 = tail call fast float @air.fast_fract.f32(float %135) #4
  %137 = insertelement <3 x float> poison, float %136, i64 0
  %138 = shufflevector <3 x float> %137, <3 x float> poison, <3 x i32> zeroinitializer
  %139 = fadd fast <3 x float> %138, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %140 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %139, i32 0) #6
  %141 = fmul fast <3 x float> %140, splat (float 6.000000e+00)
  %142 = fadd fast <3 x float> %141, splat (float -3.000000e+00)
  %143 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %142) #4
  %144 = fadd fast <3 x float> %143, splat (float -1.000000e+00)
  %145 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %144, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %146 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %145, <3 x float> splat (float f0x3F733333)) #4
  %147 = fmul fast <3 x float> %146, %125
  %148 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %125, <3 x float> %147, <3 x float> splat (float 3.500000e-01)) #4
  %149 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 12
  %150 = load float, ptr addrspace(2) %149, align 8, !tbaa !42, !alias.scope !28
  %151 = tail call fast float @air.fast_clamp.f32(float %150, float 0.000000e+00, float 1.000000e+00) #4
  %152 = fsub fast float 1.000000e+00, %151
  %153 = insertelement <3 x float> poison, float %152, i64 0
  %154 = shufflevector <3 x float> %153, <3 x float> poison, <3 x i32> zeroinitializer
  %155 = fmul fast <3 x float> %154, %148
  %156 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 11
  %157 = load float, ptr addrspace(2) %156, align 4, !tbaa !43, !alias.scope !28
  %158 = tail call fast float @air.fast_clamp.f32(float %157, float 0.000000e+00, float 3.000000e+00) #4
  %159 = fadd fast <3 x float> %155, splat (float -5.000000e-01)
  %160 = insertelement <3 x float> poison, float %158, i64 0
  %161 = shufflevector <3 x float> %160, <3 x float> poison, <3 x i32> zeroinitializer
  %162 = fmul fast <3 x float> %159, %161
  %163 = fadd fast <3 x float> %162, splat (float 5.000000e-01)
  %164 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %163, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %165 = tail call fast <3 x float> @air.fast_sqrt.v3f32(<3 x float> %164) #4
  %166 = shufflevector <3 x float> %165, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %167 = insertelement <4 x float> %166, float 1.000000e+00, i64 3
  ret <4 x float> %167
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sqrt.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #7
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #7
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #7
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_cos.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #6 = { nounwind }
attributes #7 = { nounwind memory(none) }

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
!15 = !{ptr @tl_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"TurboLenceUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"speed", i32 20, i32 4, i32 0, !"float", !"zoom", i32 24, i32 4, i32 0, !"float", !"rotation", i32 28, i32 4, i32 0, !"float", !"octaves", i32 32, i32 4, i32 0, !"float", !"amplitude", i32 36, i32 4, i32 0, !"float", !"frequency", i32 40, i32 4, i32 0, !"float", !"exponent", i32 44, i32 4, i32 0, !"float", !"colorFreq", i32 48, i32 4, i32 0, !"float", !"hueShift", i32 52, i32 4, i32 0, !"float", !"contrast", i32 56, i32 4, i32 0, !"float", !"darkness"}
!23 = !{!24, !25, i64 28}
!24 = !{!"_ZTS18TurboLenceUniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36, !25, i64 40, !25, i64 44, !25, i64 48, !25, i64 52, !25, i64 56}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(tl_fragment)"}
!31 = !{!24, !25, i64 40}
!32 = !{!24, !25, i64 0}
!33 = !{!24, !25, i64 36}
!34 = !{!24, !25, i64 32}
!35 = !{!24, !25, i64 24}
!36 = !{!26, !26, i64 0}
!37 = !{!24, !25, i64 20}
!38 = distinct !{!38, !39}
!39 = !{!"llvm.loop.mustprogress"}
!40 = !{!24, !25, i64 44}
!41 = !{!24, !25, i64 48}
!42 = !{!24, !25, i64 56}
!43 = !{!24, !25, i64 52}
