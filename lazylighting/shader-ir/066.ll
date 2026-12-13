; ModuleID = 'air/066.bc'
source_filename = "psych_petal_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @psych_petal_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !alias.scope !23
  %6 = extractelement <2 x float> %5, i64 0
  %7 = tail call fast float @air.fast_fmax.f32(float %6, float 1.000000e+00) #4
  %8 = extractelement <2 x float> %5, i64 1
  %9 = tail call fast float @air.fast_fmax.f32(float %8, float 1.000000e+00) #4
  %10 = fdiv fast float %7, %9
  %11 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %12 = insertelement <2 x float> <float poison, float 1.000000e+00>, float %10, i64 0
  %13 = fmul fast <2 x float> %12, %11
  %14 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !26, !alias.scope !23
  %16 = tail call fast float @air.dot.v2f32(<2 x float> %13, <2 x float> %13) #4
  %17 = tail call fast float @air.fast_sqrt.f32(float %16) #4
  %18 = fadd fast float %17, 1.000000e-03
  %19 = extractelement <2 x float> %13, i64 1
  %20 = extractelement <2 x float> %13, i64 0
  %21 = tail call fast float @air.fast_atan2.f32(float %19, float %20) #4
  %22 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %23 = load float, ptr addrspace(2) %22, align 8, !tbaa !31, !alias.scope !23
  %24 = tail call fast float @air.mix.f32(float 5.000000e+00, float 1.300000e+01, float %23) #4
  %25 = fadd fast float %24, 5.000000e-01
  %26 = tail call fast float @air.fast_floor.f32(float %25) #4
  %27 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %28 = load float, ptr addrspace(2) %27, align 4, !tbaa !32, !alias.scope !23
  %29 = tail call fast float @air.mix.f32(float 1.600000e-01, float 6.000000e-02, float %28) #4
  %30 = fadd fast float %18, %29
  %31 = fdiv fast float 1.000000e+00, %30
  %32 = fmul fast float %26, %21
  %33 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %34 = load float, ptr addrspace(2) %33, align 8, !tbaa !33, !alias.scope !23
  %35 = tail call fast float @air.mix.f32(float 1.800000e-01, float f0x3F333333, float %34) #4
  %36 = fmul fast float %31, %35
  %37 = fmul fast float %15, -5.800000e-01
  %38 = fadd fast float %32, %37
  %39 = fadd fast float %38, %36
  %40 = tail call fast float @air.fast_sin.f32(float %39) #4
  %41 = fmul fast float %32, 5.000000e-01
  %42 = fmul fast float %34, 1.400000e+00
  %43 = fmul fast float %42, %40
  %44 = fmul fast float %15, 1.600000e-01
  %45 = fadd fast float %41, %44
  %46 = fadd fast float %45, %43
  %47 = tail call fast float @air.fast_cos.f32(float %46) #4
  %48 = tail call fast float @air.fast_fabs.f32(float %47) #4
  %49 = tail call fast float @air.mix.f32(float 1.000000e+00, float 5.200000e+00, float %28) #4
  %50 = tail call fast float @air.fast_pow.f32(float %48, float %49) #4
  %51 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %52 = load float, ptr addrspace(2) %51, align 4, !tbaa !34, !alias.scope !23
  %53 = tail call fast float @air.mix.f32(float 5.500000e-01, float 2.200000e+00, float %52) #4
  %54 = fmul fast float %53, %31
  %55 = tail call fast float @air.mix.f32(float 3.000000e-01, float 1.150000e+00, float %34) #4
  %56 = fmul fast float %55, %50
  %57 = fsub fast float %54, %15
  %58 = fadd fast float %57, %56
  %59 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %60 = load float, ptr addrspace(2) %59, align 8, !tbaa !35, !alias.scope !23
  %61 = tail call fast float @air.mix.f32(float 2.200000e-01, float 4.500000e-02, float %60) #4
  %62 = tail call fast float @air.fast_fract.f32(float %58) #4
  %63 = fadd fast float %62, -5.000000e-01
  %64 = tail call fast float @air.fast_fabs.f32(float %63) #4
  %65 = fsub fast float %64, %61
  %66 = fmul fast float %65, f0x41E49249
  %67 = tail call fast float @air.fast_clamp.f32(float %66, float 0.000000e+00, float 1.000000e+00) #4
  %68 = fmul fast float %67, %67
  %69 = fmul fast float %67, 2.000000e+00
  %70 = fsub fast float 3.000000e+00, %69
  %71 = fmul fast float %68, %70
  %72 = fsub fast float 1.000000e+00, %71
  %73 = fadd fast float %58, 5.000000e-01
  %74 = tail call fast float @air.mix.f32(float 1.300000e-01, float 3.500000e-02, float %60) #4
  %75 = tail call fast float @air.fast_fract.f32(float %73) #4
  %76 = fadd fast float %75, -5.000000e-01
  %77 = tail call fast float @air.fast_fabs.f32(float %76) #4
  %78 = fsub fast float %77, %74
  %79 = fmul fast float %78, f0x41E49249
  %80 = tail call fast float @air.fast_clamp.f32(float %79, float 0.000000e+00, float 1.000000e+00) #4
  %81 = fmul fast float %80, %80
  %82 = fmul fast float %80, 2.000000e+00
  %83 = fsub fast float 3.000000e+00, %82
  %84 = fmul fast float %81, %83
  %85 = fsub fast float 1.000000e+00, %84
  %86 = fadd fast float %48, -5.000000e-01
  %87 = tail call fast float @air.fast_fabs.f32(float %86) #4
  %88 = fadd fast float %87, -1.600000e-01
  %89 = fmul fast float %88, f0x3FED097C
  %90 = tail call fast float @air.fast_clamp.f32(float %89, float 0.000000e+00, float 1.000000e+00) #4
  %91 = fmul fast float %90, %90
  %92 = fmul fast float %90, 2.000000e+00
  %93 = fsub fast float 3.000000e+00, %92
  %94 = fmul fast float %91, %93
  %95 = fsub fast float 1.000000e+00, %94
  %96 = fadd fast float %17, -3.900000e-02
  %97 = fmul fast float %96, f0x4091745D
  %98 = tail call fast float @air.fast_clamp.f32(float %97, float 0.000000e+00, float 1.000000e+00) #4
  %99 = fmul fast float %98, %98
  %100 = fmul fast float %98, 2.000000e+00
  %101 = fsub fast float 3.000000e+00, %100
  %102 = fadd fast float %17, f0xBF8645A1
  %103 = fmul fast float %102, f0x3F9FFFFF
  %104 = tail call fast float @air.fast_clamp.f32(float %103, float 0.000000e+00, float 1.000000e+00) #4
  %105 = fmul fast float %104, %104
  %106 = fmul fast float %104, 2.000000e+00
  %107 = fsub fast float 3.000000e+00, %106
  %108 = fmul fast float %105, %107
  %109 = fsub fast float 1.000000e+00, %108
  %110 = fmul fast float %58, 5.500000e-02
  %111 = fmul fast float %50, 2.800000e-01
  %112 = fmul fast float %31, 1.800000e-02
  %113 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %114 = load float, ptr addrspace(2) %113, align 8, !tbaa !36, !alias.scope !23
  %115 = fadd fast float %111, %112
  %116 = fadd fast float %115, %110
  %117 = fadd fast float %116, %114
  %118 = fadd fast float %117, 1.200000e-01
  %119 = insertelement <3 x float> poison, float %118, i64 0
  %120 = shufflevector <3 x float> %119, <3 x float> poison, <3 x i32> zeroinitializer
  %121 = fadd fast <3 x float> %120, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %122 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %121, i32 0) #5
  %123 = fmul fast <3 x float> %122, splat (float 6.000000e+00)
  %124 = fadd fast <3 x float> %123, splat (float -3.000000e+00)
  %125 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %124) #4
  %126 = fadd fast <3 x float> %125, splat (float -1.000000e+00)
  %127 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %126, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %128 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %127, <3 x float> splat (float 5.600000e-01)) #4
  %129 = fadd fast float %117, 5.000000e-01
  %130 = insertelement <3 x float> poison, float %129, i64 0
  %131 = shufflevector <3 x float> %130, <3 x float> poison, <3 x i32> zeroinitializer
  %132 = fadd fast <3 x float> %131, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %133 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %132, i32 0) #5
  %134 = fmul fast <3 x float> %133, splat (float 6.000000e+00)
  %135 = fadd fast <3 x float> %134, splat (float -3.000000e+00)
  %136 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %135) #4
  %137 = fadd fast <3 x float> %136, splat (float -1.000000e+00)
  %138 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %137, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %139 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %138, <3 x float> splat (float f0x3F51EB85)) #4
  %140 = fmul fast <3 x float> %139, splat (float 8.600000e-01)
  %141 = fadd fast float %117, f0x3F6147AE
  %142 = insertelement <3 x float> poison, float %141, i64 0
  %143 = shufflevector <3 x float> %142, <3 x float> poison, <3 x i32> zeroinitializer
  %144 = fadd fast <3 x float> %143, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %145 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %144, i32 0) #5
  %146 = fmul fast <3 x float> %145, splat (float 6.000000e+00)
  %147 = fadd fast <3 x float> %146, splat (float -3.000000e+00)
  %148 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %147) #4
  %149 = fadd fast <3 x float> %148, splat (float -1.000000e+00)
  %150 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %149, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %151 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %150, <3 x float> splat (float 7.800000e-01)) #4
  %152 = insertelement <3 x float> poison, float %50, i64 0
  %153 = shufflevector <3 x float> %152, <3 x float> poison, <3 x i32> zeroinitializer
  %154 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %140, <3 x float> %128, <3 x float> %153) #4
  %155 = fmul fast float %95, %72
  %156 = fadd fast float %155, -5.500000e-01
  %157 = fmul fast float %156, f0x400E38E4
  %158 = tail call fast float @air.fast_clamp.f32(float %157, float 0.000000e+00, float 1.000000e+00) #4
  %159 = fmul fast float %158, %158
  %160 = fmul fast float %158, 2.000000e+00
  %161 = fsub fast float 3.000000e+00, %160
  %162 = fmul fast float %159, %161
  %163 = insertelement <3 x float> poison, float %162, i64 0
  %164 = shufflevector <3 x float> %163, <3 x float> poison, <3 x i32> zeroinitializer
  %165 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %154, <3 x float> %151, <3 x float> %164) #4
  %166 = fmul fast float %72, 1.050000e+00
  %167 = fmul fast float %50, 4.200000e-01
  %168 = fadd fast float %167, 2.000000e-01
  %169 = fadd fast float %168, %166
  %170 = fmul fast float %99, %169
  %171 = fmul fast float %170, %101
  %172 = fmul fast float %171, %109
  %173 = insertelement <3 x float> poison, float %172, i64 0
  %174 = shufflevector <3 x float> %173, <3 x float> poison, <3 x i32> zeroinitializer
  %175 = fmul fast <3 x float> %165, %174
  %176 = tail call fast float @air.mix.f32(float 5.500000e-01, float 9.200000e-01, float %60) #4
  %177 = fmul fast float %176, %85
  %178 = fsub fast float 1.000000e+00, %177
  %179 = insertelement <3 x float> poison, float %178, i64 0
  %180 = shufflevector <3 x float> %179, <3 x float> poison, <3 x i32> zeroinitializer
  %181 = fmul fast <3 x float> %175, %180
  %182 = fadd fast float %114, 4.000000e-02
  %183 = fmul fast float %60, 5.200000e-01
  %184 = fmul fast float %72, %72
  %185 = fmul fast float %184, %183
  %186 = insertelement <3 x float> poison, float %182, i64 0
  %187 = shufflevector <3 x float> %186, <3 x float> poison, <3 x i32> zeroinitializer
  %188 = fadd fast <3 x float> %187, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %189 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %188, i32 0) #5
  %190 = fmul fast <3 x float> %189, splat (float 6.000000e+00)
  %191 = fadd fast <3 x float> %190, splat (float -3.000000e+00)
  %192 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %191) #4
  %193 = insertelement <3 x float> poison, float %185, i64 0
  %194 = shufflevector <3 x float> %193, <3 x float> poison, <3 x i32> zeroinitializer
  %195 = fadd fast <3 x float> %192, splat (float -1.000000e+00)
  %196 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %195, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %197 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %196, <3 x float> splat (float 4.500000e-01)) #4
  %198 = fmul fast <3 x float> %197, %194
  %199 = fadd fast <3 x float> %181, %198
  %200 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %199, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %201 = shufflevector <3 x float> %200, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %202 = insertelement <4 x float> %201, float 1.000000e+00, i64 3
  ret <4 x float> %202
}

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
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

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
!15 = !{ptr @psych_petal_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PsychedelicPetalTunnelUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"speed", i32 24, i32 4, i32 0, !"float", !"petals", i32 28, i32 4, i32 0, !"float", !"rings", i32 32, i32 4, i32 0, !"float", !"warp", i32 36, i32 4, i32 0, !"float", !"layers", i32 40, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(psych_petal_fragment)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"_ZTS30PsychedelicPetalTunnelUniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 24}
!32 = !{!27, !28, i64 36}
!33 = !{!27, !28, i64 32}
!34 = !{!27, !28, i64 28}
!35 = !{!27, !28, i64 40}
!36 = !{!27, !28, i64 16}
