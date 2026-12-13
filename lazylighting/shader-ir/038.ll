; ModuleID = 'air/038.bc'
source_filename = "pl_neon_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8
@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_neon_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #8
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 2
  %13 = fcmp fast olt float %11, 4.000000e-03
  br i1 %13, label %137, label %14

14:                                               ; preds = %9
  %15 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 6
  %16 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 3
  %17 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %18 = load <4 x float>, ptr addrspace(2) %17, align 16, !alias.scope !31, !noalias !34
  %19 = extractelement <4 x float> %18, i64 0
  %20 = extractelement <4 x float> %18, i64 1
  %21 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %22 = load <4 x float>, ptr addrspace(2) %21, align 16, !alias.scope !31, !noalias !34
  %23 = extractelement <4 x float> %22, i64 1
  %24 = extractelement <4 x float> %22, i64 2
  %25 = extractelement <4 x float> %22, i64 3
  %26 = fmul fast float %25, 2.000000e-02
  %27 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %28 = load <4 x float>, ptr addrspace(2) %27, align 16, !alias.scope !31, !noalias !34
  %29 = extractelement <4 x float> %28, i64 0
  %30 = extractelement <4 x float> %28, i64 1
  %31 = extractelement <4 x float> %28, i64 2
  %32 = tail call fast fastcc <4 x float> @_ZL7pl_tubeDv2_ffffffN5metal9texture2dIfLNS0_6accessE0EvEES3_(<2 x float> noundef %1, float noundef %19, float noundef %23, float noundef %29, float noundef %30, float noundef %31, ptr addrspace(1) %4, ptr addrspace(1) %5) #8
  %33 = fmul fast float %19, 5.000000e+01
  %34 = fmul fast float %15, 3.000000e+01
  %35 = fadd fast float %33, %34
  %36 = tail call fast float @air.fast_sin.f32(float %35) #4
  %37 = fmul fast float %36, 8.000000e-02
  %38 = fadd fast float %37, 9.200000e-01
  %39 = fmul fast float %16, 6.000000e+01
  %40 = fmul fast float %19, 4.000000e+00
  %41 = fsub fast float %39, %40
  %42 = tail call fast float @air.fast_sin.f32(float %41) #4
  %43 = fmul fast float %42, 1.500000e-01
  %44 = fadd fast float %43, 8.500000e-01
  %45 = fmul fast float %44, %38
  %46 = insertelement <4 x float> poison, float %45, i64 0
  %47 = shufflevector <4 x float> %46, <4 x float> poison, <4 x i32> zeroinitializer
  %48 = fmul fast <4 x float> %47, %32
  %49 = insertelement <2 x float> poison, float %12, i64 0
  %50 = fcmp fast ult float %20, 1.000000e+00
  %51 = fmul fast <2 x float> %49, <float f0x3F666666, float poison>
  %52 = shufflevector <2 x float> %51, <2 x float> poison, <2 x i32> zeroinitializer
  br label %111

53:                                               ; preds = %130
  %54 = fmul fast float %24, 5.000000e-03
  %55 = fadd fast float %26, 3.000000e-03
  %56 = fmul fast <4 x float> %134, <float f0x3E124925, float f0x3E124925, float f0x3E124925, float poison>
  %57 = tail call fast float @air.fwidth.f32(float %12) #9
  %58 = tail call fast float @air.fast_fmax.f32(float %57, float 4.000000e-04) #4
  %59 = fmul fast float %24, f0x3AE56041
  %60 = fsub fast float %12, %59
  %61 = fdiv fast float %60, %58
  %62 = tail call fast float @air.fast_clamp.f32(float %61, float 0.000000e+00, float 1.000000e+00) #4
  %63 = fmul fast float %62, %62
  %64 = fmul fast float %62, 2.000000e+00
  %65 = fsub fast float 3.000000e+00, %64
  %66 = fmul fast float %63, %65
  %67 = fsub fast float 1.000000e+00, %66
  %68 = fmul fast float %58, 1.500000e+00
  %69 = fsub fast float %12, %54
  %70 = fdiv fast float %69, %68
  %71 = tail call fast float @air.fast_clamp.f32(float %70, float 0.000000e+00, float 1.000000e+00) #4
  %72 = fmul fast float %71, %71
  %73 = fmul fast float %71, 2.000000e+00
  %74 = fsub fast float 3.000000e+00, %73
  %75 = fmul fast float %72, %74
  %76 = fsub fast float 1.000000e+00, %75
  %77 = fneg fast float %12
  %78 = fdiv fast float %77, %55
  %79 = tail call fast float @air.fast_exp.f32(float %78) #4
  %80 = shufflevector <4 x float> %48, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %81 = insertelement <3 x float> poison, float %76, i64 0
  %82 = shufflevector <3 x float> %81, <3 x float> poison, <3 x i32> zeroinitializer
  %83 = fmul fast <3 x float> %80, splat (float f0x3F666666)
  %84 = fmul fast <3 x float> %83, %82
  %85 = shufflevector <4 x float> %56, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %86 = insertelement <3 x float> poison, float %79, i64 0
  %87 = shufflevector <3 x float> %86, <3 x float> poison, <3 x i32> zeroinitializer
  %88 = fmul fast <3 x float> %85, splat (float 6.000000e-01)
  %89 = fmul fast <3 x float> %88, %87
  %90 = fadd fast <3 x float> %84, %89
  %91 = extractelement <4 x float> %48, i64 3
  %92 = fmul fast float %91, f0x3F333333
  %93 = fmul fast float %92, %67
  %94 = insertelement <3 x float> poison, float %93, i64 0
  %95 = shufflevector <3 x float> %94, <3 x float> poison, <3 x i32> zeroinitializer
  %96 = fadd fast <3 x float> %90, %95
  %97 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %96, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %98 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %99 = insertelement <3 x float> poison, float %98, i64 0
  %100 = shufflevector <3 x float> %99, <3 x float> poison, <3 x i32> zeroinitializer
  %101 = shufflevector <4 x float> %18, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %102 = fmul fast <3 x float> %97, %101
  %103 = fmul fast <3 x float> %102, %100
  %104 = shufflevector <3 x float> %103, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %105 = extractelement <3 x float> %103, i64 0
  %106 = extractelement <3 x float> %103, i64 1
  %107 = extractelement <3 x float> %103, i64 2
  %108 = tail call fast float @air.fast_fmax.f32(float %106, float %107) #4
  %109 = tail call fast float @air.fast_fmax.f32(float %105, float %108) #4
  %110 = insertelement <4 x float> %104, float %109, i64 3
  br label %137

111:                                              ; preds = %130, %14
  %112 = phi <4 x float> [ %48, %14 ], [ %134, %130 ]
  %113 = phi i32 [ 0, %14 ], [ %135, %130 ]
  %114 = tail call fast float @air.convert.f.f32.s.i32(i32 %113) #4
  %115 = fmul fast float %114, 1.047200e+00
  %116 = fadd fast float %115, 3.000000e-01
  %117 = tail call fast float @air.fast_cos.f32(float %116) #4
  %118 = insertelement <2 x float> undef, float %117, i64 0
  %119 = tail call fast float @air.fast_sin.f32(float %116) #4
  %120 = insertelement <2 x float> %118, float %119, i64 1
  %121 = fmul fast <2 x float> %52, %120
  br i1 %50, label %126, label %122

122:                                              ; preds = %111
  %123 = extractelement <2 x float> %121, i64 1
  %124 = fmul fast float %123, %20
  %125 = insertelement <2 x float> %121, float %124, i64 1
  br label %130

126:                                              ; preds = %111
  %127 = extractelement <2 x float> %121, i64 0
  %128 = fdiv fast float %127, %20
  %129 = insertelement <2 x float> %121, float %128, i64 0
  br label %130

130:                                              ; preds = %126, %122
  %131 = phi fast <2 x float> [ %125, %122 ], [ %129, %126 ]
  %132 = fadd fast <2 x float> %131, %1
  %133 = tail call fast fastcc <4 x float> @_ZL7pl_tubeDv2_ffffffN5metal9texture2dIfLNS0_6accessE0EvEES3_(<2 x float> noundef %132, float noundef %19, float noundef %23, float noundef %29, float noundef %30, float noundef %31, ptr addrspace(1) %4, ptr addrspace(1) %5) #8
  %134 = fadd fast <4 x float> %133, %112
  %135 = add nuw nsw i32 %113, 1
  %136 = icmp eq i32 %135, 6
  br i1 %136, label %53, label %111, !llvm.loop !36

137:                                              ; preds = %53, %9
  %138 = phi <4 x float> [ %110, %53 ], [ zeroinitializer, %9 ]
  ret <4 x float> %138
}

; Function Attrs: convergent mustprogress nounwind
define internal fastcc <4 x float> @_ZL7pl_tubeDv2_ffffffN5metal9texture2dIfLNS0_6accessE0EvEES3_(<2 x float> noundef %0, float noundef %1, float noundef %2, float noundef %3, float noundef %4, float noundef %5, ptr addrspace(1) readonly captures(none) %6, ptr addrspace(1) readonly captures(none) %7) unnamed_addr #0 {
  %9 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %10 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %11 = extractvalue { <4 x float>, i8 } %10, 0
  %12 = extractelement <4 x float> %11, i64 0
  %13 = fmul fast float %3, 1.000000e+01
  %14 = fadd fast float %13, 1.500000e+00
  %15 = fmul fast float %14, %1
  %16 = fmul fast float %12, 1.700000e+01
  %17 = fadd fast float %16, %15
  %18 = tail call fast float @air.fast_floor.f32(float %17) #4
  %19 = fmul fast float %18, 1.310000e+00
  %20 = fmul fast float %12, f0x42B76666
  %21 = fadd fast float %20, %19
  %22 = fmul fast float %21, 1.271000e+02
  %23 = tail call fast float @air.fast_sin.f32(float %22) #4
  %24 = fmul fast float %23, f0x472AEE8C
  %25 = tail call fast float @air.fast_fract.f32(float %24) #4
  %26 = fmul fast float %3, 3.000000e-01
  %27 = fcmp fast olt float %25, %26
  br i1 %27, label %28, label %36

28:                                               ; preds = %8
  %29 = fadd fast float %18, 3.300000e+00
  %30 = fmul fast float %29, 1.271000e+02
  %31 = tail call fast float @air.fast_sin.f32(float %30) #4
  %32 = fmul fast float %31, f0x472AEE8C
  %33 = tail call fast float @air.fast_fract.f32(float %32) #4
  %34 = fmul fast float %33, 2.500000e-01
  %35 = fadd fast float %34, 8.000000e-02
  br label %36

36:                                               ; preds = %28, %8
  %37 = phi fast float [ %35, %28 ], [ 1.000000e+00, %8 ]
  %38 = extractvalue { <4 x float>, i8 } %9, 0
  %39 = extractelement <4 x float> %38, i64 3
  %40 = fadd fast float %2, -9.700000e-01
  %41 = fadd fast float %40, %39
  %42 = fmul fast float %41, f0x4185555E
  %43 = tail call fast float @air.fast_clamp.f32(float %42, float 0.000000e+00, float 1.000000e+00) #4
  %44 = fmul fast float %43, 2.000000e+00
  %45 = fsub fast float 3.000000e+00, %44
  %46 = fmul fast float %43, %43
  %47 = fmul fast float %46, %37
  %48 = fmul fast float %47, %45
  %49 = fadd fast float %12, -5.000000e-01
  %50 = fmul fast float %49, %5
  %51 = fadd fast float %50, %4
  %52 = insertelement <3 x float> poison, float %51, i64 0
  %53 = shufflevector <3 x float> %52, <3 x float> poison, <3 x i32> zeroinitializer
  %54 = fadd fast <3 x float> %53, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %55 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %54, i32 0) #11
  %56 = fmul fast <3 x float> %55, splat (float 6.000000e+00)
  %57 = fadd fast <3 x float> %56, splat (float -3.000000e+00)
  %58 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %57) #4
  %59 = fadd fast <3 x float> %58, splat (float -1.000000e+00)
  %60 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %59, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %61 = insertelement <3 x float> poison, float %48, i64 0
  %62 = shufflevector <3 x float> %61, <3 x float> poison, <3 x i32> zeroinitializer
  %63 = fmul fast <3 x float> %62, %60
  %64 = shufflevector <3 x float> %63, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %65 = insertelement <4 x float> %64, float %48, i64 3
  ret <4 x float> %65
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #12
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #12
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #12
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #6

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #7 {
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

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #6 = { convergent mustprogress nounwind willreturn }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #8 = { convergent nobuiltin "no-builtins" }
attributes #9 = { convergent nounwind willreturn }
attributes #10 = { convergent nounwind willreturn memory(argmem: read) }
attributes #11 = { nounwind }
attributes #12 = { nounwind memory(none) }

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
!15 = !{ptr @pl_neon_fragment, !16, !18}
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
!29 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!30 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!31 = !{!32}
!32 = distinct !{!32, !33, !"air-alias-scope-arg(8)"}
!33 = distinct !{!33, !"air-alias-scopes(pl_neon_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
