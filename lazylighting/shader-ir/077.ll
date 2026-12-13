; ModuleID = 'air/077.bc'
source_filename = "synth_tiles_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.NeonGridUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @synth_tiles_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(56) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %8 = fadd fast <2 x float> %7, splat (float -1.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !29, !alias.scope !26
  %16 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %17 = load float, ptr addrspace(2) %16, align 4, !tbaa !32, !alias.scope !26
  %18 = tail call fast float @air.fast_clamp.f32(float %17, float 0.000000e+00, float 1.000000e+00) #4
  %19 = tail call fast float @air.mix.f32(float 4.000000e+00, float 2.400000e+01, float %18) #4
  %20 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %21 = load float, ptr addrspace(2) %20, align 8, !tbaa !33, !alias.scope !26
  %22 = tail call fast float @air.fast_fmax.f32(float %21, float 2.000000e-01) #4
  %23 = fmul fast float %22, %19
  %24 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %25 = load float, ptr addrspace(2) %24, align 8, !tbaa !34, !alias.scope !26
  %26 = tail call fast float @air.fast_clamp.f32(float %25, float 0.000000e+00, float 1.000000e+00) #4
  %27 = tail call fast float @air.mix.f32(float f0x3C23D70A, float 9.000000e-02, float %26) #4
  %28 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %29 = load float, ptr addrspace(2) %28, align 8, !tbaa !35, !alias.scope !26
  %30 = fmul fast float %29, 3.000000e-01
  %31 = tail call fast float @air.fast_sin.f32(float %30) #4
  %32 = fmul fast float %31, 1.800000e-01
  %33 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %34 = load float, ptr addrspace(2) %33, align 8, !tbaa !36, !alias.scope !26
  %35 = fmul fast float %32, %34
  %36 = tail call fast float @air.fast_sin.f32(float %35) #4
  %37 = tail call fast float @air.fast_cos.f32(float %35) #4
  %38 = fmul fast float %37, %13
  %39 = extractelement <2 x float> %8, i64 1
  %40 = fmul fast float %36, %39
  %41 = fsub fast float %38, %40
  %42 = insertelement <2 x float> undef, float %41, i64 0
  %43 = fmul fast float %36, %13
  %44 = fmul fast float %37, %39
  %45 = fadd fast float %44, %43
  %46 = insertelement <2 x float> %42, float %45, i64 1
  %47 = insertelement <2 x float> poison, float %23, i64 0
  %48 = shufflevector <2 x float> %47, <2 x float> poison, <2 x i32> zeroinitializer
  %49 = fmul fast <2 x float> %46, %48
  %50 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %49) #4
  %51 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %49, i32 0) #7
  %52 = fadd fast <2 x float> %51, splat (float -5.000000e-01)
  %53 = extractelement <2 x float> %52, i64 0
  %54 = tail call fast float @air.fast_fabs.f32(float %53) #4
  %55 = extractelement <2 x float> %52, i64 1
  %56 = tail call fast float @air.fast_fabs.f32(float %55) #4
  %57 = fadd fast float %54, -4.400000e-01
  %58 = fadd fast float %57, %56
  %59 = tail call fast float @air.fwidth.f32(float %58) #8
  %60 = fmul fast float %59, 7.500000e-01
  %61 = tail call fast float @air.fast_fmax.f32(float %60, float 1.000000e-03) #4
  %62 = tail call fast float @air.fast_fabs.f32(float %58) #4
  %63 = fsub fast float %62, %27
  %64 = fdiv fast float %63, %61
  %65 = tail call fast float @air.fast_clamp.f32(float %64, float 0.000000e+00, float 1.000000e+00) #4
  %66 = fmul fast float %65, %65
  %67 = fmul fast float %65, 2.000000e+00
  %68 = fsub fast float 3.000000e+00, %67
  %69 = fmul fast float %66, %68
  %70 = fsub fast float 1.000000e+00, %69
  %71 = tail call fast <2 x float> @air.fast_fabs.v2f32(<2 x float> %52) #4
  %72 = fadd fast <2 x float> %71, splat (float -2.400000e-01)
  %73 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %72, <2 x float> zeroinitializer) #4
  %74 = tail call fast float @air.dot.v2f32(<2 x float> %73, <2 x float> %73) #4
  %75 = tail call fast float @air.fast_sqrt.f32(float %74) #4
  %76 = extractelement <2 x float> %72, i64 0
  %77 = extractelement <2 x float> %72, i64 1
  %78 = tail call fast float @air.fast_fmax.f32(float %76, float %77) #4
  %79 = tail call fast float @air.fast_fmin.f32(float %78, float 0.000000e+00) #4
  %80 = fadd fast float %79, %75
  %81 = fmul fast float %80, f0x425E38E4
  %82 = tail call fast float @air.fast_clamp.f32(float %81, float 0.000000e+00, float 1.000000e+00) #4
  %83 = fmul fast float %82, %82
  %84 = fmul fast float %82, 2.000000e+00
  %85 = fsub fast float 3.000000e+00, %84
  %86 = fmul fast float %83, %85
  %87 = fadd fast <2 x float> %71, splat (float -1.600000e-01)
  %88 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %87, <2 x float> zeroinitializer) #4
  %89 = tail call fast float @air.dot.v2f32(<2 x float> %88, <2 x float> %88) #4
  %90 = tail call fast float @air.fast_sqrt.f32(float %89) #4
  %91 = extractelement <2 x float> %87, i64 0
  %92 = extractelement <2 x float> %87, i64 1
  %93 = tail call fast float @air.fast_fmax.f32(float %91, float %92) #4
  %94 = tail call fast float @air.fast_fmin.f32(float %93, float 0.000000e+00) #4
  %95 = fadd fast float %94, %90
  %96 = fmul fast float %95, f0x425E38E4
  %97 = tail call fast float @air.fast_clamp.f32(float %96, float 0.000000e+00, float 1.000000e+00) #4
  %98 = fmul fast float %97, %97
  %99 = fmul fast float %97, 2.000000e+00
  %100 = fsub fast float 3.000000e+00, %99
  %101 = fmul fast float %98, %100
  %102 = fsub fast float %101, %86
  %103 = fmul fast float %15, 8.000000e-01
  %104 = fmul fast float %29, 2.200000e+00
  %105 = fadd fast float %104, %103
  %106 = shufflevector <2 x float> %50, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %107 = fmul fast <3 x float> %106, splat (float 1.031000e-01)
  %108 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %107, i32 0) #7
  %109 = fadd fast <3 x float> %108, splat (float 3.333000e+01)
  %110 = shufflevector <3 x float> %109, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %111 = tail call fast float @air.dot.v3f32(<3 x float> %108, <3 x float> %110) #4
  %112 = insertelement <3 x float> poison, float %111, i64 0
  %113 = shufflevector <3 x float> %112, <3 x float> poison, <3 x i32> zeroinitializer
  %114 = fadd fast <3 x float> %113, %108
  %115 = extractelement <3 x float> %114, i64 0
  %116 = extractelement <3 x float> %114, i64 1
  %117 = fadd fast float %115, %116
  %118 = extractelement <3 x float> %114, i64 2
  %119 = fmul fast float %117, %118
  %120 = tail call fast float @air.fast_fract.f32(float %119) #4
  %121 = fmul fast float %120, f0x40C90FDB
  %122 = fadd fast float %105, %121
  %123 = tail call fast float @air.fast_sin.f32(float %122) #4
  %124 = fmul fast float %123, 4.500000e-01
  %125 = fadd fast float %124, 5.500000e-01
  %126 = fmul fast float %27, 4.000000e-01
  %127 = tail call fast float @air.fwidth.f32(float %53) #8
  %128 = fmul fast float %127, 7.500000e-01
  %129 = tail call fast float @air.fast_fmax.f32(float %128, float 1.000000e-03) #4
  %130 = fsub fast float %54, %126
  %131 = fdiv fast float %130, %129
  %132 = tail call fast float @air.fast_clamp.f32(float %131, float 0.000000e+00, float 1.000000e+00) #4
  %133 = fmul fast float %132, %132
  %134 = fmul fast float %132, 2.000000e+00
  %135 = fsub fast float 3.000000e+00, %134
  %136 = fmul fast float %133, %135
  %137 = fsub fast float 1.000000e+00, %136
  %138 = tail call fast float @air.fwidth.f32(float %55) #8
  %139 = fmul fast float %138, 7.500000e-01
  %140 = tail call fast float @air.fast_fmax.f32(float %139, float 1.000000e-03) #4
  %141 = fsub fast float %56, %126
  %142 = fdiv fast float %141, %140
  %143 = tail call fast float @air.fast_clamp.f32(float %142, float 0.000000e+00, float 1.000000e+00) #4
  %144 = fmul fast float %143, %143
  %145 = fmul fast float %143, 2.000000e+00
  %146 = fsub fast float 3.000000e+00, %145
  %147 = fmul fast float %144, %146
  %148 = fsub fast float 1.000000e+00, %147
  %149 = tail call fast float @air.fast_fmax.f32(float %137, float %148) #4
  %150 = fadd fast <2 x float> %50, splat (float 2.000000e+00)
  %151 = shufflevector <2 x float> %150, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %152 = fmul fast <3 x float> %151, splat (float 1.031000e-01)
  %153 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %152, i32 0) #7
  %154 = fadd fast <3 x float> %153, splat (float 3.333000e+01)
  %155 = shufflevector <3 x float> %154, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %156 = tail call fast float @air.dot.v3f32(<3 x float> %153, <3 x float> %155) #4
  %157 = insertelement <3 x float> poison, float %156, i64 0
  %158 = shufflevector <3 x float> %157, <3 x float> poison, <3 x i32> zeroinitializer
  %159 = fadd fast <3 x float> %158, %153
  %160 = extractelement <3 x float> %159, i64 0
  %161 = extractelement <3 x float> %159, i64 1
  %162 = fadd fast float %160, %161
  %163 = extractelement <3 x float> %159, i64 2
  %164 = fmul fast float %162, %163
  %165 = tail call fast float @air.fast_fract.f32(float %164) #4
  %166 = fcmp fast oge float %165, 6.200000e-01
  %167 = tail call fast float @air.convert.f.f32.u.i1(i1 %166) #4
  %168 = fmul fast float %167, %149
  %169 = fmul fast float %125, %102
  %170 = tail call fast float @air.fast_fmax.f32(float %70, float %169) #4
  %171 = fmul fast float %168, 5.500000e-01
  %172 = fadd fast float %171, %170
  %173 = fadd fast float %168, %102
  %174 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %175 = load float, ptr addrspace(2) %174, align 8, !tbaa !37, !alias.scope !26
  %176 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %177 = load float, ptr addrspace(2) %176, align 4, !tbaa !38, !alias.scope !26
  %178 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %179 = load float, ptr addrspace(2) %178, align 4, !tbaa !39, !alias.scope !26
  %180 = tail call fastcc <4 x float> @_ZL8cy_colorDv2_fffffffff(<2 x float> noundef %1, float noundef %172, float noundef %173, float noundef 1.000000e-01, float noundef %175, float noundef %177, float noundef %179, float noundef %15) #9
  ret <4 x float> %180
}

; Function Attrs: convergent mustprogress nounwind
define internal fastcc <4 x float> @_ZL8cy_colorDv2_fffffffff(<2 x float> noundef %0, float noundef %1, float noundef %2, float noundef %3, float noundef %4, float noundef %5, float noundef %6, float noundef %7) unnamed_addr #0 {
  %9 = tail call fast float @air.fast_fract.f32(float %4) #4
  %10 = tail call fast float @air.fast_saturate.f32(float %1) #4
  %11 = tail call fast float @air.fast_clamp.f32(float %5, float 0.000000e+00, float 1.000000e+00) #4
  %12 = fsub fast float 1.000000e+00, %11
  %13 = fmul fast float %12, 1.200000e+00
  %14 = fadd fast float %13, 3.800000e-01
  %15 = tail call fast float @air.fast_pow.f32(float %10, float %14) #4
  %16 = tail call fast float @air.fast_fract.f32(float %9) #4
  %17 = insertelement <3 x float> poison, float %16, i64 0
  %18 = shufflevector <3 x float> %17, <3 x float> poison, <3 x i32> zeroinitializer
  %19 = fadd fast <3 x float> %18, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %20 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %19, i32 0) #7
  %21 = fmul fast <3 x float> %20, splat (float 6.000000e+00)
  %22 = fadd fast <3 x float> %21, splat (float -3.000000e+00)
  %23 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %22) #4
  %24 = fadd fast <3 x float> %23, splat (float -1.000000e+00)
  %25 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %24, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %26 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %25, <3 x float> splat (float 9.200000e-01)) #4
  %27 = fadd fast float %9, 4.300000e-01
  %28 = tail call fast float @air.fast_fract.f32(float %27) #4
  %29 = insertelement <3 x float> poison, float %28, i64 0
  %30 = shufflevector <3 x float> %29, <3 x float> poison, <3 x i32> zeroinitializer
  %31 = fadd fast <3 x float> %30, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %32 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %31, i32 0) #7
  %33 = fmul fast <3 x float> %32, splat (float 6.000000e+00)
  %34 = fadd fast <3 x float> %33, splat (float -3.000000e+00)
  %35 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %34) #4
  %36 = fadd fast <3 x float> %35, splat (float -1.000000e+00)
  %37 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %36, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %38 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %37, <3 x float> splat (float 9.200000e-01)) #4
  %39 = fadd fast float %9, 1.100000e-01
  %40 = tail call fast float @air.fast_fract.f32(float %39) #4
  %41 = insertelement <3 x float> poison, float %40, i64 0
  %42 = shufflevector <3 x float> %41, <3 x float> poison, <3 x i32> zeroinitializer
  %43 = fadd fast <3 x float> %42, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %44 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %43, i32 0) #7
  %45 = fmul fast <3 x float> %44, splat (float 6.000000e+00)
  %46 = fadd fast <3 x float> %45, splat (float -3.000000e+00)
  %47 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %46) #4
  %48 = fadd fast <3 x float> %47, splat (float -1.000000e+00)
  %49 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %48, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %50 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %49, <3 x float> splat (float 9.200000e-01)) #4
  %51 = fadd fast float %9, 6.200000e-01
  %52 = tail call fast float @air.fast_fract.f32(float %51) #4
  %53 = insertelement <3 x float> poison, float %52, i64 0
  %54 = shufflevector <3 x float> %53, <3 x float> poison, <3 x i32> zeroinitializer
  %55 = fadd fast <3 x float> %54, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %56 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %55, i32 0) #7
  %57 = fmul fast <3 x float> %56, splat (float 6.000000e+00)
  %58 = fadd fast <3 x float> %57, splat (float -3.000000e+00)
  %59 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %58) #4
  %60 = fadd fast <3 x float> %59, splat (float -1.000000e+00)
  %61 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %60, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %62 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %61, <3 x float> splat (float 9.200000e-01)) #4
  %63 = fmul fast float %3, 2.000000e-01
  %64 = fadd fast float %63, 2.000000e-01
  %65 = insertelement <3 x float> poison, float %64, i64 0
  %66 = fmul fast <3 x float> %65, <float 8.000000e-02, float poison, float poison>
  %67 = shufflevector <3 x float> %66, <3 x float> poison, <3 x i32> zeroinitializer
  %68 = fmul fast <3 x float> %67, %62
  %69 = insertelement <3 x float> poison, float %10, i64 0
  %70 = fmul fast float %5, 5.500000e-01
  %71 = fadd fast float %70, f0x3F6147AE
  %72 = insertelement <3 x float> poison, float %71, i64 0
  %73 = fmul fast <3 x float> %69, %72
  %74 = shufflevector <3 x float> %73, <3 x float> poison, <3 x i32> zeroinitializer
  %75 = fmul fast <3 x float> %74, %26
  %76 = insertelement <3 x float> poison, float %15, i64 0
  %77 = insertelement <3 x float> poison, float %5, i64 0
  %78 = fmul fast <3 x float> %77, <float 5.200000e-01, float poison, float poison>
  %79 = fmul fast <3 x float> %78, %76
  %80 = shufflevector <3 x float> %79, <3 x float> poison, <3 x i32> zeroinitializer
  %81 = fmul fast <3 x float> %80, %38
  %82 = tail call fast float @air.fast_saturate.f32(float %2) #4
  %83 = insertelement <3 x float> poison, float %82, i64 0
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> zeroinitializer
  %85 = fmul fast float %5, 3.500000e-01
  %86 = fadd fast float %85, 4.500000e-01
  %87 = insertelement <3 x float> poison, float %86, i64 0
  %88 = fmul fast <3 x float> %87, <float 8.500000e-01, float poison, float poison>
  %89 = shufflevector <3 x float> %88, <3 x float> poison, <3 x i32> zeroinitializer
  %90 = fmul fast <3 x float> %89, %50
  %91 = fmul fast <3 x float> %90, %84
  %92 = fadd fast <3 x float> %81, %75
  %93 = fadd fast <3 x float> %92, %68
  %94 = fadd fast <3 x float> %93, %91
  %95 = extractelement <2 x float> %0, i64 0
  %96 = extractelement <2 x float> %0, i64 1
  %97 = fadd fast float %95, %96
  %98 = fmul fast float %97, 1.600000e+01
  %99 = fadd fast float %98, %7
  %100 = tail call fast float @air.fast_sin.f32(float %99) #4
  %101 = fmul fast float %100, 1.800000e-01
  %102 = fadd fast float %101, 9.200000e-01
  %103 = insertelement <3 x float> poison, float %102, i64 0
  %104 = shufflevector <3 x float> %103, <3 x float> poison, <3 x i32> zeroinitializer
  %105 = fmul fast <3 x float> %94, %104
  %106 = tail call fast float @air.fast_clamp.f32(float %6, float 0.000000e+00, float 1.000000e+00) #4
  %107 = fmul fast float %10, 7.800000e-01
  %108 = fmul fast float %5, 3.800000e-01
  %109 = fmul fast float %108, %15
  %110 = fmul fast float %3, 1.800000e-01
  %111 = fadd fast float %110, 1.800000e-01
  %112 = fadd fast float %111, %107
  %113 = fadd fast float %112, %109
  %114 = tail call fast float @air.fast_saturate.f32(float %113) #4
  %115 = fmul fast float %114, %106
  %116 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %105) #4
  %117 = shufflevector <3 x float> %116, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %118 = insertelement <4 x float> %117, float %115, i64 3
  ret <4 x float> %118
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_saturate.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_saturate.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #10
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #10
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #10
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fabs.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #6 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #6 align 2 {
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
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { nounwind }
attributes #8 = { convergent nounwind willreturn }
attributes #9 = { convergent nobuiltin "no-builtins" }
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
!15 = !{ptr @synth_tiles_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 56, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 56, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SynthTilesUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"speed", i32 24, i32 4, i32 0, !"float", !"scale", i32 28, i32 4, i32 0, !"float", !"density", i32 32, i32 4, i32 0, !"float", !"thickness", i32 36, i32 4, i32 0, !"float", !"glow", i32 40, i32 4, i32 0, !"float", !"motion", i32 44, i32 4, i32 0, !"float", !"opacity", i32 48, i32 4, i32 0, !"float", !"motionPhase"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(synth_tiles_fragment)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS18SynthTilesUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 28}
!33 = !{!30, !31, i64 24}
!34 = !{!30, !31, i64 32}
!35 = !{!30, !31, i64 48}
!36 = !{!30, !31, i64 40}
!37 = !{!30, !31, i64 16}
!38 = !{!30, !31, i64 36}
!39 = !{!30, !31, i64 44}
