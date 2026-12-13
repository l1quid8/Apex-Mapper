; ModuleID = 'air/096.bc'
source_filename = "rb_relief_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pc_Uniforms = type { <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @rb_relief_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = extractelement <4 x float> %6, i64 3
  %8 = fcmp fast olt float %7, 5.000000e-03
  br i1 %8, label %222, label %9

9:                                                ; preds = %4
  %10 = extractelement <4 x float> %6, i64 0
  %11 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e-03) #5
  %12 = fdiv fast float %10, %11
  %13 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #5
  %14 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %2, i32 0) #8, !alias.scope !25, !noalias !28
  %15 = tail call fast float @air.convert.f.f32.u.i32(i32 %14) #5
  %16 = insertelement <2 x float> undef, float %15, i64 0
  %17 = tail call i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none) %2, i32 0) #8, !alias.scope !25, !noalias !28
  %18 = tail call fast float @air.convert.f.f32.u.i32(i32 %17) #5
  %19 = insertelement <2 x float> %16, float %18, i64 1
  %20 = fdiv fast <2 x float> splat (float 1.000000e+00), %19
  %21 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %20, <2 x float> splat (float 3.000000e-03)) #5
  %22 = insertelement <2 x float> %21, float 0.000000e+00, i64 1
  %23 = fadd fast <2 x float> %22, %1
  %24 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %23, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %25 = extractvalue { <4 x float>, i8 } %24, 0
  %26 = extractelement <4 x float> %25, i64 3
  %27 = fcmp fast ogt float %26, 1.600000e-01
  br i1 %27, label %28, label %32

28:                                               ; preds = %9
  %29 = extractelement <4 x float> %25, i64 0
  %30 = fdiv fast float %29, %26
  %31 = tail call fast float @air.fast_clamp.f32(float %30, float 0.000000e+00, float 1.000000e+00) #5
  br label %32

32:                                               ; preds = %28, %9
  %33 = phi fast float [ %31, %28 ], [ %13, %9 ]
  %34 = fsub fast <2 x float> %1, %22
  %35 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %34, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %36 = extractvalue { <4 x float>, i8 } %35, 0
  %37 = extractelement <4 x float> %36, i64 3
  %38 = fcmp fast ogt float %37, 1.600000e-01
  br i1 %38, label %39, label %43

39:                                               ; preds = %32
  %40 = extractelement <4 x float> %36, i64 0
  %41 = fdiv fast float %40, %37
  %42 = tail call fast float @air.fast_clamp.f32(float %41, float 0.000000e+00, float 1.000000e+00) #5
  br label %43

43:                                               ; preds = %39, %32
  %44 = phi fast float [ %42, %39 ], [ %13, %32 ]
  %45 = insertelement <2 x float> %21, float 0.000000e+00, i64 0
  %46 = fadd fast <2 x float> %45, %1
  %47 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %46, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %48 = extractvalue { <4 x float>, i8 } %47, 0
  %49 = extractelement <4 x float> %48, i64 3
  %50 = fcmp fast ogt float %49, 1.600000e-01
  br i1 %50, label %51, label %55

51:                                               ; preds = %43
  %52 = extractelement <4 x float> %48, i64 0
  %53 = fdiv fast float %52, %49
  %54 = tail call fast float @air.fast_clamp.f32(float %53, float 0.000000e+00, float 1.000000e+00) #5
  br label %55

55:                                               ; preds = %51, %43
  %56 = phi fast float [ %54, %51 ], [ %13, %43 ]
  %57 = fsub fast <2 x float> %1, %45
  %58 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %57, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %59 = extractvalue { <4 x float>, i8 } %58, 0
  %60 = extractelement <4 x float> %59, i64 3
  %61 = fcmp fast ogt float %60, 1.600000e-01
  br i1 %61, label %62, label %66

62:                                               ; preds = %55
  %63 = extractelement <4 x float> %59, i64 0
  %64 = fdiv fast float %63, %60
  %65 = tail call fast float @air.fast_clamp.f32(float %64, float 0.000000e+00, float 1.000000e+00) #5
  br label %66

66:                                               ; preds = %62, %55
  %67 = phi fast float [ %65, %62 ], [ %13, %55 ]
  %68 = fsub fast float %56, %67
  %69 = fsub fast float %44, %33
  %70 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %71 = load <4 x float>, ptr addrspace(2) %70, align 16, !alias.scope !28, !noalias !25
  %72 = extractelement <4 x float> %71, i64 1
  %73 = fmul fast float %72, 2.400000e+01
  %74 = fmul fast float %73, %69
  %75 = fmul fast float %73, %68
  %76 = insertelement <3 x float> <float poison, float poison, float 1.000000e+00>, float %74, i64 0
  %77 = insertelement <3 x float> %76, float %75, i64 1
  %78 = tail call fast float @air.dot.v3f32(<3 x float> %77, <3 x float> %77) #5
  %79 = tail call fast float @air.fast_rsqrt.f32(float %78) #5
  %80 = insertelement <3 x float> poison, float %79, i64 0
  %81 = shufflevector <3 x float> %80, <3 x float> poison, <3 x i32> zeroinitializer
  %82 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 0
  %83 = load <4 x float>, ptr addrspace(2) %82, align 16, !alias.scope !28, !noalias !25
  %84 = extractelement <4 x float> %83, i64 0
  %85 = fmul fast float %84, 8.500000e-01
  %86 = tail call fast float @air.fast_cos.f32(float %85) #5
  %87 = insertelement <2 x float> undef, float %86, i64 0
  %88 = tail call fast float @air.fast_sin.f32(float %85) #5
  %89 = insertelement <2 x float> %87, float %88, i64 1
  %90 = shufflevector <2 x float> %89, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %91 = extractelement <4 x float> %71, i64 3
  %92 = insertelement <3 x float> %90, float %91, i64 2
  %93 = tail call fast float @air.dot.v3f32(<3 x float> %92, <3 x float> %92) #5
  %94 = tail call fast float @air.fast_rsqrt.f32(float %93) #5
  %95 = insertelement <3 x float> poison, float %94, i64 0
  %96 = shufflevector <3 x float> %95, <3 x float> poison, <3 x i32> zeroinitializer
  %97 = extractelement <4 x float> %71, i64 2
  %98 = fmul fast float %97, 1.100000e-02
  br label %184

99:                                               ; preds = %201
  %100 = fmul fast <3 x float> %77, %81
  %101 = fmul fast <3 x float> %96, %92
  %102 = tail call fast float @air.dot.v3f32(<3 x float> %100, <3 x float> %101) #5
  %103 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %102) #5
  %104 = fneg fast <3 x float> %101
  %105 = tail call fast float @air.dot.v3f32(<3 x float> %100, <3 x float> %104) #5
  %106 = extractelement <3 x float> %104, i64 2
  %107 = extractelement <3 x float> %100, i64 2
  %108 = fmul fast float %107, 2.000000e+00
  %109 = fmul fast float %108, %105
  %110 = fsub fast float %106, %109
  %111 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %110) #5
  %112 = tail call fast float @air.fast_pow.f32(float %111, float 2.800000e+01) #5
  %113 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %114 = load <4 x float>, ptr addrspace(2) %113, align 16, !alias.scope !28, !noalias !25
  %115 = extractelement <4 x float> %114, i64 0
  %116 = fmul fast float %115, %112
  %117 = extractelement <4 x float> %114, i64 1
  %118 = fmul fast float %13, 8.000000e-02
  %119 = fadd fast float %117, %118
  %120 = insertelement <3 x float> poison, float %119, i64 0
  %121 = shufflevector <3 x float> %120, <3 x float> poison, <3 x i32> zeroinitializer
  %122 = fadd fast <3 x float> %121, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %123 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %122, i32 0) #9
  %124 = fmul fast <3 x float> %123, splat (float 6.000000e+00)
  %125 = fadd fast <3 x float> %124, splat (float -3.000000e+00)
  %126 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %125) #5
  %127 = fadd fast <3 x float> %126, splat (float -1.000000e+00)
  %128 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %127, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %129 = fadd fast float %119, 1.100000e-01
  %130 = insertelement <3 x float> poison, float %129, i64 0
  %131 = shufflevector <3 x float> %130, <3 x float> poison, <3 x i32> zeroinitializer
  %132 = fadd fast <3 x float> %131, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %133 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %132, i32 0) #9
  %134 = fmul fast <3 x float> %133, splat (float 6.000000e+00)
  %135 = fadd fast <3 x float> %134, splat (float -3.000000e+00)
  %136 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %135) #5
  %137 = fadd fast <3 x float> %136, splat (float -1.000000e+00)
  %138 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %137, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %139 = fmul fast <3 x float> %128, splat (float 1.600000e-01)
  %140 = fmul fast float %219, 8.500000e-01
  %141 = fsub fast float 1.000000e+00, %140
  %142 = fmul fast float %103, %141
  %143 = insertelement <3 x float> poison, float %142, i64 0
  %144 = shufflevector <3 x float> %143, <3 x float> poison, <3 x i32> zeroinitializer
  %145 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %139, <3 x float> %138, <3 x float> %144) #5
  %146 = insertelement <3 x float> poison, float %116, i64 0
  %147 = fsub fast float 1.000000e+00, %219
  %148 = insertelement <3 x float> poison, float %147, i64 0
  %149 = fmul fast <3 x float> %148, <float 7.500000e-01, float poison, float poison>
  %150 = fmul fast <3 x float> %149, %146
  %151 = shufflevector <3 x float> %150, <3 x float> poison, <3 x i32> zeroinitializer
  %152 = fmul fast <3 x float> %151, %138
  %153 = fsub fast float 1.000000e+00, %107
  %154 = tail call fast float @air.fast_pow.f32(float %153, float 2.000000e+00) #5
  %155 = insertelement <3 x float> poison, float %154, i64 0
  %156 = shufflevector <3 x float> %155, <3 x float> poison, <3 x i32> zeroinitializer
  %157 = fmul fast <3 x float> %128, splat (float 3.200000e-01)
  %158 = fmul fast <3 x float> %157, %156
  %159 = fadd fast <3 x float> %145, splat (float -1.200000e-01)
  %160 = fadd fast <3 x float> %159, %152
  %161 = fadd fast <3 x float> %160, %158
  %162 = shufflevector <4 x float> %114, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %163 = fmul fast <3 x float> %161, %162
  %164 = fadd fast <3 x float> %163, splat (float 1.200000e-01)
  %165 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %164, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %166 = extractelement <3 x float> %165, i64 0
  %167 = extractelement <3 x float> %165, i64 1
  %168 = extractelement <3 x float> %165, i64 2
  %169 = tail call fast float @air.fast_fmax.f32(float %167, float %168) #5
  %170 = tail call fast float @air.fast_fmax.f32(float %166, float %169) #5
  %171 = fadd fast float %170, -5.000000e-03
  %172 = fmul fast float %171, f0x3FEADCC5
  %173 = tail call fast float @air.fast_clamp.f32(float %172, float 0.000000e+00, float 1.000000e+00) #5
  %174 = fmul fast float %173, 2.000000e+00
  %175 = fsub fast float 3.000000e+00, %174
  %176 = fmul fast float %173, %173
  %177 = fmul fast float %176, %7
  %178 = fmul fast float %177, %175
  %179 = insertelement <3 x float> poison, float %178, i64 0
  %180 = shufflevector <3 x float> %179, <3 x float> poison, <3 x i32> zeroinitializer
  %181 = fmul fast <3 x float> %180, %165
  %182 = shufflevector <3 x float> %181, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %183 = insertelement <4 x float> %182, float %178, i64 3
  br label %222

184:                                              ; preds = %201, %66
  %185 = phi float [ 0.000000e+00, %66 ], [ %219, %201 ]
  %186 = phi i32 [ 1, %66 ], [ %220, %201 ]
  %187 = tail call fast float @air.convert.f.f32.s.i32(i32 %186) #5
  %188 = fmul fast float %98, %187
  %189 = insertelement <2 x float> poison, float %188, i64 0
  %190 = shufflevector <2 x float> %189, <2 x float> poison, <2 x i32> zeroinitializer
  %191 = fmul fast <2 x float> %190, %89
  %192 = fadd fast <2 x float> %191, %1
  %193 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %192, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %194 = extractvalue { <4 x float>, i8 } %193, 0
  %195 = extractelement <4 x float> %194, i64 3
  %196 = fcmp fast ogt float %195, 1.600000e-01
  br i1 %196, label %197, label %201

197:                                              ; preds = %184
  %198 = extractelement <4 x float> %194, i64 0
  %199 = fdiv fast float %198, %195
  %200 = tail call fast float @air.fast_clamp.f32(float %199, float 0.000000e+00, float 1.000000e+00) #5
  br label %201

201:                                              ; preds = %197, %184
  %202 = phi fast float [ %200, %197 ], [ %13, %184 ]
  %203 = fmul fast float %188, 2.500000e-01
  %204 = fsub fast float -1.500000e-02, %203
  %205 = fmul fast float %188, 4.500000e-01
  %206 = fadd fast float %205, 9.000000e-02
  %207 = fsub fast float %204, %13
  %208 = fadd fast float %207, %202
  %209 = fadd fast float %206, %204
  %210 = fdiv fast float %208, %209
  %211 = tail call fast float @air.fast_clamp.f32(float %210, float 0.000000e+00, float 1.000000e+00) #5
  %212 = fmul fast float %211, 2.000000e+00
  %213 = fsub fast float 3.000000e+00, %212
  %214 = fmul fast float %187, 7.000000e-02
  %215 = fsub fast float 1.000000e+00, %214
  %216 = fmul fast float %211, %211
  %217 = fmul fast float %216, %215
  %218 = fmul fast float %217, %213
  %219 = tail call fast float @air.fast_fmax.f32(float %185, float %218) #5
  %220 = add nuw nsw i32 %186, 1
  %221 = icmp eq i32 %220, 7
  br i1 %221, label %99, label %184, !llvm.loop !30

222:                                              ; preds = %99, %4
  %223 = phi <4 x float> [ %183, %99 ], [ zeroinitializer, %4 ]
  ret <4 x float> %223
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #6

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent nounwind willreturn memory(argmem: read) }
attributes #8 = { nounwind willreturn memory(argmem: read) }
attributes #9 = { nounwind }
attributes #10 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!24}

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
!15 = !{ptr @rb_relief_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"map"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"rb_Uniforms", !"air.arg_name", !"u"}
!23 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26}
!26 = distinct !{!26, !27, !"air-alias-scope-textures"}
!27 = distinct !{!27, !"air-alias-scopes(rb_relief_fragment)"}
!28 = !{!29}
!29 = distinct !{!29, !27, !"air-alias-scope-arg(3)"}
!30 = distinct !{!30, !31}
!31 = !{!"llvm.loop.mustprogress"}
