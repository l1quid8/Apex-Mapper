; ModuleID = 'air/129.bc'
source_filename = "fr_fractal_ribbons_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @fr_fractal_ribbons_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %5 = load float, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !28
  %6 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %5) #4
  %7 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %8 = load float, ptr addrspace(2) %7, align 4, !tbaa !31, !alias.scope !28
  %9 = tail call fast float @air.fast_clamp.f32(float %8, float 0.000000e+00, float 1.000000e+00) #4
  %10 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %11 = load float, ptr addrspace(2) %10, align 8, !tbaa !32, !alias.scope !28
  %12 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %13 = tail call fast float @air.mix.f32(float 1.800000e-02, float 1.250000e-01, float %12) #4
  %14 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %15 = load float, ptr addrspace(2) %14, align 4, !tbaa !33, !alias.scope !28
  %16 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %15) #4
  %17 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %18 = load float, ptr addrspace(2) %17, align 8, !tbaa !34, !alias.scope !28
  %19 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %20 = load <2 x float>, ptr addrspace(2) %19, align 8, !tbaa !35, !alias.scope !28
  %21 = extractelement <2 x float> %20, i64 0
  %22 = tail call fast float @air.fast_fmax.f32(float %21, float 1.000000e+00) #4
  %23 = extractelement <2 x float> %20, i64 1
  %24 = tail call fast float @air.fast_fmax.f32(float %23, float 1.000000e+00) #4
  %25 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %26 = fmul fast float %22, 2.000000e+00
  %27 = fdiv fast float %26, %24
  %28 = insertelement <2 x float> <float poison, float 2.000000e+00>, float %27, i64 0
  %29 = fmul fast <2 x float> %28, %25
  %30 = tail call fast float @air.mix.f32(float f0x3F51EB85, float 1.220000e+00, float %9) #4
  %31 = insertelement <2 x float> poison, float %30, i64 0
  %32 = shufflevector <2 x float> %31, <2 x float> poison, <2 x i32> zeroinitializer
  %33 = fmul fast <2 x float> %29, %32
  %34 = tail call fast float @air.mix.f32(float 2.000000e+00, float 5.800000e+00, float %9) #4
  %35 = tail call fast float @air.mix.f32(float 1.160000e+00, float 1.480000e+00, float %9) #4
  %36 = fmul fast float %18, 4.300000e-01
  %37 = fmul fast float %6, 7.500000e-02
  %38 = fadd fast float %37, 1.050000e-01
  %39 = insertelement <2 x float> poison, float %35, i64 0
  %40 = shufflevector <2 x float> %39, <2 x float> poison, <2 x i32> zeroinitializer
  %41 = fmul fast float %16, 5.200000e-02
  %42 = insertelement <2 x float> poison, float %41, i64 0
  %43 = shufflevector <2 x float> %42, <2 x float> poison, <2 x i32> zeroinitializer
  %44 = fmul fast float %18, %6
  %45 = fmul fast float %16, 3.400000e-01
  br label %119

46:                                               ; preds = %119
  %47 = fadd fast float %186, 6.800000e-01
  %48 = fdiv fast float %186, %47
  %49 = extractelement <2 x float> %29, i64 0
  %50 = fmul fast float %49, 1.180000e+00
  %51 = extractelement <2 x float> %29, i64 1
  %52 = fmul fast float %51, 1.520000e+00
  %53 = fmul fast float %18, -1.300000e-01
  %54 = fadd fast float %52, %53
  %55 = fadd fast float %54, %50
  %56 = tail call fast float @air.fast_cos.f32(float %55) #4
  %57 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %58 = load float, ptr addrspace(2) %57, align 4, !tbaa !36, !alias.scope !28
  %59 = tail call fast float @air.fast_clamp.f32(float %58, float 0.000000e+00, float 1.000000e+00) #4
  %60 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %61 = load float, ptr addrspace(2) %60, align 8, !tbaa !37, !alias.scope !28
  %62 = fmul fast float %191, 1.900000e-01
  %63 = fmul fast float %49, 1.000000e-01
  %64 = fmul fast float %51, -8.000000e-02
  %65 = fmul fast float %18, 2.800000e-02
  %66 = fadd fast float %63, %65
  %67 = fadd fast float %66, %64
  %68 = fadd fast float %67, %62
  %69 = fmul fast float %68, %59
  %70 = fadd fast float %69, %61
  %71 = fmul fast float %56, 3.500000e-02
  %72 = fadd fast float %71, 2.150000e-01
  %73 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %74 = load float, ptr addrspace(2) %73, align 8, !tbaa !38, !alias.scope !28
  %75 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %74) #4
  %76 = fmul fast float %75, 3.800000e-01
  %77 = fadd fast float %76, 6.600000e-01
  %78 = fmul fast float %77, %48
  %79 = fadd fast float %72, %78
  %80 = tail call fast float @air.mix.f32(float 6.200000e-01, float f0x3F70A3D7, float %59) #4
  %81 = insertelement <3 x float> poison, float %70, i64 0
  %82 = shufflevector <3 x float> %81, <3 x float> poison, <3 x i32> zeroinitializer
  %83 = fadd fast <3 x float> %82, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %84 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %83, i32 0) #5
  %85 = fmul fast <3 x float> %84, splat (float 6.000000e+00)
  %86 = fadd fast <3 x float> %85, splat (float -3.000000e+00)
  %87 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %86) #4
  %88 = insertelement <3 x float> poison, float %79, i64 0
  %89 = shufflevector <3 x float> %88, <3 x float> poison, <3 x i32> zeroinitializer
  %90 = fadd fast <3 x float> %87, splat (float -1.000000e+00)
  %91 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %90, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %92 = insertelement <3 x float> poison, float %80, i64 0
  %93 = shufflevector <3 x float> %92, <3 x float> poison, <3 x i32> zeroinitializer
  %94 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %91, <3 x float> %93) #4
  %95 = fmul fast <3 x float> %89, %94
  %96 = fadd fast float %70, 8.000000e-02
  %97 = insertelement <3 x float> poison, float %96, i64 0
  %98 = shufflevector <3 x float> %97, <3 x float> poison, <3 x i32> zeroinitializer
  %99 = fadd fast <3 x float> %98, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %100 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %99, i32 0) #5
  %101 = fmul fast <3 x float> %100, splat (float 6.000000e+00)
  %102 = fadd fast <3 x float> %101, splat (float -3.000000e+00)
  %103 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %102) #4
  %104 = fadd fast <3 x float> %103, splat (float -1.000000e+00)
  %105 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %104, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %106 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %105, <3 x float> splat (float 2.800000e-01)) #4
  %107 = insertelement <3 x float> poison, float %48, i64 0
  %108 = fmul fast <3 x float> %107, %107
  %109 = insertelement <3 x float> poison, float %75, i64 0
  %110 = fmul fast <3 x float> %108, <float 2.200000e-01, float poison, float poison>
  %111 = fmul fast <3 x float> %110, %109
  %112 = shufflevector <3 x float> %111, <3 x float> poison, <3 x i32> zeroinitializer
  %113 = fmul fast <3 x float> %112, %106
  %114 = fadd fast <3 x float> %113, %95
  %115 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %114, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %116 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %115) #4
  %117 = shufflevector <3 x half> %116, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %118 = insertelement <4 x half> %117, half 1.000000e+00, i64 3
  ret <4 x half> %118

119:                                              ; preds = %119, %3
  %120 = phi <2 x float> [ %33, %3 ], [ %207, %119 ]
  %121 = phi float [ 0.000000e+00, %3 ], [ %186, %119 ]
  %122 = phi float [ 0.000000e+00, %3 ], [ %191, %119 ]
  %123 = phi i32 [ 0, %3 ], [ %208, %119 ]
  %124 = tail call fast float @air.convert.f.f32.s.i32(i32 %123) #4
  %125 = fadd fast float %124, 1.000000e+00
  %126 = fmul fast float %125, 5.200000e-01
  %127 = fmul fast float %125, 1.200000e-02
  %128 = fadd fast float %127, 5.500000e-02
  %129 = fmul fast float %44, %128
  %130 = fadd fast float %129, %126
  %131 = tail call fast float @air.fast_sin.f32(float %130) #4
  %132 = tail call fast float @air.fast_cos.f32(float %130) #4
  %133 = extractelement <2 x float> %120, i64 0
  %134 = fmul fast float %132, %133
  %135 = extractelement <2 x float> %120, i64 1
  %136 = fmul fast float %131, %135
  %137 = fsub fast float %134, %136
  %138 = insertelement <2 x float> undef, float %137, i64 0
  %139 = fmul fast float %131, %133
  %140 = fmul fast float %132, %135
  %141 = fadd fast float %140, %139
  %142 = insertelement <2 x float> %138, float %141, i64 1
  %143 = tail call fast <2 x float> @air.fast_fabs.v2f32(<2 x float> %142) #4
  %144 = fmul fast float %125, 1.800000e-02
  %145 = fsub fast float 6.100000e-01, %144
  %146 = insertelement <2 x float> undef, float %145, i64 0
  %147 = fmul fast float %125, 2.200000e-02
  %148 = fadd fast float %147, 3.900000e-01
  %149 = insertelement <2 x float> %146, float %148, i64 1
  %150 = fsub fast <2 x float> %143, %149
  %151 = extractelement <2 x float> %150, i64 0
  %152 = fmul fast float %125, 4.400000e-01
  %153 = fadd fast float %152, %34
  %154 = fmul fast float %151, %153
  %155 = fmul fast float %125, 7.000000e-02
  %156 = fadd fast float %155, 6.200000e-01
  %157 = fmul fast float %156, %18
  %158 = fmul fast float %125, 1.470000e+00
  %159 = fadd fast float %157, %158
  %160 = fadd fast float %159, %154
  %161 = tail call fast float @air.fast_sin.f32(float %160) #4
  %162 = extractelement <2 x float> %150, i64 1
  %163 = fadd fast float %151, %162
  %164 = fmul fast float %125, 3.600000e-01
  %165 = fadd fast float %164, 1.800000e+00
  %166 = fmul fast float %163, %165
  %167 = fsub fast float %166, %36
  %168 = tail call fast float @air.fast_sin.f32(float %167) #4
  %169 = fmul fast float %45, %168
  %170 = fadd fast float %169, %161
  %171 = fmul fast float %170, %38
  %172 = fsub fast float %162, %171
  %173 = tail call fast float @air.fast_fabs.f32(float %172) #4
  %174 = fsub fast float %173, %13
  %175 = fmul fast float %174, f0x3F3DA130
  %176 = fdiv fast float %175, %13
  %177 = tail call fast float @air.fast_clamp.f32(float %176, float 0.000000e+00, float 1.000000e+00) #4
  %178 = fmul fast float %177, %177
  %179 = fmul fast float %177, 2.000000e+00
  %180 = fsub fast float 3.000000e+00, %179
  %181 = fmul fast float %178, %180
  %182 = fsub fast float 1.000000e+00, %181
  %183 = fmul fast float %125, 2.000000e-01
  %184 = fadd fast float %183, 1.000000e+00
  %185 = fdiv fast float %182, %184
  %186 = fadd fast float %185, %121
  %187 = fmul fast float %125, 2.300000e-01
  %188 = fmul fast float %151, 7.000000e-02
  %189 = fadd fast float %188, %187
  %190 = fmul fast float %182, %189
  %191 = fadd fast float %190, %122
  %192 = fmul fast <2 x float> %150, %40
  %193 = shufflevector <2 x float> %192, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %194 = fmul fast float %125, 3.100000e-01
  %195 = fadd fast float %194, 1.200000e+00
  %196 = insertelement <2 x float> poison, float %195, i64 0
  %197 = shufflevector <2 x float> %196, <2 x float> poison, <2 x i32> zeroinitializer
  %198 = fmul fast <2 x float> %193, %197
  %199 = fmul fast float %125, 4.000000e-02
  %200 = fadd fast float %199, 2.700000e-01
  %201 = fmul fast float %200, %18
  %202 = insertelement <2 x float> poison, float %201, i64 0
  %203 = shufflevector <2 x float> %202, <2 x float> poison, <2 x i32> zeroinitializer
  %204 = fadd fast <2 x float> %198, %203
  %205 = tail call fast <2 x float> @air.fast_sin.v2f32(<2 x float> %204) #4
  %206 = fmul fast <2 x float> %205, %43
  %207 = fadd fast <2 x float> %206, %192
  %208 = add nuw nsw i32 %123, 1
  %209 = icmp eq i32 %208, 4
  br i1 %209, label %46, label %119, !llvm.loop !39
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_sin.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fabs.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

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
!15 = !{ptr @fr_fractal_ribbons_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"FRUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"curl", i32 20, i32 4, i32 0, !"float", !"branches", i32 24, i32 4, i32 0, !"float", !"ribbonWidth", i32 28, i32 4, i32 0, !"float", !"turbulence", i32 32, i32 4, i32 0, !"float", !"color", i32 36, i32 4, i32 0, !"float", !"rainbow", i32 40, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24, !25, i64 16}
!24 = !{!"_ZTS10FRUniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36, !25, i64 40}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(fr_fractal_ribbons_frag)"}
!31 = !{!24, !25, i64 20}
!32 = !{!24, !25, i64 24}
!33 = !{!24, !25, i64 28}
!34 = !{!24, !25, i64 0}
!35 = !{!26, !26, i64 0}
!36 = !{!24, !25, i64 36}
!37 = !{!24, !25, i64 32}
!38 = !{!24, !25, i64 40}
!39 = distinct !{!39, !40}
!40 = !{!"llvm.loop.mustprogress"}
