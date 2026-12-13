; ModuleID = 'air/090.bc'
source_filename = "pixel_solar_flare_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PixelShaderUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pixel_solar_flare_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(112) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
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
  %25 = tail call fast float @air.dot.v2f32(<2 x float> %24, <2 x float> %24) #4
  %26 = tail call fast float @air.fast_sqrt.f32(float %25) #4
  %27 = extractelement <2 x float> %24, i64 1
  %28 = extractelement <2 x float> %24, i64 0
  %29 = tail call fast float @air.fast_atan2.f32(float %27, float %28) #4
  %30 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 22
  %31 = load float, ptr addrspace(2) %30, align 8, !tbaa !32, !alias.scope !26
  %32 = tail call fast float @air.fast_saturate.f32(float %31) #4
  %33 = fmul fast float %29, 5.000000e+00
  %34 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %35 = load float, ptr addrspace(2) %34, align 8, !tbaa !33, !alias.scope !26
  %36 = fmul fast float %35, 1.350000e+00
  %37 = fsub fast float %33, %36
  %38 = tail call fast float @air.fast_sin.f32(float %37) #4
  %39 = fmul fast float %29, 1.100000e+01
  %40 = fmul fast float %35, 7.200000e-01
  %41 = fadd fast float %40, %39
  %42 = tail call fast float @air.fast_sin.f32(float %41) #4
  %43 = fmul fast float %42, 4.800000e-01
  %44 = fadd fast float %43, %38
  %45 = fmul fast float %44, %32
  %46 = fmul fast float %45, 1.100000e-01
  %47 = fadd fast float %46, %26
  %48 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %47) #4
  %49 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %50 = load float, ptr addrspace(2) %49, align 8, !tbaa !34, !alias.scope !26
  %51 = tail call fast float @air.fast_saturate.f32(float %50) #4
  %52 = tail call fast float @air.mix.f32(float 7.000000e+00, float 1.900000e+01, float %51) #4
  %53 = fmul fast float %52, %29
  %54 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %55 = load float, ptr addrspace(2) %54, align 8, !tbaa !35, !alias.scope !26
  %56 = fmul fast float %55, 2.800000e+00
  %57 = fadd fast float %56, %53
  %58 = tail call fast float @air.mix.f32(float 3.000000e+00, float 7.000000e+00, float %32) #4
  %59 = fmul fast float %58, %48
  %60 = fadd fast float %57, %59
  %61 = tail call fast float @air.fast_sin.f32(float %60) #4
  %62 = fmul fast float %61, 5.000000e-01
  %63 = fadd fast float %62, 5.000000e-01
  %64 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %44) #4
  %65 = fmul fast float %32, 1.000000e-01
  %66 = fmul fast float %65, %64
  %67 = fsub fast float 6.100000e-01, %66
  %68 = fcmp fast oge float %63, %67
  %69 = tail call fast float @air.convert.f.f32.u.i1(i1 %68) #4
  %70 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 21
  %71 = load float, ptr addrspace(2) %70, align 4, !tbaa !36, !alias.scope !26
  %72 = tail call fast float @air.fast_saturate.f32(float %71) #4
  %73 = tail call fast float @air.mix.f32(float 3.000000e+00, float 9.000000e+00, float %72) #4
  %74 = fmul fast float %73, %35
  %75 = tail call fast float @air.fast_floor.f32(float %74) #4
  %76 = insertelement <2 x float> undef, float %75, i64 0
  %77 = fmul fast float %75, -3.700000e-01
  %78 = insertelement <2 x float> %76, float %77, i64 1
  %79 = fadd fast <2 x float> %78, %6
  %80 = shufflevector <2 x float> %79, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %81 = fmul fast <3 x float> %80, splat (float 1.031000e-01)
  %82 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %81, i32 0) #6
  %83 = fadd fast <3 x float> %82, splat (float 3.333000e+01)
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %85 = tail call fast float @air.dot.v3f32(<3 x float> %82, <3 x float> %84) #4
  %86 = insertelement <3 x float> poison, float %85, i64 0
  %87 = shufflevector <3 x float> %86, <3 x float> poison, <3 x i32> zeroinitializer
  %88 = fadd fast <3 x float> %87, %82
  %89 = extractelement <3 x float> %88, i64 0
  %90 = extractelement <3 x float> %88, i64 1
  %91 = fadd fast float %89, %90
  %92 = extractelement <3 x float> %88, i64 2
  %93 = fmul fast float %91, %92
  %94 = tail call fast float @air.fast_fract.f32(float %93) #4
  %95 = tail call fast float @air.mix.f32(float f0x3F70A3D7, float 6.800000e-01, float %72) #4
  %96 = fcmp fast oge float %94, %95
  %97 = tail call fast float @air.convert.f.f32.u.i1(i1 %96) #4
  %98 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 20
  %99 = load float, ptr addrspace(2) %98, align 8, !tbaa !37, !alias.scope !26
  %100 = tail call fast float @air.fast_saturate.f32(float %99) #4
  %101 = fmul fast float %48, 1.300000e+01
  %102 = fmul fast float %35, -2.400000e+00
  %103 = fmul fast float %29, 4.000000e+00
  %104 = fadd fast float %102, %103
  %105 = fadd fast float %104, %101
  %106 = tail call fast float @air.fast_sin.f32(float %105) #4
  %107 = fmul fast float %106, 5.000000e-01
  %108 = fadd fast float %107, 5.000000e-01
  %109 = fadd fast float %48, -2.500000e-01
  %110 = fmul fast float %109, f0x40082B93
  %111 = tail call fast float @air.fast_clamp.f32(float %110, float 0.000000e+00, float 1.000000e+00) #4
  %112 = fmul fast float %111, 2.000000e+00
  %113 = fsub fast float 3.000000e+00, %112
  %114 = fadd fast float %48, f0xBF51EB85
  %115 = fmul fast float %114, f0x3F8E38E3
  %116 = tail call fast float @air.fast_clamp.f32(float %115, float 0.000000e+00, float 1.000000e+00) #4
  %117 = fmul fast float %116, %116
  %118 = fmul fast float %116, 2.000000e+00
  %119 = fsub fast float 3.000000e+00, %118
  %120 = fmul fast float %117, %119
  %121 = fsub fast float 1.000000e+00, %120
  %122 = tail call fast float @air.mix.f32(float 4.500000e-01, float 1.000000e+00, float %108) #4
  %123 = fmul fast float %111, %111
  %124 = fmul fast float %123, %100
  %125 = fmul fast float %124, %113
  %126 = fmul fast float %125, %122
  %127 = fmul fast float %126, %121
  %128 = fmul fast float %48, 8.000000e-01
  %129 = tail call fast float @air.fast_clamp.f32(float %128, float 0.000000e+00, float 1.000000e+00) #4
  %130 = fmul fast float %129, %129
  %131 = fmul fast float %129, 2.000000e+00
  %132 = fsub fast float 3.000000e+00, %131
  %133 = fmul fast float %130, %132
  %134 = fsub fast float 1.000000e+00, %133
  %135 = fmul fast float %134, 5.500000e-01
  %136 = fmul fast float %69, 3.000000e-01
  %137 = fmul fast float %97, 2.500000e-01
  %138 = fmul fast float %127, 4.200000e-01
  %139 = fadd fast float %136, 2.500000e-01
  %140 = fadd fast float %139, %137
  %141 = fadd fast float %140, %135
  %142 = fadd fast float %141, %138
  %143 = tail call fast float @air.fast_saturate.f32(float %142) #4
  %144 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %145 = load float, ptr addrspace(2) %144, align 8, !tbaa !38, !alias.scope !26
  %146 = fmul fast float %100, 7.000000e-02
  %147 = fmul fast float %146, %108
  %148 = fmul fast float %45, 4.000000e-02
  %149 = fadd fast float %97, %48
  %150 = fmul fast float %149, 1.000000e-01
  %151 = fadd fast float %148, 4.000000e-02
  %152 = fadd fast float %151, %150
  %153 = fadd fast float %152, %147
  %154 = fadd fast float %153, %145
  %155 = fadd fast float %97, %69
  %156 = fadd fast float %155, %127
  %157 = tail call fast float @air.fast_saturate.f32(float %156) #4
  %158 = tail call fast float @air.mix.f32(float 6.200000e-01, float f0x3F75C28F, float %157) #4
  %159 = insertelement <3 x float> undef, float %154, i64 0
  %160 = shufflevector <3 x float> %159, <3 x float> poison, <3 x i32> zeroinitializer
  %161 = fadd fast <3 x float> %160, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %162 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %161, i32 0) #6
  %163 = fmul fast <3 x float> %162, splat (float 6.000000e+00)
  %164 = fadd fast <3 x float> %163, splat (float -3.000000e+00)
  %165 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %164) #4
  %166 = insertelement <3 x float> undef, float %143, i64 0
  %167 = shufflevector <3 x float> %166, <3 x float> poison, <3 x i32> zeroinitializer
  %168 = fadd fast <3 x float> %165, splat (float -1.000000e+00)
  %169 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %168, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %170 = insertelement <3 x float> undef, float %158, i64 0
  %171 = shufflevector <3 x float> %170, <3 x float> poison, <3 x i32> zeroinitializer
  %172 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %169, <3 x float> %171) #4
  %173 = fmul fast <3 x float> %172, %167
  %174 = tail call fast fastcc <4 x float> @_ZL9px_finishDv2_fDv3_ffRU11MTLconstantK19PixelShaderUniforms(<2 x float> noundef %1, <3 x float> noundef %173, float noundef %143, ptr addrspace(2) noundef align 8 dereferenceable(112) %2) #7
  ret <4 x float> %174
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
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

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
!15 = !{ptr @pixel_solar_flare_fragment, !16, !18}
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
!28 = distinct !{!28, !"air-alias-scopes(pixel_solar_flare_fragment)"}
!29 = !{!30, !31, i64 20}
!30 = !{!"_ZTS19PixelShaderUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60, !31, i64 64, !31, i64 68, !31, i64 72, !31, i64 76, !31, i64 80, !31, i64 84, !31, i64 88, !31, i64 92, !31, i64 96, !31, i64 100, !31, i64 104, !31, i64 108}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 96}
!33 = !{!30, !31, i64 0}
!34 = !{!30, !31, i64 32}
!35 = !{!30, !31, i64 48}
!36 = !{!30, !31, i64 92}
!37 = !{!30, !31, i64 88}
!38 = !{!30, !31, i64 16}
!39 = !{!30, !31, i64 24}
!40 = !{!30, !31, i64 28}
!41 = !{!30, !31, i64 44}
