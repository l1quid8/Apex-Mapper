; ModuleID = 'air/036.bc'
source_filename = "pl_ripples_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_ripples_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #8
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %13 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 2
  %14 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 6
  %15 = fcmp fast olt float %11, 4.000000e-03
  br i1 %15, label %175, label %16

16:                                               ; preds = %9
  %17 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 5
  %18 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %19 = load <4 x float>, ptr addrspace(2) %18, align 16, !alias.scope !31, !noalias !34
  %20 = extractelement <4 x float> %19, i64 0
  %21 = extractelement <4 x float> %19, i64 1
  %22 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %23 = load <4 x float>, ptr addrspace(2) %22, align 16, !alias.scope !31, !noalias !34
  %24 = extractelement <4 x float> %23, i64 1
  %25 = fmul fast float %24, 1.000000e-01
  %26 = tail call fast float @air.fast_fmax.f32(float %25, float 4.000000e-03) #4
  %27 = extractelement <4 x float> %23, i64 2
  %28 = extractelement <4 x float> %23, i64 3
  %29 = fmul fast float %28, 2.500000e-02
  %30 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %31 = load <4 x float>, ptr addrspace(2) %30, align 16, !alias.scope !31, !noalias !34
  %32 = extractelement <4 x float> %31, i64 0
  %33 = tail call fast float @air.fast_fmax.f32(float %32, float f0x3C23D70A) #4
  %34 = extractelement <4 x float> %31, i64 1
  %35 = extractelement <4 x float> %31, i64 2
  %36 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 3
  %37 = load <4 x float>, ptr addrspace(2) %36, align 16, !alias.scope !31, !noalias !34
  %38 = extractelement <4 x float> %37, i64 0
  %39 = insertelement <2 x float> <float poison, float 0.000000e+00>, float %38, i64 0
  %40 = fadd fast <2 x float> %39, %1
  %41 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %40, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %42 = extractvalue { <4 x float>, i8 } %41, 0
  %43 = extractelement <4 x float> %42, i64 0
  %44 = fsub fast <2 x float> %1, %39
  %45 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %44, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %46 = extractvalue { <4 x float>, i8 } %45, 0
  %47 = extractelement <4 x float> %46, i64 0
  %48 = fsub fast float %43, %47
  %49 = insertelement <2 x float> undef, float %48, i64 0
  %50 = extractelement <4 x float> %37, i64 1
  %51 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %50, i64 1
  %52 = fadd fast <2 x float> %51, %1
  %53 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %52, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %54 = extractvalue { <4 x float>, i8 } %53, 0
  %55 = extractelement <4 x float> %54, i64 0
  %56 = fsub fast <2 x float> %1, %51
  %57 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %56, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %58 = extractvalue { <4 x float>, i8 } %57, 0
  %59 = extractelement <4 x float> %58, i64 0
  %60 = fsub fast float %55, %59
  %61 = insertelement <2 x float> %49, float %60, i64 1
  %62 = tail call fast float @air.dot.v2f32(<2 x float> %61, <2 x float> %61) #4
  %63 = tail call fast float @air.fast_sqrt.f32(float %62) #4
  %64 = tail call fast float @air.fast_fmax.f32(float %63, float f0x358637BD) #4
  %65 = insertelement <2 x float> poison, float %64, i64 0
  %66 = shufflevector <2 x float> %65, <2 x float> poison, <2 x i32> zeroinitializer
  %67 = fdiv fast float %13, %26
  %68 = fmul fast float %20, -8.000000e-01
  %69 = fadd fast float %67, %68
  %70 = fmul fast float %14, 3.000000e+00
  %71 = fmul fast float %70, %34
  %72 = fadd fast float %69, %71
  %73 = fmul fast float %72, 6.283200e+00
  %74 = tail call fast float @air.fast_cos.f32(float %73) #4
  %75 = fmul fast float %74, 5.000000e-01
  %76 = fadd fast float %75, 5.000000e-01
  %77 = tail call fast float @air.fast_pow.f32(float %76, float %27) #4
  %78 = fneg fast float %13
  %79 = fdiv fast float %78, %33
  %80 = tail call fast float @air.fast_exp.f32(float %79) #4
  %81 = tail call fast float @air.mix.f32(float 3.500000e-01, float 1.000000e+00, float %17) #4
  %82 = fmul fast float %81, %80
  %83 = insertelement <2 x float> poison, float %29, i64 0
  %84 = shufflevector <2 x float> %83, <2 x float> poison, <2 x i32> zeroinitializer
  %85 = fmul fast <2 x float> %61, %84
  %86 = tail call fast float @air.fast_sin.f32(float %73) #4
  %87 = insertelement <2 x float> poison, float %86, i64 0
  %88 = shufflevector <2 x float> %87, <2 x float> poison, <2 x i32> zeroinitializer
  %89 = fmul fast <2 x float> %85, %88
  %90 = insertelement <2 x float> poison, float %82, i64 0
  %91 = shufflevector <2 x float> %90, <2 x float> poison, <2 x i32> zeroinitializer
  %92 = fmul fast <2 x float> %89, %91
  %93 = fdiv fast <2 x float> %92, %66
  %94 = fcmp fast ult float %21, 1.000000e+00
  br i1 %94, label %99, label %95

95:                                               ; preds = %16
  %96 = extractelement <2 x float> %93, i64 1
  %97 = fmul fast float %96, %21
  %98 = insertelement <2 x float> %93, float %97, i64 1
  br label %103

99:                                               ; preds = %16
  %100 = extractelement <2 x float> %93, i64 0
  %101 = fdiv fast float %100, %21
  %102 = insertelement <2 x float> %93, float %101, i64 0
  br label %103

103:                                              ; preds = %99, %95
  %104 = phi fast <2 x float> [ %98, %95 ], [ %102, %99 ]
  %105 = fadd fast <2 x float> %104, %1
  %106 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %105, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %107 = extractvalue { <4 x float>, i8 } %106, 0
  %108 = extractelement <4 x float> %107, i64 3
  %109 = fcmp fast ogt float %108, f0x3C23D70A
  br i1 %109, label %110, label %115

110:                                              ; preds = %103
  %111 = shufflevector <4 x float> %107, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %112 = shufflevector <4 x float> %107, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %113 = fdiv fast <3 x float> %111, %112
  %114 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %113, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  br label %115

115:                                              ; preds = %110, %103
  %116 = phi fast <3 x float> [ %114, %110 ], [ %12, %103 ]
  %117 = tail call fast float @air.fwidth.f32(float %13) #10
  %118 = tail call fast float @air.fast_fmax.f32(float %117, float 4.000000e-04) #4
  %119 = fmul fast float %118, 1.500000e+00
  %120 = fadd fast float %13, -1.500000e-03
  %121 = fdiv fast float %120, %119
  %122 = tail call fast float @air.fast_clamp.f32(float %121, float 0.000000e+00, float 1.000000e+00) #4
  %123 = fmul fast float %122, %122
  %124 = fmul fast float %122, 2.000000e+00
  %125 = fsub fast float 3.000000e+00, %124
  %126 = fmul fast float %123, %125
  %127 = fsub fast float 1.000000e+00, %126
  %128 = tail call fast float @air.dot.v3f32(<3 x float> %116, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %129 = insertelement <3 x float> poison, float %128, i64 0
  %130 = shufflevector <3 x float> %129, <3 x float> poison, <3 x i32> zeroinitializer
  %131 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %130, <3 x float> %116, <3 x float> splat (float 1.300000e+00)) #4
  %132 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %131, <3 x float> zeroinitializer) #4
  %133 = fmul fast float %77, f0x3F570A3D
  %134 = fmul fast float %133, %82
  %135 = fadd fast float %134, 1.600000e-01
  %136 = insertelement <3 x float> poison, float %135, i64 0
  %137 = shufflevector <3 x float> %136, <3 x float> poison, <3 x i32> zeroinitializer
  %138 = fmul fast <3 x float> %132, %137
  %139 = fmul fast float %14, 1.000000e-01
  %140 = fadd fast float %35, %139
  %141 = insertelement <3 x float> poison, float %140, i64 0
  %142 = shufflevector <3 x float> %141, <3 x float> poison, <3 x i32> zeroinitializer
  %143 = fadd fast <3 x float> %142, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %144 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %143, i32 0) #11
  %145 = fmul fast <3 x float> %144, splat (float 6.000000e+00)
  %146 = fadd fast <3 x float> %145, splat (float -3.000000e+00)
  %147 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %146) #4
  %148 = fadd fast <3 x float> %147, splat (float -1.000000e+00)
  %149 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %148, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %150 = insertelement <3 x float> poison, float %77, i64 0
  %151 = insertelement <3 x float> poison, float %82, i64 0
  %152 = fmul fast <3 x float> %150, <float 4.500000e-01, float poison, float poison>
  %153 = fmul fast <3 x float> %152, %151
  %154 = shufflevector <3 x float> %153, <3 x float> poison, <3 x i32> zeroinitializer
  %155 = fmul fast <3 x float> %154, %149
  %156 = fmul fast float %127, 5.500000e-01
  %157 = insertelement <3 x float> poison, float %156, i64 0
  %158 = shufflevector <3 x float> %157, <3 x float> poison, <3 x i32> zeroinitializer
  %159 = fadd fast <3 x float> %158, %138
  %160 = fadd fast <3 x float> %159, %155
  %161 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %160, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %162 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %163 = insertelement <3 x float> poison, float %162, i64 0
  %164 = shufflevector <3 x float> %163, <3 x float> poison, <3 x i32> zeroinitializer
  %165 = shufflevector <4 x float> %19, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %166 = fmul fast <3 x float> %161, %165
  %167 = fmul fast <3 x float> %166, %164
  %168 = shufflevector <3 x float> %167, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %169 = extractelement <3 x float> %167, i64 0
  %170 = extractelement <3 x float> %167, i64 1
  %171 = extractelement <3 x float> %167, i64 2
  %172 = tail call fast float @air.fast_fmax.f32(float %170, float %171) #4
  %173 = tail call fast float @air.fast_fmax.f32(float %169, float %172) #4
  %174 = insertelement <4 x float> %168, float %173, i64 3
  br label %175

175:                                              ; preds = %115, %9
  %176 = phi <4 x float> [ %174, %115 ], [ zeroinitializer, %9 ]
  ret <4 x float> %176
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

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
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #7 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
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
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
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
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #8 = { convergent nobuiltin "no-builtins" }
attributes #9 = { convergent nounwind willreturn memory(argmem: read) }
attributes #10 = { convergent nounwind willreturn }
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
!15 = !{ptr @pl_ripples_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_ripples_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
