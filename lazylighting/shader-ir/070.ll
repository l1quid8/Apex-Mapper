; ModuleID = 'air/070.bc'
source_filename = "bd_ball_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BDUniforms = type { <2 x float>, float, float, float, float, float, float, <4 x float> }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @bd_ball_fragment(<4 x float> %0, <2 x float> %1, <4 x float> %2, float %3, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %4, ptr addrspace(1) %5, ptr addrspace(2) readonly captures(none) %6) local_unnamed_addr #0 {
  %8 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 3
  %9 = load float, ptr addrspace(2) %8, align 16, !tbaa !27, !alias.scope !32, !noalias !35
  %10 = fcmp fast ogt float %9, 5.000000e-01
  br i1 %10, label %11, label %135

11:                                               ; preds = %7
  %12 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %5, i32 0) #7, !alias.scope !38, !noalias !39
  %13 = icmp ugt i32 %12, 1
  br i1 %13, label %14, label %135

14:                                               ; preds = %11
  %15 = fcmp fast ogt float %9, 1.500000e+00
  br i1 %15, label %16, label %86

16:                                               ; preds = %14
  %17 = fmul fast <2 x float> %1, splat (float 5.000000e-01)
  %18 = fadd fast <2 x float> %17, splat (float 5.000000e-01)
  %19 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) %6, <2 x float> %18, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8, !alias.scope !35, !noalias !32
  %20 = extractvalue { <4 x float>, i8 } %19, 0
  %21 = extractelement <4 x float> %20, i64 3
  %22 = tail call fast float @air.fast_clamp.f32(float %21, float 0.000000e+00, float 1.000000e+00) #5
  %23 = fcmp fast ugt float %22, 1.000000e-03
  br i1 %23, label %24, label %168

24:                                               ; preds = %16
  %25 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 7
  %26 = load <4 x float>, ptr addrspace(2) %25, align 16, !alias.scope !32, !noalias !35
  %27 = extractelement <4 x float> %26, i64 1
  %28 = tail call fast float @air.fast_clamp.f32(float %27, float 0.000000e+00, float 1.000000e+00) #5
  %29 = fcmp fast ogt float %28, 0.000000e+00
  br i1 %29, label %30, label %80

30:                                               ; preds = %24
  %31 = fadd fast float %22, -1.000000e-03
  %32 = fmul fast float %31, f0x425286BD
  %33 = tail call fast float @air.fast_clamp.f32(float %32, float 0.000000e+00, float 1.000000e+00) #5
  %34 = fmul fast float %33, %33
  %35 = fmul fast float %33, 2.000000e+00
  %36 = fsub fast float 3.000000e+00, %35
  %37 = fmul fast float %34, %36
  %38 = fadd fast float %28, f0xBF6147AE
  %39 = fmul fast float %38, f0x41055555
  %40 = tail call fast float @air.fast_clamp.f32(float %39, float 0.000000e+00, float 1.000000e+00) #5
  %41 = fmul fast float %40, %40
  %42 = fmul fast float %40, 2.000000e+00
  %43 = fsub fast float 3.000000e+00, %42
  %44 = fmul fast float %41, %43
  %45 = fmul fast float %44, %37
  %46 = fmul fast float %28, f0x3F91745D
  %47 = tail call fast float @air.fast_fmin.f32(float %46, float 1.000000e+00) #5
  %48 = fmul fast float %47, f0x3F547AE1
  %49 = insertelement <3 x float> poison, float %48, i64 0
  %50 = shufflevector <3 x float> %49, <3 x float> poison, <3 x i32> zeroinitializer
  %51 = fadd fast <3 x float> %50, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %52 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %51, i32 0) #9
  %53 = fmul fast <3 x float> %52, splat (float 6.000000e+00)
  %54 = fadd fast <3 x float> %53, splat (float -3.000000e+00)
  %55 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %54) #5
  %56 = fadd fast <3 x float> %55, splat (float -1.000000e+00)
  %57 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %56, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %58 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %57, <3 x float> splat (float 1.000000e+00)) #5
  %59 = shufflevector <4 x float> %20, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %60 = tail call fast float @air.dot.v3f32(<3 x float> %59, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #5
  %61 = tail call fast float @air.mix.f32(float 6.200000e-01, float 1.000000e+00, float %60) #5
  %62 = insertelement <3 x float> poison, float %61, i64 0
  %63 = shufflevector <3 x float> %62, <3 x float> poison, <3 x i32> zeroinitializer
  %64 = fmul fast <3 x float> %63, %58
  %65 = fmul fast float %28, f0x41855556
  %66 = tail call fast float @air.fast_clamp.f32(float %65, float 0.000000e+00, float 1.000000e+00) #5
  %67 = fmul fast float %66, 2.000000e+00
  %68 = fsub fast float 3.000000e+00, %67
  %69 = fmul fast float %66, %66
  %70 = fmul fast float %69, %37
  %71 = fmul fast float %70, %68
  %72 = insertelement <3 x float> poison, float %71, i64 0
  %73 = shufflevector <3 x float> %72, <3 x float> poison, <3 x i32> zeroinitializer
  %74 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %59, <3 x float> %64, <3 x float> %73) #5
  %75 = insertelement <3 x float> poison, float %45, i64 0
  %76 = shufflevector <3 x float> %75, <3 x float> poison, <3 x i32> zeroinitializer
  %77 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %74, <3 x float> splat (float 1.000000e+00), <3 x float> %76) #5
  %78 = shufflevector <3 x float> %77, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %79 = shufflevector <4 x float> %78, <4 x float> %20, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  br label %80

80:                                               ; preds = %30, %24
  %81 = phi <4 x float> [ %79, %30 ], [ %20, %24 ]
  %82 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 2
  %83 = load float, ptr addrspace(2) %82, align 4, !tbaa !40, !alias.scope !32, !noalias !35
  %84 = fmul fast float %83, %22
  %85 = insertelement <4 x float> %81, float %84, i64 3
  br label %168

86:                                               ; preds = %14
  %87 = extractelement <2 x float> %1, i64 0
  %88 = fneg fast float %3
  %89 = tail call fast float @air.fast_sin.f32(float %88) #5
  %90 = fmul fast float %89, %87
  %91 = extractelement <2 x float> %1, i64 1
  %92 = tail call fast float @air.fast_cos.f32(float %88) #5
  %93 = fmul fast float %92, %91
  %94 = fadd fast float %93, %90
  %95 = fmul fast float %92, %87
  %96 = fmul fast float %89, %91
  %97 = fsub fast float %95, %96
  %98 = extractelement <4 x float> %2, i64 3
  %99 = fadd fast float %98, 5.000000e-01
  %100 = tail call fast float @air.fast_floor.f32(float %99) #5
  %101 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 4
  %102 = load float, ptr addrspace(2) %101, align 4, !tbaa !41, !alias.scope !32, !noalias !35
  %103 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 5
  %104 = load float, ptr addrspace(2) %103, align 8, !tbaa !42, !alias.scope !32, !noalias !35
  %105 = fmul fast float %104, %102
  %106 = fadd fast float %105, -1.000000e+00
  %107 = tail call fast float @air.fast_clamp.f32(float %100, float 0.000000e+00, float %106) #5
  %108 = tail call fast float @air.fast_fmod.f32(float %107, float %102) #5
  %109 = fadd fast float %104, -1.000000e+00
  %110 = fdiv fast float %107, %102
  %111 = tail call fast float @air.fast_floor.f32(float %110) #5
  %112 = fsub fast float %109, %111
  %113 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 6
  %114 = load float, ptr addrspace(2) %113, align 4, !tbaa !43, !alias.scope !32, !noalias !35
  %115 = fmul fast float %114, 5.000000e-01
  %116 = fmul fast float %115, %97
  %117 = fadd fast float %116, 5.000000e-01
  %118 = insertelement <2 x float> undef, float %117, i64 0
  %119 = fmul fast float %115, %94
  %120 = fsub fast float 5.000000e-01, %119
  %121 = insertelement <2 x float> %118, float %120, i64 1
  %122 = insertelement <2 x float> undef, float %108, i64 0
  %123 = insertelement <2 x float> %122, float %112, i64 1
  %124 = fadd fast <2 x float> %123, %121
  %125 = insertelement <2 x float> undef, float %102, i64 0
  %126 = insertelement <2 x float> %125, float %104, i64 1
  %127 = fdiv fast <2 x float> %124, %126
  %128 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) %6, <2 x float> %127, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8, !alias.scope !35, !noalias !32
  %129 = extractvalue { <4 x float>, i8 } %128, 0
  %130 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 2
  %131 = load float, ptr addrspace(2) %130, align 4, !tbaa !40, !alias.scope !32, !noalias !35
  %132 = extractelement <4 x float> %129, i64 3
  %133 = fmul fast float %132, %131
  %134 = insertelement <4 x float> %129, float %133, i64 3
  br label %168

135:                                              ; preds = %11, %7
  %136 = tail call fast float @air.dot.v2f32(<2 x float> %1, <2 x float> %1) #5
  %137 = tail call fast float @air.fast_sqrt.f32(float %136) #5
  %138 = fadd fast float %137, -1.000000e+00
  %139 = fmul fast float %138, f0xC11FFFFE
  %140 = tail call fast float @air.fast_clamp.f32(float %139, float 0.000000e+00, float 1.000000e+00) #5
  %141 = fmul fast float %140, %140
  %142 = fmul fast float %140, 2.000000e+00
  %143 = fsub fast float 3.000000e+00, %142
  %144 = fmul fast float %141, %143
  %145 = fadd fast float %137, -1.750000e+00
  %146 = fmul fast float %145, f0xBF9A3785
  %147 = tail call fast float @air.fast_clamp.f32(float %146, float 0.000000e+00, float 1.000000e+00) #5
  %148 = fmul fast float %147, %147
  %149 = fmul fast float %147, 2.000000e+00
  %150 = fsub fast float 3.000000e+00, %149
  %151 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 1
  %152 = load float, ptr addrspace(2) %151, align 8, !tbaa !44, !alias.scope !32, !noalias !35
  %153 = fmul fast float %148, %152
  %154 = fmul fast float %153, %150
  %155 = fmul fast float %154, 3.500000e-01
  %156 = fadd fast float %155, %144
  %157 = tail call fast float @air.fast_clamp.f32(float %156, float 0.000000e+00, float 1.000000e+00) #5
  %158 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %4, i64 0, i32 2
  %159 = load float, ptr addrspace(2) %158, align 4, !tbaa !40, !alias.scope !32, !noalias !35
  %160 = fmul fast float %159, %157
  %161 = shufflevector <4 x float> %2, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %162 = fmul fast float %154, 1.575000e-01
  %163 = insertelement <3 x float> poison, float %162, i64 0
  %164 = shufflevector <3 x float> %163, <3 x float> poison, <3 x i32> zeroinitializer
  %165 = fadd fast <3 x float> %164, %161
  %166 = shufflevector <3 x float> %165, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %167 = insertelement <4 x float> %166, float %160, i64 3
  br label %168

168:                                              ; preds = %135, %86, %80, %16
  %169 = phi <4 x float> [ %167, %135 ], [ %134, %86 ], [ %85, %80 ], [ zeroinitializer, %16 ]
  ret <4 x float> %169
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmod.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #6

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { nounwind willreturn memory(argmem: read) }
attributes #8 = { convergent nounwind willreturn memory(argmem: read) }
attributes #9 = { nounwind }
attributes #10 = { nounwind memory(none) }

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
!15 = !{ptr @bd_ball_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22, !23, !25, !26}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(5localDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"local"}
!21 = !{i32 2, !"air.fragment_input", !"generated(5colorDv4_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"color"}
!22 = !{i32 3, !"air.fragment_input", !"generated(8rotationf)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float", !"air.arg_name", !"rotation"}
!23 = !{i32 4, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !24, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"BDUniforms", !"air.arg_name", !"uniforms"}
!24 = !{i32 0, i32 8, i32 0, !"float2", !"resolution", i32 8, i32 4, i32 0, !"float", !"glow", i32 12, i32 4, i32 0, !"float", !"alpha", i32 16, i32 4, i32 0, !"float", !"textureMode", i32 20, i32 4, i32 0, !"float", !"textureColumns", i32 24, i32 4, i32 0, !"float", !"textureRows", i32 28, i32 4, i32 0, !"float", !"textureFill", i32 32, i32 16, i32 0, !"float4", !"textureInfo"}
!25 = !{i32 5, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"dropTexture"}
!26 = !{i32 6, !"air.sampler", !"air.location_index", i32 0, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"dropSampler"}
!27 = !{!28, !31, i64 16}
!28 = !{!"_ZTS10BDUniforms", !29, i64 0, !31, i64 8, !31, i64 12, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !29, i64 32}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!"float", !29, i64 0}
!32 = !{!33}
!33 = distinct !{!33, !34, !"air-alias-scope-arg(4)"}
!34 = distinct !{!34, !"air-alias-scopes(bd_ball_fragment)"}
!35 = !{!36, !37}
!36 = distinct !{!36, !34, !"air-alias-scope-textures"}
!37 = distinct !{!37, !34, !"air-alias-scope-samplers"}
!38 = !{!36}
!39 = !{!33, !37}
!40 = !{!28, !31, i64 12}
!41 = !{!28, !31, i64 20}
!42 = !{!28, !31, i64 24}
!43 = !{!28, !31, i64 28}
!44 = !{!28, !31, i64 8}
