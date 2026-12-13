; ModuleID = 'air/034.bc'
source_filename = "pl_tonesweep_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_tonesweep_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #7
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %13 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 8
  %14 = fcmp fast olt float %11, 4.000000e-03
  br i1 %14, label %118, label %15

15:                                               ; preds = %9
  %16 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %17 = load <4 x float>, ptr addrspace(2) %16, align 16, !alias.scope !31, !noalias !34
  %18 = extractelement <4 x float> %17, i64 0
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !31, !noalias !34
  %21 = extractelement <4 x float> %20, i64 1
  %22 = tail call fast float @air.fast_fmax.f32(float %21, float f0x3C23D70A) #4
  %23 = extractelement <4 x float> %20, i64 2
  %24 = extractelement <4 x float> %20, i64 3
  %25 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %26 = load <4 x float>, ptr addrspace(2) %25, align 16, !alias.scope !31, !noalias !34
  %27 = extractelement <4 x float> %26, i64 0
  %28 = fmul fast float %18, 1.000000e-01
  %29 = tail call fast float @air.fast_fract.f32(float %28) #4
  %30 = fcmp fast olt float %24, 5.000000e-01
  br i1 %30, label %43, label %31

31:                                               ; preds = %15
  %32 = fcmp fast olt float %24, 1.500000e+00
  br i1 %32, label %33, label %35

33:                                               ; preds = %31
  %34 = fsub fast float 1.000000e+00, %29
  br label %43

35:                                               ; preds = %31
  %36 = fmul fast float %29, 2.000000e+00
  %37 = fadd fast float %36, -1.000000e+00
  %38 = tail call fast float @air.fast_fabs.f32(float %37) #4
  %39 = fsub fast float 1.000000e+00, %38
  %40 = fcmp fast olt float %29, 5.000000e-01
  %41 = select i1 %40, i32 1, i32 -1
  %42 = tail call fast float @air.convert.f.f32.s.i32(i32 %41) #4
  br label %43

43:                                               ; preds = %35, %33, %15
  %44 = phi float [ -1.000000e+00, %33 ], [ %42, %35 ], [ 1.000000e+00, %15 ]
  %45 = phi float [ %34, %33 ], [ %39, %35 ], [ %29, %15 ]
  %46 = fneg fast float %22
  %47 = fadd fast float %22, 1.000000e+00
  %48 = tail call fast float @air.mix.f32(float %46, float %47, float %45) #4
  %49 = fsub fast float %13, %48
  %50 = fdiv fast float %49, %22
  %51 = tail call fast float @air.fast_pow.f32(float %50, float 2.000000e+00) #4
  %52 = fmul fast float %51, -2.000000e+00
  %53 = tail call fast float @air.fast_exp.f32(float %52) #4
  %54 = fsub fast float %48, %13
  %55 = fmul fast float %54, %44
  %56 = fcmp fast ogt float %55, 0.000000e+00
  br i1 %56, label %57, label %64

57:                                               ; preds = %43
  %58 = fneg fast float %55
  %59 = fmul fast float %23, 4.500000e-01
  %60 = fadd fast float %59, 2.000000e-02
  %61 = fdiv fast float %58, %60
  %62 = tail call fast float @air.fast_exp.f32(float %61) #4
  %63 = fmul fast float %62, %23
  br label %64

64:                                               ; preds = %57, %43
  %65 = phi fast float [ %63, %57 ], [ 0.000000e+00, %43 ]
  %66 = tail call fast float @air.fast_pow.f32(float %13, float 2.200000e+00) #4
  %67 = fmul fast float %18, 1.300000e+00
  %68 = tail call fast float @air.fast_sin.f32(float %67) #4
  %69 = fmul fast float %68, 1.500000e-01
  %70 = fadd fast float %69, 8.500000e-01
  %71 = fmul fast float %27, 3.500000e-01
  %72 = fmul fast float %71, %66
  %73 = fmul fast float %72, %70
  %74 = tail call fast float @air.dot.v3f32(<3 x float> %12, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %75 = insertelement <3 x float> poison, float %74, i64 0
  %76 = shufflevector <3 x float> %75, <3 x float> poison, <3 x i32> zeroinitializer
  %77 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %76, <3 x float> %12, <3 x float> splat (float 1.400000e+00)) #4
  %78 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %77, <3 x float> zeroinitializer) #4
  %79 = fmul fast <3 x float> %78, splat (float 1.250000e+00)
  %80 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %79, <3 x float> splat (float 5.000000e-02)) #4
  %81 = shufflevector <4 x float> %26, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %82 = fadd fast <3 x float> %81, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %83 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %82, i32 0) #8
  %84 = fmul fast <3 x float> %83, splat (float 6.000000e+00)
  %85 = fadd fast <3 x float> %84, splat (float -3.000000e+00)
  %86 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %85) #4
  %87 = fadd fast <3 x float> %86, splat (float -1.000000e+00)
  %88 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %87, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %89 = fadd fast float %13, 4.500000e-01
  %90 = insertelement <3 x float> poison, float %89, i64 0
  %91 = shufflevector <3 x float> %90, <3 x float> poison, <3 x i32> zeroinitializer
  %92 = fmul fast <3 x float> %88, %91
  %93 = shufflevector <4 x float> %26, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %94 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %80, <3 x float> %92, <3 x float> %93) #4
  %95 = tail call fast float @air.fast_fmax.f32(float %53, float %65) #4
  %96 = fadd fast float %95, %73
  %97 = insertelement <3 x float> poison, float %96, i64 0
  %98 = shufflevector <3 x float> %97, <3 x float> poison, <3 x i32> zeroinitializer
  %99 = fmul fast <3 x float> %98, %94
  %100 = fmul fast float %53, 1.800000e-01
  %101 = insertelement <3 x float> poison, float %100, i64 0
  %102 = shufflevector <3 x float> %101, <3 x float> poison, <3 x i32> zeroinitializer
  %103 = fadd fast <3 x float> %99, %102
  %104 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %103, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %105 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %106 = insertelement <3 x float> poison, float %105, i64 0
  %107 = shufflevector <3 x float> %106, <3 x float> poison, <3 x i32> zeroinitializer
  %108 = shufflevector <4 x float> %17, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %109 = fmul fast <3 x float> %104, %108
  %110 = fmul fast <3 x float> %109, %107
  %111 = shufflevector <3 x float> %110, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %112 = extractelement <3 x float> %110, i64 0
  %113 = extractelement <3 x float> %110, i64 1
  %114 = extractelement <3 x float> %110, i64 2
  %115 = tail call fast float @air.fast_fmax.f32(float %113, float %114) #4
  %116 = tail call fast float @air.fast_fmax.f32(float %112, float %115) #4
  %117 = insertelement <4 x float> %111, float %116, i64 3
  br label %118

118:                                              ; preds = %64, %9
  %119 = phi <4 x float> [ %117, %64 ], [ zeroinitializer, %9 ]
  ret <4 x float> %119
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
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #5 {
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
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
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

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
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
!15 = !{ptr @pl_tonesweep_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_tonesweep_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
