; ModuleID = 'air/072.bc'
source_filename = "dtx_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.DiscoTextureUniforms = type { float, float, float, <2 x float>, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @dtx_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 3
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
  %15 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = tail call fast float @air.fast_fmax.f32(float 5.000000e-02, float %16) #4
  %18 = insertelement <2 x float> poison, float %17, i64 0
  %19 = shufflevector <2 x float> %18, <2 x float> poison, <2 x i32> zeroinitializer
  %20 = fdiv fast <2 x float> %14, %19
  %21 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %22 = load float, ptr addrspace(2) %21, align 4, !tbaa !32, !alias.scope !26
  %23 = fmul fast float %22, f0x40C90FDB
  %24 = tail call fast float @air.fast_sin.f32(float %23) #4
  %25 = tail call fast float @air.fast_cos.f32(float %23) #4
  %26 = extractelement <2 x float> %20, i64 0
  %27 = fmul fast float %26, %25
  %28 = extractelement <2 x float> %20, i64 1
  %29 = fmul fast float %28, %24
  %30 = fsub fast float %27, %29
  %31 = insertelement <2 x float> undef, float %30, i64 0
  %32 = fmul fast float %26, %24
  %33 = fmul fast float %28, %25
  %34 = fadd fast float %32, %33
  %35 = insertelement <2 x float> %31, float %34, i64 1
  %36 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %37 = load float, ptr addrspace(2) %36, align 8, !tbaa !33, !alias.scope !26
  %38 = tail call fast float @air.fast_clamp.f32(float %37, float 2.500000e-01, float 8.000000e+00) #4
  %39 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %40 = load float, ptr addrspace(2) %39, align 4, !tbaa !34, !alias.scope !26
  %41 = tail call fast float @air.fast_clamp.f32(float %40, float 0.000000e+00, float 4.000000e+00) #4
  %42 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %43 = load float, ptr addrspace(2) %42, align 8, !tbaa !35, !alias.scope !26
  %44 = tail call fast float @air.fast_clamp.f32(float %43, float 0.000000e+00, float 3.000000e+00) #4
  %45 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %46 = load float, ptr addrspace(2) %45, align 8, !tbaa !36, !alias.scope !26
  %47 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %48 = load float, ptr addrspace(2) %47, align 4, !tbaa !37, !alias.scope !26
  %49 = insertelement <2 x float> poison, float %38, i64 0
  %50 = shufflevector <2 x float> %49, <2 x float> poison, <2 x i32> zeroinitializer
  %51 = fmul fast <2 x float> %35, %50
  %52 = insertelement <2 x float> poison, float %41, i64 0
  %53 = shufflevector <2 x float> %52, <2 x float> poison, <2 x i32> zeroinitializer
  %54 = extractelement <2 x float> %51, i64 1
  %55 = fmul fast float %54, 1.100000e+00
  %56 = fmul fast float %48, f0x3F666666
  %57 = fadd fast float %56, %55
  %58 = tail call fast float @air.fast_sin.f32(float %57) #4
  %59 = insertelement <2 x float> undef, float %58, i64 0
  %60 = extractelement <2 x float> %51, i64 0
  %61 = fmul fast float %48, 8.000000e-01
  %62 = fadd fast float %61, %60
  %63 = tail call fast float @air.fast_cos.f32(float %62) #4
  %64 = insertelement <2 x float> %59, float %63, i64 1
  %65 = fmul fast <2 x float> %64, %53
  %66 = fadd fast <2 x float> %65, %51
  %67 = extractelement <2 x float> %66, i64 0
  %68 = fmul fast float %46, 6.300000e-01
  %69 = fadd fast float %67, %68
  %70 = tail call fast float @air.fast_sin.f32(float %69) #4
  %71 = extractelement <2 x float> %66, i64 1
  %72 = fmul fast float %71, 1.300000e+00
  %73 = fmul fast float %46, 4.100000e-01
  %74 = fsub fast float %72, %73
  %75 = tail call fast float @air.fast_sin.f32(float %74) #4
  %76 = fadd fast float %75, %70
  %77 = fadd fast float %67, %71
  %78 = fmul fast float %77, f0x3F666666
  %79 = fmul fast float %46, 2.700000e-01
  %80 = fadd fast float %78, %79
  %81 = tail call fast float @air.fast_sin.f32(float %80) #4
  %82 = fadd fast float %76, %81
  %83 = fmul fast float %82, f0x3F3BB6ED
  %84 = tail call fast float @air.fast_sin.f32(float %83) #4
  %85 = fmul fast float %84, 5.000000e-01
  %86 = fadd fast float %85, 5.000000e-01
  %87 = tail call fast float @air.fast_clamp.f32(float %86, float 0.000000e+00, float 1.000000e+00) #4
  %88 = fmul fast float %44, 5.000000e-01
  %89 = fsub fast float 1.600000e+00, %88
  %90 = tail call fast float @air.fast_fmax.f32(float 2.500000e-01, float %89) #4
  %91 = tail call fast float @air.fast_pow.f32(float %87, float %90) #4
  %92 = fadd fast float %91, -2.000000e-01
  %93 = fmul fast float %92, f0x3FD55555
  %94 = tail call fast float @air.fast_clamp.f32(float %93, float 0.000000e+00, float 1.000000e+00) #4
  %95 = fmul fast float %94, %94
  %96 = fmul fast float %94, 2.000000e+00
  %97 = fsub fast float 3.000000e+00, %96
  %98 = fmul fast float %95, %97
  %99 = tail call fast float @air.fast_clamp.f32(float %44, float 0.000000e+00, float 1.000000e+00) #4
  %100 = tail call fast float @air.mix.f32(float %91, float %98, float %99) #4
  %101 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %102 = load float, ptr addrspace(2) %101, align 4, !tbaa !38, !alias.scope !26
  %103 = tail call fast float @air.fast_fract.f32(float %102) #4
  %104 = fmul fast float %100, f0x3F570A3D
  %105 = fadd fast float %104, 1.600000e-01
  %106 = fmul fast float %100, f0x3F51EB85
  %107 = fadd fast float %103, %106
  %108 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %109 = load float, ptr addrspace(2) %108, align 8, !tbaa !39, !alias.scope !26
  %110 = fmul fast float %109, 3.500000e-01
  %111 = fadd fast float %107, %110
  %112 = tail call fast float @air.fast_fract.f32(float %111) #4
  %113 = insertelement <3 x float> poison, float %103, i64 0
  %114 = shufflevector <3 x float> %113, <3 x float> poison, <3 x i32> zeroinitializer
  %115 = fadd fast <3 x float> %114, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %116 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %115, i32 0) #5
  %117 = fmul fast <3 x float> %116, splat (float 6.000000e+00)
  %118 = fadd fast <3 x float> %117, splat (float -3.000000e+00)
  %119 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %118) #4
  %120 = insertelement <3 x float> undef, float %105, i64 0
  %121 = shufflevector <3 x float> %120, <3 x float> poison, <3 x i32> zeroinitializer
  %122 = fadd fast <3 x float> %119, splat (float -1.000000e+00)
  %123 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %122, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %124 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %123, <3 x float> splat (float 9.200000e-01)) #4
  %125 = fmul fast <3 x float> %124, %121
  %126 = insertelement <3 x float> poison, float %112, i64 0
  %127 = shufflevector <3 x float> %126, <3 x float> poison, <3 x i32> zeroinitializer
  %128 = fadd fast <3 x float> %127, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %129 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %128, i32 0) #5
  %130 = fmul fast <3 x float> %129, splat (float 6.000000e+00)
  %131 = fadd fast <3 x float> %130, splat (float -3.000000e+00)
  %132 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %131) #4
  %133 = fadd fast <3 x float> %132, splat (float -1.000000e+00)
  %134 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %133, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %135 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %134, <3 x float> splat (float 1.000000e+00)) #4
  %136 = fmul fast <3 x float> %135, %121
  %137 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %138 = load float, ptr addrspace(2) %137, align 8, !tbaa !40, !alias.scope !26
  %139 = tail call fast float @air.fast_clamp.f32(float %138, float 0.000000e+00, float 1.000000e+00) #4
  %140 = insertelement <3 x float> poison, float %139, i64 0
  %141 = shufflevector <3 x float> %140, <3 x float> poison, <3 x i32> zeroinitializer
  %142 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %125, <3 x float> %136, <3 x float> %141) #4
  %143 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %144 = load float, ptr addrspace(2) %143, align 4, !tbaa !41, !alias.scope !26
  %145 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %144) #4
  %146 = insertelement <3 x float> poison, float %145, i64 0
  %147 = shufflevector <3 x float> %146, <3 x float> poison, <3 x i32> zeroinitializer
  %148 = fmul fast <3 x float> %147, %142
  %149 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %148, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %150 = tail call fast float @air.dot.v3f32(<3 x float> %149, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %151 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %152 = load float, ptr addrspace(2) %151, align 8, !tbaa !42, !alias.scope !26
  %153 = tail call fast float @air.fast_clamp.f32(float %152, float 0.000000e+00, float 6.000000e-01) #4
  %154 = getelementptr inbounds %struct.DiscoTextureUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %155 = load float, ptr addrspace(2) %154, align 4, !tbaa !43, !alias.scope !26
  %156 = tail call fast float @air.fast_clamp.f32(float %155, float f0x3C23D70A, float 6.000000e-01) #4
  %157 = fsub fast float %150, %153
  %158 = fdiv fast float %157, %156
  %159 = tail call fast float @air.fast_clamp.f32(float %158, float 0.000000e+00, float 1.000000e+00) #4
  %160 = fmul fast float %159, %159
  %161 = fmul fast float %159, 2.000000e+00
  %162 = fsub fast float 3.000000e+00, %161
  %163 = fmul fast float %160, %162
  %164 = fcmp fast ugt float %163, 5.000000e-05
  %165 = insertelement <3 x float> poison, float %163, i64 0
  %166 = shufflevector <3 x float> %165, <3 x float> poison, <3 x i32> zeroinitializer
  %167 = fmul fast <3 x float> %166, %149
  %168 = shufflevector <3 x float> %167, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %169 = insertelement <4 x float> %168, float %163, i64 3
  %170 = select i1 %164, <4 x float> %169, <4 x float> zeroinitializer
  ret <4 x float> %170
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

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
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @dtx_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"DiscoTextureUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"timeFlow", i32 4, i32 4, i32 0, !"float", !"flowPhase", i32 8, i32 4, i32 0, !"float", !"palettePhase", i32 16, i32 8, i32 0, !"float2", !"resolution", i32 24, i32 4, i32 0, !"float", !"zoom", i32 28, i32 4, i32 0, !"float", !"rotation", i32 32, i32 4, i32 0, !"float", !"texScale", i32 36, i32 4, i32 0, !"float", !"texWarp", i32 40, i32 4, i32 0, !"float", !"texContrast", i32 44, i32 4, i32 0, !"float", !"color", i32 48, i32 4, i32 0, !"float", !"rainbow", i32 52, i32 4, i32 0, !"float", !"intensity", i32 56, i32 4, i32 0, !"float", !"alphaCut", i32 60, i32 4, i32 0, !"float", !"alphaSoft"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(dtx_fragment)"}
!29 = !{!30, !31, i64 24}
!30 = !{!"_ZTS20DiscoTextureUniforms", !31, i64 0, !31, i64 4, !31, i64 8, !24, i64 16, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 28}
!33 = !{!30, !31, i64 32}
!34 = !{!30, !31, i64 36}
!35 = !{!30, !31, i64 40}
!36 = !{!30, !31, i64 0}
!37 = !{!30, !31, i64 4}
!38 = !{!30, !31, i64 44}
!39 = !{!30, !31, i64 8}
!40 = !{!30, !31, i64 48}
!41 = !{!30, !31, i64 52}
!42 = !{!30, !31, i64 56}
!43 = !{!30, !31, i64 60}
