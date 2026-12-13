; ModuleID = 'air/088.bc'
source_filename = "pixel_acid_checker_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PixelShaderUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pixel_acid_checker_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(112) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %1, <2 x float> zeroinitializer, <2 x float> splat (float 9.990000e-01)) #4
  %5 = fmul fast <2 x float> %4, <float 3.600000e+01, float 6.400000e+01>
  %6 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %5) #4
  %7 = fadd fast <2 x float> %6, splat (float 5.000000e-01)
  %8 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %9 = load <2 x float>, ptr addrspace(2) %8, align 8, !tbaa !23, !alias.scope !26
  %10 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %11 = load float, ptr addrspace(2) %10, align 4, !tbaa !29, !alias.scope !26
  %12 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %9, <2 x float> splat (float 1.000000e+00)) #4
  %13 = fmul fast <2 x float> %7, <float f0x3D638E39, float 3.125000e-02>
  %14 = fadd fast <2 x float> %13, splat (float -1.000000e+00)
  %15 = extractelement <2 x float> %12, i64 0
  %16 = extractelement <2 x float> %12, i64 1
  %17 = extractelement <2 x float> %14, i64 0
  %18 = fmul fast float %15, %17
  %19 = fdiv fast float %18, %16
  %20 = insertelement <2 x float> %14, float %19, i64 0
  %21 = tail call fast float @air.fast_fmax.f32(float 2.000000e-01, float %11) #4
  %22 = insertelement <2 x float> poison, float %21, i64 0
  %23 = shufflevector <2 x float> %22, <2 x float> poison, <2 x i32> zeroinitializer
  %24 = fmul fast <2 x float> %20, %23
  %25 = fmul fast <2 x float> %24, splat (float 3.000000e+00)
  %26 = shufflevector <2 x float> %25, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %27 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %28 = load float, ptr addrspace(2) %27, align 8, !tbaa !32, !alias.scope !26
  %29 = fmul fast float %28, 2.200000e+00
  %30 = insertelement <2 x float> poison, float %29, i64 0
  %31 = shufflevector <2 x float> %30, <2 x float> poison, <2 x i32> zeroinitializer
  %32 = fadd fast <2 x float> %26, %31
  %33 = tail call fast <2 x float> @air.fast_sin.v2f32(<2 x float> %32) #4
  %34 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %35 = load float, ptr addrspace(2) %34, align 8, !tbaa !33, !alias.scope !26
  %36 = tail call fast float @air.fast_saturate.f32(float %35) #4
  %37 = fmul fast float %36, 4.200000e-01
  %38 = fadd fast float %37, 1.400000e-01
  %39 = insertelement <2 x float> poison, float %38, i64 0
  %40 = shufflevector <2 x float> %39, <2 x float> poison, <2 x i32> zeroinitializer
  %41 = fmul fast <2 x float> %40, %33
  %42 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 15
  %43 = load float, ptr addrspace(2) %42, align 4, !tbaa !34, !alias.scope !26
  %44 = tail call fast float @air.fast_saturate.f32(float %43) #4
  %45 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 14
  %46 = load float, ptr addrspace(2) %45, align 8, !tbaa !35, !alias.scope !26
  %47 = tail call fast float @air.fast_saturate.f32(float %46) #4
  %48 = tail call fast float @air.dot.v2f32(<2 x float> %24, <2 x float> %24) #4
  %49 = tail call fast float @air.fast_sqrt.f32(float %48) #4
  %50 = tail call fast float @air.fast_fmax.f32(float %49, float 1.000000e-03) #4
  %51 = extractelement <2 x float> %24, i64 1
  %52 = extractelement <2 x float> %24, i64 0
  %53 = tail call fast float @air.fast_atan2.f32(float %51, float %52) #4
  %54 = fmul fast float %50, 1.200000e+01
  %55 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %56 = load float, ptr addrspace(2) %55, align 8, !tbaa !36, !alias.scope !26
  %57 = fmul fast float %56, -3.600000e+00
  %58 = fmul fast float %53, 2.000000e+00
  %59 = fadd fast float %58, %54
  %60 = fadd fast float %59, %57
  %61 = tail call fast float @air.fast_sin.f32(float %60) #4
  %62 = insertelement <2 x float> poison, float %50, i64 0
  %63 = shufflevector <2 x float> %62, <2 x float> poison, <2 x i32> zeroinitializer
  %64 = insertelement <2 x float> poison, float %61, i64 0
  %65 = shufflevector <2 x float> %64, <2 x float> poison, <2 x i32> zeroinitializer
  %66 = fmul fast float %47, 4.500000e-01
  %67 = insertelement <2 x float> poison, float %66, i64 0
  %68 = shufflevector <2 x float> %67, <2 x float> poison, <2 x i32> zeroinitializer
  %69 = fmul fast <2 x float> %68, %24
  %70 = fmul fast <2 x float> %69, %65
  %71 = fdiv fast <2 x float> %70, %63
  %72 = fmul fast float %51, 2.350000e+00
  %73 = fmul fast float %56, 1.150000e+00
  %74 = fadd fast float %73, %72
  %75 = tail call fast float @air.fast_sin.f32(float %74) #4
  %76 = fadd fast float %52, %51
  %77 = fmul fast float %76, 1.700000e+00
  %78 = fmul fast float %56, 6.200000e-01
  %79 = fsub fast float %77, %78
  %80 = tail call fast float @air.fast_sin.f32(float %79) #4
  %81 = fmul fast float %80, 4.500000e-01
  %82 = fadd fast float %81, %75
  %83 = insertelement <2 x float> undef, float %82, i64 0
  %84 = fmul fast float %52, 2.100000e+00
  %85 = fmul fast float %56, 9.200000e-01
  %86 = fsub fast float %84, %85
  %87 = tail call fast float @air.fast_cos.f32(float %86) #4
  %88 = fsub fast float %52, %51
  %89 = fmul fast float %88, 1.850000e+00
  %90 = fmul fast float %56, f0x3F35C28F
  %91 = fadd fast float %90, %89
  %92 = tail call fast float @air.fast_cos.f32(float %91) #4
  %93 = fmul fast float %92, 4.200000e-01
  %94 = fadd fast float %93, %87
  %95 = insertelement <2 x float> %83, float %94, i64 1
  %96 = fadd fast <2 x float> %71, %24
  %97 = fmul fast <2 x float> %96, splat (float 3.600000e+00)
  %98 = fmul fast float %44, 5.800000e-01
  %99 = insertelement <2 x float> poison, float %98, i64 0
  %100 = shufflevector <2 x float> %99, <2 x float> poison, <2 x i32> zeroinitializer
  %101 = fmul fast <2 x float> %95, %100
  %102 = insertelement <2 x float> poison, float %56, i64 0
  %103 = shufflevector <2 x float> %102, <2 x float> poison, <2 x i32> zeroinitializer
  %104 = fmul fast <2 x float> %103, <float 3.500000e-01, float -2.200000e-01>
  %105 = fadd fast <2 x float> %104, %41
  %106 = fadd fast <2 x float> %105, %97
  %107 = fadd fast <2 x float> %106, %101
  %108 = extractelement <2 x float> %107, i64 0
  %109 = tail call fast float @air.fast_floor.f32(float %108) #4
  %110 = extractelement <2 x float> %107, i64 1
  %111 = tail call fast float @air.fast_floor.f32(float %110) #4
  %112 = fadd fast float %111, %109
  %113 = fmul fast float %112, 5.000000e-01
  %114 = tail call fast float @air.fast_fract.f32(float %113) #4
  %115 = fmul fast float %114, 2.000000e+00
  %116 = fsub fast float %108, %110
  %117 = fmul fast float %116, 2.200000e+00
  %118 = fmul fast float %56, 5.000000e+00
  %119 = fadd fast float %117, %118
  %120 = tail call fast float @air.fast_sin.f32(float %119) #4
  %121 = fmul fast float %50, 1.400000e+01
  %122 = fmul fast float %56, 4.000000e+00
  %123 = fsub fast float %121, %122
  %124 = tail call fast float @air.fast_sin.f32(float %123) #4
  %125 = fmul fast float %124, 5.000000e-01
  %126 = fadd fast float %125, 5.000000e-01
  %127 = tail call fast float @air.mix.f32(float 5.200000e-01, float 9.800000e-01, float %115) #4
  %128 = fcmp fast oge float %120, 0.000000e+00
  %129 = tail call fast float @air.convert.f.f32.u.i1(i1 %128) #4
  %130 = fmul fast float %129, 1.800000e-01
  %131 = fadd fast float %130, f0x3F51EB85
  %132 = fmul fast float %126, 3.800000e-01
  %133 = fadd fast float %132, 7.200000e-01
  %134 = tail call fast float @air.mix.f32(float 1.000000e+00, float %133, float %47) #4
  %135 = fmul fast float %134, %127
  %136 = fmul fast float %135, %131
  %137 = fmul fast float %52, 1.800000e-01
  %138 = fmul fast float %51, -1.400000e-01
  %139 = fadd fast float %137, %138
  %140 = fmul fast float %56, 1.000000e-01
  %141 = fadd fast float %139, %140
  %142 = fmul fast float %76, 2.200000e+00
  %143 = fmul fast float %56, 7.300000e-01
  %144 = fsub fast float %142, %143
  %145 = tail call fast float @air.fast_sin.f32(float %144) #4
  %146 = fmul fast float %145, 1.200000e-01
  %147 = fadd fast float %141, %146
  %148 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %149 = load float, ptr addrspace(2) %148, align 8, !tbaa !37, !alias.scope !26
  %150 = fmul fast float %114, 6.200000e-01
  %151 = fmul fast float %120, 5.500000e-02
  %152 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 16
  %153 = load float, ptr addrspace(2) %152, align 8, !tbaa !38, !alias.scope !26
  %154 = tail call fast float @air.fast_saturate.f32(float %153) #4
  %155 = fmul fast float %154, %147
  %156 = fmul fast float %47, 1.800000e-01
  %157 = fmul fast float %156, %126
  %158 = fadd fast float %151, %150
  %159 = fadd fast float %158, %157
  %160 = fadd fast float %159, %149
  %161 = fadd fast float %160, %155
  %162 = insertelement <3 x float> poison, float %161, i64 0
  %163 = shufflevector <3 x float> %162, <3 x float> poison, <3 x i32> zeroinitializer
  %164 = fadd fast <3 x float> %163, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %165 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %164, i32 0) #6
  %166 = fmul fast <3 x float> %165, splat (float 6.000000e+00)
  %167 = fadd fast <3 x float> %166, splat (float -3.000000e+00)
  %168 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %167) #4
  %169 = insertelement <3 x float> undef, float %136, i64 0
  %170 = shufflevector <3 x float> %169, <3 x float> poison, <3 x i32> zeroinitializer
  %171 = fadd fast <3 x float> %168, splat (float -1.000000e+00)
  %172 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %171, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %173 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %172, <3 x float> splat (float 9.800000e-01)) #4
  %174 = fmul fast <3 x float> %173, %170
  %175 = tail call fast fastcc <4 x float> @_ZL9px_finishDv2_fDv3_ffRU11MTLconstantK19PixelShaderUniforms(<2 x float> noundef %1, <3 x float> noundef %174, float noundef %136, ptr addrspace(2) noundef align 8 dereferenceable(112) %2) #7
  ret <4 x float> %175
}

; Function Attrs: convergent mustprogress nounwind
define internal fastcc <4 x float> @_ZL9px_finishDv2_fDv3_ffRU11MTLconstantK19PixelShaderUniforms(<2 x float> noundef %0, <3 x float> noundef %1, float noundef %2, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(112) %3) unnamed_addr #0 {
  %5 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %0, <2 x float> zeroinitializer, <2 x float> splat (float 9.990000e-01)) #4
  %6 = fmul fast <2 x float> %5, <float 3.600000e+01, float 6.400000e+01>
  %7 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %6, i32 0) #6
  %8 = extractelement <2 x float> %7, i64 0
  %9 = fsub fast float 1.000000e+00, %8
  %10 = tail call fast float @air.fast_fmin.f32(float %8, float %9) #4
  %11 = extractelement <2 x float> %7, i64 1
  %12 = fsub fast float 1.000000e+00, %11
  %13 = tail call fast float @air.fast_fmin.f32(float %11, float %12) #4
  %14 = tail call fast float @air.fast_fmin.f32(float %10, float %13) #4
  %15 = fcmp fast oge float %14, 3.800000e-02
  %16 = tail call fast float @air.convert.f.f32.u.i1(i1 %15) #4
  %17 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %3, i64 0, i32 4
  %18 = load float, ptr addrspace(2) %17, align 8, !tbaa !39
  %19 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %18) #4
  %20 = insertelement <3 x float> poison, float %19, i64 0
  %21 = shufflevector <3 x float> %20, <3 x float> poison, <3 x i32> zeroinitializer
  %22 = fmul fast <3 x float> %21, %1
  %23 = tail call fast float @air.mix.f32(float 6.600000e-01, float 1.000000e+00, float %16) #4
  %24 = insertelement <3 x float> poison, float %23, i64 0
  %25 = shufflevector <3 x float> %24, <3 x float> poison, <3 x i32> zeroinitializer
  %26 = fmul fast <3 x float> %22, %25
  %27 = fadd fast <3 x float> %26, splat (float -5.000000e-01)
  %28 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %3, i64 0, i32 5
  %29 = load float, ptr addrspace(2) %28, align 4, !tbaa !40
  %30 = tail call fast float @air.fast_clamp.f32(float %29, float 0.000000e+00, float 3.000000e+00) #4
  %31 = insertelement <3 x float> poison, float %30, i64 0
  %32 = shufflevector <3 x float> %31, <3 x float> poison, <3 x i32> zeroinitializer
  %33 = fmul fast <3 x float> %27, %32
  %34 = fadd fast <3 x float> %33, splat (float 5.000000e-01)
  %35 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %34) #4
  %36 = tail call fast float @air.dot.v3f32(<3 x float> %35, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %37 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %3, i64 0, i32 9
  %38 = load float, ptr addrspace(2) %37, align 4, !tbaa !41
  %39 = tail call fast float @air.fast_saturate.f32(float %38) #4
  %40 = tail call fast float @air.fast_fmax.f32(float %36, float %2) #4
  %41 = fmul fast float %40, 7.600000e-01
  %42 = fadd fast float %41, 2.400000e-01
  %43 = tail call fast float @air.fast_saturate.f32(float %42) #4
  %44 = fmul fast float %43, %39
  %45 = shufflevector <3 x float> %35, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %46 = insertelement <4 x float> %45, float %44, i64 3
  ret <4 x float> %46
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_saturate.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_saturate.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #2 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #2 align 2 {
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

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #3 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #8
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #8
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #8
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_clamp.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #5 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #5 align 2 {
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

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_sin.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind }
attributes #7 = { convergent nobuiltin "no-builtins" }
attributes #8 = { nounwind memory(none) }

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
!15 = !{ptr @pixel_acid_checker_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 112, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 112, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PixelShaderUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"scale", i32 24, i32 4, i32 0, !"float", !"intensity", i32 28, i32 4, i32 0, !"float", !"contrast", i32 32, i32 4, i32 0, !"float", !"motion", i32 36, i32 4, i32 0, !"float", !"fade", i32 40, i32 4, i32 0, !"float", !"pixelChange", i32 44, i32 4, i32 0, !"float", !"opacity", i32 48, i32 4, i32 0, !"float", !"motionPhase", i32 52, i32 4, i32 0, !"float", !"pixelCount", i32 56, i32 4, i32 0, !"float", !"warp", i32 60, i32 4, i32 0, !"float", !"orbit", i32 64, i32 4, i32 0, !"float", !"ripple", i32 68, i32 4, i32 0, !"float", !"melt", i32 72, i32 4, i32 0, !"float", !"rainbow", i32 76, i32 4, i32 0, !"float", !"spin", i32 80, i32 4, i32 0, !"float", !"shatter", i32 84, i32 4, i32 0, !"float", !"pulse", i32 88, i32 4, i32 0, !"float", !"corona", i32 92, i32 4, i32 0, !"float", !"embers", i32 96, i32 4, i32 0, !"float", !"eruption", i32 100, i32 4, i32 0, !"float", !"liquify", i32 104, i32 4, i32 0, !"float", !"phase", i32 108, i32 4, i32 0, !"float", !"charge"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(pixel_acid_checker_fragment)"}
!29 = !{!30, !31, i64 20}
!30 = !{!"_ZTS19PixelShaderUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60, !31, i64 64, !31, i64 68, !31, i64 72, !31, i64 76, !31, i64 80, !31, i64 84, !31, i64 88, !31, i64 92, !31, i64 96, !31, i64 100, !31, i64 104, !31, i64 108}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 48}
!33 = !{!30, !31, i64 32}
!34 = !{!30, !31, i64 68}
!35 = !{!30, !31, i64 64}
!36 = !{!30, !31, i64 0}
!37 = !{!30, !31, i64 16}
!38 = !{!30, !31, i64 72}
!39 = !{!30, !31, i64 24}
!40 = !{!30, !31, i64 28}
!41 = !{!30, !31, i64 44}
