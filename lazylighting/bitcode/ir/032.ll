; ModuleID = 'air/032.bc'
source_filename = "pl_runners_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_runners_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #8
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = fcmp fast olt float %11, 4.000000e-03
  br i1 %12, label %129, label %13

13:                                               ; preds = %9
  %14 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 6
  %15 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 5
  %16 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 3
  %17 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 2
  %18 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !31, !noalias !34
  %21 = extractelement <4 x float> %20, i64 0
  %22 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %23 = load <4 x float>, ptr addrspace(2) %22, align 16, !alias.scope !31, !noalias !34
  %24 = extractelement <4 x float> %23, i64 1
  %25 = tail call fast float @air.fast_fmax.f32(float %24, float 1.000000e+00) #4
  %26 = extractelement <4 x float> %23, i64 2
  %27 = tail call fast float @air.fast_fmax.f32(float %26, float 2.000000e-02) #4
  %28 = extractelement <4 x float> %23, i64 3
  %29 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %30 = load <4 x float>, ptr addrspace(2) %29, align 16, !alias.scope !31, !noalias !34
  %31 = extractelement <4 x float> %30, i64 0
  %32 = extractelement <4 x float> %30, i64 2
  %33 = fadd fast float %15, f0xBF75C28F
  %34 = fadd fast float %33, %31
  %35 = fmul fast float %34, f0x41480003
  %36 = tail call fast float @air.fast_clamp.f32(float %35, float 0.000000e+00, float 1.000000e+00) #4
  %37 = fmul fast float %36, %36
  %38 = fmul fast float %36, 2.000000e+00
  %39 = fsub fast float 3.000000e+00, %38
  %40 = fmul fast float %37, %39
  %41 = tail call fast float @air.fwidth.f32(float %17) #9
  %42 = tail call fast float @air.fast_fmax.f32(float %41, float 4.000000e-04) #4
  %43 = fmul fast float %42, 1.500000e+00
  %44 = fadd fast float %17, -1.600000e-03
  %45 = fdiv fast float %44, %43
  %46 = tail call fast float @air.fast_clamp.f32(float %45, float 0.000000e+00, float 1.000000e+00) #4
  %47 = fmul fast float %46, 2.000000e+00
  %48 = fsub fast float 3.000000e+00, %47
  %49 = fneg fast float %46
  %50 = fmul fast float %46, %49
  %51 = fmul fast float %50, %48
  %52 = fmul fast float %17, f0xC379FFFF
  %53 = tail call fast float @air.fast_exp.f32(float %52) #4
  %54 = fmul fast float %53, 4.500000e-01
  %55 = fmul fast float %21, 2.500000e-01
  %56 = fsub fast float %55, %16
  %57 = fmul fast float %56, %25
  %58 = fmul fast float %14, 7.310000e+00
  %59 = fadd fast float %57, %58
  %60 = tail call fast float @air.fast_fract.f32(float %59) #4
  %61 = fneg fast float %60
  %62 = fdiv fast float %61, %27
  %63 = tail call fast float @air.fast_exp.f32(float %62) #4
  %64 = fsub fast float 1.000000e+00, %60
  %65 = tail call fast float @air.fast_fmin.f32(float %60, float %64) #4
  %66 = fdiv fast float %65, %25
  %67 = fmul fast float %28, 1.200000e-02
  %68 = fadd fast float %67, 4.000000e-03
  %69 = fmul fast float %17, %17
  %70 = fmul fast float %66, %66
  %71 = fadd fast float %70, %69
  %72 = fneg fast float %71
  %73 = fmul fast float %68, %68
  %74 = fdiv fast float %72, %73
  %75 = tail call fast float @air.fast_exp.f32(float %74) #4
  %76 = fmul fast float %75, %28
  %77 = fadd fast float %14, -5.000000e-01
  %78 = fmul fast float %77, 1.800000e-01
  %79 = fadd fast float %32, %78
  %80 = insertelement <3 x float> poison, float %79, i64 0
  %81 = shufflevector <3 x float> %80, <3 x float> poison, <3 x i32> zeroinitializer
  %82 = fadd fast <3 x float> %81, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %83 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %82, i32 0) #10
  %84 = fmul fast <3 x float> %83, splat (float 6.000000e+00)
  %85 = fadd fast <3 x float> %84, splat (float -3.000000e+00)
  %86 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %85) #4
  %87 = fadd fast <3 x float> %86, splat (float -1.000000e+00)
  %88 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %87, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %89 = tail call fast float @air.dot.v3f32(<3 x float> %18, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %90 = insertelement <3 x float> poison, float %89, i64 0
  %91 = shufflevector <3 x float> %90, <3 x float> poison, <3 x i32> zeroinitializer
  %92 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %91, <3 x float> %18, <3 x float> splat (float 1.500000e+00)) #4
  %93 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %92, <3 x float> zeroinitializer) #4
  %94 = fmul fast <3 x float> %93, splat (float 1.300000e+00)
  %95 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %94, <3 x float> splat (float 6.000000e-02)) #4
  %96 = shufflevector <4 x float> %30, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %97 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %88, <3 x float> %95, <3 x float> %96) #4
  %98 = fadd fast float %54, 1.000000e+00
  %99 = fadd fast float %98, %51
  %100 = insertelement <3 x float> poison, float %99, i64 0
  %101 = fmul fast float %63, 1.100000e+00
  %102 = fadd fast float %101, 1.200000e-01
  %103 = insertelement <3 x float> poison, float %102, i64 0
  %104 = fmul fast <3 x float> %103, %100
  %105 = shufflevector <3 x float> %104, <3 x float> poison, <3 x i32> zeroinitializer
  %106 = fmul fast <3 x float> %105, %97
  %107 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %97, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 6.500000e-01)) #4
  %108 = insertelement <3 x float> poison, float %76, i64 0
  %109 = shufflevector <3 x float> %108, <3 x float> poison, <3 x i32> zeroinitializer
  %110 = fmul fast <3 x float> %107, %109
  %111 = fadd fast <3 x float> %106, %110
  %112 = insertelement <3 x float> poison, float %40, i64 0
  %113 = shufflevector <3 x float> %112, <3 x float> poison, <3 x i32> zeroinitializer
  %114 = fmul fast <3 x float> %111, %113
  %115 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %114, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %116 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %117 = insertelement <3 x float> poison, float %116, i64 0
  %118 = shufflevector <3 x float> %117, <3 x float> poison, <3 x i32> zeroinitializer
  %119 = shufflevector <4 x float> %20, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %120 = fmul fast <3 x float> %115, %119
  %121 = fmul fast <3 x float> %120, %118
  %122 = shufflevector <3 x float> %121, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %123 = extractelement <3 x float> %121, i64 0
  %124 = extractelement <3 x float> %121, i64 1
  %125 = extractelement <3 x float> %121, i64 2
  %126 = tail call fast float @air.fast_fmax.f32(float %124, float %125) #4
  %127 = tail call fast float @air.fast_fmax.f32(float %123, float %126) #4
  %128 = insertelement <4 x float> %122, float %127, i64 3
  br label %129

129:                                              ; preds = %13, %9
  %130 = phi <4 x float> [ %128, %13 ], [ zeroinitializer, %9 ]
  ret <4 x float> %130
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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #11
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #11
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #11
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #6 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = extractelement <4 x float> %9, i64 3
  %11 = fcmp fast ogt float %10, f0x3C23D70A
  br i1 %11, label %12, label %17

12:                                               ; preds = %6
  %13 = shufflevector <4 x float> %9, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %14 = shufflevector <4 x float> %9, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %15 = fdiv fast <3 x float> %13, %14
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  br label %17

17:                                               ; preds = %12, %6
  %18 = phi fast <3 x float> [ %16, %12 ], [ zeroinitializer, %6 ]
  %19 = extractvalue { <4 x float>, i8 } %7, 0
  %20 = extractelement <4 x float> %19, i64 3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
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
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #7

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #8 = { convergent nobuiltin "no-builtins" }
attributes #9 = { convergent nounwind willreturn }
attributes #10 = { nounwind }
attributes #11 = { nounwind memory(none) }
attributes #12 = { convergent nounwind willreturn memory(argmem: read) }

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
!15 = !{ptr @pl_runners_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_runners_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
