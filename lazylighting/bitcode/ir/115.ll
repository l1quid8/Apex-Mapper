; ModuleID = 'air/115.bc'
source_filename = "ssc_smooth_squiggle_contours_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SSCUniforms = type { float, float, <2 x float>, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @ssc_smooth_squiggle_contours_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %8 = load float, ptr addrspace(2) %7, align 8, !tbaa !29, !alias.scope !26
  %9 = tail call fast float @air.fast_fmax.f32(float %8, float 1.000000e-03) #4
  %10 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %11 = load float, ptr addrspace(2) %10, align 4, !tbaa !32, !alias.scope !26
  %12 = tail call fast float @air.fast_clamp.f32(float %11, float 1.000000e-03, float f0x3F733333) #4
  %13 = fmul fast float %12, %9
  %14 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !33, !alias.scope !26
  %16 = tail call fast float @air.fast_clamp.f32(float %15, float 0.000000e+00, float 1.000000e+00) #4
  %17 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %18 = load float, ptr addrspace(2) %17, align 4, !tbaa !34, !alias.scope !26
  %19 = tail call fast float @air.fast_clamp.f32(float %18, float 0.000000e+00, float 1.000000e+00) #4
  %20 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %21 = load float, ptr addrspace(2) %20, align 8, !tbaa !35, !alias.scope !26
  %22 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %23 = fmul fast <2 x float> %22, splat (float 2.000000e+00)
  %24 = extractelement <2 x float> %6, i64 0
  %25 = extractelement <2 x float> %6, i64 1
  %26 = extractelement <2 x float> %23, i64 0
  %27 = fmul fast float %24, %26
  %28 = fdiv fast float %27, %25
  %29 = insertelement <2 x float> %23, float %28, i64 0
  %30 = fmul fast float %21, 1.900000e-01
  %31 = tail call fast float @air.fast_sin.f32(float %30) #4
  %32 = fmul fast float %21, 7.100000e-02
  %33 = fadd fast float %32, 1.800000e+00
  %34 = tail call fast float @air.fast_sin.f32(float %33) #4
  %35 = fmul fast float %34, 4.200000e-01
  %36 = fadd fast float %35, %31
  %37 = insertelement <2 x float> undef, float %36, i64 0
  %38 = fmul fast float %21, 1.600000e-01
  %39 = fadd fast float %38, f0x3F333333
  %40 = tail call fast float @air.fast_cos.f32(float %39) #4
  %41 = fmul fast float %21, 9.700000e-02
  %42 = fadd fast float %41, -4.000000e-01
  %43 = tail call fast float @air.fast_sin.f32(float %42) #4
  %44 = fmul fast float %43, 3.600000e-01
  %45 = fadd fast float %44, %40
  %46 = insertelement <2 x float> %37, float %45, i64 1
  %47 = fmul fast float %19, 5.200000e-02
  %48 = insertelement <2 x float> poison, float %47, i64 0
  %49 = shufflevector <2 x float> %48, <2 x float> poison, <2 x i32> zeroinitializer
  %50 = fmul fast <2 x float> %46, %49
  %51 = fsub fast <2 x float> %29, %50
  %52 = tail call fast float @air.dot.v2f32(<2 x float> %51, <2 x float> %51) #4
  %53 = tail call fast float @air.fast_sqrt.f32(float %52) #4
  %54 = fadd fast float %53, -1.000000e-01
  %55 = fmul fast float %54, 3.125000e+00
  %56 = tail call fast float @air.fast_clamp.f32(float %55, float 0.000000e+00, float 1.000000e+00) #4
  %57 = fmul fast float %56, %56
  %58 = fmul fast float %56, 2.000000e+00
  %59 = fsub fast float 3.000000e+00, %58
  %60 = fmul fast float %57, %59
  %61 = tail call fast fastcc <2 x float> @_ZL13ssc_wave_flowDv2_fff(<2 x float> noundef %51, float noundef %21, float noundef %19) #6
  %62 = fmul fast <2 x float> %51, splat (float 1.650000e+00)
  %63 = fmul fast <2 x float> %61, splat (float 2.200000e-01)
  %64 = fadd fast <2 x float> %62, %63
  %65 = fmul fast float %21, 7.400000e-01
  %66 = fadd fast float %65, 3.400000e+00
  %67 = tail call fast fastcc <2 x float> @_ZL13ssc_wave_flowDv2_fff(<2 x float> noundef %64, float noundef %66, float noundef %19) #6
  %68 = fmul fast <2 x float> %61, splat (float 7.400000e-01)
  %69 = fmul fast <2 x float> %67, splat (float 3.400000e-01)
  %70 = fadd fast <2 x float> %69, %68
  %71 = insertelement <2 x float> poison, float %19, i64 0
  %72 = shufflevector <2 x float> %71, <2 x float> poison, <2 x i32> zeroinitializer
  %73 = fmul fast <2 x float> %70, %72
  %74 = insertelement <2 x float> poison, float %60, i64 0
  %75 = shufflevector <2 x float> %74, <2 x float> poison, <2 x i32> zeroinitializer
  %76 = fmul fast <2 x float> %73, %75
  %77 = fadd fast <2 x float> %76, %51
  %78 = tail call fast float @air.dot.v2f32(<2 x float> %77, <2 x float> %77) #4
  %79 = tail call fast float @air.fast_sqrt.f32(float %78) #4
  %80 = extractelement <2 x float> %77, i64 0
  %81 = tail call fast float @air.fast_fabs.f32(float %80) #4
  %82 = extractelement <2 x float> %77, i64 1
  %83 = tail call fast float @air.fast_fabs.f32(float %82) #4
  %84 = tail call fast float @air.fast_fmax.f32(float %81, float %83) #4
  %85 = tail call fast float @air.fast_clamp.f32(float %16, float 0.000000e+00, float 1.000000e+00) #4
  %86 = fmul fast float %85, %85
  %87 = fmul fast float %85, 2.000000e+00
  %88 = fsub fast float 3.000000e+00, %87
  %89 = fmul fast float %86, %88
  %90 = tail call fast float @air.mix.f32(float %79, float %84, float %89) #4
  %91 = tail call fast float @air.fast_fmax.f32(float %90, float f0x38D1B717) #4
  %92 = fmul fast float %80, f0x3F51EB85
  %93 = fmul fast float %82, 5.600000e-01
  %94 = fadd fast float %92, %93
  %95 = tail call fast float @air.mix.f32(float 1.100000e+00, float 2.800000e+00, float %19) #4
  %96 = fmul fast float %95, %94
  %97 = fmul fast float %21, 4.000000e-01
  %98 = fadd fast float %96, %97
  %99 = tail call fast float @air.fast_sin.f32(float %98) #4
  %100 = fmul fast float %80, 3.800000e-01
  %101 = fmul fast float %82, f0x3F70A3D7
  %102 = fsub fast float %101, %100
  %103 = tail call fast float @air.mix.f32(float f0x3F666666, float 2.100000e+00, float %19) #4
  %104 = fmul fast float %103, %102
  %105 = fmul fast float %21, 3.300000e-01
  %106 = fsub fast float %104, %105
  %107 = tail call fast float @air.fast_cos.f32(float %106) #4
  %108 = fmul fast float %107, 7.200000e-01
  %109 = fadd fast float %108, %99
  %110 = fmul fast float %19, 2.600000e-02
  %111 = fmul fast float %110, %60
  %112 = fmul fast float %111, %109
  %113 = fadd fast float %112, %91
  %114 = fdiv fast float %113, %9
  %115 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %116 = load float, ptr addrspace(2) %115, align 4, !tbaa !36, !alias.scope !26
  %117 = fadd fast float %114, %116
  %118 = tail call fast float @air.fast_fract.f32(float %117) #4
  %119 = fsub fast float 1.000000e+00, %118
  %120 = tail call fast float @air.fast_fmin.f32(float %118, float %119) #4
  %121 = fmul fast float %120, %9
  %122 = tail call fast float @air.fast_fmin.f32(float %24, float %25) #4
  %123 = fdiv fast float 1.200000e+00, %122
  %124 = tail call fast float @air.fast_fmax.f32(float %123, float 1.000000e-03) #4
  %125 = fsub fast float %121, %13
  %126 = fmul fast float %124, 2.000000e+00
  %127 = fdiv fast float %125, %126
  %128 = tail call fast float @air.fast_clamp.f32(float %127, float 0.000000e+00, float 1.000000e+00) #4
  %129 = fmul fast float %128, %128
  %130 = fmul fast float %128, 2.000000e+00
  %131 = fsub fast float 3.000000e+00, %130
  %132 = fmul fast float %129, %131
  %133 = fsub fast float 1.000000e+00, %132
  %134 = fneg fast float %121
  %135 = tail call fast float @air.mix.f32(float 1.600000e+01, float 4.400000e+01, float %12) #4
  %136 = fmul fast float %135, %134
  %137 = tail call fast float @air.fast_exp.f32(float %136) #4
  %138 = tail call fast float @air.mix.f32(float 2.800000e-01, float 7.800000e-01, float %19) #4
  %139 = fmul fast float %138, %137
  %140 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %141 = load float, ptr addrspace(2) %140, align 8, !tbaa !37, !alias.scope !26
  %142 = tail call fast float @air.fast_clamp.f32(float %141, float 0.000000e+00, float 1.000000e+00) #4
  %143 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %144 = load float, ptr addrspace(2) %143, align 4, !tbaa !38, !alias.scope !26
  %145 = tail call fast float @air.fast_clamp.f32(float %144, float 0.000000e+00, float 1.000000e+00) #4
  %146 = fadd fast float %145, 5.800000e-01
  %147 = tail call fast float @air.fast_fract.f32(float %146) #4
  %148 = fmul fast float %114, 3.500000e-02
  %149 = fmul fast float %113, 1.800000e-01
  %150 = fadd fast float %148, %149
  %151 = tail call fast float @air.dot.v2f32(<2 x float> %76, <2 x float> <float 4.500000e-01, float 2.400000e-01>) #4
  %152 = fadd fast float %150, %151
  %153 = fmul fast float %152, %142
  %154 = getelementptr inbounds %struct.SSCUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %155 = load float, ptr addrspace(2) %154, align 4, !tbaa !39, !alias.scope !26
  %156 = fadd fast float %155, %147
  %157 = fadd fast float %156, %153
  %158 = tail call fast float @air.fast_fract.f32(float %157) #4
  %159 = insertelement <3 x float> poison, float %158, i64 0
  %160 = shufflevector <3 x float> %159, <3 x float> poison, <3 x i32> zeroinitializer
  %161 = fadd fast <3 x float> %160, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %162 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %161, i32 0) #7
  %163 = fadd fast float %158, 1.000000e-01
  %164 = insertelement <3 x float> poison, float %163, i64 0
  %165 = shufflevector <3 x float> %164, <3 x float> poison, <3 x i32> zeroinitializer
  %166 = fadd fast <3 x float> %165, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %167 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %166, i32 0) #7
  %168 = fmul fast float %139, 4.600000e-01
  %169 = fadd fast float %168, %133
  %170 = tail call fast float @air.fast_clamp.f32(float %169, float 0.000000e+00, float 1.000000e+00) #4
  %171 = fcmp fast ugt float %170, 5.000000e-05
  br i1 %171, label %172, label %220

172:                                              ; preds = %3
  %173 = fmul fast <3 x float> %167, splat (float 6.000000e+00)
  %174 = fadd fast <3 x float> %173, splat (float -3.000000e+00)
  %175 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %174) #4
  %176 = fadd fast <3 x float> %175, splat (float -1.000000e+00)
  %177 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %176, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %178 = tail call fast float @air.mix.f32(float 7.200000e-01, float f0x3F733333, float %142) #4
  %179 = fadd fast float %145, -2.000000e-02
  %180 = fmul fast float %179, f0x40C7FFFF
  %181 = tail call fast float @air.fast_clamp.f32(float %180, float 0.000000e+00, float 1.000000e+00) #4
  %182 = fmul fast float %181, %181
  %183 = fmul fast float %181, 2.000000e+00
  %184 = fsub fast float 3.000000e+00, %183
  %185 = fmul fast float %182, %184
  %186 = tail call fast float @air.mix.f32(float 0.000000e+00, float %178, float %185) #4
  %187 = fmul fast float %186, f0x3F333333
  %188 = insertelement <3 x float> poison, float %187, i64 0
  %189 = shufflevector <3 x float> %188, <3 x float> poison, <3 x i32> zeroinitializer
  %190 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %177, <3 x float> %189) #4
  %191 = fmul fast float %139, 2.800000e-01
  %192 = fmul fast float %191, %185
  %193 = insertelement <3 x float> poison, float %192, i64 0
  %194 = shufflevector <3 x float> %193, <3 x float> poison, <3 x i32> zeroinitializer
  %195 = fmul fast <3 x float> %194, %190
  %196 = fmul fast <3 x float> %162, splat (float 6.000000e+00)
  %197 = fadd fast <3 x float> %196, splat (float -3.000000e+00)
  %198 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %197) #4
  %199 = fadd fast <3 x float> %198, splat (float -1.000000e+00)
  %200 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %199, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %201 = insertelement <3 x float> poison, float %186, i64 0
  %202 = shufflevector <3 x float> %201, <3 x float> poison, <3 x i32> zeroinitializer
  %203 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %200, <3 x float> %202) #4
  %204 = fmul fast float %133, 1.080000e+00
  %205 = fmul fast float %139, 6.200000e-01
  %206 = fadd fast float %204, %205
  %207 = tail call fast float @air.fast_clamp.f32(float %206, float 0.000000e+00, float 1.000000e+00) #4
  %208 = insertelement <3 x float> poison, float %207, i64 0
  %209 = shufflevector <3 x float> %208, <3 x float> poison, <3 x i32> zeroinitializer
  %210 = fmul fast <3 x float> %209, %203
  %211 = fadd fast <3 x float> %210, %195
  %212 = insertelement <3 x float> poison, float %185, i64 0
  %213 = shufflevector <3 x float> %212, <3 x float> poison, <3 x i32> zeroinitializer
  %214 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %209, <3 x float> %211, <3 x float> %213) #4
  %215 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %214, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %216 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %215) #4
  %217 = shufflevector <3 x half> %216, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %218 = fptrunc float %170 to half
  %219 = insertelement <4 x half> %217, half %218, i64 3
  br label %220

220:                                              ; preds = %172, %3
  %221 = phi <4 x half> [ %219, %172 ], [ zeroinitializer, %3 ]
  ret <4 x half> %221
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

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
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: inlinehint mustprogress nofree nosync nounwind willreturn memory(none)
define internal fastcc <2 x float> @_ZL13ssc_wave_flowDv2_fff(<2 x float> noundef %0, float noundef %1, float noundef %2) unnamed_addr #5 {
  %4 = tail call fast float @air.mix.f32(float 4.200000e-01, float 7.800000e-01, float %2) #4
  %5 = fmul fast float %4, %1
  %6 = extractelement <2 x float> %0, i64 1
  %7 = tail call fast float @air.mix.f32(float 1.250000e+00, float 2.750000e+00, float %2) #4
  %8 = fmul fast float %7, %6
  %9 = extractelement <2 x float> %0, i64 0
  %10 = fmul fast float %9, 3.800000e-01
  %11 = fadd fast float %8, %10
  %12 = fmul fast float %5, 1.150000e+00
  %13 = fadd fast float %11, %12
  %14 = tail call fast float @air.fast_sin.f32(float %13) #4
  %15 = tail call fast float @air.mix.f32(float 1.000000e+00, float 2.300000e+00, float %2) #4
  %16 = fmul fast float %15, %9
  %17 = fmul fast float %6, -4.600000e-01
  %18 = fmul fast float %5, -9.200000e-01
  %19 = fadd fast float %18, %17
  %20 = fadd fast float %19, %16
  %21 = tail call fast float @air.fast_sin.f32(float %20) #4
  %22 = tail call fast float @air.dot.v2f32(<2 x float> %0, <2 x float> <float 7.200000e-01, float f0x3F75C28F>) #4
  %23 = tail call fast float @air.mix.f32(float 1.100000e+00, float 2.200000e+00, float %2) #4
  %24 = fmul fast float %23, %22
  %25 = fmul fast float %5, 6.600000e-01
  %26 = fadd fast float %24, %25
  %27 = tail call fast float @air.fast_sin.f32(float %26) #4
  %28 = tail call fast float @air.dot.v2f32(<2 x float> %0, <2 x float> <float f0xBF51EB85, float 5.800000e-01>) #4
  %29 = tail call fast float @air.mix.f32(float f0x3F733333, float 1.800000e+00, float %2) #4
  %30 = fmul fast float %29, %28
  %31 = fmul fast float %5, 5.400000e-01
  %32 = fsub fast float %30, %31
  %33 = tail call fast float @air.fast_cos.f32(float %32) #4
  %34 = fmul fast float %14, 1.700000e-01
  %35 = fmul fast float %27, 1.000000e-01
  %36 = fadd fast float %35, %34
  %37 = fmul fast float %33, 4.500000e-02
  %38 = fadd fast float %36, %37
  %39 = insertelement <2 x float> undef, float %38, i64 0
  %40 = fmul fast float %21, 1.500000e-01
  %41 = fmul fast float %27, -7.500000e-02
  %42 = fadd fast float %41, %40
  %43 = fmul fast float %33, 5.500000e-02
  %44 = fadd fast float %42, %43
  %45 = insertelement <2 x float> %39, float %44, i64 1
  ret <2 x float> %45
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { inlinehint mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { nobuiltin "no-builtins" }
attributes #7 = { nounwind }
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
!15 = !{ptr @ssc_smooth_squiggle_contours_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SSCUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 4, i32 4, i32 0, !"float", !"ringPhase", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"spacing", i32 20, i32 4, i32 0, !"float", !"thickness", i32 24, i32 4, i32 0, !"float", !"speed", i32 28, i32 4, i32 0, !"float", !"warp", i32 32, i32 4, i32 0, !"float", !"squareAmount", i32 36, i32 4, i32 0, !"float", !"hue", i32 40, i32 4, i32 0, !"float", !"colorTravel", i32 44, i32 4, i32 0, !"float", !"colorPhase"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(ssc_smooth_squiggle_contours_frag)"}
!29 = !{!30, !31, i64 16}
!30 = !{!"_ZTS11SSCUniforms", !31, i64 0, !31, i64 4, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 20}
!33 = !{!30, !31, i64 32}
!34 = !{!30, !31, i64 28}
!35 = !{!30, !31, i64 0}
!36 = !{!30, !31, i64 4}
!37 = !{!30, !31, i64 40}
!38 = !{!30, !31, i64 36}
!39 = !{!30, !31, i64 44}
