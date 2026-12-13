; ModuleID = 'air/091.bc'
source_filename = "pixel_plasma_tiles_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PixelShaderUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pixel_plasma_tiles_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(112) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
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
  %25 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 23
  %26 = load float, ptr addrspace(2) %25, align 4, !tbaa !32, !alias.scope !26
  %27 = tail call fast float @air.fast_saturate.f32(float %26) #4
  %28 = extractelement <2 x float> %24, i64 1
  %29 = fmul fast float %28, 2.600000e+00
  %30 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %31 = load float, ptr addrspace(2) %30, align 8, !tbaa !33, !alias.scope !26
  %32 = fmul fast float %31, 1.100000e+00
  %33 = fadd fast float %29, %32
  %34 = tail call fast float @air.fast_sin.f32(float %33) #4
  %35 = extractelement <2 x float> %24, i64 0
  %36 = fsub fast float %35, %28
  %37 = fmul fast float %36, 3.200000e+00
  %38 = fmul fast float %31, 6.800000e-01
  %39 = fsub fast float %37, %38
  %40 = tail call fast float @air.fast_sin.f32(float %39) #4
  %41 = fmul fast float %40, 4.200000e-01
  %42 = fadd fast float %41, %34
  %43 = insertelement <2 x float> undef, float %42, i64 0
  %44 = fmul fast float %35, 2.200000e+00
  %45 = fmul fast float %31, 8.700000e-01
  %46 = fsub fast float %44, %45
  %47 = tail call fast float @air.fast_cos.f32(float %46) #4
  %48 = fadd fast float %35, %28
  %49 = fmul fast float %48, 2.800000e+00
  %50 = fmul fast float %31, 7.400000e-01
  %51 = fadd fast float %49, %50
  %52 = tail call fast float @air.fast_cos.f32(float %51) #4
  %53 = fmul fast float %52, 3.800000e-01
  %54 = fadd fast float %53, %47
  %55 = insertelement <2 x float> %43, float %54, i64 1
  %56 = fmul fast float %27, 2.400000e-01
  %57 = insertelement <2 x float> poison, float %56, i64 0
  %58 = shufflevector <2 x float> %57, <2 x float> poison, <2 x i32> zeroinitializer
  %59 = fmul fast <2 x float> %55, %58
  %60 = fadd fast <2 x float> %59, %24
  %61 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 24
  %62 = load float, ptr addrspace(2) %61, align 8, !tbaa !34, !alias.scope !26
  %63 = tail call fast float @air.fast_saturate.f32(float %62) #4
  %64 = fmul fast float %31, 5.800000e-01
  %65 = tail call fast float @air.fast_sin.f32(float %64) #4
  %66 = fmul fast float %63, 7.200000e-01
  %67 = fmul fast float %66, %65
  %68 = tail call fast float @air.fast_sin.f32(float %67) #4
  %69 = tail call fast float @air.fast_cos.f32(float %67) #4
  %70 = extractelement <2 x float> %60, i64 0
  %71 = fmul fast float %70, %69
  %72 = extractelement <2 x float> %60, i64 1
  %73 = fmul fast float %72, %68
  %74 = fsub fast float %71, %73
  %75 = fmul fast float %70, %68
  %76 = fmul fast float %72, %69
  %77 = fadd fast float %75, %76
  %78 = fmul fast float %31, 7.300000e-01
  %79 = tail call fast float @air.fast_sin.f32(float %78) #4
  %80 = fmul fast float %63, 3.400000e-01
  %81 = fmul fast float %80, %79
  %82 = fadd fast float %81, 1.000000e+00
  %83 = fmul fast float %74, 3.000000e+00
  %84 = fmul fast float %83, %82
  %85 = fmul fast float %31, 2.400000e+00
  %86 = fadd fast float %84, %85
  %87 = tail call fast float @air.fast_sin.f32(float %86) #4
  %88 = fmul fast float %77, 4.300000e+00
  %89 = fdiv fast float %88, %82
  %90 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %91 = load float, ptr addrspace(2) %90, align 8, !tbaa !35, !alias.scope !26
  %92 = fmul fast float %91, 2.000000e+00
  %93 = fsub fast float %89, %92
  %94 = tail call fast float @air.fast_sin.f32(float %93) #4
  %95 = fadd fast float %94, %87
  %96 = fadd fast float %74, %77
  %97 = fmul fast float %96, 2.200000e+00
  %98 = tail call fast float @air.mix.f32(float 1.300000e+00, float 2.100000e+00, float %63) #4
  %99 = fmul fast float %98, %31
  %100 = fadd fast float %99, %97
  %101 = tail call fast float @air.fast_sin.f32(float %100) #4
  %102 = fadd fast float %95, %101
  %103 = shufflevector <2 x float> %6, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %104 = fmul fast <3 x float> %103, splat (float 1.031000e-01)
  %105 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %104, i32 0) #6
  %106 = fadd fast <3 x float> %105, splat (float 3.333000e+01)
  %107 = shufflevector <3 x float> %106, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %108 = tail call fast float @air.dot.v3f32(<3 x float> %105, <3 x float> %107) #4
  %109 = insertelement <3 x float> poison, float %108, i64 0
  %110 = shufflevector <3 x float> %109, <3 x float> poison, <3 x i32> zeroinitializer
  %111 = fadd fast <3 x float> %110, %105
  %112 = extractelement <3 x float> %111, i64 0
  %113 = extractelement <3 x float> %111, i64 1
  %114 = fadd fast float %112, %113
  %115 = extractelement <3 x float> %111, i64 2
  %116 = fmul fast float %114, %115
  %117 = tail call fast float @air.fast_fract.f32(float %116) #4
  %118 = fadd fast float %117, -5.000000e-01
  %119 = fmul fast float %118, 5.500000e-01
  %120 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %121 = load float, ptr addrspace(2) %120, align 8, !tbaa !36, !alias.scope !26
  %122 = tail call fast float @air.fast_saturate.f32(float %121) #4
  %123 = fmul fast float %119, %122
  %124 = fadd fast float %102, %123
  %125 = fmul fast float %124, 1.660000e-01
  %126 = fadd fast float %125, 5.000000e-01
  %127 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 25
  %128 = load float, ptr addrspace(2) %127, align 4, !tbaa !37, !alias.scope !26
  %129 = tail call fast float @air.fast_saturate.f32(float %128) #4
  %130 = tail call fast float @air.mix.f32(float 1.600000e-01, float 4.500000e-02, float %129) #4
  %131 = fmul fast float %124, 1.750000e+00
  %132 = fmul fast float %31, 1.450000e+00
  %133 = fadd fast float %131, %132
  %134 = tail call fast float @air.fast_sin.f32(float %133) #4
  %135 = tail call fast float @air.fast_fabs.f32(float %134) #4
  %136 = fdiv fast float %135, %130
  %137 = tail call fast float @air.fast_clamp.f32(float %136, float 0.000000e+00, float 1.000000e+00) #4
  %138 = fmul fast float %137, %137
  %139 = fmul fast float %137, 2.000000e+00
  %140 = fsub fast float 3.000000e+00, %139
  %141 = fmul fast float %138, %140
  %142 = fsub fast float 1.000000e+00, %141
  %143 = tail call fast float @air.fast_saturate.f32(float %126) #4
  %144 = fmul fast float %143, 5.000000e-01
  %145 = fmul fast float %142, %129
  %146 = fmul fast float %145, 4.400000e-01
  %147 = fadd fast float %146, 5.000000e-01
  %148 = fadd fast float %147, %144
  %149 = tail call fast float @air.fast_saturate.f32(float %148) #4
  %150 = getelementptr inbounds %struct.PixelShaderUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %151 = load float, ptr addrspace(2) %150, align 8, !tbaa !38, !alias.scope !26
  %152 = fmul fast float %126, 4.200000e-01
  %153 = fmul fast float %31, 3.500000e-02
  %154 = fmul fast float %145, 1.600000e-01
  %155 = fmul fast float %31, 4.100000e-01
  %156 = fmul fast float %126, 4.000000e+00
  %157 = fadd fast float %156, %155
  %158 = tail call fast float @air.fast_sin.f32(float %157) #4
  %159 = fmul fast float %63, 9.000000e-02
  %160 = fmul fast float %159, %158
  %161 = fadd fast float %154, %153
  %162 = fadd fast float %161, %152
  %163 = fadd fast float %162, %151
  %164 = fadd fast float %163, %160
  %165 = insertelement <3 x float> poison, float %164, i64 0
  %166 = shufflevector <3 x float> %165, <3 x float> poison, <3 x i32> zeroinitializer
  %167 = fadd fast <3 x float> %166, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %168 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %167, i32 0) #6
  %169 = fmul fast <3 x float> %168, splat (float 6.000000e+00)
  %170 = fadd fast <3 x float> %169, splat (float -3.000000e+00)
  %171 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %170) #4
  %172 = insertelement <3 x float> undef, float %149, i64 0
  %173 = shufflevector <3 x float> %172, <3 x float> poison, <3 x i32> zeroinitializer
  %174 = fadd fast <3 x float> %171, splat (float -1.000000e+00)
  %175 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %174, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %176 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %175, <3 x float> splat (float 9.300000e-01)) #4
  %177 = fmul fast <3 x float> %176, %173
  %178 = tail call fast fastcc <4 x float> @_ZL9px_finishDv2_fDv3_ffRU11MTLconstantK19PixelShaderUniforms(<2 x float> noundef %1, <3 x float> noundef %177, float noundef %149, ptr addrspace(2) noundef align 8 dereferenceable(112) %2) #7
  ret <4 x float> %178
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
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @pixel_plasma_tiles_fragment, !16, !18}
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
!28 = distinct !{!28, !"air-alias-scopes(pixel_plasma_tiles_fragment)"}
!29 = !{!30, !31, i64 20}
!30 = !{!"_ZTS19PixelShaderUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60, !31, i64 64, !31, i64 68, !31, i64 72, !31, i64 76, !31, i64 80, !31, i64 84, !31, i64 88, !31, i64 92, !31, i64 96, !31, i64 100, !31, i64 104, !31, i64 108}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 100}
!33 = !{!30, !31, i64 0}
!34 = !{!30, !31, i64 104}
!35 = !{!30, !31, i64 48}
!36 = !{!30, !31, i64 32}
!37 = !{!30, !31, i64 108}
!38 = !{!30, !31, i64 16}
!39 = !{!30, !31, i64 24}
!40 = !{!30, !31, i64 28}
!41 = !{!30, !31, i64 44}
