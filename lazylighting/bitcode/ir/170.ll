; ModuleID = 'air/170.bc'
source_filename = "pw_weave_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pc_Uniforms = type { <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pw_weave_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = extractelement <4 x float> %6, i64 3
  %8 = fcmp fast olt float %7, 5.000000e-03
  br i1 %8, label %166, label %9

9:                                                ; preds = %4
  %10 = extractelement <4 x float> %6, i64 0
  %11 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e-03) #5
  %12 = fdiv fast float %10, %11
  %13 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #5
  %14 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 0
  %15 = load <4 x float>, ptr addrspace(2) %14, align 16, !alias.scope !25, !noalias !28
  %16 = extractelement <4 x float> %15, i64 0
  %17 = fmul fast float %16, 6.600000e-01
  %18 = tail call fast float @air.fast_sin.f32(float %17) #5
  %19 = insertelement <2 x float> undef, float %18, i64 0
  %20 = fmul fast float %16, 4.700000e-01
  %21 = tail call fast float @air.fast_cos.f32(float %20) #5
  %22 = insertelement <2 x float> %19, float %21, i64 1
  %23 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %24 = load <4 x float>, ptr addrspace(2) %23, align 16, !alias.scope !25, !noalias !28
  %25 = shufflevector <4 x float> %24, <4 x float> undef, <2 x i32> <i32 1, i32 1>
  %26 = fmul fast <2 x float> %22, splat (float 9.000000e-02)
  %27 = fmul fast <2 x float> %26, %25
  br label %145

28:                                               ; preds = %157
  %29 = shufflevector <4 x float> %24, <4 x float> undef, <2 x i32> <i32 2, i32 2>
  %30 = fmul fast <2 x float> %29, %163
  %31 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %32 = load <4 x float>, ptr addrspace(2) %31, align 16, !alias.scope !25, !noalias !28
  %33 = extractelement <4 x float> %32, i64 0
  %34 = fmul fast float %33, %158
  %35 = insertelement <2 x float> poison, float %34, i64 0
  %36 = shufflevector <2 x float> %35, <2 x float> poison, <2 x i32> zeroinitializer
  %37 = fmul fast <2 x float> %36, <float 1.700000e+00, float -1.200000e+00>
  %38 = fadd fast <2 x float> %37, %30
  %39 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %38, i32 0) #9
  %40 = fadd fast <2 x float> %39, splat (float -5.000000e-01)
  %41 = tail call fast <2 x float> @air.fast_fabs.v2f32(<2 x float> %40) #5
  %42 = extractelement <2 x float> %38, i64 0
  %43 = tail call fast float @air.fwidth.f32(float %42) #10
  %44 = tail call fast float @air.fast_fmax.f32(float %43, float 1.500000e-02) #5
  %45 = extractelement <2 x float> %38, i64 1
  %46 = tail call fast float @air.fwidth.f32(float %45) #10
  %47 = tail call fast float @air.fast_fmax.f32(float %46, float 1.500000e-02) #5
  %48 = extractelement <4 x float> %24, i64 3
  %49 = extractelement <2 x float> %41, i64 0
  %50 = fsub fast float %49, %48
  %51 = fdiv fast float %50, %44
  %52 = tail call fast float @air.fast_clamp.f32(float %51, float 0.000000e+00, float 1.000000e+00) #5
  %53 = fmul fast float %52, %52
  %54 = fmul fast float %52, 2.000000e+00
  %55 = fsub fast float 3.000000e+00, %54
  %56 = fmul fast float %53, %55
  %57 = fsub fast float 1.000000e+00, %56
  %58 = extractelement <2 x float> %41, i64 1
  %59 = fsub fast float %58, %48
  %60 = fdiv fast float %59, %47
  %61 = tail call fast float @air.fast_clamp.f32(float %60, float 0.000000e+00, float 1.000000e+00) #5
  %62 = fmul fast float %61, %61
  %63 = fmul fast float %61, 2.000000e+00
  %64 = fsub fast float 3.000000e+00, %63
  %65 = fmul fast float %62, %64
  %66 = fsub fast float 1.000000e+00, %65
  %67 = tail call fast float @air.fast_floor.f32(float %42) #5
  %68 = tail call fast float @air.fast_floor.f32(float %45) #5
  %69 = fadd fast float %68, %67
  %70 = fmul fast float %69, 5.000000e-01
  %71 = tail call fast float @air.fast_fract.f32(float %70) #5
  %72 = fcmp fast oge float %71, 5.000000e-01
  %73 = tail call fast float @air.convert.f.f32.u.i1(i1 %72) #5
  %74 = extractelement <4 x float> %32, i64 1
  %75 = fmul fast float %158, 1.900000e-01
  %76 = fadd fast float %74, %75
  %77 = insertelement <3 x float> poison, float %76, i64 0
  %78 = shufflevector <3 x float> %77, <3 x float> poison, <3 x i32> zeroinitializer
  %79 = fadd fast <3 x float> %78, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %80 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %79, i32 0) #9
  %81 = fmul fast <3 x float> %80, splat (float 6.000000e+00)
  %82 = fadd fast <3 x float> %81, splat (float -3.000000e+00)
  %83 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %82) #5
  %84 = fadd fast <3 x float> %83, splat (float -1.000000e+00)
  %85 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %84, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %86 = fmul fast float %158, 9.000000e-02
  %87 = fadd fast float %86, 4.800000e-01
  %88 = fadd fast float %87, %74
  %89 = insertelement <3 x float> poison, float %88, i64 0
  %90 = shufflevector <3 x float> %89, <3 x float> poison, <3 x i32> zeroinitializer
  %91 = fadd fast <3 x float> %90, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %92 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %91, i32 0) #9
  %93 = fmul fast <3 x float> %92, splat (float 6.000000e+00)
  %94 = fadd fast <3 x float> %93, splat (float -3.000000e+00)
  %95 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %94) #5
  %96 = fadd fast <3 x float> %95, splat (float -1.000000e+00)
  %97 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %96, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %98 = insertelement <3 x float> poison, float %57, i64 0
  %99 = shufflevector <3 x float> %98, <3 x float> poison, <3 x i32> zeroinitializer
  %100 = fmul fast <3 x float> %85, %99
  %101 = tail call fast float @air.mix.f32(float 4.500000e-01, float 1.000000e+00, float %73) #5
  %102 = insertelement <3 x float> poison, float %101, i64 0
  %103 = shufflevector <3 x float> %102, <3 x float> poison, <3 x i32> zeroinitializer
  %104 = fmul fast <3 x float> %100, %103
  %105 = insertelement <3 x float> poison, float %66, i64 0
  %106 = shufflevector <3 x float> %105, <3 x float> poison, <3 x i32> zeroinitializer
  %107 = fmul fast <3 x float> %97, %106
  %108 = tail call fast float @air.mix.f32(float 1.000000e+00, float 4.500000e-01, float %73) #5
  %109 = insertelement <3 x float> poison, float %108, i64 0
  %110 = shufflevector <3 x float> %109, <3 x float> poison, <3 x i32> zeroinitializer
  %111 = fmul fast <3 x float> %107, %110
  %112 = fmul fast float %66, %57
  %113 = insertelement <3 x float> poison, float %112, i64 0
  %114 = shufflevector <3 x float> %113, <3 x float> poison, <3 x i32> zeroinitializer
  %115 = shufflevector <4 x float> %32, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %116 = fmul fast <3 x float> %115, <float 5.000000e-01, float 4.750000e-01, float 4.250000e-01>
  %117 = fmul fast <3 x float> %116, %114
  %118 = fadd fast <3 x float> %117, <float 1.400000e-02, float 1.200000e-02, float 3.200000e-02>
  %119 = fadd fast <3 x float> %118, %104
  %120 = fadd fast <3 x float> %119, %111
  %121 = fmul fast float %158, 7.500000e-01
  %122 = fadd fast float %121, 4.500000e-01
  %123 = insertelement <3 x float> poison, float %122, i64 0
  %124 = shufflevector <3 x float> %123, <3 x float> poison, <3 x i32> zeroinitializer
  %125 = fmul fast <3 x float> %120, %124
  %126 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %125, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %127 = extractelement <3 x float> %126, i64 0
  %128 = extractelement <3 x float> %126, i64 1
  %129 = extractelement <3 x float> %126, i64 2
  %130 = tail call fast float @air.fast_fmax.f32(float %128, float %129) #5
  %131 = tail call fast float @air.fast_fmax.f32(float %127, float %130) #5
  %132 = fadd fast float %131, -5.000000e-03
  %133 = fmul fast float %132, f0x3FEADCC5
  %134 = tail call fast float @air.fast_clamp.f32(float %133, float 0.000000e+00, float 1.000000e+00) #5
  %135 = fmul fast float %134, 2.000000e+00
  %136 = fsub fast float 3.000000e+00, %135
  %137 = fmul fast float %134, %134
  %138 = fmul fast float %137, %7
  %139 = fmul fast float %138, %136
  %140 = insertelement <3 x float> poison, float %139, i64 0
  %141 = shufflevector <3 x float> %140, <3 x float> poison, <3 x i32> zeroinitializer
  %142 = fmul fast <3 x float> %141, %126
  %143 = shufflevector <3 x float> %142, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %144 = insertelement <4 x float> %143, float %139, i64 3
  br label %166

145:                                              ; preds = %157, %9
  %146 = phi float [ %13, %9 ], [ %158, %157 ]
  %147 = phi <2 x float> [ %1, %9 ], [ %163, %157 ]
  %148 = phi i32 [ 0, %9 ], [ %164, %157 ]
  %149 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %147, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %150 = extractvalue { <4 x float>, i8 } %149, 0
  %151 = extractelement <4 x float> %150, i64 3
  %152 = fcmp fast ogt float %151, 1.200000e-01
  br i1 %152, label %153, label %157

153:                                              ; preds = %145
  %154 = extractelement <4 x float> %150, i64 0
  %155 = fdiv fast float %154, %151
  %156 = tail call fast float @air.fast_clamp.f32(float %155, float 0.000000e+00, float 1.000000e+00) #5
  br label %157

157:                                              ; preds = %153, %145
  %158 = phi fast float [ %156, %153 ], [ %146, %145 ]
  %159 = fadd fast float %158, -4.500000e-01
  %160 = insertelement <2 x float> poison, float %159, i64 0
  %161 = shufflevector <2 x float> %160, <2 x float> poison, <2 x i32> zeroinitializer
  %162 = fmul fast <2 x float> %27, %161
  %163 = fsub fast <2 x float> %1, %162
  %164 = add nuw nsw i32 %148, 1
  %165 = icmp eq i32 %164, 4
  br i1 %165, label %28, label %145, !llvm.loop !30

166:                                              ; preds = %28, %4
  %167 = phi <4 x float> [ %144, %28 ], [ zeroinitializer, %4 ]
  ret <4 x float> %167
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #11
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #11
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #11
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fabs.v2f32(<2 x float>) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #7 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #7 align 2 {
  %3 = extractelement <2 x float> %0, i64 0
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
  %22 = extractelement <2 x float> %0, i64 1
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
  %40 = insertelement <2 x float> undef, float %21, i64 0
  %41 = insertelement <2 x float> %40, float %39, i64 1
  ret <2 x float> %41
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent mustprogress nounwind willreturn }
attributes #7 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #8 = { convergent nounwind willreturn memory(argmem: read) }
attributes #9 = { nounwind }
attributes #10 = { convergent nounwind willreturn }
attributes #11 = { nounwind memory(none) }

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
!15 = !{ptr @pw_weave_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"map"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pw_Uniforms", !"air.arg_name", !"u"}
!23 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26}
!26 = distinct !{!26, !27, !"air-alias-scope-arg(3)"}
!27 = distinct !{!27, !"air-alias-scopes(pw_weave_fragment)"}
!28 = !{!29}
!29 = distinct !{!29, !27, !"air-alias-scope-textures"}
!30 = distinct !{!30, !31}
!31 = !{!"llvm.loop.mustprogress"}
