; ModuleID = 'air/027.bc'
source_filename = "ag_ambient_glow_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @ag_ambient_glow_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !alias.scope !23
  %6 = extractelement <2 x float> %5, i64 0
  %7 = extractelement <2 x float> %5, i64 1
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #4
  %9 = fdiv fast float %6, %8
  %10 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %11 = insertelement <2 x float> <float poison, float 1.000000e+00>, float %9, i64 0
  %12 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %13 = load float, ptr addrspace(2) %12, align 8, !tbaa !26, !alias.scope !23
  %14 = insertelement <2 x float> poison, float %13, i64 0
  %15 = shufflevector <2 x float> %14, <2 x float> poison, <2 x i32> zeroinitializer
  %16 = fmul fast <2 x float> %10, splat (float 1.600000e+00)
  %17 = fmul fast <2 x float> %16, %11
  %18 = fmul fast <2 x float> %17, %15
  %19 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %20 = load float, ptr addrspace(2) %19, align 8, !tbaa !31, !alias.scope !23
  %21 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %22 = load float, ptr addrspace(2) %21, align 4, !tbaa !32, !alias.scope !23
  %23 = tail call fast float @air.fast_clamp.f32(float %22, float -1.000000e+00, float 1.000000e+00) #4
  %24 = fmul fast float %20, 1.400000e-01
  %25 = insertelement <2 x float> undef, float %24, i64 0
  %26 = fmul fast float %20, 1.900000e-01
  %27 = tail call fast float @air.fast_sin.f32(float %26) #4
  %28 = fmul fast float %27, 3.200000e-01
  %29 = insertelement <2 x float> %25, float %28, i64 1
  %30 = insertelement <2 x float> poison, float %23, i64 0
  %31 = shufflevector <2 x float> %30, <2 x float> poison, <2 x i32> zeroinitializer
  %32 = fmul fast <2 x float> %29, %31
  %33 = fadd fast <2 x float> %32, %18
  %34 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %35 = load float, ptr addrspace(2) %34, align 8, !tbaa !33, !alias.scope !23
  %36 = tail call fast float @air.fast_clamp.f32(float %35, float 0.000000e+00, float 1.000000e+00) #4
  %37 = fmul fast float %20, 7.000000e-02
  %38 = tail call fast float @air.fast_sin.f32(float %37) #4
  %39 = fmul fast float %38, 1.500000e-01
  %40 = tail call fast float @air.dot.v2f32(<2 x float> %33, <2 x float> %33) #4
  %41 = tail call fast float @air.fast_sqrt.f32(float %40) #4
  %42 = fmul fast float %41, 1.150000e+00
  %43 = fmul fast float %20, 2.100000e-01
  %44 = tail call fast float @air.fast_sin.f32(float %43) #4
  %45 = fmul fast float %44, 4.200000e-01
  %46 = fadd fast float %45, %42
  %47 = fmul fast float %46, %36
  %48 = fadd fast float %47, %39
  %49 = tail call fast float @air.fast_cos.f32(float %48) #4
  %50 = tail call fast float @air.fast_sin.f32(float %48) #4
  %51 = extractelement <2 x float> %33, i64 0
  %52 = fmul fast float %49, %51
  %53 = extractelement <2 x float> %33, i64 1
  %54 = fmul fast float %50, %53
  %55 = fsub fast float %52, %54
  %56 = insertelement <2 x float> undef, float %55, i64 0
  %57 = fmul fast float %50, %51
  %58 = fmul fast float %49, %53
  %59 = fadd fast float %57, %58
  %60 = insertelement <2 x float> %56, float %59, i64 1
  %61 = fmul fast float %59, 1.700000e+00
  %62 = fmul fast float %20, 2.300000e-01
  %63 = fadd fast float %61, %62
  %64 = tail call fast float @air.fast_sin.f32(float %63) #4
  %65 = fmul fast float %59, 3.900000e+00
  %66 = fmul fast float %20, 3.100000e-01
  %67 = fsub fast float %65, %66
  %68 = tail call fast float @air.fast_sin.f32(float %67) #4
  %69 = fmul fast float %68, 5.000000e-01
  %70 = fadd fast float %69, %64
  %71 = insertelement <2 x float> undef, float %70, i64 0
  %72 = fmul fast float %55, 1.500000e+00
  %73 = fsub fast float %72, %26
  %74 = tail call fast float @air.fast_cos.f32(float %73) #4
  %75 = fmul fast float %55, 3.300000e+00
  %76 = fmul fast float %20, 2.700000e-01
  %77 = fadd fast float %75, %76
  %78 = tail call fast float @air.fast_cos.f32(float %77) #4
  %79 = fmul fast float %78, 5.000000e-01
  %80 = fadd fast float %79, %74
  %81 = insertelement <2 x float> %71, float %80, i64 1
  %82 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %83 = load float, ptr addrspace(2) %82, align 4, !tbaa !34, !alias.scope !23
  %84 = tail call fast float @air.fast_clamp.f32(float %83, float 0.000000e+00, float 1.000000e+00) #4
  %85 = fadd fast float %55, %59
  %86 = fmul fast float %85, 2.700000e+00
  %87 = fmul fast float %20, 4.300000e-01
  %88 = fsub fast float %86, %87
  %89 = tail call fast float @air.fast_sin.f32(float %88) #4
  %90 = insertelement <2 x float> undef, float %89, i64 0
  %91 = fsub fast float %55, %59
  %92 = fmul fast float %91, 2.400000e+00
  %93 = fmul fast float %20, 3.700000e-01
  %94 = fadd fast float %92, %93
  %95 = tail call fast float @air.fast_cos.f32(float %94) #4
  %96 = insertelement <2 x float> %90, float %95, i64 1
  %97 = fmul fast <2 x float> %81, splat (float 5.500000e-01)
  %98 = fadd fast <2 x float> %97, %60
  %99 = insertelement <2 x float> poison, float %84, i64 0
  %100 = fmul fast <2 x float> %99, <float 3.800000e-01, float poison>
  %101 = shufflevector <2 x float> %100, <2 x float> poison, <2 x i32> zeroinitializer
  %102 = fmul fast <2 x float> %101, %96
  %103 = fadd fast <2 x float> %98, %102
  %104 = extractelement <2 x float> %103, i64 0
  %105 = fmul fast float %104, 2.100000e+00
  %106 = fmul fast float %20, 3.300000e-01
  %107 = fadd fast float %105, %106
  %108 = tail call fast float @air.fast_sin.f32(float %107) #4
  %109 = extractelement <2 x float> %103, i64 1
  %110 = fmul fast float %109, 1.900000e+00
  %111 = fsub fast float %110, %43
  %112 = tail call fast float @air.fast_cos.f32(float %111) #4
  %113 = fmul fast float %112, %108
  %114 = fmul fast float %104, 4.700000e+00
  %115 = fmul fast float %20, 1.700000e-01
  %116 = fsub fast float %114, %115
  %117 = tail call fast float @air.fast_sin.f32(float %116) #4
  %118 = fmul fast float %117, 5.000000e-01
  %119 = fmul fast float %109, 4.300000e+00
  %120 = fmul fast float %20, 2.900000e-01
  %121 = fadd fast float %119, %120
  %122 = tail call fast float @air.fast_cos.f32(float %121) #4
  %123 = fmul fast float %118, %122
  %124 = fadd fast float %123, %113
  %125 = fmul fast float %84, 5.500000e-01
  %126 = fadd fast float %104, %109
  %127 = fmul fast float %126, 3.200000e+00
  %128 = fmul fast float %20, 5.100000e-01
  %129 = fadd fast float %127, %128
  %130 = tail call fast float @air.fast_sin.f32(float %129) #4
  %131 = fmul fast float %125, %130
  %132 = fsub fast float %104, %109
  %133 = fmul fast float %132, 2.800000e+00
  %134 = fmul fast float %20, 3.900000e-01
  %135 = fsub fast float %133, %134
  %136 = tail call fast float @air.fast_cos.f32(float %135) #4
  %137 = fmul fast float %131, %136
  %138 = fadd fast float %124, %137
  %139 = fmul fast float %138, 2.500000e-01
  %140 = fadd fast float %139, 5.000000e-01
  %141 = tail call fast float @air.fast_clamp.f32(float %140, float 0.000000e+00, float 1.000000e+00) #4
  %142 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %143 = load float, ptr addrspace(2) %142, align 8, !tbaa !35, !alias.scope !23
  %144 = tail call fast float @air.fast_clamp.f32(float %143, float 0.000000e+00, float 1.000000e+00) #4
  %145 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %146 = load float, ptr addrspace(2) %145, align 4, !tbaa !36, !alias.scope !23
  %147 = fmul fast float %141, 2.800000e-01
  %148 = fmul fast float %104, 1.000000e-01
  %149 = fmul fast float %109, -7.000000e-02
  %150 = fmul fast float %20, 3.500000e-02
  %151 = fadd fast float %148, %150
  %152 = fadd fast float %151, %149
  %153 = fadd fast float %152, %147
  %154 = fmul fast float %153, %144
  %155 = fadd fast float %154, %146
  %156 = tail call fast float @air.fast_fract.f32(float %155) #4
  %157 = insertelement <3 x float> poison, float %156, i64 0
  %158 = shufflevector <3 x float> %157, <3 x float> poison, <3 x i32> zeroinitializer
  %159 = fadd fast <3 x float> %158, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %160 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %159, i32 0) #5
  %161 = fmul fast <3 x float> %160, splat (float 6.000000e+00)
  %162 = fadd fast <3 x float> %161, splat (float -3.000000e+00)
  %163 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %162) #4
  %164 = fadd fast <3 x float> %163, splat (float -1.000000e+00)
  %165 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %164, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %166 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %165, <3 x float> splat (float 8.500000e-01)) #4
  %167 = fmul fast <3 x float> %166, splat (float 1.000000e-01)
  %168 = fmul fast float %144, 1.000000e-01
  %169 = fadd fast float %156, %168
  %170 = tail call fast float @air.fast_fract.f32(float %169) #4
  %171 = insertelement <3 x float> poison, float %170, i64 0
  %172 = shufflevector <3 x float> %171, <3 x float> poison, <3 x i32> zeroinitializer
  %173 = fadd fast <3 x float> %172, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %174 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %173, i32 0) #5
  %175 = fmul fast <3 x float> %174, splat (float 6.000000e+00)
  %176 = fadd fast <3 x float> %175, splat (float -3.000000e+00)
  %177 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %176) #4
  %178 = fadd fast <3 x float> %177, splat (float -1.000000e+00)
  %179 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %178, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %180 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %179, <3 x float> splat (float 7.500000e-01)) #4
  %181 = fmul fast <3 x float> %180, splat (float 4.000000e-01)
  %182 = fmul fast float %144, 2.000000e-01
  %183 = fadd fast float %182, 6.000000e-02
  %184 = fadd fast float %183, %156
  %185 = tail call fast float @air.fast_fract.f32(float %184) #4
  %186 = insertelement <3 x float> poison, float %185, i64 0
  %187 = shufflevector <3 x float> %186, <3 x float> poison, <3 x i32> zeroinitializer
  %188 = fadd fast <3 x float> %187, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %189 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %188, i32 0) #5
  %190 = fmul fast <3 x float> %189, splat (float 6.000000e+00)
  %191 = fadd fast <3 x float> %190, splat (float -3.000000e+00)
  %192 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %191) #4
  %193 = fadd fast <3 x float> %192, splat (float -1.000000e+00)
  %194 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %193, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %195 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %194, <3 x float> splat (float 5.500000e-01)) #4
  %196 = insertelement <3 x float> poison, float %141, i64 0
  %197 = shufflevector <3 x float> %196, <3 x float> poison, <3 x i32> zeroinitializer
  %198 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %167, <3 x float> %181, <3 x float> %197) #4
  %199 = fadd fast float %141, -6.200000e-01
  %200 = fmul fast float %199, f0x4041F07D
  %201 = tail call fast float @air.fast_clamp.f32(float %200, float 0.000000e+00, float 1.000000e+00) #4
  %202 = fmul fast float %201, %201
  %203 = fmul fast float %201, 2.000000e+00
  %204 = fsub fast float 3.000000e+00, %203
  %205 = fmul fast float %202, %204
  %206 = insertelement <3 x float> poison, float %205, i64 0
  %207 = shufflevector <3 x float> %206, <3 x float> poison, <3 x i32> zeroinitializer
  %208 = fmul fast <3 x float> %195, splat (float 2.520000e-01)
  %209 = fmul fast <3 x float> %208, %207
  %210 = fadd fast <3 x float> %209, %198
  %211 = fmul fast float %20, 1.600000e+00
  %212 = fmul fast float %20, 4.000000e-01
  %213 = tail call fast float @air.fast_sin.f32(float %212) #4
  %214 = fadd fast float %213, %211
  %215 = tail call fast float @air.fast_sin.f32(float %214) #4
  %216 = fmul fast float %215, 1.200000e-01
  %217 = fadd fast float %216, f0x3F6147AE
  %218 = insertelement <3 x float> poison, float %217, i64 0
  %219 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %220 = load float, ptr addrspace(2) %219, align 8, !tbaa !37, !alias.scope !23
  %221 = insertelement <3 x float> poison, float %220, i64 0
  %222 = fmul fast <3 x float> %218, %221
  %223 = shufflevector <3 x float> %222, <3 x float> poison, <3 x i32> zeroinitializer
  %224 = fmul fast <3 x float> %223, %210
  %225 = shufflevector <3 x float> %224, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %226 = insertelement <4 x float> %225, float 1.000000e+00, i64 3
  ret <4 x float> %226
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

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
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @ag_ambient_glow_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"AG_Uniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"scale", i32 20, i32 4, i32 0, !"float", !"hue", i32 24, i32 4, i32 0, !"float", !"glow", i32 28, i32 4, i32 0, !"float", !"evolve", i32 32, i32 4, i32 0, !"float", !"colorFlow", i32 36, i32 4, i32 0, !"float", !"drift", i32 40, i32 4, i32 0, !"float", !"swirl"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(ag_ambient_glow_frag)"}
!26 = !{!27, !28, i64 16}
!27 = !{!"_ZTS11AG_Uniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 0}
!32 = !{!27, !28, i64 36}
!33 = !{!27, !28, i64 40}
!34 = !{!27, !28, i64 28}
!35 = !{!27, !28, i64 32}
!36 = !{!27, !28, i64 20}
!37 = !{!27, !28, i64 24}
