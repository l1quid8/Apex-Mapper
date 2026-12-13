; ModuleID = 'air/125.bc'
source_filename = "pde_effect_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pc_Uniforms = type { <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pde_effect_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(2) noundef readonly align 16 dereferenceable(48) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %6 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 0
  %7 = load <4 x float>, ptr addrspace(2) %6, align 16, !alias.scope !25, !noalias !28
  %8 = extractelement <4 x float> %7, i64 3
  %9 = extractelement <4 x float> %7, i64 2
  %10 = fcmp fast ogt float %8, %9
  br i1 %10, label %11, label %16

11:                                               ; preds = %4
  %12 = extractelement <2 x float> %5, i64 0
  %13 = fmul fast float %8, %12
  %14 = fdiv fast float %13, %9
  %15 = insertelement <2 x float> %5, float %14, i64 0
  br label %21

16:                                               ; preds = %4
  %17 = extractelement <2 x float> %5, i64 1
  %18 = fmul fast float %9, %17
  %19 = fdiv fast float %18, %8
  %20 = insertelement <2 x float> %5, float %19, i64 1
  br label %21

21:                                               ; preds = %16, %11
  %22 = phi <2 x float> [ %15, %11 ], [ %20, %16 ]
  %23 = fadd fast <2 x float> %22, splat (float 5.000000e-01)
  %24 = fcmp fast olt <2 x float> %23, zeroinitializer
  %25 = tail call i1 @air.any.v2i1(<2 x i1> %24) #5
  br i1 %25, label %2910, label %26

26:                                               ; preds = %21
  %27 = fcmp fast ogt <2 x float> %23, splat (float 1.000000e+00)
  %28 = tail call i1 @air.any.v2i1(<2 x i1> %27) #5
  br i1 %28, label %2910, label %29

29:                                               ; preds = %26
  %30 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %23, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %31 = extractvalue { <4 x float>, i8 } %30, 0
  %32 = extractelement <4 x float> %31, i64 3
  %33 = fcmp fast ugt float %32, f0x3727C5AC
  br i1 %33, label %34, label %2910

34:                                               ; preds = %29
  %35 = extractelement <4 x float> %31, i64 0
  %36 = fdiv fast float %35, %32
  %37 = tail call fast float @air.fast_clamp.f32(float %36, float 0.000000e+00, float 1.000000e+00) #5
  %38 = extractelement <4 x float> %7, i64 0
  %39 = extractelement <4 x float> %7, i64 1
  %40 = tail call i32 @air.convert.s.i32.f.f32(float %39) #5
  %41 = extractelement <2 x float> %23, i64 0
  %42 = fadd fast float %41, -5.000000e-01
  %43 = fmul fast float %42, %9
  %44 = insertelement <3 x float> undef, float %43, i64 0
  %45 = extractelement <2 x float> %23, i64 1
  %46 = fsub fast float 5.000000e-01, %45
  %47 = insertelement <3 x float> %44, float %46, i64 1
  %48 = fmul fast float %37, 6.500000e-01
  %49 = insertelement <3 x float> %47, float %48, i64 2
  switch i32 %40, label %137 [
    i32 44, label %50
    i32 43, label %50
    i32 15, label %50
    i32 11, label %50
    i32 10, label %50
    i32 8, label %50
    i32 7, label %50
    i32 3, label %50
    i32 2, label %50
  ]

50:                                               ; preds = %34, %34, %34, %34, %34, %34, %34, %34, %34
  %51 = add nsw i32 %40, -7
  %52 = icmp ult i32 %51, 2
  %53 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %54 = load <4 x float>, ptr addrspace(2) %53, align 16, !alias.scope !25, !noalias !28
  %55 = extractelement <4 x float> %54, i64 1
  %56 = select fast i1 %52, float 1.000000e+00, float %55
  %57 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %2, i32 0) #13, !alias.scope !28, !noalias !25
  %58 = tail call fast float @air.convert.f.f32.u.i32(i32 %57) #5
  %59 = insertelement <2 x float> undef, float %58, i64 0
  %60 = tail call i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none) %2, i32 0) #13, !alias.scope !28, !noalias !25
  %61 = tail call fast float @air.convert.f.f32.u.i32(i32 %60) #5
  %62 = insertelement <2 x float> %59, float %61, i64 1
  %63 = fdiv fast <2 x float> splat (float 1.000000e+00), %62
  %64 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %63, <2 x float> splat (float 1.200000e-02)) #5
  %65 = insertelement <2 x float> %64, float 0.000000e+00, i64 1
  %66 = fadd fast <2 x float> %65, %23
  %67 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %66, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %68 = extractvalue { <4 x float>, i8 } %67, 0
  %69 = extractelement <4 x float> %68, i64 3
  %70 = fcmp fast ogt float %69, 2.500000e-01
  br i1 %70, label %71, label %75

71:                                               ; preds = %50
  %72 = extractelement <4 x float> %68, i64 0
  %73 = fdiv fast float %72, %69
  %74 = tail call fast float @air.fast_clamp.f32(float %73, float 0.000000e+00, float 1.000000e+00) #5
  br label %75

75:                                               ; preds = %71, %50
  %76 = phi fast float [ %74, %71 ], [ %37, %50 ]
  %77 = fsub fast <2 x float> %23, %65
  %78 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %77, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %79 = extractvalue { <4 x float>, i8 } %78, 0
  %80 = extractelement <4 x float> %79, i64 3
  %81 = fcmp fast ogt float %80, 2.500000e-01
  br i1 %81, label %82, label %86

82:                                               ; preds = %75
  %83 = extractelement <4 x float> %79, i64 0
  %84 = fdiv fast float %83, %80
  %85 = tail call fast float @air.fast_clamp.f32(float %84, float 0.000000e+00, float 1.000000e+00) #5
  br label %86

86:                                               ; preds = %82, %75
  %87 = phi fast float [ %85, %82 ], [ %37, %75 ]
  %88 = insertelement <2 x float> %64, float 0.000000e+00, i64 0
  %89 = fadd fast <2 x float> %88, %23
  %90 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %89, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %91 = extractvalue { <4 x float>, i8 } %90, 0
  %92 = extractelement <4 x float> %91, i64 3
  %93 = fcmp fast ogt float %92, 2.500000e-01
  br i1 %93, label %94, label %98

94:                                               ; preds = %86
  %95 = extractelement <4 x float> %91, i64 0
  %96 = fdiv fast float %95, %92
  %97 = tail call fast float @air.fast_clamp.f32(float %96, float 0.000000e+00, float 1.000000e+00) #5
  br label %98

98:                                               ; preds = %94, %86
  %99 = phi fast float [ %97, %94 ], [ %37, %86 ]
  %100 = fsub fast <2 x float> %23, %88
  %101 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %100, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %102 = extractvalue { <4 x float>, i8 } %101, 0
  %103 = extractelement <4 x float> %102, i64 3
  %104 = fcmp fast ogt float %103, 2.500000e-01
  br i1 %104, label %105, label %109

105:                                              ; preds = %98
  %106 = extractelement <4 x float> %102, i64 0
  %107 = fdiv fast float %106, %103
  %108 = tail call fast float @air.fast_clamp.f32(float %107, float 0.000000e+00, float 1.000000e+00) #5
  br label %109

109:                                              ; preds = %105, %98
  %110 = phi fast float [ %108, %105 ], [ %37, %98 ]
  %111 = extractelement <2 x float> %64, i64 1
  %112 = fsub fast float %76, %87
  %113 = extractelement <2 x float> %64, i64 0
  %114 = fsub fast float %99, %110
  %115 = fmul fast float %9, 2.000000e+00
  %116 = fmul fast float %115, %113
  %117 = fdiv fast float %112, %116
  %118 = insertelement <2 x float> undef, float %117, i64 0
  %119 = fmul fast float %111, 2.000000e+00
  %120 = fdiv fast float %114, %119
  %121 = insertelement <2 x float> %118, float %120, i64 1
  %122 = insertelement <2 x float> poison, float %56, i64 0
  %123 = fmul fast <2 x float> %122, <float 2.000000e-01, float poison>
  %124 = shufflevector <2 x float> %123, <2 x float> poison, <2 x i32> zeroinitializer
  %125 = fmul fast <2 x float> %121, %124
  %126 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %125, <2 x float> splat (float -4.000000e+00), <2 x float> splat (float 4.000000e+00)) #5
  %127 = shufflevector <2 x float> %126, <2 x float> poison, <3 x i32> <i32 poison, i32 1, i32 poison>
  %128 = extractelement <2 x float> %126, i64 0
  %129 = fneg fast float %128
  %130 = insertelement <3 x float> <float poison, float poison, float 1.000000e+00>, float %129, i64 0
  %131 = shufflevector <3 x float> %130, <3 x float> %127, <3 x i32> <i32 0, i32 4, i32 2>
  %132 = tail call fast float @air.dot.v3f32(<3 x float> %131, <3 x float> %131) #5
  %133 = tail call fast float @air.fast_rsqrt.f32(float %132) #5
  %134 = insertelement <3 x float> poison, float %133, i64 0
  %135 = shufflevector <3 x float> %134, <3 x float> poison, <3 x i32> zeroinitializer
  %136 = fmul fast <3 x float> %135, %131
  br label %137

137:                                              ; preds = %109, %34
  %138 = phi <3 x float> [ %136, %109 ], [ <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>, %34 ]
  switch i32 %40, label %2910 [
    i32 0, label %139
    i32 1, label %164
    i32 2, label %195
    i32 3, label %279
    i32 4, label %330
    i32 5, label %383
    i32 6, label %430
    i32 7, label %482
    i32 8, label %532
    i32 9, label %636
    i32 10, label %724
    i32 11, label %801
    i32 12, label %888
    i32 13, label %979
    i32 14, label %1031
    i32 15, label %1099
    i32 16, label %1169
    i32 17, label %1239
    i32 18, label %1294
    i32 19, label %1434
    i32 20, label %1527
    i32 21, label %1584
    i32 22, label %1645
    i32 23, label %1700
    i32 24, label %1764
    i32 25, label %1829
    i32 26, label %1885
    i32 27, label %1935
    i32 28, label %1984
    i32 29, label %2046
    i32 30, label %2085
    i32 31, label %2150
    i32 32, label %2198
    i32 33, label %2236
    i32 34, label %2317
    i32 35, label %2398
    i32 36, label %2440
    i32 42, label %2505
    i32 43, label %2599
    i32 44, label %2696
    i32 45, label %2797
  ]

139:                                              ; preds = %137
  %140 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %141 = load <4 x float>, ptr addrspace(2) %140, align 16, !alias.scope !25, !noalias !28
  %142 = extractelement <4 x float> %141, i64 1
  %143 = tail call fast float @air.fast_pow.f32(float %37, float %142) #5
  %144 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %145 = load <4 x float>, ptr addrspace(2) %144, align 16, !alias.scope !25, !noalias !28
  %146 = extractelement <4 x float> %145, i64 1
  %147 = fmul fast float %146, %143
  %148 = fmul fast float %38, 1.000000e-01
  %149 = extractelement <4 x float> %145, i64 2
  %150 = fadd fast float %149, %148
  %151 = fadd fast float %150, %147
  %152 = extractelement <4 x float> %141, i64 2
  %153 = fcmp fast ult float %152, 1.000000e+00
  br i1 %153, label %158, label %154

154:                                              ; preds = %139
  %155 = fmul fast float %151, %152
  %156 = tail call fast float @air.fast_floor.f32(float %155) #5
  %157 = fdiv fast float %156, %152
  br label %158

158:                                              ; preds = %154, %139
  %159 = phi float [ %157, %154 ], [ %151, %139 ]
  %160 = extractelement <4 x float> %145, i64 3
  %161 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %159, float noundef %160, float noundef 1.000000e+00) #14
  %162 = shufflevector <4 x float> %141, <4 x float> undef, <3 x i32> zeroinitializer
  %163 = fmul fast <3 x float> %161, %162
  br label %2883

164:                                              ; preds = %137
  %165 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %166 = load <4 x float>, ptr addrspace(2) %165, align 16, !alias.scope !25, !noalias !28
  %167 = extractelement <4 x float> %166, i64 1
  %168 = fmul fast float %167, %37
  %169 = fmul fast float %38, 4.500000e-01
  %170 = fsub fast float %168, %169
  %171 = extractelement <4 x float> %166, i64 2
  %172 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %170, float noundef %171) #14
  %173 = fmul fast float %171, 2.000000e+00
  %174 = tail call fast float @air.fast_fmax.f32(float 1.800000e-01, float %173) #5
  %175 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %170, float noundef %174) #14
  %176 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %177 = load <4 x float>, ptr addrspace(2) %176, align 16, !alias.scope !25, !noalias !28
  %178 = extractelement <4 x float> %177, i64 0
  %179 = extractelement <4 x float> %177, i64 1
  %180 = fmul fast float %179, %37
  %181 = fmul fast float %38, 2.500000e-02
  %182 = fadd fast float %178, %181
  %183 = fadd fast float %182, %180
  %184 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %183, float noundef 7.500000e-01, float noundef 1.000000e+00) #14
  %185 = shufflevector <4 x float> %177, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %186 = fmul fast <3 x float> %185, <float 1.200000e-02, float 8.000000e-03, float 3.500000e-02>
  %187 = fmul fast float %172, f0x3F666666
  %188 = extractelement <4 x float> %166, i64 3
  %189 = fmul fast float %175, %188
  %190 = fadd fast float %189, %187
  %191 = insertelement <3 x float> poison, float %190, i64 0
  %192 = shufflevector <3 x float> %191, <3 x float> poison, <3 x i32> zeroinitializer
  %193 = fmul fast <3 x float> %192, %184
  %194 = fadd fast <3 x float> %193, %186
  br label %2883

195:                                              ; preds = %137
  %196 = fmul fast float %38, 4.000000e-01
  %197 = tail call fast float @air.fast_sin.f32(float %196) #5
  %198 = fmul fast float %197, 1.500000e-01
  %199 = insertelement <3 x float> <float poison, float 1.000000e-01, float 1.000000e+00>, float %198, i64 0
  %200 = tail call fast float @air.dot.v3f32(<3 x float> %199, <3 x float> %199) #5
  %201 = tail call fast float @air.fast_rsqrt.f32(float %200) #5
  %202 = insertelement <3 x float> poison, float %201, i64 0
  %203 = shufflevector <3 x float> %202, <3 x float> poison, <3 x i32> zeroinitializer
  %204 = fneg fast <3 x float> %199
  %205 = fmul fast <3 x float> %203, %204
  %206 = tail call fast float @air.dot.v3f32(<3 x float> %138, <3 x float> %205) #5
  %207 = fmul fast float %206, 2.000000e+00
  %208 = insertelement <3 x float> poison, float %207, i64 0
  %209 = shufflevector <3 x float> %208, <3 x float> poison, <3 x i32> <i32 0, i32 0, i32 poison>
  %210 = fmul fast <3 x float> %209, %138
  %211 = fsub fast <3 x float> %205, %210
  %212 = extractelement <3 x float> %211, i64 1
  %213 = fmul fast float %212, 8.000000e+00
  %214 = extractelement <3 x float> %211, i64 0
  %215 = fadd fast float %214, %37
  %216 = fmul fast float %215, 3.000000e+00
  %217 = fadd fast float %216, %213
  %218 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %219 = load <4 x float>, ptr addrspace(2) %218, align 16, !alias.scope !25, !noalias !28
  %220 = extractelement <4 x float> %219, i64 2
  %221 = fmul fast float %217, %220
  %222 = fmul fast float %38, 6.000000e-01
  %223 = fadd fast float %221, %222
  %224 = tail call fast float @air.fast_sin.f32(float %223) #5
  %225 = fmul fast float %224, 5.000000e-01
  %226 = fadd fast float %225, 5.000000e-01
  %227 = extractelement <4 x float> %219, i64 3
  %228 = fmul fast float %227, f0x3CAAAAAB
  %229 = tail call fast float @air.fast_sqrt.f32(float %228) #5
  %230 = fmul fast float %229, 6.000000e+00
  %231 = tail call fast float @air.fast_pow.f32(float %226, float %230) #5
  %232 = fmul fast float %38, 4.500000e-01
  %233 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %234 = load <4 x float>, ptr addrspace(2) %233, align 16, !alias.scope !25, !noalias !28
  %235 = extractelement <4 x float> %234, i64 0
  %236 = fmul fast float %235, f0x40C90FDB
  %237 = fadd fast float %236, %232
  %238 = tail call fast float @air.fast_cos.f32(float %237) #5
  %239 = fmul fast float %238, f0x3F333333
  %240 = tail call fast float @air.fast_sin.f32(float %237) #5
  %241 = fmul fast float %240, f0x3F333333
  %242 = insertelement <3 x float> <float poison, float poison, float 1.000000e+00>, float %239, i64 0
  %243 = insertelement <3 x float> %242, float %241, i64 1
  %244 = tail call fast float @air.dot.v3f32(<3 x float> %243, <3 x float> %243) #5
  %245 = tail call fast float @air.fast_rsqrt.f32(float %244) #5
  %246 = insertelement <3 x float> poison, float %245, i64 0
  %247 = shufflevector <3 x float> %246, <3 x float> poison, <3 x i32> zeroinitializer
  %248 = fmul fast <3 x float> %247, %243
  %249 = fadd fast <3 x float> %248, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %250 = tail call fast float @air.dot.v3f32(<3 x float> %249, <3 x float> %249) #5
  %251 = tail call fast float @air.fast_rsqrt.f32(float %250) #5
  %252 = insertelement <3 x float> poison, float %251, i64 0
  %253 = shufflevector <3 x float> %252, <3 x float> poison, <3 x i32> zeroinitializer
  %254 = fmul fast <3 x float> %249, %253
  %255 = tail call fast float @air.dot.v3f32(<3 x float> %138, <3 x float> %254) #5
  %256 = tail call fast float @air.fast_fmax.f32(float %255, float 0.000000e+00) #5
  %257 = tail call fast float @air.fast_pow.f32(float %256, float %227) #5
  %258 = extractelement <4 x float> %234, i64 1
  %259 = fmul fast float %214, 5.000000e-01
  %260 = fadd fast float %259, %258
  %261 = tail call fast float @air.fast_clamp.f32(float %260, float 0.000000e+00, float 1.000000e+00) #5
  %262 = insertelement <3 x float> poison, float %261, i64 0
  %263 = shufflevector <3 x float> %262, <3 x float> poison, <3 x i32> zeroinitializer
  %264 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 5.500000e-01, float 7.200000e-01, float f0x3F733333>, <3 x float> <float 1.000000e+00, float 8.600000e-01, float 6.400000e-01>, <3 x float> %263) #5
  %265 = extractelement <3 x float> %138, i64 2
  %266 = fmul fast float %265, 1.200000e-01
  %267 = fadd fast float %266, 8.000000e-02
  %268 = fmul fast float %231, 6.500000e-01
  %269 = fadd fast float %267, %268
  %270 = insertelement <3 x float> poison, float %269, i64 0
  %271 = shufflevector <3 x float> %270, <3 x float> poison, <3 x i32> zeroinitializer
  %272 = fmul fast <3 x float> %264, %271
  %273 = fmul fast float %257, 6.000000e-01
  %274 = insertelement <3 x float> poison, float %273, i64 0
  %275 = shufflevector <3 x float> %274, <3 x float> poison, <3 x i32> zeroinitializer
  %276 = fadd fast <3 x float> %272, %275
  %277 = shufflevector <4 x float> %234, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %278 = fmul fast <3 x float> %276, %277
  br label %2883

279:                                              ; preds = %137
  %280 = extractelement <3 x float> %138, i64 2
  %281 = tail call fast float @air.fast_clamp.f32(float %280, float 0.000000e+00, float 1.000000e+00) #5
  %282 = fsub fast float 1.000000e+00, %281
  %283 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %284 = load <4 x float>, ptr addrspace(2) %283, align 16, !alias.scope !25, !noalias !28
  %285 = extractelement <4 x float> %284, i64 2
  %286 = fmul fast float %285, %282
  %287 = extractelement <4 x float> %284, i64 3
  %288 = fmul fast float %287, %37
  %289 = fmul fast float %38, 6.000000e-02
  %290 = fadd fast float %288, %289
  %291 = fadd fast float %290, %286
  %292 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %293 = load <4 x float>, ptr addrspace(2) %292, align 16, !alias.scope !25, !noalias !28
  %294 = extractelement <4 x float> %293, i64 0
  %295 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %291, float noundef %294, float noundef 1.000000e+00) #14
  %296 = shufflevector <4 x float> %293, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %297 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %295, <3 x float> splat (float 1.000000e+00), <3 x float> %296) #5
  %298 = fmul fast float %38, 3.500000e-01
  %299 = tail call fast float @air.fast_sin.f32(float %298) #5
  %300 = tail call fast float @air.fast_cos.f32(float %298) #5
  %301 = fmul fast float %300, 6.000000e-01
  %302 = insertelement <3 x float> <float poison, float poison, float 1.200000e+00>, float %299, i64 0
  %303 = insertelement <3 x float> %302, float %301, i64 1
  %304 = tail call fast float @air.dot.v3f32(<3 x float> %303, <3 x float> %303) #5
  %305 = tail call fast float @air.fast_rsqrt.f32(float %304) #5
  %306 = insertelement <3 x float> poison, float %305, i64 0
  %307 = shufflevector <3 x float> %306, <3 x float> poison, <3 x i32> zeroinitializer
  %308 = fmul fast <3 x float> %307, %303
  %309 = tail call fast float @air.dot.v3f32(<3 x float> %138, <3 x float> %308) #5
  %310 = tail call fast float @air.fast_fmax.f32(float %309, float 0.000000e+00) #5
  %311 = fmul fast float %310, 6.500000e-01
  %312 = fadd fast float %311, 3.500000e-01
  %313 = fadd fast <3 x float> %308, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %314 = tail call fast float @air.dot.v3f32(<3 x float> %313, <3 x float> %313) #5
  %315 = tail call fast float @air.fast_rsqrt.f32(float %314) #5
  %316 = insertelement <3 x float> poison, float %315, i64 0
  %317 = shufflevector <3 x float> %316, <3 x float> poison, <3 x i32> zeroinitializer
  %318 = fmul fast <3 x float> %317, %313
  %319 = tail call fast float @air.dot.v3f32(<3 x float> %138, <3 x float> %318) #5
  %320 = tail call fast float @air.fast_fmax.f32(float %319, float 0.000000e+00) #5
  %321 = tail call fast float @air.fast_pow.f32(float %320, float 3.200000e+01) #5
  %322 = insertelement <3 x float> poison, float %312, i64 0
  %323 = shufflevector <3 x float> %322, <3 x float> poison, <3 x i32> zeroinitializer
  %324 = fmul fast <3 x float> %323, %297
  %325 = extractelement <4 x float> %293, i64 2
  %326 = fmul fast float %321, %325
  %327 = insertelement <3 x float> poison, float %326, i64 0
  %328 = shufflevector <3 x float> %327, <3 x float> poison, <3 x i32> zeroinitializer
  %329 = fadd fast <3 x float> %328, %324
  br label %2883

330:                                              ; preds = %137
  %331 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %332 = load <4 x float>, ptr addrspace(2) %331, align 16, !alias.scope !25, !noalias !28
  %333 = extractelement <4 x float> %332, i64 1
  %334 = fmul fast float %333, %37
  %335 = insertelement <3 x float> %47, float %334, i64 2
  %336 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %337 = load <4 x float>, ptr addrspace(2) %336, align 16, !alias.scope !25, !noalias !28
  %338 = shufflevector <4 x float> %337, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %339 = fmul fast <3 x float> %335, %338
  %340 = fmul fast float %38, 1.200000e-01
  %341 = insertelement <3 x float> undef, float %340, i64 0
  %342 = fmul fast float %38, -7.000000e-02
  %343 = insertelement <3 x float> %341, float %342, i64 1
  %344 = fmul fast float %38, 1.000000e-01
  %345 = insertelement <3 x float> %343, float %344, i64 2
  %346 = fadd fast <3 x float> %339, %345
  %347 = tail call fast fastcc float @_ZL9pde_cloudDv3_f(<3 x float> noundef %346) #14
  %348 = extractelement <4 x float> %337, i64 2
  %349 = fadd fast float %347, -5.000000e-01
  %350 = tail call fast float @air.fast_fabs.f32(float %349) #5
  %351 = fadd fast float %350, -2.000000e-02
  %352 = fadd fast float %348, -2.000000e-02
  %353 = fdiv fast float %351, %352
  %354 = tail call fast float @air.fast_clamp.f32(float %353, float 0.000000e+00, float 1.000000e+00) #5
  %355 = fmul fast float %354, %354
  %356 = fmul fast float %354, 2.000000e+00
  %357 = fsub fast float 3.000000e+00, %356
  %358 = fmul fast float %355, %357
  %359 = fsub fast float 1.000000e+00, %358
  %360 = extractelement <4 x float> %337, i64 3
  %361 = fadd fast float %360, -5.000000e-01
  %362 = insertelement <3 x float> poison, float %361, i64 0
  %363 = shufflevector <3 x float> %362, <3 x float> poison, <3 x i32> zeroinitializer
  %364 = fmul fast <3 x float> %363, <float 1.000000e-01, float 5.000000e-01, float 1.600000e-01>
  %365 = fadd fast <3 x float> %364, <float f0x3F733333, float 1.200000e-01, float 2.000000e-03>
  %366 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %365, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %367 = fmul fast <3 x float> %363, <float 6.000000e-01, float 4.000000e-01, float 6.000000e-01>
  %368 = fadd fast <3 x float> %367, <float 4.500000e-01, float 5.800000e-01, float 8.000000e-02>
  %369 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %368, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %370 = shufflevector <4 x float> %332, <4 x float> undef, <3 x i32> zeroinitializer
  %371 = fmul fast <3 x float> %370, <float 2.500000e-02, float 4.000000e-03, float 8.000000e-03>
  %372 = insertelement <3 x float> poison, float %359, i64 0
  %373 = shufflevector <3 x float> %372, <3 x float> poison, <3 x i32> zeroinitializer
  %374 = fmul fast <3 x float> %373, %366
  %375 = fadd fast <3 x float> %374, %371
  %376 = tail call fast float @air.fast_pow.f32(float %359, float 4.000000e+00) #5
  %377 = insertelement <3 x float> poison, float %376, i64 0
  %378 = shufflevector <3 x float> %377, <3 x float> poison, <3 x i32> zeroinitializer
  %379 = shufflevector <4 x float> %332, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %380 = fmul fast <3 x float> %369, %379
  %381 = fmul fast <3 x float> %380, %378
  %382 = fadd fast <3 x float> %375, %381
  br label %2883

383:                                              ; preds = %137
  %384 = fmul fast <3 x float> %49, splat (float 3.000000e+00)
  %385 = fmul fast float %38, 8.000000e-02
  %386 = insertelement <3 x float> <float 0.000000e+00, float poison, float poison>, float %385, i64 1
  %387 = fmul fast float %38, -3.500000e-02
  %388 = insertelement <3 x float> %386, float %387, i64 2
  %389 = fadd fast <3 x float> %384, %388
  %390 = tail call fast fastcc float @_ZL9pde_cloudDv3_f(<3 x float> noundef %389) #14
  %391 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %392 = load <4 x float>, ptr addrspace(2) %391, align 16, !alias.scope !25, !noalias !28
  %393 = extractelement <4 x float> %392, i64 1
  %394 = fmul fast float %393, %43
  %395 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %396 = load <4 x float>, ptr addrspace(2) %395, align 16, !alias.scope !25, !noalias !28
  %397 = extractelement <4 x float> %396, i64 0
  %398 = fmul fast float %397, %37
  %399 = extractelement <4 x float> %392, i64 3
  %400 = fmul fast float %399, %390
  %401 = fmul fast float %38, 3.500000e-01
  %402 = fadd fast float %394, %401
  %403 = fadd fast float %402, %400
  %404 = fadd fast float %403, %398
  %405 = tail call fast float @air.fast_sin.f32(float %404) #5
  %406 = fmul fast float %405, 5.000000e-01
  %407 = fadd fast float %406, 5.000000e-01
  %408 = extractelement <4 x float> %392, i64 2
  %409 = tail call fast float @air.fast_pow.f32(float %407, float %408) #5
  %410 = extractelement <4 x float> %396, i64 1
  %411 = fmul fast float %37, 4.000000e+00
  %412 = fmul fast float %38, 1.500000e-01
  %413 = fadd fast float %411, %412
  %414 = tail call fast float @air.fast_sin.f32(float %413) #5
  %415 = fmul fast float %414, 5.000000e-01
  %416 = fadd fast float %415, %410
  %417 = tail call fast float @air.fast_clamp.f32(float %416, float 0.000000e+00, float 1.000000e+00) #5
  %418 = insertelement <3 x float> poison, float %417, i64 0
  %419 = shufflevector <3 x float> %418, <3 x float> poison, <3 x i32> zeroinitializer
  %420 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 8.000000e-02, float f0x3F733333, float 4.200000e-01>, <3 x float> <float 3.000000e-01, float 1.400000e-01, float 1.000000e+00>, <3 x float> %419) #5
  %421 = fmul fast float %390, 1.200000e-01
  %422 = fmul fast float %409, f0x3F6147AE
  %423 = fadd fast float %422, %421
  %424 = insertelement <3 x float> poison, float %423, i64 0
  %425 = shufflevector <3 x float> %424, <3 x float> poison, <3 x i32> zeroinitializer
  %426 = shufflevector <4 x float> %396, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %427 = fmul fast <3 x float> %420, %426
  %428 = fmul fast <3 x float> %427, %425
  %429 = fadd fast <3 x float> %428, <float f0x3C23D70A, float 1.500000e-02, float 5.500000e-02>
  br label %2883

430:                                              ; preds = %137
  %431 = fmul fast float %38, 1.800000e-01
  %432 = tail call fast float @air.fast_fract.f32(float %431) #5
  %433 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %434 = load <4 x float>, ptr addrspace(2) %433, align 16, !alias.scope !25, !noalias !28
  %435 = extractelement <4 x float> %434, i64 0
  %436 = fmul fast float %435, f0x3C23D70A
  %437 = tail call fast float @air.fast_fract.f32(float %436) #5
  %438 = fmul fast float %437, f0x40C90FDB
  %439 = tail call fast float @air.fast_sin.f32(float %438) #5
  %440 = insertelement <2 x float> undef, float %439, i64 0
  %441 = tail call fast float @air.fast_cos.f32(float %438) #5
  %442 = insertelement <2 x float> %440, float %441, i64 1
  %443 = insertelement <2 x float> undef, float %43, i64 0
  %444 = fadd fast float %45, -5.000000e-01
  %445 = insertelement <2 x float> %443, float %444, i64 1
  %446 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %447 = load <4 x float>, ptr addrspace(2) %446, align 16, !alias.scope !25, !noalias !28
  %448 = extractelement <4 x float> %447, i64 3
  %449 = fmul fast float %37, 7.500000e-01
  %450 = fmul fast float %449, %448
  %451 = tail call fast float @air.dot.v2f32(<2 x float> %445, <2 x float> %442) #5
  %452 = fmul fast float %451, f0x3F733333
  %453 = fadd fast float %450, %452
  %454 = fadd fast float %432, 1.000000e+00
  %455 = fsub fast float %454, %453
  %456 = tail call fast float @air.fast_fract.f32(float %455) #5
  %457 = extractelement <4 x float> %447, i64 2
  %458 = fmul fast float %456, -1.800000e+00
  %459 = fdiv fast float %458, %457
  %460 = tail call fast float @air.fast_exp.f32(float %459) #5
  %461 = fsub fast float %453, %432
  %462 = extractelement <4 x float> %447, i64 1
  %463 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %461, float noundef %462) #14
  %464 = extractelement <4 x float> %434, i64 1
  %465 = extractelement <4 x float> %434, i64 2
  %466 = fmul fast float %465, %38
  %467 = fmul fast float %37, 1.600000e-01
  %468 = fadd fast float %464, %467
  %469 = fadd fast float %468, %466
  %470 = fadd fast float %469, 4.000000e-02
  %471 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %470, float noundef f0x3F666666, float noundef 1.000000e+00) #14
  %472 = insertelement <3 x float> poison, float %460, i64 0
  %473 = fmul fast <3 x float> %472, <float f0x3F333333, float poison, float poison>
  %474 = shufflevector <3 x float> %473, <3 x float> poison, <3 x i32> zeroinitializer
  %475 = fmul fast <3 x float> %474, %471
  %476 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %469, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %477 = insertelement <3 x float> poison, float %463, i64 0
  %478 = fmul fast <3 x float> %477, <float 1.150000e+00, float poison, float poison>
  %479 = shufflevector <3 x float> %478, <3 x float> poison, <3 x i32> zeroinitializer
  %480 = fmul fast <3 x float> %479, %476
  %481 = fadd fast <3 x float> %480, %475
  br label %2883

482:                                              ; preds = %137
  %483 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %484 = load <4 x float>, ptr addrspace(2) %483, align 16, !alias.scope !25, !noalias !28
  %485 = extractelement <4 x float> %484, i64 1
  %486 = fmul fast float %485, %37
  %487 = fadd fast float %486, %45
  %488 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %489 = load <4 x float>, ptr addrspace(2) %488, align 16, !alias.scope !25, !noalias !28
  %490 = extractelement <4 x float> %489, i64 1
  %491 = fmul fast float %487, %490
  %492 = fmul fast float %38, f0x3F333333
  %493 = fadd fast float %491, %492
  %494 = extractelement <4 x float> %489, i64 2
  %495 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %493, float noundef %494) #14
  %496 = fmul fast float %38, 1.000000e-01
  %497 = fadd fast float %496, 1.000000e+00
  %498 = fsub fast float %497, %45
  %499 = fadd fast float %498, %486
  %500 = tail call fast float @air.fast_fract.f32(float %499) #5
  %501 = fadd fast float %500, -5.000000e-01
  %502 = extractelement <4 x float> %489, i64 3
  %503 = fmul fast float %501, 1.800000e+00
  %504 = fdiv fast float %503, %502
  %505 = tail call fast float @air.fast_pow.f32(float %504, float 2.000000e+00) #5
  %506 = fneg fast float %505
  %507 = tail call fast float @air.fast_exp.f32(float %506) #5
  %508 = extractelement <3 x float> %138, i64 2
  %509 = tail call fast float @air.fast_fmax.f32(float %508, float 0.000000e+00) #5
  %510 = fsub fast float 1.000000e+00, %509
  %511 = tail call fast float @air.fast_pow.f32(float %510, float 1.500000e+00) #5
  %512 = fmul fast float %37, 5.000000e-01
  %513 = fadd fast float %512, 2.500000e-01
  %514 = insertelement <3 x float> <float 2.000000e-02, float poison, float poison>, float %513, i64 1
  %515 = fmul fast float %37, 3.500000e-01
  %516 = fadd fast float %515, 6.000000e-01
  %517 = insertelement <3 x float> %514, float %516, i64 2
  %518 = fmul fast float %495, 5.000000e-01
  %519 = fadd fast float %518, 3.000000e-01
  %520 = extractelement <4 x float> %484, i64 0
  %521 = fmul fast float %511, %520
  %522 = fadd fast float %519, %521
  %523 = insertelement <3 x float> poison, float %522, i64 0
  %524 = shufflevector <3 x float> %523, <3 x float> poison, <3 x i32> zeroinitializer
  %525 = fmul fast <3 x float> %524, %517
  %526 = insertelement <3 x float> poison, float %507, i64 0
  %527 = shufflevector <3 x float> %526, <3 x float> poison, <3 x i32> zeroinitializer
  %528 = fmul fast <3 x float> %527, <float f0x3D6147AF, float f0x3EE147AF, float 5.500000e-01>
  %529 = fadd fast <3 x float> %525, %528
  %530 = extractelement <4 x float> %484, i64 2
  %531 = tail call fast fastcc <3 x float> @_ZL12pde_shiftHueDv3_ff(<3 x float> noundef %529, float noundef %530) #15
  br label %2883

532:                                              ; preds = %137
  %533 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %534 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %535 = load <4 x float>, ptr addrspace(2) %534, align 16, !alias.scope !25, !noalias !28
  %536 = shufflevector <4 x float> %535, <4 x float> undef, <2 x i32> <i32 1, i32 1>
  %537 = fmul fast <2 x float> %536, %533
  %538 = insertelement <2 x float> poison, float %37, i64 0
  %539 = shufflevector <2 x float> %538, <2 x float> poison, <2 x i32> zeroinitializer
  %540 = fmul fast <2 x float> %539, <float 2.500000e+00, float 1.500000e+00>
  %541 = shufflevector <4 x float> %535, <4 x float> undef, <2 x i32> <i32 3, i32 3>
  %542 = fmul fast <2 x float> %540, %541
  %543 = fadd fast <2 x float> %537, %542
  %544 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %543) #5
  %545 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %543, i32 0) #16
  %546 = extractelement <2 x float> %545, i64 0
  %547 = extractelement <2 x float> %545, i64 1
  %548 = fadd fast float %546, %547
  %549 = fcmp fast oge float %548, 1.000000e+00
  %550 = tail call fast float @air.convert.f.f32.u.i1(i1 %549) #5
  %551 = shufflevector <2 x float> %544, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %552 = insertelement <3 x float> %551, float %550, i64 2
  %553 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %552) #14
  %554 = fadd fast float %553, -5.000000e-01
  %555 = fadd fast <2 x float> %544, splat (float 7.000000e+00)
  %556 = shufflevector <2 x float> %555, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %557 = insertelement <3 x float> %556, float %550, i64 2
  %558 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %557) #14
  %559 = fadd fast float %558, -5.000000e-01
  %560 = insertelement <3 x float> <float poison, float poison, float 1.000000e-01>, float %554, i64 0
  %561 = insertelement <3 x float> %560, float %559, i64 1
  %562 = shufflevector <4 x float> %535, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %563 = fmul fast <3 x float> %561, %562
  %564 = fadd fast <3 x float> %563, %138
  %565 = tail call fast float @air.dot.v3f32(<3 x float> %564, <3 x float> %564) #5
  %566 = tail call fast float @air.fast_rsqrt.f32(float %565) #5
  %567 = insertelement <3 x float> poison, float %566, i64 0
  %568 = shufflevector <3 x float> %567, <3 x float> poison, <3 x i32> zeroinitializer
  %569 = fmul fast <3 x float> %564, %568
  %570 = fmul fast float %38, 5.000000e-01
  %571 = tail call fast float @air.fast_cos.f32(float %570) #5
  %572 = tail call fast float @air.fast_sin.f32(float %570) #5
  %573 = insertelement <3 x float> <float poison, float poison, float 1.100000e+00>, float %571, i64 0
  %574 = insertelement <3 x float> %573, float %572, i64 1
  %575 = tail call fast float @air.dot.v3f32(<3 x float> %574, <3 x float> %574) #5
  %576 = tail call fast float @air.fast_rsqrt.f32(float %575) #5
  %577 = insertelement <3 x float> poison, float %576, i64 0
  %578 = shufflevector <3 x float> %577, <3 x float> poison, <3 x i32> zeroinitializer
  %579 = fmul fast <3 x float> %578, %574
  %580 = tail call fast float @air.dot.v3f32(<3 x float> %569, <3 x float> %579) #5
  %581 = tail call fast float @air.fast_fmax.f32(float %580, float 0.000000e+00) #5
  %582 = fmul fast float %581, 6.500000e-01
  %583 = fadd fast float %582, 2.500000e-01
  %584 = fadd fast <3 x float> %579, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %585 = tail call fast float @air.dot.v3f32(<3 x float> %584, <3 x float> %584) #5
  %586 = tail call fast float @air.fast_rsqrt.f32(float %585) #5
  %587 = insertelement <3 x float> poison, float %586, i64 0
  %588 = shufflevector <3 x float> %587, <3 x float> poison, <3 x i32> zeroinitializer
  %589 = fmul fast <3 x float> %588, %584
  %590 = tail call fast float @air.dot.v3f32(<3 x float> %569, <3 x float> %589) #5
  %591 = tail call fast float @air.fast_fmax.f32(float %590, float 0.000000e+00) #5
  %592 = tail call fast float @air.fast_pow.f32(float %591, float 6.400000e+01) #5
  %593 = fsub fast float 1.000000e+00, %546
  %594 = tail call fast float @air.fast_fmin.f32(float %546, float %593) #5
  %595 = fsub fast float 1.000000e+00, %547
  %596 = tail call fast float @air.fast_fmin.f32(float %547, float %595) #5
  %597 = fsub fast float %593, %547
  %598 = tail call fast float @air.fast_fabs.f32(float %597) #5
  %599 = fmul fast float %598, 7.070000e-01
  %600 = tail call fast float @air.fast_fmin.f32(float %596, float %599) #5
  %601 = tail call fast float @air.fast_fmin.f32(float %594, float %600) #5
  %602 = extractelement <2 x float> %543, i64 0
  %603 = tail call fast float @air.fwidth.f32(float %602) #17
  %604 = tail call fast float @air.fast_fmax.f32(float %603, float 3.500000e-02) #5
  %605 = fadd fast float %601, f0xBC23D70A
  %606 = fadd fast float %604, f0xBC23D70A
  %607 = fdiv fast float %605, %606
  %608 = tail call fast float @air.fast_clamp.f32(float %607, float 0.000000e+00, float 1.000000e+00) #5
  %609 = fmul fast float %608, %608
  %610 = fmul fast float %608, 2.000000e+00
  %611 = fsub fast float 3.000000e+00, %610
  %612 = fmul fast float %609, %611
  %613 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %614 = load <4 x float>, ptr addrspace(2) %613, align 16, !alias.scope !25, !noalias !28
  %615 = extractelement <4 x float> %614, i64 1
  %616 = fmul fast float %553, 2.200000e-01
  %617 = fmul fast float %37, 2.000000e-01
  %618 = fadd fast float %616, %617
  %619 = fadd fast float %618, %615
  %620 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %619, float noundef 6.000000e-01, float noundef 1.000000e+00) #14
  %621 = insertelement <3 x float> poison, float %583, i64 0
  %622 = shufflevector <3 x float> %621, <3 x float> poison, <3 x i32> zeroinitializer
  %623 = fmul fast <3 x float> %620, %622
  %624 = extractelement <4 x float> %614, i64 2
  %625 = fsub fast float 1.000000e+00, %612
  %626 = fmul fast float %625, %624
  %627 = fsub fast float 1.000000e+00, %626
  %628 = insertelement <3 x float> poison, float %627, i64 0
  %629 = shufflevector <3 x float> %628, <3 x float> poison, <3 x i32> zeroinitializer
  %630 = fmul fast <3 x float> %623, %629
  %631 = extractelement <4 x float> %614, i64 0
  %632 = fmul fast float %631, %592
  %633 = insertelement <3 x float> poison, float %632, i64 0
  %634 = shufflevector <3 x float> %633, <3 x float> poison, <3 x i32> zeroinitializer
  %635 = fadd fast <3 x float> %630, %634
  br label %2883

636:                                              ; preds = %137
  %637 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %638 = load <4 x float>, ptr addrspace(2) %637, align 16, !alias.scope !25, !noalias !28
  %639 = shufflevector <4 x float> %638, <4 x float> undef, <3 x i32> zeroinitializer
  %640 = fmul fast <3 x float> %639, %49
  %641 = fmul fast float %38, 2.500000e-02
  %642 = insertelement <3 x float> <float poison, float 0.000000e+00, float poison>, float %641, i64 0
  %643 = fmul fast float %38, 4.000000e-02
  %644 = insertelement <3 x float> %642, float %643, i64 2
  %645 = fadd fast <3 x float> %640, %644
  %646 = tail call fast fastcc float @_ZL9pde_cloudDv3_f(<3 x float> noundef %645) #14
  %647 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %648 = insertelement <2 x float> poison, float %37, i64 0
  %649 = shufflevector <2 x float> %648, <2 x float> poison, <2 x i32> zeroinitializer
  %650 = fmul fast <2 x float> %649, <float 3.000000e-01, float -1.500000e-01>
  %651 = shufflevector <4 x float> %638, <4 x float> undef, <2 x i32> <i32 2, i32 2>
  %652 = fmul fast <2 x float> %650, %651
  %653 = fadd fast <2 x float> %652, %647
  %654 = fmul fast <2 x float> %653, splat (float 6.000000e+01)
  %655 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %654) #5
  %656 = shufflevector <2 x float> %655, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %657 = insertelement <3 x float> %656, float 3.000000e+00, i64 2
  %658 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %657) #14
  %659 = insertelement <3 x float> %656, float 1.000000e+00, i64 2
  %660 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %659) #14
  %661 = insertelement <2 x float> undef, float %660, i64 0
  %662 = insertelement <3 x float> %656, float 2.000000e+00, i64 2
  %663 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %662) #14
  %664 = insertelement <2 x float> %661, float %663, i64 1
  %665 = fmul fast float %658, 4.500000e-02
  %666 = fadd fast float %665, 2.500000e-02
  %667 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %668 = load <4 x float>, ptr addrspace(2) %667, align 16, !alias.scope !25, !noalias !28
  %669 = extractelement <4 x float> %668, i64 2
  %670 = fmul fast float %669, %666
  %671 = fmul fast float %670, 4.000000e-01
  %672 = extractelement <2 x float> %654, i64 0
  %673 = tail call fast float @air.fwidth.f32(float %672) #17
  %674 = tail call fast float @air.fast_fmax.f32(float %673, float f0x3C23D70A) #5
  %675 = fadd fast float %670, %674
  %676 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %654, i32 0) #16
  %677 = fmul fast <2 x float> %664, splat (float 8.000000e-01)
  %678 = fsub fast <2 x float> splat (float -1.000000e-01), %677
  %679 = fadd fast <2 x float> %678, %676
  %680 = tail call fast float @air.dot.v2f32(<2 x float> %679, <2 x float> %679) #5
  %681 = tail call fast float @air.fast_sqrt.f32(float %680) #5
  %682 = fsub fast float %681, %671
  %683 = fsub fast float %675, %671
  %684 = fdiv fast float %682, %683
  %685 = tail call fast float @air.fast_clamp.f32(float %684, float 0.000000e+00, float 1.000000e+00) #5
  %686 = fmul fast float %685, %685
  %687 = fmul fast float %685, 2.000000e+00
  %688 = fsub fast float 3.000000e+00, %687
  %689 = fmul fast float %686, %688
  %690 = fsub fast float 1.000000e+00, %689
  %691 = extractelement <4 x float> %668, i64 1
  %692 = fsub fast float 1.000000e+00, %691
  %693 = fcmp fast oge float %658, %692
  %694 = tail call fast float @air.convert.f.f32.u.i1(i1 %693) #5
  %695 = fmul fast float %690, %694
  %696 = extractelement <4 x float> %668, i64 3
  %697 = fsub fast float 1.000000e+00, %696
  %698 = fmul fast float %38, 1.500000e+00
  %699 = fmul fast float %658, f0x40C90E56
  %700 = fadd fast float %699, %698
  %701 = tail call fast float @air.fast_sin.f32(float %700) #5
  %702 = fmul fast float %701, 5.000000e-01
  %703 = fadd fast float %702, 5.000000e-01
  %704 = tail call fast float @air.fast_pow.f32(float %703, float 2.000000e+00) #5
  %705 = fmul fast float %704, %696
  %706 = fadd fast float %697, %705
  %707 = insertelement <3 x float> poison, float %37, i64 0
  %708 = shufflevector <3 x float> %707, <3 x float> poison, <3 x i32> zeroinitializer
  %709 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 5.000000e-02, float 8.000000e-02, float 3.000000e-01>, <3 x float> <float 5.000000e-01, float 2.500000e-02, float 3.500000e-01>, <3 x float> %708) #5
  %710 = tail call fast float @air.fast_pow.f32(float %646, float 2.000000e+00) #5
  %711 = insertelement <3 x float> poison, float %710, i64 0
  %712 = shufflevector <3 x float> %711, <3 x float> poison, <3 x i32> zeroinitializer
  %713 = shufflevector <4 x float> %638, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %714 = fmul fast <3 x float> %709, %713
  %715 = fmul fast <3 x float> %714, %712
  %716 = fadd fast <3 x float> %715, <float 5.000000e-03, float 5.000000e-03, float 3.500000e-02>
  %717 = insertelement <3 x float> poison, float %695, i64 0
  %718 = shufflevector <3 x float> %717, <3 x float> poison, <3 x i32> zeroinitializer
  %719 = fmul fast <3 x float> %718, <float 1.000000e+00, float f0x3F666666, float f0x3F333333>
  %720 = insertelement <3 x float> poison, float %706, i64 0
  %721 = shufflevector <3 x float> %720, <3 x float> poison, <3 x i32> zeroinitializer
  %722 = fmul fast <3 x float> %719, %721
  %723 = fadd fast <3 x float> %716, %722
  br label %2883

724:                                              ; preds = %137
  %725 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %726 = shufflevector <3 x float> %138, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %727 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %728 = load <4 x float>, ptr addrspace(2) %727, align 16, !alias.scope !25, !noalias !28
  %729 = shufflevector <4 x float> %728, <4 x float> undef, <2 x i32> <i32 3, i32 3>
  %730 = fmul fast <2 x float> %726, splat (float 3.500000e-01)
  %731 = fmul fast <2 x float> %730, %729
  %732 = fadd fast <2 x float> %731, %725
  %733 = extractelement <2 x float> %732, i64 0
  %734 = extractelement <4 x float> %728, i64 2
  %735 = fmul fast float %734, 6.000000e+00
  %736 = fmul fast float %735, %733
  %737 = fmul fast float %38, 3.500000e-01
  %738 = fadd fast float %736, %737
  %739 = tail call fast float @air.fast_sin.f32(float %738) #5
  %740 = extractelement <2 x float> %732, i64 1
  %741 = fmul fast float %734, 4.000000e+00
  %742 = fmul fast float %741, %740
  %743 = fmul fast float %38, -2.500000e-01
  %744 = fmul fast float %37, -7.000000e+00
  %745 = fadd fast float %744, %743
  %746 = fadd fast float %745, %742
  %747 = tail call fast float @air.fast_cos.f32(float %746) #5
  %748 = fadd fast float %747, %739
  %749 = extractelement <3 x float> %138, i64 2
  %750 = tail call fast float @air.fast_clamp.f32(float %749, float 0.000000e+00, float 1.000000e+00) #5
  %751 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %752 = load <4 x float>, ptr addrspace(2) %751, align 16, !alias.scope !25, !noalias !28
  %753 = extractelement <4 x float> %752, i64 0
  %754 = extractelement <4 x float> %728, i64 3
  %755 = fmul fast float %754, %37
  %756 = fmul fast float %748, 1.600000e-01
  %757 = fmul fast float %38, 3.500000e-02
  %758 = fadd fast float %755, %757
  %759 = fadd fast float %758, %756
  %760 = fadd fast float %759, %753
  %761 = extractelement <4 x float> %752, i64 1
  %762 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %760, float noundef %761, float noundef 1.000000e+00) #14
  %763 = fmul fast float %748, 2.500000e+00
  %764 = fmul fast float %750, 5.000000e+00
  %765 = fadd fast float %763, %764
  %766 = tail call fast float @air.fast_sin.f32(float %765) #5
  %767 = fmul fast float %38, 3.000000e-01
  %768 = tail call fast float @air.fast_cos.f32(float %767) #5
  %769 = fmul fast float %768, 8.000000e-01
  %770 = tail call fast float @air.fast_sin.f32(float %767) #5
  %771 = fmul fast float %770, 8.000000e-01
  %772 = insertelement <3 x float> <float poison, float poison, float 1.000000e+00>, float %769, i64 0
  %773 = insertelement <3 x float> %772, float %771, i64 1
  %774 = tail call fast float @air.dot.v3f32(<3 x float> %773, <3 x float> %773) #5
  %775 = tail call fast float @air.fast_rsqrt.f32(float %774) #5
  %776 = insertelement <3 x float> poison, float %775, i64 0
  %777 = shufflevector <3 x float> %776, <3 x float> poison, <3 x i32> zeroinitializer
  %778 = fmul fast <3 x float> %777, %773
  %779 = fadd fast <3 x float> %778, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %780 = tail call fast float @air.dot.v3f32(<3 x float> %779, <3 x float> %779) #5
  %781 = tail call fast float @air.fast_rsqrt.f32(float %780) #5
  %782 = insertelement <3 x float> poison, float %781, i64 0
  %783 = shufflevector <3 x float> %782, <3 x float> poison, <3 x i32> zeroinitializer
  %784 = fmul fast <3 x float> %779, %783
  %785 = tail call fast float @air.dot.v3f32(<3 x float> %138, <3 x float> %784) #5
  %786 = tail call fast float @air.fast_fmax.f32(float %785, float 0.000000e+00) #5
  %787 = tail call fast float @air.fast_pow.f32(float %786, float 7.200000e+01) #5
  %788 = fmul fast float %766, 3.250000e-01
  %789 = fsub fast float 1.000000e+00, %750
  %790 = fmul fast float %789, 3.000000e-01
  %791 = fadd fast float %790, 4.450000e-01
  %792 = fadd fast float %791, %788
  %793 = insertelement <3 x float> poison, float %792, i64 0
  %794 = shufflevector <3 x float> %793, <3 x float> poison, <3 x i32> zeroinitializer
  %795 = fmul fast <3 x float> %794, %762
  %796 = extractelement <4 x float> %752, i64 2
  %797 = fmul fast float %787, %796
  %798 = insertelement <3 x float> poison, float %797, i64 0
  %799 = shufflevector <3 x float> %798, <3 x float> poison, <3 x i32> zeroinitializer
  %800 = fadd fast <3 x float> %799, %795
  br label %2883

801:                                              ; preds = %137
  %802 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %803 = load <4 x float>, ptr addrspace(2) %802, align 16, !alias.scope !25, !noalias !28
  %804 = shufflevector <4 x float> %803, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %805 = fmul fast <3 x float> %804, %49
  %806 = fmul fast float %38, 1.200000e-01
  %807 = insertelement <3 x float> <float 0.000000e+00, float 0.000000e+00, float poison>, float %806, i64 2
  %808 = fadd fast <3 x float> %805, %807
  %809 = tail call fast fastcc float @_ZL9pde_noiseDv3_f(<3 x float> noundef %808) #14
  %810 = extractelement <4 x float> %803, i64 2
  %811 = fmul fast float %46, 6.000000e+00
  %812 = fmul fast float %811, %810
  %813 = tail call fast float @air.fast_sin.f32(float %812) #5
  %814 = fadd fast float %809, -5.000000e-01
  %815 = insertelement <3 x float> <float poison, float poison, float 0.000000e+00>, float %813, i64 0
  %816 = insertelement <3 x float> %815, float %814, i64 1
  %817 = shufflevector <4 x float> %803, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %818 = fmul fast <3 x float> %817, splat (float 3.500000e-01)
  %819 = fmul fast <3 x float> %818, %816
  %820 = fadd fast <3 x float> %819, %138
  %821 = tail call fast float @air.dot.v3f32(<3 x float> %820, <3 x float> %820) #5
  %822 = tail call fast float @air.fast_rsqrt.f32(float %821) #5
  %823 = insertelement <3 x float> poison, float %822, i64 0
  %824 = shufflevector <3 x float> %823, <3 x float> poison, <3 x i32> zeroinitializer
  %825 = fmul fast <3 x float> %820, %824
  %826 = tail call fast float @air.dot.v3f32(<3 x float> %825, <3 x float> <float -0.000000e+00, float -0.000000e+00, float -1.000000e+00>) #5
  %827 = fmul fast float %826, 2.000000e+00
  %828 = insertelement <3 x float> poison, float %827, i64 0
  %829 = shufflevector <3 x float> %828, <3 x float> poison, <3 x i32> <i32 0, i32 0, i32 poison>
  %830 = fneg fast <3 x float> %825
  %831 = fmul fast <3 x float> %829, %830
  %832 = fmul fast float %38, 3.500000e-01
  %833 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %834 = load <4 x float>, ptr addrspace(2) %833, align 16, !alias.scope !25, !noalias !28
  %835 = extractelement <4 x float> %834, i64 0
  %836 = fmul fast float %835, f0x40C90FDB
  %837 = fadd fast float %836, %832
  %838 = tail call fast float @air.fast_cos.f32(float %837) #5
  %839 = fmul fast float %838, f0x3F666666
  %840 = tail call fast float @air.fast_sin.f32(float %837) #5
  %841 = fmul fast float %840, f0x3F666666
  %842 = insertelement <3 x float> <float poison, float poison, float 1.100000e+00>, float %839, i64 0
  %843 = insertelement <3 x float> %842, float %841, i64 1
  %844 = tail call fast float @air.dot.v3f32(<3 x float> %843, <3 x float> %843) #5
  %845 = tail call fast float @air.fast_rsqrt.f32(float %844) #5
  %846 = insertelement <3 x float> poison, float %845, i64 0
  %847 = shufflevector <3 x float> %846, <3 x float> poison, <3 x i32> zeroinitializer
  %848 = fmul fast <3 x float> %847, %843
  %849 = extractelement <3 x float> %831, i64 1
  %850 = fmul fast float %849, 8.000000e+00
  %851 = extractelement <3 x float> %831, i64 0
  %852 = fmul fast float %851, 4.000000e+00
  %853 = fmul fast float %37, 5.000000e+00
  %854 = fmul fast float %38, 3.000000e-01
  %855 = fadd fast float %853, %854
  %856 = fadd fast float %855, %852
  %857 = fadd fast float %856, %850
  %858 = tail call fast float @air.fast_sin.f32(float %857) #5
  %859 = fmul fast float %858, 5.000000e-01
  %860 = fadd fast float %859, 5.000000e-01
  %861 = tail call fast float @air.fast_pow.f32(float %860, float 4.000000e+00) #5
  %862 = fadd fast <3 x float> %848, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %863 = tail call fast float @air.dot.v3f32(<3 x float> %862, <3 x float> %862) #5
  %864 = tail call fast float @air.fast_rsqrt.f32(float %863) #5
  %865 = insertelement <3 x float> poison, float %864, i64 0
  %866 = shufflevector <3 x float> %865, <3 x float> poison, <3 x i32> zeroinitializer
  %867 = fmul fast <3 x float> %866, %862
  %868 = tail call fast float @air.dot.v3f32(<3 x float> %825, <3 x float> %867) #5
  %869 = tail call fast float @air.fast_fmax.f32(float %868, float 0.000000e+00) #5
  %870 = tail call fast float @air.fast_pow.f32(float %869, float 4.800000e+01) #5
  %871 = shufflevector <4 x float> %834, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %872 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 8.000000e-01, float 2.800000e-01, float 5.500000e-02>, <3 x float> <float 1.000000e+00, float 7.800000e-01, float 2.200000e-01>, <3 x float> %871) #5
  %873 = fmul fast float %861, 6.500000e-01
  %874 = fadd fast float %873, 1.200000e-01
  %875 = tail call fast float @air.dot.v3f32(<3 x float> %825, <3 x float> %848) #5
  %876 = tail call fast float @air.fast_fmax.f32(float %875, float 0.000000e+00) #5
  %877 = fmul fast float %876, 2.200000e-01
  %878 = fadd fast float %874, %877
  %879 = insertelement <3 x float> poison, float %878, i64 0
  %880 = shufflevector <3 x float> %879, <3 x float> poison, <3 x i32> zeroinitializer
  %881 = fmul fast <3 x float> %880, %872
  %882 = insertelement <3 x float> poison, float %870, i64 0
  %883 = shufflevector <3 x float> %882, <3 x float> poison, <3 x i32> zeroinitializer
  %884 = fmul fast <3 x float> %883, <float 6.000000e-01, float 5.640000e-01, float f0x3ED70A3E>
  %885 = fadd fast <3 x float> %881, %884
  %886 = shufflevector <4 x float> %834, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %887 = fmul fast <3 x float> %885, %886
  br label %2883

888:                                              ; preds = %137
  %889 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %890 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %891 = load <4 x float>, ptr addrspace(2) %890, align 16, !alias.scope !25, !noalias !28
  %892 = shufflevector <4 x float> %891, <4 x float> undef, <2 x i32> <i32 1, i32 1>
  %893 = fmul fast <2 x float> %892, %889
  %894 = fmul fast float %37, 6.000000e+00
  %895 = fmul fast float %38, 3.000000e-01
  %896 = fadd fast float %894, %895
  %897 = tail call fast float @air.fast_sin.f32(float %896) #5
  %898 = insertelement <2 x float> undef, float %897, i64 0
  %899 = fmul fast float %37, 4.000000e+00
  %900 = fmul fast float %38, 2.000000e-01
  %901 = fsub fast float %899, %900
  %902 = tail call fast float @air.fast_cos.f32(float %901) #5
  %903 = insertelement <2 x float> %898, float %902, i64 1
  %904 = shufflevector <4 x float> %891, <4 x float> undef, <2 x i32> <i32 3, i32 3>
  %905 = fmul fast <2 x float> %903, %904
  %906 = fadd fast <2 x float> %905, %893
  %907 = extractelement <2 x float> %906, i64 0
  %908 = fmul fast float %38, 6.000000e-01
  %909 = fadd fast float %907, %908
  %910 = tail call fast float @air.fast_sin.f32(float %909) #5
  %911 = extractelement <2 x float> %906, i64 1
  %912 = fmul fast float %911, 1.200000e+00
  %913 = fmul fast float %38, 5.000000e-01
  %914 = fsub fast float %912, %913
  %915 = tail call fast float @air.fast_sin.f32(float %914) #5
  %916 = fadd fast float %915, %910
  %917 = fmul fast float %907, f0x3F333333
  %918 = fmul fast float %38, -3.500000e-01
  %919 = fmul fast float %911, f0xBF666666
  %920 = fadd fast float %919, %918
  %921 = fadd fast float %920, %917
  %922 = tail call fast float @air.fast_sin.f32(float %921) #5
  %923 = fmul fast float %911, 8.000000e-01
  %924 = fmul fast float %38, 4.000000e-01
  %925 = fmul fast float %37, 2.000000e+00
  %926 = fadd fast float %925, %924
  %927 = fadd fast float %926, %923
  %928 = tail call fast float @air.fast_cos.f32(float %927) #5
  %929 = fadd fast float %928, %922
  %930 = extractelement <4 x float> %891, i64 2
  %931 = tail call fast float @air.fwidth.f32(float %916) #17
  %932 = tail call fast float @air.fast_fmax.f32(float %931, float 1.500000e-02) #5
  %933 = tail call fast float @air.fast_fabs.f32(float %916) #5
  %934 = fsub fast float %933, %930
  %935 = fdiv fast float %934, %932
  %936 = tail call fast float @air.fast_clamp.f32(float %935, float 0.000000e+00, float 1.000000e+00) #5
  %937 = fmul fast float %936, %936
  %938 = fmul fast float %936, 2.000000e+00
  %939 = fsub fast float 3.000000e+00, %938
  %940 = fmul fast float %937, %939
  %941 = fsub fast float 1.000000e+00, %940
  %942 = tail call fast float @air.fwidth.f32(float %929) #17
  %943 = tail call fast float @air.fast_fmax.f32(float %942, float 1.500000e-02) #5
  %944 = tail call fast float @air.fast_fabs.f32(float %929) #5
  %945 = fsub fast float %944, %930
  %946 = fdiv fast float %945, %943
  %947 = tail call fast float @air.fast_clamp.f32(float %946, float 0.000000e+00, float 1.000000e+00) #5
  %948 = fmul fast float %947, %947
  %949 = fmul fast float %947, 2.000000e+00
  %950 = fsub fast float 3.000000e+00, %949
  %951 = fmul fast float %948, %950
  %952 = fsub fast float 1.000000e+00, %951
  %953 = fmul fast float %941, f0x3F333333
  %954 = fmul fast float %941, 6.000000e-01
  %955 = fadd fast float %954, 4.000000e-01
  %956 = fmul fast float %955, %952
  %957 = fadd fast float %956, %953
  %958 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %959 = load <4 x float>, ptr addrspace(2) %958, align 16, !alias.scope !25, !noalias !28
  %960 = extractelement <4 x float> %959, i64 0
  %961 = fmul fast float %37, 4.000000e-02
  %962 = fadd fast float %960, %961
  %963 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %962, float noundef f0x3F733333, float noundef 1.000000e+00) #14
  %964 = shufflevector <4 x float> %959, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %965 = fmul fast float %37, 1.500000e-01
  %966 = fadd fast float %965, 8.000000e-02
  %967 = insertelement <3 x float> poison, float %966, i64 0
  %968 = shufflevector <3 x float> %967, <3 x float> poison, <3 x i32> zeroinitializer
  %969 = fmul fast <3 x float> %964, %968
  %970 = fmul fast <3 x float> %969, %963
  %971 = fadd fast float %960, -8.000000e-02
  %972 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %971, float noundef 4.500000e-01, float noundef 1.000000e+00) #14
  %973 = insertelement <3 x float> poison, float %957, i64 0
  %974 = shufflevector <3 x float> %973, <3 x float> poison, <3 x i32> zeroinitializer
  %975 = shufflevector <4 x float> %959, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %976 = fmul fast <3 x float> %972, %975
  %977 = fmul fast <3 x float> %976, %974
  %978 = fadd fast <3 x float> %977, %970
  br label %2883

979:                                              ; preds = %137
  %980 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %981 = load <4 x float>, ptr addrspace(2) %980, align 16, !alias.scope !25, !noalias !28
  %982 = extractelement <4 x float> %981, i64 1
  %983 = fmul fast float %982, %43
  %984 = fmul fast float %46, 4.000000e+00
  %985 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %986 = load <4 x float>, ptr addrspace(2) %985, align 16, !alias.scope !25, !noalias !28
  %987 = extractelement <4 x float> %986, i64 0
  %988 = fmul fast float %987, %37
  %989 = fmul fast float %38, 4.000000e-01
  %990 = fadd fast float %984, %989
  %991 = fadd fast float %990, %988
  %992 = tail call fast float @air.fast_sin.f32(float %991) #5
  %993 = extractelement <4 x float> %981, i64 3
  %994 = fmul fast float %992, %993
  %995 = fsub fast float %994, %38
  %996 = fmul fast float %995, 3.500000e-01
  %997 = fadd fast float %988, %983
  %998 = fadd fast float %997, %996
  %999 = extractelement <4 x float> %981, i64 2
  %1000 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %998, float noundef %999) #14
  %1001 = fmul fast float %999, 2.000000e+00
  %1002 = fadd fast float %1001, 8.000000e-02
  %1003 = tail call fast float @air.fast_fmin.f32(float 4.800000e-01, float %1002) #5
  %1004 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %998, float noundef %1003) #14
  %1005 = extractelement <4 x float> %986, i64 1
  %1006 = tail call fast float @air.fast_floor.f32(float %998) #5
  %1007 = fmul fast float %1006, 1.300000e-01
  %1008 = fmul fast float %37, 2.400000e-01
  %1009 = fmul fast float %38, 2.500000e-02
  %1010 = fadd fast float %1008, %1009
  %1011 = fadd fast float %1010, %1005
  %1012 = fadd fast float %1011, %1007
  %1013 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1012, float noundef 8.000000e-01, float noundef 1.000000e+00) #14
  %1014 = fmul fast float %46, 7.000000e+00
  %1015 = fmul fast float %37, -4.000000e+00
  %1016 = fmul fast float %38, 6.000000e-01
  %1017 = fadd fast float %1014, %1016
  %1018 = fadd fast float %1017, %1015
  %1019 = tail call fast float @air.fast_sin.f32(float %1018) #5
  %1020 = fmul fast float %1019, 3.500000e-01
  %1021 = fadd fast float %1020, 6.500000e-01
  %1022 = fmul fast float %1021, %1000
  %1023 = extractelement <4 x float> %986, i64 2
  %1024 = fmul fast float %1023, 2.200000e-01
  %1025 = fmul fast float %1024, %1004
  %1026 = fadd fast float %1022, %1025
  %1027 = insertelement <3 x float> poison, float %1026, i64 0
  %1028 = shufflevector <3 x float> %1027, <3 x float> poison, <3 x i32> zeroinitializer
  %1029 = fmul fast <3 x float> %1028, %1013
  %1030 = fadd fast <3 x float> %1029, <float 8.000000e-03, float 3.000000e-03, float 2.500000e-02>
  br label %2883

1031:                                             ; preds = %137
  %1032 = fmul fast float %46, 1.800000e+01
  %1033 = insertelement <3 x float> undef, float %1032, i64 0
  %1034 = fmul fast float %38, 3.500000e-01
  %1035 = insertelement <3 x float> %1033, float %1034, i64 1
  %1036 = fmul fast float %37, 2.000000e+00
  %1037 = insertelement <3 x float> %1035, float %1036, i64 2
  %1038 = tail call fast fastcc float @_ZL9pde_noiseDv3_f(<3 x float> noundef %1037) #14
  %1039 = fmul fast float %1038, 5.000000e-01
  %1040 = fmul fast float %46, 1.400000e+01
  %1041 = fadd fast float %1040, %38
  %1042 = tail call fast float @air.fast_sin.f32(float %1041) #5
  %1043 = fmul fast float %1042, 1.200000e-01
  %1044 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1045 = load <4 x float>, ptr addrspace(2) %1044, align 16, !alias.scope !25, !noalias !28
  %1046 = extractelement <4 x float> %1045, i64 1
  %1047 = fmul fast float %1046, %43
  %1048 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1049 = load <4 x float>, ptr addrspace(2) %1048, align 16, !alias.scope !25, !noalias !28
  %1050 = extractelement <4 x float> %1049, i64 0
  %1051 = fmul fast float %1050, %37
  %1052 = fadd fast float %1043, %1039
  %1053 = fadd fast float %1052, %1047
  %1054 = fadd fast float %1053, %1051
  %1055 = extractelement <4 x float> %1045, i64 2
  %1056 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1054, float noundef %1055) #14
  %1057 = extractelement <4 x float> %1045, i64 3
  %1058 = fmul fast float %46, 7.000000e+00
  %1059 = fmul fast float %38, 4.000000e-01
  %1060 = fadd fast float %1058, %1059
  %1061 = tail call fast float @air.fast_sin.f32(float %1060) #5
  %1062 = fmul fast float %1061, 5.000000e-01
  %1063 = fadd fast float %1062, 5.000000e-01
  %1064 = fmul fast float %1063, %1057
  %1065 = fadd fast float %1064, %1054
  %1066 = fmul fast float %1055, f0x3F333333
  %1067 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1065, float noundef %1066) #14
  %1068 = fmul fast float %1055, 4.000000e+00
  %1069 = fadd fast float %1068, 4.000000e-02
  %1070 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1054, float noundef %1069) #14
  %1071 = fmul fast float %38, 3.000000e+00
  %1072 = tail call fast float @air.fast_floor.f32(float %1054) #5
  %1073 = fmul fast float %1072, 2.400000e+00
  %1074 = fadd fast float %1073, %1071
  %1075 = tail call fast float @air.fast_sin.f32(float %1074) #5
  %1076 = fmul fast float %1075, 3.500000e-01
  %1077 = fadd fast float %1076, 6.500000e-01
  %1078 = extractelement <4 x float> %1049, i64 1
  %1079 = fmul fast float %37, 8.000000e-02
  %1080 = fadd fast float %1078, %1079
  %1081 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1080, float noundef f0x3F333333, float noundef 1.000000e+00) #14
  %1082 = fmul fast float %1067, 6.000000e-01
  %1083 = fadd fast float %1082, %1056
  %1084 = extractelement <4 x float> %1049, i64 2
  %1085 = fmul fast float %1084, 2.200000e-01
  %1086 = fmul fast float %1085, %1070
  %1087 = fadd fast float %1083, %1086
  %1088 = fmul fast float %1077, %1087
  %1089 = fadd fast float %1088, 2.500000e-02
  %1090 = insertelement <3 x float> poison, float %1089, i64 0
  %1091 = shufflevector <3 x float> %1090, <3 x float> poison, <3 x i32> zeroinitializer
  %1092 = fmul fast <3 x float> %1091, %1081
  %1093 = insertelement <3 x float> poison, float %1056, i64 0
  %1094 = fmul fast <3 x float> %1093, <float 5.500000e-01, float poison, float poison>
  %1095 = insertelement <3 x float> poison, float %1077, i64 0
  %1096 = fmul fast <3 x float> %1094, %1095
  %1097 = shufflevector <3 x float> %1096, <3 x float> poison, <3 x i32> zeroinitializer
  %1098 = fadd fast <3 x float> %1092, %1097
  br label %2883

1099:                                             ; preds = %137
  %1100 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1101 = load <4 x float>, ptr addrspace(2) %1100, align 16, !alias.scope !25, !noalias !28
  %1102 = extractelement <4 x float> %1101, i64 2
  %1103 = fmul fast float %1102, %43
  %1104 = extractelement <4 x float> %1101, i64 3
  %1105 = fmul fast float %1104, %37
  %1106 = fmul fast float %46, 4.000000e+00
  %1107 = fmul fast float %38, 2.000000e-01
  %1108 = fadd fast float %1106, %1107
  %1109 = tail call fast float @air.fast_sin.f32(float %1108) #5
  %1110 = fmul fast float %38, -3.500000e-01
  %1111 = fadd fast float %1109, %1110
  %1112 = fadd fast float %1111, %1105
  %1113 = fadd fast float %1112, %1103
  %1114 = tail call fast float @air.fast_cos.f32(float %1113) #5
  %1115 = fmul fast float %1114, 3.500000e-01
  %1116 = fmul fast float %1113, f0x3F333333
  %1117 = tail call fast float @air.fast_sin.f32(float %1116) #5
  %1118 = fmul fast float %1117, 1.500000e-01
  %1119 = insertelement <3 x float> <float poison, float poison, float 0.000000e+00>, float %1115, i64 0
  %1120 = insertelement <3 x float> %1119, float %1118, i64 1
  %1121 = shufflevector <4 x float> %1101, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %1122 = fmul fast <3 x float> %1120, %1121
  %1123 = fadd fast <3 x float> %1122, %138
  %1124 = tail call fast float @air.dot.v3f32(<3 x float> %1123, <3 x float> %1123) #5
  %1125 = tail call fast float @air.fast_rsqrt.f32(float %1124) #5
  %1126 = insertelement <3 x float> poison, float %1125, i64 0
  %1127 = shufflevector <3 x float> %1126, <3 x float> poison, <3 x i32> zeroinitializer
  %1128 = fmul fast <3 x float> %1123, %1127
  %1129 = fmul fast float %38, 2.500000e-01
  %1130 = tail call fast float @air.fast_cos.f32(float %1129) #5
  %1131 = fmul fast float %1130, 4.000000e-01
  %1132 = tail call fast float @air.fast_sin.f32(float %1129) #5
  %1133 = fmul fast float %1132, 6.000000e-01
  %1134 = insertelement <3 x float> <float poison, float poison, float 1.200000e+00>, float %1131, i64 0
  %1135 = insertelement <3 x float> %1134, float %1133, i64 1
  %1136 = tail call fast float @air.dot.v3f32(<3 x float> %1135, <3 x float> %1135) #5
  %1137 = tail call fast float @air.fast_rsqrt.f32(float %1136) #5
  %1138 = insertelement <3 x float> poison, float %1137, i64 0
  %1139 = shufflevector <3 x float> %1138, <3 x float> poison, <3 x i32> zeroinitializer
  %1140 = fmul fast <3 x float> %1139, %1135
  %1141 = tail call fast float @air.dot.v3f32(<3 x float> %1128, <3 x float> %1140) #5
  %1142 = tail call fast float @air.fast_fmax.f32(float %1141, float 0.000000e+00) #5
  %1143 = fmul fast float %1142, 6.500000e-01
  %1144 = fadd fast float %1143, 1.200000e-01
  %1145 = extractelement <3 x float> %1128, i64 2
  %1146 = tail call fast float @air.fast_clamp.f32(float %1145, float 0.000000e+00, float 1.000000e+00) #5
  %1147 = fsub fast float 1.000000e+00, %1146
  %1148 = tail call fast float @air.fast_pow.f32(float %1147, float 6.500000e-01) #5
  %1149 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1150 = load <4 x float>, ptr addrspace(2) %1149, align 16, !alias.scope !25, !noalias !28
  %1151 = extractelement <4 x float> %1150, i64 0
  %1152 = fmul fast float %1151, %1148
  %1153 = extractelement <4 x float> %1150, i64 1
  %1154 = fmul fast float %37, 1.000000e-01
  %1155 = fadd fast float %1153, %1154
  %1156 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1155, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %1157 = insertelement <3 x float> poison, float %1144, i64 0
  %1158 = shufflevector <3 x float> %1157, <3 x float> poison, <3 x i32> zeroinitializer
  %1159 = fmul fast <3 x float> %1156, %1158
  %1160 = shufflevector <4 x float> %1150, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %1161 = fmul fast <3 x float> %1159, %1160
  %1162 = fadd fast float %1153, 1.700000e-01
  %1163 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1162, float noundef 3.500000e-01, float noundef 1.000000e+00) #14
  %1164 = insertelement <3 x float> poison, float %1152, i64 0
  %1165 = shufflevector <3 x float> %1164, <3 x float> poison, <3 x i32> zeroinitializer
  %1166 = fmul fast <3 x float> %1163, splat (float 5.500000e-01)
  %1167 = fmul fast <3 x float> %1166, %1165
  %1168 = fadd fast <3 x float> %1167, %1161
  br label %2883

1169:                                             ; preds = %137
  %1170 = fadd fast float %43, %46
  %1171 = insertelement <2 x float> undef, float %1170, i64 0
  %1172 = fsub fast float %46, %43
  %1173 = insertelement <2 x float> %1171, float %1172, i64 1
  %1174 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1175 = load <4 x float>, ptr addrspace(2) %1174, align 16, !alias.scope !25, !noalias !28
  %1176 = shufflevector <4 x float> %1175, <4 x float> undef, <2 x i32> <i32 1, i32 1>
  %1177 = fmul fast <2 x float> %1176, %1173
  %1178 = insertelement <2 x float> poison, float %37, i64 0
  %1179 = shufflevector <2 x float> %1178, <2 x float> poison, <2 x i32> zeroinitializer
  %1180 = fmul fast <2 x float> %1179, <float 1.800000e+00, float -1.200000e+00>
  %1181 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1182 = load <4 x float>, ptr addrspace(2) %1181, align 16, !alias.scope !25, !noalias !28
  %1183 = shufflevector <4 x float> %1182, <4 x float> undef, <2 x i32> zeroinitializer
  %1184 = fmul fast <2 x float> %1180, %1183
  %1185 = fadd fast <2 x float> %1184, %1177
  %1186 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %1185) #5
  %1187 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %1185, i32 0) #16
  %1188 = shufflevector <2 x float> %1186, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %1189 = insertelement <3 x float> %1188, float 1.200000e+01, i64 2
  %1190 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %1189) #14
  %1191 = extractelement <2 x float> %1187, i64 0
  %1192 = fsub fast float 1.000000e+00, %1191
  %1193 = tail call fast float @air.fast_fmin.f32(float %1191, float %1192) #5
  %1194 = extractelement <2 x float> %1187, i64 1
  %1195 = fsub fast float 1.000000e+00, %1194
  %1196 = tail call fast float @air.fast_fmin.f32(float %1194, float %1195) #5
  %1197 = tail call fast float @air.fast_fmin.f32(float %1193, float %1196) #5
  %1198 = extractelement <4 x float> %1175, i64 2
  %1199 = extractelement <2 x float> %1185, i64 0
  %1200 = tail call fast float @air.fwidth.f32(float %1199) #17
  %1201 = tail call fast float @air.fast_fmax.f32(float %1200, float f0x3C23D70A) #5
  %1202 = fsub fast float %1197, %1198
  %1203 = fdiv fast float %1202, %1201
  %1204 = tail call fast float @air.fast_clamp.f32(float %1203, float 0.000000e+00, float 1.000000e+00) #5
  %1205 = fmul fast float %1204, %1204
  %1206 = fmul fast float %1204, 2.000000e+00
  %1207 = fsub fast float 3.000000e+00, %1206
  %1208 = fmul fast float %1205, %1207
  %1209 = fmul fast float %37, 3.500000e-01
  %1210 = fadd fast float %1209, 4.500000e-01
  %1211 = fmul fast float %37, 6.000000e+00
  %1212 = fmul fast float %1190, f0x40C90E56
  %1213 = fmul fast float %38, 5.000000e-01
  %1214 = fadd fast float %1211, %1213
  %1215 = fadd fast float %1214, %1212
  %1216 = tail call fast float @air.fast_sin.f32(float %1215) #5
  %1217 = fmul fast float %1216, 2.000000e-01
  %1218 = fadd fast float %1210, %1217
  %1219 = extractelement <4 x float> %1182, i64 1
  %1220 = extractelement <4 x float> %1175, i64 3
  %1221 = fmul fast float %1190, %1220
  %1222 = fmul fast float %37, 8.000000e-02
  %1223 = fadd fast float %1219, %1222
  %1224 = fadd fast float %1223, %1221
  %1225 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1224, float noundef f0x3F51EB85, float noundef 1.000000e+00) #14
  %1226 = insertelement <3 x float> poison, float %1208, i64 0
  %1227 = shufflevector <3 x float> %1226, <3 x float> poison, <3 x i32> zeroinitializer
  %1228 = insertelement <3 x float> poison, float %1218, i64 0
  %1229 = shufflevector <3 x float> %1228, <3 x float> poison, <3 x i32> zeroinitializer
  %1230 = shufflevector <4 x float> %1182, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %1231 = fmul fast <3 x float> %1225, %1230
  %1232 = fmul fast <3 x float> %1231, %1227
  %1233 = fmul fast <3 x float> %1232, %1229
  %1234 = fsub fast float 1.000000e+00, %1208
  %1235 = insertelement <3 x float> poison, float %1234, i64 0
  %1236 = shufflevector <3 x float> %1235, <3 x float> poison, <3 x i32> zeroinitializer
  %1237 = fmul fast <3 x float> %1236, <float 8.000000e-03, float 8.000000e-03, float 1.600000e-02>
  %1238 = fadd fast <3 x float> %1233, %1237
  br label %2883

1239:                                             ; preds = %137
  %1240 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %1241 = tail call fast float @air.dot.v2f32(<2 x float> %1240, <2 x float> %1240) #5
  %1242 = tail call fast float @air.fast_sqrt.f32(float %1241) #5
  %1243 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1244 = load <4 x float>, ptr addrspace(2) %1243, align 16, !alias.scope !25, !noalias !28
  %1245 = extractelement <4 x float> %1244, i64 0
  %1246 = fmul fast float %1245, %37
  %1247 = fmul fast float %1246, 1.800000e-01
  %1248 = fadd fast float %1247, %1242
  %1249 = tail call fast float @air.fast_atan2.f32(float %46, float %43) #5
  %1250 = fmul fast float %38, 1.300000e-01
  %1251 = fmul fast float %1249, f0xBE22F983
  %1252 = fmul fast float %1246, -1.500000e-01
  %1253 = fadd fast float %1250, -5.000000e-01
  %1254 = fadd fast float %1253, %1251
  %1255 = fadd fast float %1254, %1252
  %1256 = tail call fast float @air.fast_fract.f32(float %1255) #5
  %1257 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1258 = load <4 x float>, ptr addrspace(2) %1257, align 16, !alias.scope !25, !noalias !28
  %1259 = extractelement <4 x float> %1258, i64 3
  %1260 = fdiv fast float %1256, %1259
  %1261 = tail call fast float @air.fast_pow.f32(float %1260, float 2.000000e+00) #5
  %1262 = fneg fast float %1261
  %1263 = tail call fast float @air.fast_exp.f32(float %1262) #5
  %1264 = extractelement <4 x float> %1244, i64 2
  %1265 = fmul fast float %1256, -8.000000e+00
  %1266 = fdiv fast float %1265, %1264
  %1267 = tail call fast float @air.fast_exp.f32(float %1266) #5
  %1268 = extractelement <4 x float> %1258, i64 1
  %1269 = fmul fast float %1248, %1268
  %1270 = extractelement <4 x float> %1258, i64 2
  %1271 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1269, float noundef %1270) #14
  %1272 = fmul fast float %37, 3.200000e+01
  %1273 = fmul fast float %46, 1.100000e+01
  %1274 = fadd fast float %1272, %1273
  %1275 = tail call fast float @air.fast_sin.f32(float %1274) #5
  %1276 = fmul fast float %1275, 5.000000e-01
  %1277 = fadd fast float %1276, 5.000000e-01
  %1278 = tail call fast float @air.fast_pow.f32(float %1277, float 1.200000e+01) #5
  %1279 = extractelement <4 x float> %1244, i64 1
  %1280 = fmul fast float %37, 3.500000e-02
  %1281 = fadd fast float %1279, %1280
  %1282 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1281, float noundef 8.000000e-01, float noundef 1.000000e+00) #14
  %1283 = fmul fast float %1271, 1.800000e-01
  %1284 = fmul fast float %1267, 4.000000e-01
  %1285 = fmul fast float %1278, 6.000000e-01
  %1286 = fadd fast float %1285, 4.500000e-01
  %1287 = fmul fast float %1286, %1263
  %1288 = fadd fast float %1284, 2.500000e-02
  %1289 = fadd fast float %1288, %1283
  %1290 = fadd fast float %1289, %1287
  %1291 = insertelement <3 x float> poison, float %1290, i64 0
  %1292 = shufflevector <3 x float> %1291, <3 x float> poison, <3 x i32> zeroinitializer
  %1293 = fmul fast <3 x float> %1292, %1282
  br label %2883

1294:                                             ; preds = %137
  %1295 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1296 = load <4 x float>, ptr addrspace(2) %1295, align 16, !alias.scope !25, !noalias !28
  %1297 = extractelement <4 x float> %1296, i64 1
  %1298 = fmul fast float %1297, %41
  %1299 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1300 = load <4 x float>, ptr addrspace(2) %1299, align 16, !alias.scope !25, !noalias !28
  %1301 = extractelement <4 x float> %1300, i64 0
  %1302 = fmul fast float %1301, %37
  %1303 = fmul fast float %1302, 2.000000e+00
  %1304 = fadd fast float %1303, %1298
  %1305 = tail call fast float @air.fast_floor.f32(float %1304) #5
  %1306 = insertelement <3 x float> <float poison, float 0.000000e+00, float 5.000000e+00>, float %1305, i64 0
  %1307 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %1306) #14
  %1308 = insertelement <2 x float> undef, float %1304, i64 0
  %1309 = extractelement <4 x float> %1296, i64 2
  %1310 = fmul fast float %1309, %45
  %1311 = fmul fast float %1302, 3.000000e+00
  %1312 = fadd fast float %1311, %1310
  %1313 = fmul fast float %1307, 2.000000e+00
  %1314 = fsub fast float -1.000000e+00, %1313
  %1315 = fmul fast float %1314, %38
  %1316 = fadd fast float %1312, %1315
  %1317 = insertelement <2 x float> %1308, float %1316, i64 1
  %1318 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %1317) #5
  %1319 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %1317, i32 0) #16
  %1320 = shufflevector <2 x float> %1318, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %1321 = insertelement <3 x float> %1320, float 9.000000e+00, i64 2
  %1322 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %1321) #14
  %1323 = tail call fast float @air.fwidth.f32(float %1304) #17
  %1324 = tail call fast float @air.fwidth.f32(float %1316) #17
  %1325 = tail call fast float @air.fast_fmax.f32(float %1323, float %1324) #5
  %1326 = tail call fast float @air.fast_fmax.f32(float %1325, float f0x3C23D70A) #5
  %1327 = fcmp fast ogt float %1322, 5.000000e-01
  %1328 = select fast i1 %1327, float 2.700000e-01, float 7.300000e-01
  %1329 = extractelement <2 x float> %1319, i64 0
  %1330 = fsub fast float %1329, %1328
  %1331 = tail call fast float @air.fast_fabs.f32(float %1330) #5
  %1332 = fadd fast float %1331, -4.500000e-02
  %1333 = fdiv fast float %1332, %1326
  %1334 = tail call fast float @air.fast_clamp.f32(float %1333, float 0.000000e+00, float 1.000000e+00) #5
  %1335 = fmul fast float %1334, %1334
  %1336 = fmul fast float %1334, 2.000000e+00
  %1337 = fsub fast float 3.000000e+00, %1336
  %1338 = fmul fast float %1335, %1337
  %1339 = fsub fast float 1.000000e+00, %1338
  %1340 = extractelement <2 x float> %1319, i64 1
  %1341 = fmul fast float %1340, 3.000000e+00
  %1342 = fadd fast float %1341, 2.500000e-01
  %1343 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1342, float noundef 1.100000e-01) #14
  %1344 = tail call fast float @air.fast_floor.f32(float %1341) #5
  %1345 = fadd fast float %1344, 2.000000e+00
  %1346 = insertelement <3 x float> %1320, float %1345, i64 2
  %1347 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %1346) #14
  %1348 = fcmp fast oge float %1347, 3.000000e-01
  %1349 = tail call fast float @air.convert.f.f32.u.i1(i1 %1348) #5
  %1350 = fadd fast float %1340, -1.000000e+00
  %1351 = fadd fast float %1350, %1329
  %1352 = tail call fast float @air.fast_fabs.f32(float %1351) #5
  %1353 = fadd fast float %1352, -4.000000e-02
  %1354 = fdiv fast float %1353, %1326
  %1355 = tail call fast float @air.fast_clamp.f32(float %1354, float 0.000000e+00, float 1.000000e+00) #5
  %1356 = fmul fast float %1355, %1355
  %1357 = fmul fast float %1355, 2.000000e+00
  %1358 = fsub fast float 3.000000e+00, %1357
  %1359 = fmul fast float %1356, %1358
  %1360 = fsub fast float 1.000000e+00, %1359
  %1361 = fcmp fast oge float %1322, 6.500000e-01
  %1362 = tail call fast float @air.convert.f.f32.u.i1(i1 %1361) #5
  %1363 = fmul fast float %1360, %1362
  %1364 = fsub fast float 1.000000e+00, %1329
  %1365 = tail call fast float @air.fast_fmin.f32(float %1329, float %1364) #5
  %1366 = fsub fast float 1.000000e+00, %1340
  %1367 = tail call fast float @air.fast_fmin.f32(float %1340, float %1366) #5
  %1368 = tail call fast float @air.fast_fmin.f32(float %1365, float %1367) #5
  %1369 = extractelement <4 x float> %1296, i64 3
  %1370 = fsub fast float 1.000000e+00, %1369
  %1371 = fcmp fast oge float %1322, %1370
  %1372 = tail call fast float @air.convert.f.f32.u.i1(i1 %1371) #5
  %1373 = fmul fast float %1349, %1343
  %1374 = tail call fast float @air.fast_fmax.f32(float %1339, float %1373) #5
  %1375 = tail call fast float @air.fast_fmax.f32(float %1374, float %1363) #5
  %1376 = fadd fast float %1368, -8.000000e-02
  %1377 = fdiv fast float %1376, %1326
  %1378 = tail call fast float @air.fast_clamp.f32(float %1377, float 0.000000e+00, float 1.000000e+00) #5
  %1379 = fmul fast float %1378, 2.000000e+00
  %1380 = fsub fast float 3.000000e+00, %1379
  %1381 = fmul fast float %1375, %1372
  %1382 = fmul fast float %1378, %1378
  %1383 = fmul fast float %1382, %1381
  %1384 = fmul fast float %1383, %1380
  %1385 = tail call fast float @air.fwidth.f32(float %1304) #17
  %1386 = fmul fast float %1385, 4.000000e+00
  %1387 = tail call fast float @air.fwidth.f32(float %1316) #17
  %1388 = fmul fast float %1387, 5.000000e+00
  %1389 = tail call fast float @air.fast_fmax.f32(float %1386, float %1388) #5
  %1390 = fmul fast float %1369, 4.500000e-01
  %1391 = fadd fast float %1389, -3.500000e-01
  %1392 = fmul fast float %1391, 2.000000e+00
  %1393 = tail call fast float @air.fast_clamp.f32(float %1392, float 0.000000e+00, float 1.000000e+00) #5
  %1394 = fmul fast float %1393, %1393
  %1395 = fmul fast float %1393, 2.000000e+00
  %1396 = fsub fast float 3.000000e+00, %1395
  %1397 = fmul fast float %1394, %1396
  %1398 = tail call fast float @air.mix.f32(float %1384, float %1390, float %1397) #5
  %1399 = fmul fast float %1302, 1.000000e-01
  %1400 = fadd fast float %1399, %45
  %1401 = fmul fast float %1400, 1.300000e+00
  %1402 = fmul fast float %38, 8.000000e-02
  %1403 = fadd fast float %1307, 5.000000e-01
  %1404 = fmul fast float %1402, %1403
  %1405 = fsub fast float %1401, %1404
  %1406 = tail call fast float @air.fast_fract.f32(float %1405) #5
  %1407 = fneg fast float %1406
  %1408 = extractelement <4 x float> %1300, i64 2
  %1409 = fdiv fast float %1407, %1408
  %1410 = tail call fast float @air.fast_exp.f32(float %1409) #5
  %1411 = fmul fast float %1406, -7.000000e+01
  %1412 = tail call fast float @air.fast_exp.f32(float %1411) #5
  %1413 = extractelement <4 x float> %1300, i64 1
  %1414 = fmul fast float %37, 8.000000e-02
  %1415 = fadd fast float %1413, %1414
  %1416 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1415, float noundef f0x3F666666, float noundef 1.000000e+00) #14
  %1417 = insertelement <3 x float> poison, float %1398, i64 0
  %1418 = shufflevector <3 x float> %1417, <3 x float> poison, <3 x i32> zeroinitializer
  %1419 = fadd fast float %48, 3.500000e-01
  %1420 = insertelement <3 x float> poison, float %1419, i64 0
  %1421 = shufflevector <3 x float> %1420, <3 x float> poison, <3 x i32> zeroinitializer
  %1422 = fmul fast float %1410, 1.400000e+00
  %1423 = fadd fast float %1422, 1.500000e-01
  %1424 = fadd fast float %1423, %1412
  %1425 = insertelement <3 x float> poison, float %1424, i64 0
  %1426 = shufflevector <3 x float> %1425, <3 x float> poison, <3 x i32> zeroinitializer
  %1427 = fmul fast <3 x float> %1416, %1421
  %1428 = fmul fast <3 x float> %1427, %1426
  %1429 = insertelement <3 x float> poison, float %1412, i64 0
  %1430 = fmul fast <3 x float> %1429, <float 6.000000e-01, float poison, float poison>
  %1431 = shufflevector <3 x float> %1430, <3 x float> poison, <3 x i32> zeroinitializer
  %1432 = fadd fast <3 x float> %1428, %1431
  %1433 = fmul fast <3 x float> %1432, %1418
  br label %2883

1434:                                             ; preds = %137
  %1435 = fmul fast float %46, 3.000000e+00
  %1436 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1437 = load <4 x float>, ptr addrspace(2) %1436, align 16, !alias.scope !25, !noalias !28
  %1438 = extractelement <4 x float> %1437, i64 0
  %1439 = fmul fast float %1438, %37
  %1440 = fmul fast float %38, 3.000000e-01
  %1441 = fadd fast float %1435, %1440
  %1442 = fadd fast float %1441, %1439
  %1443 = tail call fast float @air.fast_sin.f32(float %1442) #5
  %1444 = insertelement <2 x float> undef, float %1443, i64 0
  %1445 = fmul fast float %43, 2.000000e+00
  %1446 = fmul fast float %38, -2.500000e-01
  %1447 = fadd fast float %1445, %1446
  %1448 = fadd fast float %1447, %1439
  %1449 = tail call fast float @air.fast_cos.f32(float %1448) #5
  %1450 = insertelement <2 x float> %1444, float %1449, i64 1
  %1451 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %1452 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1453 = load <4 x float>, ptr addrspace(2) %1452, align 16, !alias.scope !25, !noalias !28
  %1454 = shufflevector <4 x float> %1453, <4 x float> undef, <2 x i32> <i32 3, i32 3>
  %1455 = fmul fast <2 x float> %1450, splat (float 6.000000e-02)
  %1456 = fmul fast <2 x float> %1455, %1454
  %1457 = fadd fast <2 x float> %1456, %1451
  %1458 = shufflevector <4 x float> %1453, <4 x float> undef, <2 x i32> <i32 1, i32 1>
  %1459 = fmul fast <2 x float> %1457, %1458
  %1460 = insertelement <2 x float> poison, float %37, i64 0
  %1461 = shufflevector <2 x float> %1460, <2 x float> poison, <2 x i32> zeroinitializer
  %1462 = fmul fast <2 x float> %1461, <float 4.000000e-01, float -2.500000e-01>
  %1463 = shufflevector <4 x float> %1437, <4 x float> undef, <2 x i32> zeroinitializer
  %1464 = fmul fast <2 x float> %1462, %1463
  %1465 = fadd fast <2 x float> %1459, %1464
  %1466 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %1465) #5
  %1467 = shufflevector <2 x float> %1466, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %1468 = insertelement <3 x float> %1467, float 4.000000e+00, i64 2
  %1469 = tail call fast fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %1468) #14
  %1470 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %1465, i32 0) #16
  %1471 = fadd fast <2 x float> %1470, splat (float -5.000000e-01)
  %1472 = tail call fast float @air.dot.v2f32(<2 x float> %1471, <2 x float> %1471) #5
  %1473 = tail call fast float @air.fast_sqrt.f32(float %1472) #5
  %1474 = fmul fast float %38, 8.000000e-01
  %1475 = fmul fast float %1469, f0x40C90E56
  %1476 = fmul fast float %37, 2.000000e+00
  %1477 = fadd fast float %1476, %1474
  %1478 = fadd fast float %1477, %1475
  %1479 = tail call fast float @air.fast_sin.f32(float %1478) #5
  %1480 = fmul fast float %1479, 4.000000e-01
  %1481 = fadd fast float %1480, 6.000000e-01
  %1482 = extractelement <4 x float> %1453, i64 2
  %1483 = fmul fast float %1481, 3.000000e-01
  %1484 = fadd fast float %1483, f0x3F333333
  %1485 = fmul fast float %1484, %1482
  %1486 = tail call fast float @air.fwidth.f32(float %1473) #17
  %1487 = tail call fast float @air.fast_fmax.f32(float %1486, float f0x3C23D70A) #5
  %1488 = fsub fast float %1473, %1485
  %1489 = tail call fast float @air.fast_fabs.f32(float %1488) #5
  %1490 = fadd fast float %1489, -2.000000e-02
  %1491 = fdiv fast float %1490, %1487
  %1492 = tail call fast float @air.fast_clamp.f32(float %1491, float 0.000000e+00, float 1.000000e+00) #5
  %1493 = fmul fast float %1492, %1492
  %1494 = fmul fast float %1492, 2.000000e+00
  %1495 = fsub fast float 3.000000e+00, %1494
  %1496 = fmul fast float %1493, %1495
  %1497 = fsub fast float 1.000000e+00, %1496
  %1498 = fneg fast float %1473
  %1499 = fmul fast float %1473, %1498
  %1500 = fmul fast float %1485, %1485
  %1501 = fmul fast float %1500, 3.500000e-01
  %1502 = fdiv fast float %1499, %1501
  %1503 = tail call fast float @air.fast_exp.f32(float %1502) #5
  %1504 = fmul fast float %1500, 2.000000e+00
  %1505 = fdiv fast float %1499, %1504
  %1506 = tail call fast float @air.fast_exp.f32(float %1505) #5
  %1507 = extractelement <4 x float> %1437, i64 1
  %1508 = fmul fast float %37, 2.000000e-01
  %1509 = fadd fast float %1507, %1508
  %1510 = fmul fast float %1469, 7.000000e-02
  %1511 = fadd fast float %1509, %1510
  %1512 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1511, float noundef 6.500000e-01, float noundef 1.000000e+00) #14
  %1513 = fmul fast float %1497, f0x3F333333
  %1514 = fmul fast float %1503, 4.000000e-01
  %1515 = extractelement <4 x float> %1437, i64 2
  %1516 = fmul fast float %1515, 2.500000e-01
  %1517 = fmul fast float %1516, %1506
  %1518 = fadd fast float %1514, 2.500000e-02
  %1519 = fadd fast float %1518, %1517
  %1520 = fadd fast float %1519, %1513
  %1521 = insertelement <3 x float> poison, float %1520, i64 0
  %1522 = shufflevector <3 x float> %1521, <3 x float> poison, <3 x i32> zeroinitializer
  %1523 = insertelement <3 x float> poison, float %1481, i64 0
  %1524 = shufflevector <3 x float> %1523, <3 x float> poison, <3 x i32> zeroinitializer
  %1525 = fmul fast <3 x float> %1512, %1524
  %1526 = fmul fast <3 x float> %1525, %1522
  br label %2883

1527:                                             ; preds = %137
  %1528 = insertelement <2 x float> undef, float %43, i64 0
  %1529 = fneg fast float %46
  %1530 = insertelement <2 x float> %1528, float %1529, i64 1
  %1531 = fmul fast <2 x float> %1530, splat (float 8.000000e+00)
  %1532 = fmul fast float %38, 2.000000e-01
  %1533 = insertelement <2 x float> poison, float %1532, i64 0
  %1534 = shufflevector <2 x float> %1533, <2 x float> poison, <2 x i32> zeroinitializer
  %1535 = fadd fast <2 x float> %1531, %1534
  %1536 = fadd fast float %37, -5.000000e-01
  %1537 = insertelement <2 x float> poison, float %1536, i64 0
  %1538 = shufflevector <2 x float> %1537, <2 x float> poison, <2 x i32> zeroinitializer
  %1539 = fmul fast <2 x float> %1538, <float f0x3F666666, float -1.400000e+00>
  %1540 = fadd fast <2 x float> %1535, %1539
  %1541 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %1540, i32 0) #16
  %1542 = fadd fast <2 x float> %1541, splat (float -5.000000e-01)
  %1543 = tail call fast <2 x float> @air.fast_fabs.v2f32(<2 x float> %1542) #5
  %1544 = extractelement <2 x float> %1543, i64 0
  %1545 = extractelement <2 x float> %1543, i64 1
  %1546 = tail call fast float @air.fast_fmax.f32(float %1544, float %1545) #5
  %1547 = fsub fast float 5.000000e-01, %1546
  %1548 = extractelement <2 x float> %1540, i64 0
  %1549 = tail call fast float @air.fwidth.f32(float %1548) #17
  %1550 = extractelement <2 x float> %1540, i64 1
  %1551 = tail call fast float @air.fwidth.f32(float %1550) #17
  %1552 = tail call fast float @air.fast_fmax.f32(float %1549, float %1551) #5
  %1553 = fmul fast float %1552, 2.000000e+00
  %1554 = fsub fast float f0x3EE8F5C2, %1546
  %1555 = fadd fast float %1554, %1553
  %1556 = fmul fast float %1552, 4.000000e+00
  %1557 = fdiv fast float %1555, %1556
  %1558 = tail call fast float @air.fast_clamp.f32(float %1557, float 0.000000e+00, float 1.000000e+00) #5
  %1559 = fmul fast float %1558, %1558
  %1560 = fmul fast float %1558, 2.000000e+00
  %1561 = fsub fast float 3.000000e+00, %1560
  %1562 = fmul fast float %1559, %1561
  %1563 = fsub fast float 1.000000e+00, %1562
  %1564 = fmul fast float %1547, f0x40555555
  %1565 = tail call fast float @air.fast_clamp.f32(float %1564, float 0.000000e+00, float 1.000000e+00) #5
  %1566 = fmul fast float %1565, %1565
  %1567 = fmul fast float %1565, 2.000000e+00
  %1568 = fsub fast float 3.000000e+00, %1567
  %1569 = fmul fast float %1566, %1568
  %1570 = fsub fast float 1.000000e+00, %1569
  %1571 = fmul fast float %1563, f0x3F666666
  %1572 = fmul fast float %1570, %1570
  %1573 = fmul fast float %1572, 2.200000e-01
  %1574 = fadd fast float %1573, %1571
  %1575 = insertelement <3 x float> poison, float %1574, i64 0
  %1576 = shufflevector <3 x float> %1575, <3 x float> poison, <3 x i32> zeroinitializer
  %1577 = fmul fast float %37, 4.500000e-01
  %1578 = fadd fast float %1577, 5.500000e-01
  %1579 = insertelement <3 x float> poison, float %1578, i64 0
  %1580 = shufflevector <3 x float> %1579, <3 x float> poison, <3 x i32> zeroinitializer
  %1581 = fmul fast <3 x float> %1580, <float 3.450000e-01, float 2.980000e-01, float f0x3F5EF9DB>
  %1582 = fmul fast <3 x float> %1581, %1576
  %1583 = fadd fast <3 x float> %1582, <float 7.100000e-02, float 7.100000e-02, float 1.020000e-01>
  br label %2883

1584:                                             ; preds = %137
  %1585 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1586 = load <4 x float>, ptr addrspace(2) %1585, align 16, !alias.scope !25, !noalias !28
  %1587 = extractelement <4 x float> %1586, i64 2
  %1588 = fmul fast float %1587, f0x3C23D70A
  %1589 = tail call fast float @air.fast_fract.f32(float %1588) #5
  %1590 = fmul fast float %1589, f0x40C90FDB
  %1591 = tail call fast float @air.fast_sin.f32(float %1590) #5
  %1592 = insertelement <2 x float> undef, float %1591, i64 0
  %1593 = tail call fast float @air.fast_cos.f32(float %1590) #5
  %1594 = insertelement <2 x float> %1592, float %1593, i64 1
  %1595 = insertelement <2 x float> undef, float %43, i64 0
  %1596 = fadd fast float %45, -5.000000e-01
  %1597 = insertelement <2 x float> %1595, float %1596, i64 1
  %1598 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1599 = load <4 x float>, ptr addrspace(2) %1598, align 16, !alias.scope !25, !noalias !28
  %1600 = extractelement <4 x float> %1599, i64 1
  %1601 = fmul fast float %1600, %37
  %1602 = fmul fast float %38, -1.150000e+00
  %1603 = fadd fast float %1601, %1602
  %1604 = tail call fast float @air.dot.v2f32(<2 x float> %1597, <2 x float> %1594) #5
  %1605 = fmul fast float %1604, 1.500000e+00
  %1606 = fadd fast float %1603, %1605
  %1607 = fmul fast float %43, 5.000000e+00
  %1608 = fmul fast float %38, 8.000000e-01
  %1609 = fadd fast float %1607, %1608
  %1610 = tail call fast float @air.fast_sin.f32(float %1609) #5
  %1611 = extractelement <4 x float> %1586, i64 0
  %1612 = fmul fast float %1611, 2.200000e-01
  %1613 = fmul fast float %1612, %1610
  %1614 = fadd fast float %1606, %1613
  %1615 = extractelement <4 x float> %1599, i64 2
  %1616 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1614, float noundef %1615) #14
  %1617 = fmul fast float %1615, 2.700000e+00
  %1618 = tail call fast float @air.fast_fmin.f32(float 4.500000e-01, float %1617) #5
  %1619 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1614, float noundef %1618) #14
  %1620 = fmul fast float %38, 2.300000e+00
  %1621 = tail call fast float @air.fast_sin.f32(float %1620) #5
  %1622 = fmul fast float %1621, 5.000000e-01
  %1623 = fadd fast float %1622, 5.000000e-01
  %1624 = fmul fast float %1623, %1611
  %1625 = fadd fast float %1624, 2.500000e-01
  %1626 = tail call fast float @air.fast_floor.f32(float %1614) #5
  %1627 = extractelement <4 x float> %1599, i64 3
  %1628 = fmul fast float %1626, %1627
  %1629 = fdiv fast float %1628, %1600
  %1630 = fmul fast float %38, 8.000000e-02
  %1631 = fadd fast float %1629, %1630
  %1632 = extractelement <4 x float> %1586, i64 1
  %1633 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1631, float noundef %1632, float noundef 1.000000e+00) #14
  %1634 = fmul fast float %1625, 6.500000e-01
  %1635 = fadd fast float %1634, 5.200000e-01
  %1636 = fmul fast float %1635, %1616
  %1637 = fmul fast float %1619, 1.600000e-01
  %1638 = fadd fast float %1637, 4.500000e-02
  %1639 = fadd fast float %1638, %1636
  %1640 = fmul fast float %1639, 5.000000e-01
  %1641 = tail call fast float @air.fast_fmin.f32(float f0x3F733333, float %1640) #5
  %1642 = insertelement <3 x float> poison, float %1641, i64 0
  %1643 = shufflevector <3 x float> %1642, <3 x float> poison, <3 x i32> zeroinitializer
  %1644 = fmul fast <3 x float> %1643, %1633
  br label %2883

1645:                                             ; preds = %137
  %1646 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1647 = load <4 x float>, ptr addrspace(2) %1646, align 16, !alias.scope !25, !noalias !28
  %1648 = extractelement <4 x float> %1647, i64 1
  %1649 = fmul fast float %1648, %37
  %1650 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1651 = load <4 x float>, ptr addrspace(2) %1650, align 16, !alias.scope !25, !noalias !28
  %1652 = extractelement <4 x float> %1651, i64 1
  %1653 = fmul fast float %1652, %38
  %1654 = fsub fast float %1649, %1653
  %1655 = fmul fast float %37, 1.800000e+01
  %1656 = fmul fast float %38, 2.300000e+00
  %1657 = fsub fast float %1655, %1656
  %1658 = tail call fast float @air.fast_sin.f32(float %1657) #5
  %1659 = extractelement <4 x float> %1651, i64 0
  %1660 = fmul fast float %1659, 1.800000e-01
  %1661 = fmul fast float %1660, %1658
  %1662 = fadd fast float %1654, %1661
  %1663 = extractelement <4 x float> %1647, i64 2
  %1664 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1662, float noundef %1663) #14
  %1665 = fmul fast float %1663, 3.200000e+00
  %1666 = tail call fast float @air.fast_fmin.f32(float 4.500000e-01, float %1665) #5
  %1667 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1662, float noundef %1666) #14
  %1668 = fmul fast float %38, 4.100000e+00
  %1669 = tail call fast float @air.fast_floor.f32(float %1662) #5
  %1670 = fmul fast float %1669, 1.900000e+00
  %1671 = fadd fast float %1670, %1668
  %1672 = tail call fast float @air.fast_sin.f32(float %1671) #5
  %1673 = fmul fast float %1659, 2.000000e-01
  %1674 = fmul fast float %1673, %1672
  %1675 = fadd fast float %1674, 8.000000e-01
  %1676 = extractelement <4 x float> %1647, i64 3
  %1677 = fadd fast float %1676, -4.000000e-02
  %1678 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1677, float noundef f0x3F75C28F, float noundef 6.500000e-01) #14
  %1679 = fadd fast float %1676, 5.500000e-02
  %1680 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1679, float noundef f0x3F51EB85, float noundef 1.000000e+00) #14
  %1681 = insertelement <3 x float> poison, float %1667, i64 0
  %1682 = shufflevector <3 x float> %1681, <3 x float> poison, <3 x i32> zeroinitializer
  %1683 = extractelement <4 x float> %1651, i64 2
  %1684 = shufflevector <4 x float> %1651, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %1685 = fmul fast <3 x float> %1684, splat (float 2.000000e-01)
  %1686 = fmul fast <3 x float> %1685, %1682
  %1687 = insertelement <3 x float> poison, float %1664, i64 0
  %1688 = insertelement <3 x float> poison, float %1675, i64 0
  %1689 = shufflevector <3 x float> %1688, <3 x float> poison, <3 x i32> zeroinitializer
  %1690 = fmul fast float %1683, 2.500000e-01
  %1691 = fadd fast float %1690, 6.500000e-01
  %1692 = insertelement <3 x float> poison, float %1691, i64 0
  %1693 = fmul fast <3 x float> %1692, %1687
  %1694 = shufflevector <3 x float> %1693, <3 x float> poison, <3 x i32> zeroinitializer
  %1695 = fmul fast <3 x float> %1694, %1680
  %1696 = fmul fast <3 x float> %1695, %1689
  %1697 = fadd fast <3 x float> %1686, splat (float 1.400000e-02)
  %1698 = fmul fast <3 x float> %1697, %1678
  %1699 = fadd fast <3 x float> %1696, %1698
  br label %2883

1700:                                             ; preds = %137
  %1701 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1702 = load <4 x float>, ptr addrspace(2) %1701, align 16, !alias.scope !25, !noalias !28
  %1703 = extractelement <4 x float> %1702, i64 0
  %1704 = fmul fast float %43, 3.000000e+00
  %1705 = fmul fast float %1704, %1703
  %1706 = fmul fast float %38, 1.400000e+00
  %1707 = fadd fast float %1705, %1706
  %1708 = tail call fast float @air.fast_sin.f32(float %1707) #5
  %1709 = fmul fast float %1708, 3.200000e-01
  %1710 = fmul fast float %1703, %46
  %1711 = fmul fast float %1710, 3.400000e+00
  %1712 = fmul fast float %38, 1.100000e+00
  %1713 = fsub fast float %1711, %1712
  %1714 = tail call fast float @air.fast_cos.f32(float %1713) #5
  %1715 = fmul fast float %1714, 2.000000e-01
  %1716 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1717 = load <4 x float>, ptr addrspace(2) %1716, align 16, !alias.scope !25, !noalias !28
  %1718 = extractelement <4 x float> %1717, i64 1
  %1719 = fmul fast float %1718, %37
  %1720 = fmul fast float %38, -5.800000e-01
  %1721 = fadd fast float %1709, %1720
  %1722 = fadd fast float %1721, %1715
  %1723 = fadd fast float %1722, %1719
  %1724 = extractelement <4 x float> %1717, i64 2
  %1725 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1723, float noundef %1724) #14
  %1726 = fmul fast float %1723, 5.000000e-01
  %1727 = fmul fast float %1710, 5.500000e-01
  %1728 = fmul fast float %38, 3.100000e-01
  %1729 = fadd fast float %1727, %1728
  %1730 = fadd fast float %1729, %1726
  %1731 = fmul fast float %1724, 5.500000e-01
  %1732 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1730, float noundef %1731) #14
  %1733 = fmul fast float %38, 5.000000e+00
  %1734 = tail call fast float @air.fast_floor.f32(float %1723) #5
  %1735 = fmul fast float %1734, 2.400000e+00
  %1736 = fmul fast float %43, 1.000000e+01
  %1737 = fadd fast float %1736, %1733
  %1738 = fadd fast float %1737, %1735
  %1739 = tail call fast float @air.fast_sin.f32(float %1738) #5
  %1740 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %1739) #5
  %1741 = tail call fast float @air.fast_pow.f32(float %1740, float 8.000000e+00) #5
  %1742 = extractelement <4 x float> %1717, i64 3
  %1743 = fmul fast float %1741, %1742
  %1744 = extractelement <4 x float> %1702, i64 1
  %1745 = fmul fast float %37, 7.000000e-02
  %1746 = fadd fast float %1744, %1745
  %1747 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1746, float noundef 5.800000e-01, float noundef 1.000000e+00) #14
  %1748 = fmul fast float %1725, 7.200000e-01
  %1749 = fmul fast float %1732, 2.800000e-01
  %1750 = fadd fast float %1749, %1748
  %1751 = insertelement <3 x float> poison, float %1750, i64 0
  %1752 = shufflevector <3 x float> %1751, <3 x float> poison, <3 x i32> zeroinitializer
  %1753 = fmul fast <3 x float> %1747, %1752
  %1754 = fadd fast <3 x float> %1753, <float 5.000000e-03, float 1.500000e-02, float 3.500000e-02>
  %1755 = insertelement <3 x float> poison, float %1725, i64 0
  %1756 = shufflevector <3 x float> %1755, <3 x float> poison, <3 x i32> zeroinitializer
  %1757 = insertelement <3 x float> poison, float %1743, i64 0
  %1758 = shufflevector <3 x float> %1757, <3 x float> poison, <3 x i32> zeroinitializer
  %1759 = shufflevector <4 x float> %1702, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %1760 = fmul fast <3 x float> %1759, <float 3.150000e-01, float 3.990000e-01, float 4.200000e-01>
  %1761 = fmul fast <3 x float> %1760, %1756
  %1762 = fmul fast <3 x float> %1761, %1758
  %1763 = fadd fast <3 x float> %1754, %1762
  br label %2883

1764:                                             ; preds = %137
  %1765 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1766 = load <4 x float>, ptr addrspace(2) %1765, align 16, !alias.scope !25, !noalias !28
  %1767 = extractelement <4 x float> %1766, i64 2
  %1768 = fmul fast float %1767, f0x3C23D70A
  %1769 = tail call fast float @air.fast_fract.f32(float %1768) #5
  %1770 = fmul fast float %1769, f0x40C90FDB
  %1771 = tail call fast float @air.fast_sin.f32(float %1770) #5
  %1772 = insertelement <2 x float> undef, float %1771, i64 0
  %1773 = tail call fast float @air.fast_cos.f32(float %1770) #5
  %1774 = insertelement <2 x float> %1772, float %1773, i64 1
  %1775 = insertelement <2 x float> undef, float %43, i64 0
  %1776 = fadd fast float %45, -5.000000e-01
  %1777 = insertelement <2 x float> %1775, float %1776, i64 1
  %1778 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1779 = load <4 x float>, ptr addrspace(2) %1778, align 16, !alias.scope !25, !noalias !28
  %1780 = extractelement <4 x float> %1779, i64 1
  %1781 = fmul fast float %1780, %37
  %1782 = fmul fast float %38, f0xBF666666
  %1783 = fadd fast float %1781, %1782
  %1784 = tail call fast float @air.dot.v2f32(<2 x float> %1777, <2 x float> %1774) #5
  %1785 = fmul fast float %1784, 1.500000e+00
  %1786 = fadd fast float %1783, %1785
  %1787 = fmul fast float %37, 8.000000e+00
  %1788 = fmul fast float %38, 5.000000e-01
  %1789 = fadd fast float %1787, %1788
  %1790 = tail call fast float @air.fast_sin.f32(float %1789) #5
  %1791 = extractelement <4 x float> %1779, i64 3
  %1792 = fmul fast float %1791, 2.500000e-01
  %1793 = fmul fast float %1792, %1790
  %1794 = fadd fast float %1786, %1793
  %1795 = extractelement <4 x float> %1779, i64 2
  %1796 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1794, float noundef %1795) #14
  %1797 = fadd fast float %1794, %1791
  %1798 = fmul fast float %1795, 7.200000e-01
  %1799 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1797, float noundef %1798) #14
  %1800 = fmul fast float %1791, 2.000000e+00
  %1801 = fadd fast float %1794, %1800
  %1802 = fmul fast float %1795, 5.200000e-01
  %1803 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1801, float noundef %1802) #14
  %1804 = extractelement <4 x float> %1766, i64 0
  %1805 = fmul fast float %1804, 4.500000e-01
  %1806 = fsub fast float 1.000000e+00, %1805
  %1807 = fmul fast float %1799, %1806
  %1808 = fadd fast float %1807, %1796
  %1809 = fmul fast float %1804, 8.000000e-01
  %1810 = fsub fast float 1.000000e+00, %1809
  %1811 = fmul fast float %1803, %1810
  %1812 = fadd fast float %1808, %1811
  %1813 = extractelement <4 x float> %1766, i64 1
  %1814 = fmul fast float %37, 1.800000e-01
  %1815 = fmul fast float %38, 2.500000e-02
  %1816 = fadd fast float %1814, %1815
  %1817 = fadd fast float %1816, %1813
  %1818 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1817, float noundef 7.800000e-01, float noundef 1.000000e+00) #14
  %1819 = insertelement <3 x float> poison, float %1812, i64 0
  %1820 = shufflevector <3 x float> %1819, <3 x float> poison, <3 x i32> zeroinitializer
  %1821 = fmul fast <3 x float> %1818, splat (float 7.800000e-01)
  %1822 = fmul fast <3 x float> %1821, %1820
  %1823 = insertelement <3 x float> poison, float %1796, i64 0
  %1824 = shufflevector <3 x float> %1823, <3 x float> poison, <3 x i32> zeroinitializer
  %1825 = fmul fast <3 x float> %1824, <float 1.260000e-01, float 1.800000e-01, float 1.746000e-01>
  %1826 = fadd fast <3 x float> %1825, <float 6.000000e-03, float 1.800000e-02, float 2.600000e-02>
  %1827 = fadd fast <3 x float> %1826, %1822
  %1828 = fmul fast <3 x float> %1827, splat (float 1.100000e+00)
  br label %2883

1829:                                             ; preds = %137
  %1830 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1831 = load <4 x float>, ptr addrspace(2) %1830, align 16, !alias.scope !25, !noalias !28
  %1832 = extractelement <4 x float> %1831, i64 1
  %1833 = fmul fast float %1832, %37
  %1834 = fmul fast float %38, 8.500000e-01
  %1835 = tail call fast float @air.fast_sin.f32(float %1834) #5
  %1836 = extractelement <4 x float> %1831, i64 3
  %1837 = fmul fast float %1836, 8.000000e-01
  %1838 = fmul fast float %1837, %1835
  %1839 = fadd fast float %1838, %1833
  %1840 = tail call fast float @air.fast_floor.f32(float %1839) #5
  %1841 = extractelement <4 x float> %1831, i64 2
  %1842 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1839, float noundef %1841) #14
  %1843 = fmul fast float %38, 2.400000e+00
  %1844 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1845 = load <4 x float>, ptr addrspace(2) %1844, align 16, !alias.scope !25, !noalias !28
  %1846 = extractelement <4 x float> %1845, i64 0
  %1847 = fmul fast float %1846, %1840
  %1848 = fsub fast float %1843, %1847
  %1849 = tail call fast float @air.fast_sin.f32(float %1848) #5
  %1850 = fmul fast float %1849, f0x3FE49249
  %1851 = fadd fast float %1850, f0x3E924926
  %1852 = tail call fast float @air.fast_clamp.f32(float %1851, float 0.000000e+00, float 1.000000e+00) #5
  %1853 = fmul fast float %1852, %1852
  %1854 = fmul fast float %1852, 2.000000e+00
  %1855 = fsub fast float 3.000000e+00, %1854
  %1856 = fmul fast float %1853, %1855
  %1857 = extractelement <4 x float> %1845, i64 1
  %1858 = fmul fast float %1840, 5.500000e-02
  %1859 = fadd fast float %1857, %1858
  %1860 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1859, float noundef 7.800000e-01, float noundef 1.000000e+00) #14
  %1861 = fsub fast float 1.000000e+00, %1856
  %1862 = extractelement <4 x float> %1845, i64 2
  %1863 = fmul fast float %1861, %1862
  %1864 = fmul fast float %1863, 7.000000e-02
  %1865 = fmul fast float %1856, 4.200000e-01
  %1866 = fadd fast float %1864, %1865
  %1867 = fmul fast float %1863, 4.200000e-01
  %1868 = fmul fast float %1856, 3.400000e-01
  %1869 = fadd fast float %1868, 4.200000e-01
  %1870 = fmul fast float %1869, %1856
  %1871 = fadd fast float %1867, %1870
  %1872 = fmul fast float %1871, %1842
  %1873 = fadd fast float %1866, %1872
  %1874 = insertelement <3 x float> poison, float %1873, i64 0
  %1875 = shufflevector <3 x float> %1874, <3 x float> poison, <3 x i32> zeroinitializer
  %1876 = fmul fast <3 x float> %1875, %1860
  %1877 = insertelement <3 x float> poison, float %1842, i64 0
  %1878 = shufflevector <3 x float> %1877, <3 x float> poison, <3 x i32> zeroinitializer
  %1879 = insertelement <3 x float> poison, float %1856, i64 0
  %1880 = shufflevector <3 x float> %1879, <3 x float> poison, <3 x i32> zeroinitializer
  %1881 = fmul fast <3 x float> %1878, <float 1.700000e-01, float 1.560000e-01, float 2.000000e-01>
  %1882 = fmul fast <3 x float> %1881, %1880
  %1883 = fadd fast <3 x float> %1876, %1882
  %1884 = fmul fast <3 x float> %1883, splat (float 1.100000e+00)
  br label %2883

1885:                                             ; preds = %137
  %1886 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1887 = load <4 x float>, ptr addrspace(2) %1886, align 16, !alias.scope !25, !noalias !28
  %1888 = extractelement <4 x float> %1887, i64 0
  %1889 = fmul fast float %1888, f0x3C23D70A
  %1890 = tail call fast float @air.fast_fract.f32(float %1889) #5
  %1891 = fmul fast float %1890, f0x40C90FDB
  %1892 = tail call fast float @air.fast_sin.f32(float %1891) #5
  %1893 = insertelement <2 x float> undef, float %1892, i64 0
  %1894 = tail call fast float @air.fast_cos.f32(float %1891) #5
  %1895 = insertelement <2 x float> %1893, float %1894, i64 1
  %1896 = insertelement <2 x float> undef, float %43, i64 0
  %1897 = fadd fast float %45, -5.000000e-01
  %1898 = insertelement <2 x float> %1896, float %1897, i64 1
  %1899 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1900 = load <4 x float>, ptr addrspace(2) %1899, align 16, !alias.scope !25, !noalias !28
  %1901 = extractelement <4 x float> %1900, i64 1
  %1902 = fmul fast float %1901, %37
  %1903 = tail call fast float @air.dot.v2f32(<2 x float> %1898, <2 x float> %1895) #5
  %1904 = fmul fast float %1903, 1.500000e+00
  %1905 = fadd fast float %1902, %1904
  %1906 = fsub fast float %1905, %38
  %1907 = extractelement <4 x float> %1900, i64 2
  %1908 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1906, float noundef %1907) #14
  %1909 = extractelement <4 x float> %1900, i64 3
  %1910 = fmul fast float %1909, %38
  %1911 = fadd fast float %1905, %1910
  %1912 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1911, float noundef %1907) #14
  %1913 = fmul fast float %1908, 4.000000e-01
  %1914 = fmul fast float %1913, %1912
  %1915 = extractelement <4 x float> %1887, i64 1
  %1916 = extractelement <4 x float> %1887, i64 2
  %1917 = fmul fast float %1916, %38
  %1918 = fadd fast float %1917, %1915
  %1919 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1918, float noundef f0x3F570A3D, float noundef 1.000000e+00) #14
  %1920 = fadd fast float %1918, 4.800000e-01
  %1921 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1920, float noundef f0x3F570A3D, float noundef 1.000000e+00) #14
  %1922 = insertelement <3 x float> poison, float %1908, i64 0
  %1923 = shufflevector <3 x float> %1922, <3 x float> poison, <3 x i32> zeroinitializer
  %1924 = fmul fast <3 x float> %1919, %1923
  %1925 = insertelement <3 x float> poison, float %1912, i64 0
  %1926 = shufflevector <3 x float> %1925, <3 x float> poison, <3 x i32> zeroinitializer
  %1927 = fmul fast <3 x float> %1921, %1926
  %1928 = insertelement <3 x float> poison, float %1914, i64 0
  %1929 = fmul fast <3 x float> %1928, <float 7.200000e-01, float poison, float poison>
  %1930 = shufflevector <3 x float> %1929, <3 x float> poison, <3 x i32> zeroinitializer
  %1931 = fadd fast <3 x float> %1927, %1924
  %1932 = fmul fast <3 x float> %1931, splat (float 5.800000e-01)
  %1933 = fadd fast <3 x float> %1930, <float 8.000000e-03, float 4.000000e-03, float 2.000000e-02>
  %1934 = fadd fast <3 x float> %1933, %1932
  br label %2883

1935:                                             ; preds = %137
  %1936 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %1937 = tail call fast float @air.dot.v2f32(<2 x float> %1936, <2 x float> %1936) #5
  %1938 = tail call fast float @air.fast_sqrt.f32(float %1937) #5
  %1939 = tail call fast float @air.fast_atan2.f32(float %46, float %43) #5
  %1940 = fmul fast float %1939, f0x3E22F983
  %1941 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1942 = load <4 x float>, ptr addrspace(2) %1941, align 16, !alias.scope !25, !noalias !28
  %1943 = extractelement <4 x float> %1942, i64 1
  %1944 = fmul fast float %1943, %37
  %1945 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %1946 = load <4 x float>, ptr addrspace(2) %1945, align 16, !alias.scope !25, !noalias !28
  %1947 = extractelement <4 x float> %1946, i64 0
  %1948 = fmul fast float %1940, %1947
  %1949 = extractelement <4 x float> %1942, i64 3
  %1950 = fmul fast float %1949, %1938
  %1951 = fsub fast float %1950, %38
  %1952 = fmul fast float %1951, 8.000000e-01
  %1953 = fadd fast float %1948, %1944
  %1954 = fadd fast float %1953, %1952
  %1955 = extractelement <4 x float> %1942, i64 2
  %1956 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1954, float noundef %1955) #14
  %1957 = fadd fast float %1954, 2.400000e-01
  %1958 = fmul fast float %1955, 5.500000e-01
  %1959 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %1957, float noundef %1958) #14
  %1960 = extractelement <4 x float> %1946, i64 1
  %1961 = fmul fast float %1939, f0x3CEAAEFB
  %1962 = fmul fast float %37, 8.000000e-02
  %1963 = extractelement <4 x float> %1946, i64 2
  %1964 = fmul fast float %1963, %38
  %1965 = fadd fast float %1961, %1962
  %1966 = fadd fast float %1965, %1960
  %1967 = fadd fast float %1966, %1964
  %1968 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1967, float noundef f0x3F51EB85, float noundef 1.000000e+00) #14
  %1969 = fadd fast float %1967, 1.200000e-01
  %1970 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1969, float noundef 3.800000e-01, float noundef 1.000000e+00) #14
  %1971 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %1967, float noundef 8.000000e-01, float noundef 1.800000e-02) #14
  %1972 = fmul fast float %1956, f0x3F570A3D
  %1973 = fmul fast float %1959, 2.600000e-01
  %1974 = fadd fast float %1973, %1972
  %1975 = insertelement <3 x float> poison, float %1974, i64 0
  %1976 = shufflevector <3 x float> %1975, <3 x float> poison, <3 x i32> zeroinitializer
  %1977 = fmul fast <3 x float> %1976, %1968
  %1978 = insertelement <3 x float> poison, float %1956, i64 0
  %1979 = fmul fast <3 x float> %1978, <float 2.300000e-01, float poison, float poison>
  %1980 = shufflevector <3 x float> %1979, <3 x float> poison, <3 x i32> zeroinitializer
  %1981 = fmul fast <3 x float> %1980, %1970
  %1982 = fadd fast <3 x float> %1981, %1971
  %1983 = fadd fast <3 x float> %1982, %1977
  br label %2883

1984:                                             ; preds = %137
  %1985 = fmul fast float %43, 1.100000e+01
  %1986 = fmul fast float %37, 1.500000e+01
  %1987 = fmul fast float %38, 8.000000e-01
  %1988 = fadd fast float %1985, %1987
  %1989 = fadd fast float %1988, %1986
  %1990 = tail call fast float @air.fast_sin.f32(float %1989) #5
  %1991 = fmul fast float %46, 1.200000e+01
  %1992 = fmul fast float %38, -6.000000e-01
  %1993 = fmul fast float %37, -1.100000e+01
  %1994 = fadd fast float %1991, %1992
  %1995 = fadd fast float %1994, %1993
  %1996 = tail call fast float @air.fast_sin.f32(float %1995) #5
  %1997 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %1998 = load <4 x float>, ptr addrspace(2) %1997, align 16, !alias.scope !25, !noalias !28
  %1999 = extractelement <4 x float> %1998, i64 3
  %2000 = fmul fast float %1990, 3.500000e-01
  %2001 = fmul fast float %2000, %1996
  %2002 = fmul fast float %2001, %1999
  %2003 = extractelement <4 x float> %1998, i64 1
  %2004 = fmul fast float %2003, %37
  %2005 = fmul fast float %38, f0x3F666666
  %2006 = fsub fast float %2002, %2005
  %2007 = fadd fast float %2006, %2004
  %2008 = extractelement <4 x float> %1998, i64 2
  %2009 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2007, float noundef %2008) #14
  %2010 = fmul fast float %37, 2.200000e+01
  %2011 = fmul fast float %38, 3.000000e+00
  %2012 = fadd fast float %2010, %2011
  %2013 = tail call fast float @air.fast_sin.f32(float %2012) #5
  %2014 = fmul fast float %1999, 1.600000e-01
  %2015 = fmul fast float %2014, %2013
  %2016 = fadd fast float %2007, %2015
  %2017 = fmul fast float %2008, 4.500000e-01
  %2018 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2016, float noundef %2017) #14
  %2019 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2020 = load <4 x float>, ptr addrspace(2) %2019, align 16, !alias.scope !25, !noalias !28
  %2021 = extractelement <4 x float> %2020, i64 0
  %2022 = fmul fast float %2007, 5.000000e-01
  %2023 = fmul fast float %38, 7.000000e-02
  %2024 = fadd fast float %2022, %2023
  %2025 = tail call fast float @air.fast_fract.f32(float %2024) #5
  %2026 = fcmp fast oge float %2025, %2021
  %2027 = tail call fast float @air.convert.f.f32.u.i1(i1 %2026) #5
  %2028 = extractelement <4 x float> %2020, i64 1
  %2029 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2028, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2030 = fadd fast float %2028, 4.800000e-01
  %2031 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2030, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2032 = insertelement <3 x float> poison, float %2027, i64 0
  %2033 = shufflevector <3 x float> %2032, <3 x float> poison, <3 x i32> zeroinitializer
  %2034 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %2029, <3 x float> %2031, <3 x float> %2033) #5
  %2035 = insertelement <3 x float> poison, float %2009, i64 0
  %2036 = fmul fast <3 x float> %2035, <float 7.200000e-01, float poison, float poison>
  %2037 = shufflevector <3 x float> %2036, <3 x float> poison, <3 x i32> zeroinitializer
  %2038 = fmul fast <3 x float> %2037, %2034
  %2039 = insertelement <3 x float> poison, float %2018, i64 0
  %2040 = shufflevector <3 x float> %2039, <3 x float> poison, <3 x i32> zeroinitializer
  %2041 = fmul fast <3 x float> %2040, <float 1.800000e-01, float f0x3E1E83E5, float 1.800000e-01>
  %2042 = fadd fast <3 x float> %2041, <float 1.200000e-02, float 5.000000e-03, float 2.000000e-02>
  %2043 = fadd fast <3 x float> %2042, %2038
  %2044 = shufflevector <4 x float> %2020, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %2045 = fmul fast <3 x float> %2043, %2044
  br label %2883

2046:                                             ; preds = %137
  %2047 = fmul fast float %38, 1.800000e-01
  %2048 = tail call fast float @air.fast_fract.f32(float %2047) #5
  %2049 = fsub fast float %37, %2048
  %2050 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2051 = load <4 x float>, ptr addrspace(2) %2050, align 16, !alias.scope !25, !noalias !28
  %2052 = extractelement <4 x float> %2051, i64 1
  %2053 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2049, float noundef %2052) #14
  %2054 = fsub fast float 1.000000e+00, %37
  %2055 = fadd fast float %2054, %2048
  %2056 = tail call fast float @air.fast_fract.f32(float %2055) #5
  %2057 = extractelement <4 x float> %2051, i64 2
  %2058 = fmul fast float %2056, -3.400000e+00
  %2059 = fdiv fast float %2058, %2057
  %2060 = tail call fast float @air.fast_exp.f32(float %2059) #5
  %2061 = extractelement <4 x float> %2051, i64 3
  %2062 = fmul fast float %2061, %37
  %2063 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2062, float noundef 4.500000e-02) #14
  %2064 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2065 = load <4 x float>, ptr addrspace(2) %2064, align 16, !alias.scope !25, !noalias !28
  %2066 = extractelement <4 x float> %2065, i64 0
  %2067 = fmul fast float %2066, %37
  %2068 = fmul fast float %38, 2.500000e-02
  %2069 = fadd fast float %2067, %2068
  %2070 = extractelement <4 x float> %2065, i64 1
  %2071 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2069, float noundef %2070, float noundef 1.000000e+00) #14
  %2072 = extractelement <4 x float> %2065, i64 2
  %2073 = fmul fast float %2072, 1.800000e-02
  %2074 = fmul fast float %2063, 4.400000e-01
  %2075 = fmul fast float %2060, 4.800000e-01
  %2076 = fadd fast float %2074, %2075
  %2077 = fadd fast float %2076, %2073
  %2078 = insertelement <3 x float> poison, float %2077, i64 0
  %2079 = shufflevector <3 x float> %2078, <3 x float> poison, <3 x i32> zeroinitializer
  %2080 = fmul fast <3 x float> %2079, %2071
  %2081 = insertelement <3 x float> poison, float %2053, i64 0
  %2082 = shufflevector <3 x float> %2081, <3 x float> poison, <3 x i32> zeroinitializer
  %2083 = fmul fast <3 x float> %2082, <float f0x3F666666, float f0x3F5AE147, float f0x3F4F5C28>
  %2084 = fadd fast <3 x float> %2080, %2083
  br label %2883

2085:                                             ; preds = %137
  %2086 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2087 = load <4 x float>, ptr addrspace(2) %2086, align 16, !alias.scope !25, !noalias !28
  %2088 = extractelement <4 x float> %2087, i64 2
  %2089 = fmul fast float %2088, f0x3C23D70A
  %2090 = tail call fast float @air.fast_fract.f32(float %2089) #5
  %2091 = fmul fast float %2090, f0x40C90FDB
  %2092 = tail call fast float @air.fast_sin.f32(float %2091) #5
  %2093 = insertelement <2 x float> undef, float %2092, i64 0
  %2094 = tail call fast float @air.fast_cos.f32(float %2091) #5
  %2095 = insertelement <2 x float> %2093, float %2094, i64 1
  %2096 = insertelement <2 x float> undef, float %43, i64 0
  %2097 = fadd fast float %45, -5.000000e-01
  %2098 = insertelement <2 x float> %2096, float %2097, i64 1
  %2099 = tail call fast float @air.dot.v2f32(<2 x float> %2098, <2 x float> %2095) #5
  %2100 = fmul fast float %2099, f0x3F733333
  %2101 = fadd fast float %2100, %37
  %2102 = fmul fast float %38, 1.500000e-01
  %2103 = tail call fast float @air.fast_fract.f32(float %2102) #5
  %2104 = fsub fast float %2101, %2103
  %2105 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2106 = load <4 x float>, ptr addrspace(2) %2105, align 16, !alias.scope !25, !noalias !28
  %2107 = extractelement <4 x float> %2106, i64 1
  %2108 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2104, float noundef %2107) #14
  %2109 = fadd fast float %2103, 1.000000e+00
  %2110 = fsub fast float %2109, %2101
  %2111 = tail call fast float @air.fast_fract.f32(float %2110) #5
  %2112 = extractelement <4 x float> %2106, i64 3
  %2113 = fmul fast float %2111, -2.600000e+00
  %2114 = fdiv fast float %2113, %2112
  %2115 = tail call fast float @air.fast_exp.f32(float %2114) #5
  %2116 = fadd fast float %2112, -2.000000e-02
  %2117 = fmul fast float %2116, f0x40055556
  %2118 = tail call fast float @air.fast_clamp.f32(float %2117, float 0.000000e+00, float 1.000000e+00) #5
  %2119 = tail call fast float @air.fast_pow.f32(float %2118, float 6.200000e-01) #5
  %2120 = extractelement <4 x float> %2106, i64 2
  %2121 = fmul fast float %2120, %37
  %2122 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2121, float noundef 4.000000e-02) #14
  %2123 = extractelement <4 x float> %2087, i64 0
  %2124 = fadd fast float %2123, -4.000000e-02
  %2125 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2124, float noundef f0x3F75C28F, float noundef f0x3F333333) #14
  %2126 = fadd fast float %2123, 5.500000e-02
  %2127 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2126, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2128 = fadd fast float %2123, 6.500000e-02
  %2129 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2128, float noundef 2.500000e-01, float noundef 1.000000e+00) #14
  %2130 = insertelement <3 x float> poison, float %2122, i64 0
  %2131 = shufflevector <3 x float> %2130, <3 x float> poison, <3 x i32> zeroinitializer
  %2132 = shufflevector <4 x float> %2087, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %2133 = fmul fast <3 x float> %2132, splat (float 4.000000e-01)
  %2134 = fmul fast <3 x float> %2133, %2125
  %2135 = fmul fast <3 x float> %2134, %2131
  %2136 = fmul fast float %2115, f0x3F666666
  %2137 = fmul fast float %2136, %2119
  %2138 = fmul fast float %2108, 9.200000e-01
  %2139 = fadd fast float %2137, %2138
  %2140 = insertelement <3 x float> poison, float %2139, i64 0
  %2141 = shufflevector <3 x float> %2140, <3 x float> poison, <3 x i32> zeroinitializer
  %2142 = fmul fast <3 x float> %2141, %2127
  %2143 = fadd fast <3 x float> %2135, %2142
  %2144 = tail call fast float @air.fast_pow.f32(float %2108, float 3.000000e+00) #5
  %2145 = insertelement <3 x float> poison, float %2144, i64 0
  %2146 = shufflevector <3 x float> %2145, <3 x float> poison, <3 x i32> zeroinitializer
  %2147 = fmul fast <3 x float> %2129, splat (float 3.000000e-01)
  %2148 = fmul fast <3 x float> %2147, %2146
  %2149 = fadd fast <3 x float> %2143, %2148
  br label %2883

2150:                                             ; preds = %137
  %2151 = fmul fast float %38, -1.600000e-01
  %2152 = tail call fast float @air.fast_fract.f32(float %2151) #5
  %2153 = fsub fast float %37, %2152
  %2154 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2155 = load <4 x float>, ptr addrspace(2) %2154, align 16, !alias.scope !25, !noalias !28
  %2156 = extractelement <4 x float> %2155, i64 1
  %2157 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2153, float noundef %2156) #14
  %2158 = fadd fast float %2153, 1.000000e+00
  %2159 = tail call fast float @air.fast_fract.f32(float %2158) #5
  %2160 = extractelement <4 x float> %2155, i64 3
  %2161 = fmul fast float %2159, -3.000000e+00
  %2162 = fdiv fast float %2161, %2160
  %2163 = tail call fast float @air.fast_exp.f32(float %2162) #5
  %2164 = extractelement <4 x float> %2155, i64 2
  %2165 = fmul fast float %2164, %37
  %2166 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2165, float noundef 3.500000e-02) #14
  %2167 = fmul fast float %2165, 5.000000e-01
  %2168 = fmul fast float %38, 5.000000e-02
  %2169 = fsub fast float %2167, %2168
  %2170 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2169, float noundef 1.800000e-02) #14
  %2171 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2172 = load <4 x float>, ptr addrspace(2) %2171, align 16, !alias.scope !25, !noalias !28
  %2173 = extractelement <4 x float> %2172, i64 1
  %2174 = fmul fast float %37, 9.000000e-02
  %2175 = fadd fast float %2173, %2174
  %2176 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2175, float noundef 6.500000e-01, float noundef 1.000000e+00) #14
  %2177 = extractelement <4 x float> %2172, i64 2
  %2178 = fmul fast float %2177, 1.200000e-02
  %2179 = fmul fast float %2166, 3.500000e-01
  %2180 = fmul fast float %2163, 3.200000e-01
  %2181 = fadd fast float %2179, %2180
  %2182 = fadd fast float %2181, %2178
  %2183 = insertelement <3 x float> poison, float %2182, i64 0
  %2184 = shufflevector <3 x float> %2183, <3 x float> poison, <3 x i32> zeroinitializer
  %2185 = fmul fast <3 x float> %2184, %2176
  %2186 = insertelement <3 x float> poison, float %2157, i64 0
  %2187 = shufflevector <3 x float> %2186, <3 x float> poison, <3 x i32> zeroinitializer
  %2188 = fmul fast <3 x float> %2187, <float 6.700000e-01, float 9.300000e-01, float 1.000000e+00>
  %2189 = insertelement <3 x float> poison, float %2170, i64 0
  %2190 = insertelement <3 x float> poison, float %2166, i64 0
  %2191 = fmul fast <3 x float> %2189, %2190
  %2192 = shufflevector <3 x float> %2191, <3 x float> poison, <3 x i32> zeroinitializer
  %2193 = shufflevector <4 x float> %2172, <4 x float> undef, <3 x i32> zeroinitializer
  %2194 = fmul fast <3 x float> %2193, splat (float 3.600000e-01)
  %2195 = fmul fast <3 x float> %2194, %2192
  %2196 = fadd fast <3 x float> %2195, %2188
  %2197 = fadd fast <3 x float> %2196, %2185
  br label %2883

2198:                                             ; preds = %137
  %2199 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2200 = load <4 x float>, ptr addrspace(2) %2199, align 16, !alias.scope !25, !noalias !28
  %2201 = extractelement <4 x float> %2200, i64 2
  %2202 = fmul fast float %2201, %37
  %2203 = fmul fast float %38, 1.800000e-01
  %2204 = fsub fast float %2202, %2203
  %2205 = extractelement <4 x float> %2200, i64 1
  %2206 = fmul fast float %2205, %2201
  %2207 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2204, float noundef %2206) #14
  %2208 = fsub fast float 1.000000e+00, %2204
  %2209 = tail call fast float @air.fast_fract.f32(float %2208) #5
  %2210 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2211 = load <4 x float>, ptr addrspace(2) %2210, align 16, !alias.scope !25, !noalias !28
  %2212 = extractelement <4 x float> %2211, i64 0
  %2213 = fmul fast float %2209, -2.400000e+00
  %2214 = fdiv fast float %2213, %2212
  %2215 = tail call fast float @air.fast_exp.f32(float %2214) #5
  %2216 = extractelement <4 x float> %2200, i64 3
  %2217 = fmul fast float %2216, %37
  %2218 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2217, float noundef 4.000000e-02) #14
  %2219 = extractelement <4 x float> %2211, i64 1
  %2220 = tail call fast float @air.fast_floor.f32(float %2202) #5
  %2221 = fmul fast float %2220, 7.500000e-02
  %2222 = fadd fast float %2221, %2219
  %2223 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2222, float noundef 7.800000e-01, float noundef 1.000000e+00) #14
  %2224 = extractelement <4 x float> %2211, i64 2
  %2225 = fmul fast float %2224, 1.400000e-02
  %2226 = fadd fast float %2218, %2215
  %2227 = fmul fast float %2226, 3.400000e-01
  %2228 = fadd fast float %2227, %2225
  %2229 = insertelement <3 x float> poison, float %2228, i64 0
  %2230 = shufflevector <3 x float> %2229, <3 x float> poison, <3 x i32> zeroinitializer
  %2231 = fmul fast <3 x float> %2230, %2223
  %2232 = insertelement <3 x float> poison, float %2207, i64 0
  %2233 = shufflevector <3 x float> %2232, <3 x float> poison, <3 x i32> zeroinitializer
  %2234 = fmul fast <3 x float> %2233, <float 5.976000e-01, float f0x3F547AE1, float 8.051000e-01>
  %2235 = fadd fast <3 x float> %2231, %2234
  br label %2883

2236:                                             ; preds = %137
  %2237 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2238 = load <4 x float>, ptr addrspace(2) %2237, align 16, !alias.scope !25, !noalias !28
  %2239 = extractelement <4 x float> %2238, i64 1
  %2240 = fmul fast float %2239, %37
  %2241 = tail call fast float @air.fast_fract.f32(float %2240) #5
  %2242 = tail call fast float @air.fwidth.f32(float %2240) #17
  %2243 = fadd fast float %2242, -4.000000e-01
  %2244 = fmul fast float %2243, f0x3F8E38E4
  %2245 = tail call fast float @air.fast_clamp.f32(float %2244, float 0.000000e+00, float 1.000000e+00) #5
  %2246 = fmul fast float %2245, %2245
  %2247 = fmul fast float %2245, 2.000000e+00
  %2248 = fsub fast float 3.000000e+00, %2247
  %2249 = fmul fast float %2246, %2248
  %2250 = fsub fast float 1.000000e+00, %2249
  %2251 = fadd fast float %2241, -1.700000e-01
  %2252 = fmul fast float %2251, f0x40C90FDB
  %2253 = tail call fast float @air.fast_cos.f32(float %2252) #5
  %2254 = fmul fast float %2253, 5.000000e-01
  %2255 = fadd fast float %2254, 5.000000e-01
  %2256 = tail call fast float @air.mix.f32(float 5.000000e-01, float %2255, float %2250) #5
  %2257 = extractelement <4 x float> %2238, i64 2
  %2258 = fmul fast float %2257, 3.000000e+00
  %2259 = fadd fast float %2258, 1.800000e-01
  %2260 = tail call fast float @air.fwidth.f32(float %2240) #17
  %2261 = fmul fast float %2260, 5.000000e-01
  %2262 = tail call fast float @air.fast_fmax.f32(float %2259, float %2261) #5
  %2263 = fmul fast float %2241, f0x40490FDB
  %2264 = tail call fast float @air.fast_sin.f32(float %2263) #5
  %2265 = fdiv fast float %2264, %2262
  %2266 = tail call fast float @air.fast_pow.f32(float %2265, float 2.000000e+00) #5
  %2267 = fneg fast float %2266
  %2268 = tail call fast float @air.fast_exp.f32(float %2267) #5
  %2269 = fmul fast float %2268, %2250
  %2270 = fmul fast float %38, 1.400000e-01
  %2271 = tail call fast float @air.fast_fract.f32(float %2270) #5
  %2272 = fadd fast float %37, 5.000000e-01
  %2273 = fsub fast float %2272, %2271
  %2274 = tail call fast float @air.fast_fract.f32(float %2273) #5
  %2275 = fadd fast float %2274, -5.000000e-01
  %2276 = tail call fast float @air.fast_fabs.f32(float %2275) #5
  %2277 = extractelement <4 x float> %2238, i64 3
  %2278 = fdiv fast float %2276, %2277
  %2279 = tail call fast float @air.fast_pow.f32(float %2278, float 2.000000e+00) #5
  %2280 = fneg fast float %2279
  %2281 = tail call fast float @air.fast_exp.f32(float %2280) #5
  %2282 = fmul fast float %2277, 2.000000e+00
  %2283 = tail call fast float @air.fast_fmax.f32(float 2.000000e-01, float %2282) #5
  %2284 = fdiv fast float %2276, %2283
  %2285 = tail call fast float @air.fast_pow.f32(float %2284, float 2.000000e+00) #5
  %2286 = fneg fast float %2285
  %2287 = tail call fast float @air.fast_exp.f32(float %2286) #5
  %2288 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2289 = load <4 x float>, ptr addrspace(2) %2288, align 16, !alias.scope !25, !noalias !28
  %2290 = extractelement <4 x float> %2289, i64 1
  %2291 = extractelement <4 x float> %2289, i64 0
  %2292 = fmul fast float %2240, 7.000000e-02
  %2293 = fmul fast float %2292, %2291
  %2294 = fadd fast float %2293, %2290
  %2295 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2294, float noundef 7.800000e-01, float noundef 1.000000e+00) #14
  %2296 = fadd fast float %2294, 2.500000e-02
  %2297 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2296, float noundef 3.500000e-01, float noundef 1.000000e+00) #14
  %2298 = extractelement <4 x float> %2289, i64 2
  %2299 = fmul fast float %2298, 2.500000e-02
  %2300 = fmul fast float %2256, 3.400000e-01
  %2301 = fmul fast float %2287, 1.500000e-01
  %2302 = fadd fast float %2300, 1.600000e-01
  %2303 = fadd fast float %2302, %2301
  %2304 = fadd fast float %2303, %2299
  %2305 = insertelement <3 x float> poison, float %2304, i64 0
  %2306 = shufflevector <3 x float> %2305, <3 x float> poison, <3 x i32> zeroinitializer
  %2307 = fmul fast <3 x float> %2306, %2295
  %2308 = fmul fast float %2287, 7.000000e-02
  %2309 = fadd fast float %2308, 9.000000e-02
  %2310 = fmul fast float %2269, %2309
  %2311 = fmul fast float %2281, 2.200000e-01
  %2312 = fadd fast float %2310, %2311
  %2313 = insertelement <3 x float> poison, float %2312, i64 0
  %2314 = shufflevector <3 x float> %2313, <3 x float> poison, <3 x i32> zeroinitializer
  %2315 = fmul fast <3 x float> %2314, %2297
  %2316 = fadd fast <3 x float> %2307, %2315
  br label %2883

2317:                                             ; preds = %137
  %2318 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2319 = load <4 x float>, ptr addrspace(2) %2318, align 16, !alias.scope !25, !noalias !28
  %2320 = extractelement <4 x float> %2319, i64 0
  %2321 = fmul fast float %2320, f0x3C23D70A
  %2322 = tail call fast float @air.fast_fract.f32(float %2321) #5
  %2323 = fmul fast float %2322, f0x40C90FDB
  %2324 = tail call fast float @air.fast_sin.f32(float %2323) #5
  %2325 = insertelement <2 x float> undef, float %2324, i64 0
  %2326 = tail call fast float @air.fast_cos.f32(float %2323) #5
  %2327 = insertelement <2 x float> %2325, float %2326, i64 1
  %2328 = insertelement <2 x float> undef, float %43, i64 0
  %2329 = fadd fast float %45, -5.000000e-01
  %2330 = insertelement <2 x float> %2328, float %2329, i64 1
  %2331 = tail call fast float @air.dot.v2f32(<2 x float> %2330, <2 x float> %2327) #5
  %2332 = fmul fast float %2331, f0x3F733333
  %2333 = fadd fast float %2332, %37
  %2334 = fmul fast float %38, 1.500000e-01
  %2335 = tail call fast float @air.fast_fract.f32(float %2334) #5
  %2336 = fmul fast float %38, 1.200000e-01
  %2337 = fsub fast float 6.500000e-01, %2336
  %2338 = tail call fast float @air.fast_fract.f32(float %2337) #5
  %2339 = fsub fast float %2333, %2335
  %2340 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2341 = load <4 x float>, ptr addrspace(2) %2340, align 16, !alias.scope !25, !noalias !28
  %2342 = extractelement <4 x float> %2341, i64 1
  %2343 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2339, float noundef %2342) #14
  %2344 = fsub fast float %2333, %2338
  %2345 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2344, float noundef %2342) #14
  %2346 = fadd fast float %2335, 1.000000e+00
  %2347 = fsub fast float %2346, %2333
  %2348 = tail call fast float @air.fast_fract.f32(float %2347) #5
  %2349 = extractelement <4 x float> %2341, i64 3
  %2350 = fmul fast float %2348, -3.000000e+00
  %2351 = fdiv fast float %2350, %2349
  %2352 = tail call fast float @air.fast_exp.f32(float %2351) #5
  %2353 = fadd fast float %2344, 1.000000e+00
  %2354 = tail call fast float @air.fast_fract.f32(float %2353) #5
  %2355 = fmul fast float %2354, -3.000000e+00
  %2356 = fdiv fast float %2355, %2349
  %2357 = tail call fast float @air.fast_exp.f32(float %2356) #5
  %2358 = fadd fast float %2349, -2.000000e-02
  %2359 = fmul fast float %2358, f0x40055556
  %2360 = tail call fast float @air.fast_clamp.f32(float %2359, float 0.000000e+00, float 1.000000e+00) #5
  %2361 = tail call fast float @air.fast_pow.f32(float %2360, float f0x3F35C28F) #5
  %2362 = extractelement <4 x float> %2341, i64 2
  %2363 = fmul fast float %2362, %2333
  %2364 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2363, float noundef 4.000000e-02) #14
  %2365 = extractelement <4 x float> %2319, i64 1
  %2366 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2365, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2367 = fadd fast float %2365, 4.800000e-01
  %2368 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2367, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2369 = fadd fast <3 x float> %2368, %2366
  %2370 = fmul fast float %2364, 1.200000e-01
  %2371 = fadd fast float %2370, 2.700000e-03
  %2372 = insertelement <3 x float> poison, float %2371, i64 0
  %2373 = shufflevector <3 x float> %2372, <3 x float> poison, <3 x i32> zeroinitializer
  %2374 = shufflevector <4 x float> %2319, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %2375 = fmul fast <3 x float> %2369, %2374
  %2376 = fmul fast <3 x float> %2375, %2373
  %2377 = fmul fast float %2343, 8.000000e-01
  %2378 = fmul fast float %2361, 5.000000e-01
  %2379 = fmul fast float %2378, %2352
  %2380 = fadd fast float %2379, %2377
  %2381 = insertelement <3 x float> poison, float %2380, i64 0
  %2382 = shufflevector <3 x float> %2381, <3 x float> poison, <3 x i32> zeroinitializer
  %2383 = fmul fast <3 x float> %2366, %2382
  %2384 = fmul fast float %2345, 8.000000e-01
  %2385 = fmul fast float %2378, %2357
  %2386 = fadd fast float %2385, %2384
  %2387 = insertelement <3 x float> poison, float %2386, i64 0
  %2388 = shufflevector <3 x float> %2387, <3 x float> poison, <3 x i32> zeroinitializer
  %2389 = fmul fast <3 x float> %2368, %2388
  %2390 = insertelement <3 x float> poison, float %2343, i64 0
  %2391 = insertelement <3 x float> poison, float %2345, i64 0
  %2392 = fmul fast <3 x float> %2390, <float 6.500000e-01, float poison, float poison>
  %2393 = fmul fast <3 x float> %2392, %2391
  %2394 = shufflevector <3 x float> %2393, <3 x float> poison, <3 x i32> zeroinitializer
  %2395 = fadd fast <3 x float> %2383, %2394
  %2396 = fadd fast <3 x float> %2395, %2389
  %2397 = fadd fast <3 x float> %2396, %2376
  br label %2883

2398:                                             ; preds = %137
  %2399 = shufflevector <3 x float> %47, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %2400 = tail call fast float @air.dot.v2f32(<2 x float> %2399, <2 x float> %2399) #5
  %2401 = tail call fast float @air.fast_sqrt.f32(float %2400) #5
  %2402 = fmul fast float %38, 1.700000e-01
  %2403 = tail call fast float @air.fast_fract.f32(float %2402) #5
  %2404 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2405 = load <4 x float>, ptr addrspace(2) %2404, align 16, !alias.scope !25, !noalias !28
  %2406 = extractelement <4 x float> %2405, i64 3
  %2407 = fmul fast float %2406, %2401
  %2408 = fsub fast float %37, %2403
  %2409 = fadd fast float %2408, %2407
  %2410 = extractelement <4 x float> %2405, i64 1
  %2411 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2409, float noundef %2410) #14
  %2412 = fsub fast float 1.000000e+00, %2409
  %2413 = tail call fast float @air.fast_fract.f32(float %2412) #5
  %2414 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2415 = load <4 x float>, ptr addrspace(2) %2414, align 16, !alias.scope !25, !noalias !28
  %2416 = extractelement <4 x float> %2415, i64 0
  %2417 = fmul fast float %2413, -3.000000e+00
  %2418 = fdiv fast float %2417, %2416
  %2419 = tail call fast float @air.fast_exp.f32(float %2418) #5
  %2420 = extractelement <4 x float> %2405, i64 2
  %2421 = fmul fast float %2420, %37
  %2422 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2421, float noundef 4.000000e-02) #14
  %2423 = extractelement <4 x float> %2415, i64 1
  %2424 = fmul fast float %2401, 1.200000e-01
  %2425 = fadd fast float %2423, %2424
  %2426 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2425, float noundef 8.000000e-01, float noundef 1.000000e+00) #14
  %2427 = fmul fast float %2422, 3.800000e-01
  %2428 = fadd fast float %2427, 4.550000e-03
  %2429 = extractelement <4 x float> %2415, i64 2
  %2430 = fmul fast float %2428, %2429
  %2431 = fmul fast float %2419, 3.500000e-01
  %2432 = fadd fast float %2430, %2431
  %2433 = insertelement <3 x float> poison, float %2432, i64 0
  %2434 = shufflevector <3 x float> %2433, <3 x float> poison, <3 x i32> zeroinitializer
  %2435 = fmul fast <3 x float> %2434, %2426
  %2436 = insertelement <3 x float> poison, float %2411, i64 0
  %2437 = shufflevector <3 x float> %2436, <3 x float> poison, <3 x i32> zeroinitializer
  %2438 = fmul fast <3 x float> %2437, <float f0x3F476C8B, float f0x3F51EB85, float 5.084000e-01>
  %2439 = fadd fast <3 x float> %2435, %2438
  br label %2883

2440:                                             ; preds = %137
  %2441 = fmul fast float %38, 8.000000e-02
  %2442 = tail call fast float @air.fast_fract.f32(float %2441) #5
  %2443 = fmul fast float %2442, 2.000000e+00
  %2444 = fadd fast float %2443, -1.000000e+00
  %2445 = tail call fast float @air.fast_fabs.f32(float %2444) #5
  %2446 = fsub fast float 1.000000e+00, %2445
  %2447 = fmul fast float %43, 1.100000e+01
  %2448 = fmul fast float %38, 2.800000e-01
  %2449 = fadd fast float %2447, %2448
  %2450 = tail call fast float @air.fast_sin.f32(float %2449) #5
  %2451 = fmul fast float %46, 9.000000e+00
  %2452 = fmul fast float %38, 2.100000e-01
  %2453 = fsub fast float %2451, %2452
  %2454 = tail call fast float @air.fast_sin.f32(float %2453) #5
  %2455 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2456 = load <4 x float>, ptr addrspace(2) %2455, align 16, !alias.scope !25, !noalias !28
  %2457 = extractelement <4 x float> %2456, i64 3
  %2458 = fmul fast float %2450, 4.500000e-02
  %2459 = fmul fast float %2458, %2454
  %2460 = fmul fast float %2459, %2457
  %2461 = fadd fast float %2460, %2446
  %2462 = extractelement <4 x float> %2456, i64 1
  %2463 = tail call fast float @air.fwidth.f32(float %37) #17
  %2464 = tail call fast float @air.fast_fmax.f32(float %2462, float %2463) #5
  %2465 = fadd fast float %2464, %37
  %2466 = fsub fast float %2465, %2461
  %2467 = fmul fast float %2464, 2.000000e+00
  %2468 = fdiv fast float %2466, %2467
  %2469 = tail call fast float @air.fast_clamp.f32(float %2468, float 0.000000e+00, float 1.000000e+00) #5
  %2470 = fmul fast float %2469, %2469
  %2471 = fmul fast float %2469, 2.000000e+00
  %2472 = fsub fast float 3.000000e+00, %2471
  %2473 = fmul fast float %2470, %2472
  %2474 = fsub fast float %37, %2461
  %2475 = fdiv fast float %2474, %2464
  %2476 = tail call fast float @air.fast_pow.f32(float %2475, float 2.000000e+00) #5
  %2477 = fneg fast float %2476
  %2478 = tail call fast float @air.fast_exp.f32(float %2477) #5
  %2479 = extractelement <4 x float> %2456, i64 2
  %2480 = fmul fast float %2479, %37
  %2481 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2480, float noundef 3.800000e-02) #14
  %2482 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2483 = load <4 x float>, ptr addrspace(2) %2482, align 16, !alias.scope !25, !noalias !28
  %2484 = extractelement <4 x float> %2483, i64 1
  %2485 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2484, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2486 = extractelement <4 x float> %2483, i64 0
  %2487 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2486, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2488 = insertelement <3 x float> poison, float %2473, i64 0
  %2489 = shufflevector <3 x float> %2488, <3 x float> poison, <3 x i32> zeroinitializer
  %2490 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %2485, <3 x float> %2487, <3 x float> %2489) #5
  %2491 = fmul fast float %2481, 4.500000e-01
  %2492 = fadd fast float %2491, 1.800000e-01
  %2493 = insertelement <3 x float> poison, float %2492, i64 0
  %2494 = shufflevector <3 x float> %2493, <3 x float> poison, <3 x i32> zeroinitializer
  %2495 = fmul fast <3 x float> %2490, %2494
  %2496 = extractelement <4 x float> %2483, i64 2
  %2497 = tail call fast float @air.fast_clamp.f32(float %2496, float 0.000000e+00, float 1.000000e+00) #5
  %2498 = insertelement <3 x float> poison, float %2497, i64 0
  %2499 = shufflevector <3 x float> %2498, <3 x float> poison, <3 x i32> zeroinitializer
  %2500 = fmul fast <3 x float> %2495, %2499
  %2501 = insertelement <3 x float> poison, float %2478, i64 0
  %2502 = shufflevector <3 x float> %2501, <3 x float> poison, <3 x i32> zeroinitializer
  %2503 = fmul fast <3 x float> %2502, <float f0x3F666666, float f0x3F4F5C28, float f0x3F666666>
  %2504 = fadd fast <3 x float> %2500, %2503
  br label %2883

2505:                                             ; preds = %137
  %2506 = fmul fast float %43, 2.600000e+00
  %2507 = insertelement <3 x float> undef, float %2506, i64 0
  %2508 = fmul fast float %46, 2.100000e+00
  %2509 = insertelement <3 x float> %2507, float %2508, i64 1
  %2510 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2511 = load <4 x float>, ptr addrspace(2) %2510, align 16, !alias.scope !25, !noalias !28
  %2512 = extractelement <4 x float> %2511, i64 0
  %2513 = fmul fast float %2512, 6.000000e-01
  %2514 = fadd fast float %2513, 1.600000e+00
  %2515 = fmul fast float %2514, %37
  %2516 = insertelement <3 x float> %2509, float %2515, i64 2
  %2517 = fmul fast float %38, 4.500000e-02
  %2518 = insertelement <3 x float> undef, float %2517, i64 0
  %2519 = fmul fast float %38, -8.000000e-02
  %2520 = insertelement <3 x float> %2518, float %2519, i64 1
  %2521 = fmul fast float %38, 3.000000e-02
  %2522 = insertelement <3 x float> %2520, float %2521, i64 2
  %2523 = fadd fast <3 x float> %2516, %2522
  %2524 = tail call fast fastcc float @_ZL9pde_cloudDv3_f(<3 x float> noundef %2523) #14
  %2525 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2526 = load <4 x float>, ptr addrspace(2) %2525, align 16, !alias.scope !25, !noalias !28
  %2527 = extractelement <4 x float> %2526, i64 1
  %2528 = fmul fast float %43, 8.000000e-01
  %2529 = fmul fast float %2528, %2527
  %2530 = fmul fast float %37, 3.200000e+00
  %2531 = fmul fast float %2530, %2512
  %2532 = fadd fast float %2524, -5.000000e-01
  %2533 = extractelement <4 x float> %2526, i64 3
  %2534 = fmul fast float %2532, 1.400000e+00
  %2535 = fmul fast float %2534, %2533
  %2536 = fmul fast float %38, 2.800000e-01
  %2537 = fadd fast float %2531, %2536
  %2538 = fadd fast float %2537, %2529
  %2539 = fadd fast float %2538, %2535
  %2540 = tail call fast float @air.fast_sin.f32(float %2539) #5
  %2541 = fmul fast float %2540, 5.000000e-01
  %2542 = fadd fast float %2541, 5.000000e-01
  %2543 = extractelement <4 x float> %2526, i64 2
  %2544 = fmul fast float %2543, 2.000000e-01
  %2545 = fadd fast float %2544, -2.500000e-01
  %2546 = fadd fast float %2544, 7.500000e-01
  %2547 = fadd fast float %2542, %2545
  %2548 = fadd fast float %2546, %2545
  %2549 = fdiv fast float %2547, %2548
  %2550 = tail call fast float @air.fast_clamp.f32(float %2549, float 0.000000e+00, float 1.000000e+00) #5
  %2551 = fmul fast float %2550, 2.000000e+00
  %2552 = fsub fast float 3.000000e+00, %2551
  %2553 = fmul fast float %2524, 7.800000e-01
  %2554 = fadd fast float %2553, 2.200000e-01
  %2555 = fmul fast float %2550, %2550
  %2556 = fmul fast float %2555, f0x3F333333
  %2557 = fmul fast float %2556, %2552
  %2558 = fadd fast float %2557, 3.000000e-01
  %2559 = fmul fast float %2558, %2554
  %2560 = fmul fast float %38, 6.200000e-01
  %2561 = tail call fast float @air.fast_sin.f32(float %2560) #5
  %2562 = fmul fast float %2561, -5.000000e-01
  %2563 = fadd fast float %37, -5.000000e-01
  %2564 = fadd fast float %2563, %2562
  %2565 = extractelement <4 x float> %2511, i64 1
  %2566 = fdiv fast float %2564, %2565
  %2567 = tail call fast float @air.fast_pow.f32(float %2566, float 2.000000e+00) #5
  %2568 = fmul fast float %2567, -5.000000e-01
  %2569 = tail call fast float @air.fast_exp.f32(float %2568) #5
  %2570 = fmul fast float %2565, 2.200000e+00
  %2571 = tail call fast float @air.fast_fmax.f32(float %2570, float 1.000000e-01) #5
  %2572 = fdiv fast float %2564, %2571
  %2573 = tail call fast float @air.fast_pow.f32(float %2572, float 2.000000e+00) #5
  %2574 = fmul fast float %2573, -5.000000e-01
  %2575 = tail call fast float @air.fast_exp.f32(float %2574) #5
  %2576 = extractelement <4 x float> %2511, i64 2
  %2577 = fmul fast float %37, 4.500000e+00
  %2578 = fmul fast float %38, 1.200000e-01
  %2579 = fadd fast float %2577, %2578
  %2580 = tail call fast float @air.fast_sin.f32(float %2579) #5
  %2581 = fmul fast float %2580, 4.000000e-01
  %2582 = fmul fast float %2532, 3.000000e-01
  %2583 = fadd fast float %2582, %2576
  %2584 = fadd fast float %2583, %2581
  %2585 = tail call fast float @air.fast_clamp.f32(float %2584, float 0.000000e+00, float 1.000000e+00) #5
  %2586 = insertelement <3 x float> poison, float %2585, i64 0
  %2587 = shufflevector <3 x float> %2586, <3 x float> poison, <3 x i32> zeroinitializer
  %2588 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 8.000000e-02, float f0x3F733333, float 4.200000e-01>, <3 x float> <float 3.000000e-01, float 1.400000e-01, float 1.000000e+00>, <3 x float> %2587) #5
  %2589 = fmul fast float %2569, 1.900000e+00
  %2590 = fadd fast float %2589, 6.000000e-02
  %2591 = fmul fast float %2559, %2590
  %2592 = fmul fast float %2524, 2.000000e-01
  %2593 = fmul fast float %2592, %2575
  %2594 = fadd fast float %2593, %2591
  %2595 = insertelement <3 x float> poison, float %2594, i64 0
  %2596 = shufflevector <3 x float> %2595, <3 x float> poison, <3 x i32> zeroinitializer
  %2597 = fmul fast <3 x float> %2596, %2588
  %2598 = fadd fast <3 x float> %2597, <float 3.000000e-03, float 4.000000e-03, float 1.700000e-02>
  br label %2883

2599:                                             ; preds = %137
  %2600 = fmul fast float %38, 4.000000e-01
  %2601 = tail call fast float @air.fast_sin.f32(float %2600) #5
  %2602 = fmul fast float %2601, 1.500000e-01
  %2603 = insertelement <3 x float> <float poison, float 1.000000e-01, float 1.000000e+00>, float %2602, i64 0
  %2604 = tail call fast float @air.dot.v3f32(<3 x float> %2603, <3 x float> %2603) #5
  %2605 = tail call fast float @air.fast_rsqrt.f32(float %2604) #5
  %2606 = insertelement <3 x float> poison, float %2605, i64 0
  %2607 = shufflevector <3 x float> %2606, <3 x float> poison, <3 x i32> zeroinitializer
  %2608 = fneg fast <3 x float> %2603
  %2609 = fmul fast <3 x float> %2607, %2608
  %2610 = tail call fast float @air.dot.v3f32(<3 x float> %138, <3 x float> %2609) #5
  %2611 = fmul fast float %2610, 2.000000e+00
  %2612 = insertelement <3 x float> poison, float %2611, i64 0
  %2613 = shufflevector <3 x float> %2612, <3 x float> poison, <3 x i32> <i32 0, i32 0, i32 poison>
  %2614 = fmul fast <3 x float> %2613, %138
  %2615 = fsub fast <3 x float> %2609, %2614
  %2616 = extractelement <3 x float> %2615, i64 1
  %2617 = fmul fast float %2616, 8.000000e+00
  %2618 = extractelement <3 x float> %2615, i64 0
  %2619 = fadd fast float %2618, %37
  %2620 = fmul fast float %2619, 3.000000e+00
  %2621 = fadd fast float %2620, %2617
  %2622 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2623 = load <4 x float>, ptr addrspace(2) %2622, align 16, !alias.scope !25, !noalias !28
  %2624 = extractelement <4 x float> %2623, i64 2
  %2625 = fmul fast float %2621, %2624
  %2626 = fmul fast float %38, 6.000000e-01
  %2627 = fadd fast float %2625, %2626
  %2628 = tail call fast float @air.fast_sin.f32(float %2627) #5
  %2629 = fmul fast float %2628, 5.000000e-01
  %2630 = fadd fast float %2629, 5.000000e-01
  %2631 = extractelement <4 x float> %2623, i64 3
  %2632 = fmul fast float %2631, f0x3CAAAAAB
  %2633 = tail call fast float @air.fast_sqrt.f32(float %2632) #5
  %2634 = fmul fast float %2633, 6.000000e+00
  %2635 = tail call fast float @air.fast_pow.f32(float %2630, float %2634) #5
  %2636 = fmul fast float %38, 4.500000e-01
  %2637 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2638 = load <4 x float>, ptr addrspace(2) %2637, align 16, !alias.scope !25, !noalias !28
  %2639 = extractelement <4 x float> %2638, i64 0
  %2640 = fmul fast float %2639, f0x40C90FDB
  %2641 = fadd fast float %2640, %2636
  %2642 = tail call fast float @air.fast_cos.f32(float %2641) #5
  %2643 = fmul fast float %2642, f0x3F333333
  %2644 = tail call fast float @air.fast_sin.f32(float %2641) #5
  %2645 = fmul fast float %2644, f0x3F333333
  %2646 = insertelement <3 x float> <float poison, float poison, float 1.000000e+00>, float %2643, i64 0
  %2647 = insertelement <3 x float> %2646, float %2645, i64 1
  %2648 = tail call fast float @air.dot.v3f32(<3 x float> %2647, <3 x float> %2647) #5
  %2649 = tail call fast float @air.fast_rsqrt.f32(float %2648) #5
  %2650 = insertelement <3 x float> poison, float %2649, i64 0
  %2651 = shufflevector <3 x float> %2650, <3 x float> poison, <3 x i32> zeroinitializer
  %2652 = fmul fast <3 x float> %2651, %2647
  %2653 = fadd fast <3 x float> %2652, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %2654 = tail call fast float @air.dot.v3f32(<3 x float> %2653, <3 x float> %2653) #5
  %2655 = tail call fast float @air.fast_rsqrt.f32(float %2654) #5
  %2656 = insertelement <3 x float> poison, float %2655, i64 0
  %2657 = shufflevector <3 x float> %2656, <3 x float> poison, <3 x i32> zeroinitializer
  %2658 = fmul fast <3 x float> %2653, %2657
  %2659 = tail call fast float @air.dot.v3f32(<3 x float> %138, <3 x float> %2658) #5
  %2660 = tail call fast float @air.fast_fmax.f32(float %2659, float 0.000000e+00) #5
  %2661 = tail call fast float @air.fast_pow.f32(float %2660, float %2631) #5
  %2662 = extractelement <4 x float> %2638, i64 1
  %2663 = fmul fast float %2618, 5.000000e-01
  %2664 = fadd fast float %2663, %2662
  %2665 = tail call fast float @air.fast_clamp.f32(float %2664, float 0.000000e+00, float 1.000000e+00) #5
  %2666 = insertelement <3 x float> poison, float %2665, i64 0
  %2667 = shufflevector <3 x float> %2666, <3 x float> poison, <3 x i32> zeroinitializer
  %2668 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 5.500000e-01, float 7.200000e-01, float f0x3F733333>, <3 x float> <float 1.000000e+00, float 8.600000e-01, float 6.400000e-01>, <3 x float> %2667) #5
  %2669 = extractelement <3 x float> %138, i64 2
  %2670 = fmul fast float %2669, 1.200000e-01
  %2671 = fadd fast float %2670, 8.000000e-02
  %2672 = fmul fast float %2635, 6.500000e-01
  %2673 = fadd fast float %2671, %2672
  %2674 = insertelement <3 x float> poison, float %2673, i64 0
  %2675 = shufflevector <3 x float> %2674, <3 x float> poison, <3 x i32> zeroinitializer
  %2676 = fmul fast <3 x float> %2668, %2675
  %2677 = fmul fast float %2661, 6.000000e-01
  %2678 = insertelement <3 x float> poison, float %2677, i64 0
  %2679 = shufflevector <3 x float> %2678, <3 x float> poison, <3 x i32> zeroinitializer
  %2680 = fadd fast <3 x float> %2676, %2679
  %2681 = fmul fast float %38, 5.800000e-01
  %2682 = tail call fast float @air.fast_sin.f32(float %2681) #5
  %2683 = fmul fast float %2682, -5.000000e-01
  %2684 = fadd fast float %37, -5.000000e-01
  %2685 = fadd fast float %2684, %2683
  %2686 = extractelement <4 x float> %2638, i64 2
  %2687 = fdiv fast float %2685, %2686
  %2688 = fmul fast float %2687, %2687
  %2689 = fmul fast float %2688, -5.000000e-01
  %2690 = tail call fast float @air.fast_exp.f32(float %2689) #5
  %2691 = fmul fast float %2690, 9.750000e-01
  %2692 = fadd fast float %2691, 2.500000e-02
  %2693 = insertelement <3 x float> poison, float %2692, i64 0
  %2694 = shufflevector <3 x float> %2693, <3 x float> poison, <3 x i32> zeroinitializer
  %2695 = fmul fast <3 x float> %2694, %2680
  br label %2883

2696:                                             ; preds = %137
  %2697 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2698 = load <4 x float>, ptr addrspace(2) %2697, align 16, !alias.scope !25, !noalias !28
  %2699 = shufflevector <4 x float> %2698, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %2700 = fmul fast <3 x float> %2699, %49
  %2701 = fmul fast float %38, 1.200000e-01
  %2702 = insertelement <3 x float> <float 0.000000e+00, float 0.000000e+00, float poison>, float %2701, i64 2
  %2703 = fadd fast <3 x float> %2700, %2702
  %2704 = tail call fast fastcc float @_ZL9pde_noiseDv3_f(<3 x float> noundef %2703) #14
  %2705 = extractelement <4 x float> %2698, i64 2
  %2706 = fmul fast float %46, 6.000000e+00
  %2707 = fmul fast float %2706, %2705
  %2708 = tail call fast float @air.fast_sin.f32(float %2707) #5
  %2709 = fadd fast float %2704, -5.000000e-01
  %2710 = insertelement <3 x float> <float poison, float poison, float 0.000000e+00>, float %2708, i64 0
  %2711 = insertelement <3 x float> %2710, float %2709, i64 1
  %2712 = shufflevector <4 x float> %2698, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %2713 = fmul fast <3 x float> %2712, splat (float 3.500000e-01)
  %2714 = fmul fast <3 x float> %2713, %2711
  %2715 = fadd fast <3 x float> %2714, %138
  %2716 = tail call fast float @air.dot.v3f32(<3 x float> %2715, <3 x float> %2715) #5
  %2717 = tail call fast float @air.fast_rsqrt.f32(float %2716) #5
  %2718 = insertelement <3 x float> poison, float %2717, i64 0
  %2719 = shufflevector <3 x float> %2718, <3 x float> poison, <3 x i32> zeroinitializer
  %2720 = fmul fast <3 x float> %2715, %2719
  %2721 = tail call fast float @air.dot.v3f32(<3 x float> %2720, <3 x float> <float -0.000000e+00, float -0.000000e+00, float -1.000000e+00>) #5
  %2722 = fmul fast float %2721, 2.000000e+00
  %2723 = insertelement <3 x float> poison, float %2722, i64 0
  %2724 = shufflevector <3 x float> %2723, <3 x float> poison, <3 x i32> <i32 0, i32 0, i32 poison>
  %2725 = fneg fast <3 x float> %2720
  %2726 = fmul fast <3 x float> %2724, %2725
  %2727 = fmul fast float %38, 3.500000e-01
  %2728 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2729 = load <4 x float>, ptr addrspace(2) %2728, align 16, !alias.scope !25, !noalias !28
  %2730 = extractelement <4 x float> %2729, i64 0
  %2731 = fmul fast float %2730, f0x40C90FDB
  %2732 = fadd fast float %2731, %2727
  %2733 = tail call fast float @air.fast_cos.f32(float %2732) #5
  %2734 = fmul fast float %2733, f0x3F666666
  %2735 = tail call fast float @air.fast_sin.f32(float %2732) #5
  %2736 = fmul fast float %2735, f0x3F666666
  %2737 = insertelement <3 x float> <float poison, float poison, float 1.100000e+00>, float %2734, i64 0
  %2738 = insertelement <3 x float> %2737, float %2736, i64 1
  %2739 = tail call fast float @air.dot.v3f32(<3 x float> %2738, <3 x float> %2738) #5
  %2740 = tail call fast float @air.fast_rsqrt.f32(float %2739) #5
  %2741 = insertelement <3 x float> poison, float %2740, i64 0
  %2742 = shufflevector <3 x float> %2741, <3 x float> poison, <3 x i32> zeroinitializer
  %2743 = fmul fast <3 x float> %2742, %2738
  %2744 = extractelement <3 x float> %2726, i64 1
  %2745 = fmul fast float %2744, 8.000000e+00
  %2746 = extractelement <3 x float> %2726, i64 0
  %2747 = fmul fast float %2746, 4.000000e+00
  %2748 = fmul fast float %37, 5.000000e+00
  %2749 = fmul fast float %38, 3.000000e-01
  %2750 = fadd fast float %2748, %2749
  %2751 = fadd fast float %2750, %2747
  %2752 = fadd fast float %2751, %2745
  %2753 = tail call fast float @air.fast_sin.f32(float %2752) #5
  %2754 = fmul fast float %2753, 5.000000e-01
  %2755 = fadd fast float %2754, 5.000000e-01
  %2756 = tail call fast float @air.fast_pow.f32(float %2755, float 4.000000e+00) #5
  %2757 = fadd fast <3 x float> %2743, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %2758 = tail call fast float @air.dot.v3f32(<3 x float> %2757, <3 x float> %2757) #5
  %2759 = tail call fast float @air.fast_rsqrt.f32(float %2758) #5
  %2760 = insertelement <3 x float> poison, float %2759, i64 0
  %2761 = shufflevector <3 x float> %2760, <3 x float> poison, <3 x i32> zeroinitializer
  %2762 = fmul fast <3 x float> %2761, %2757
  %2763 = tail call fast float @air.dot.v3f32(<3 x float> %2720, <3 x float> %2762) #5
  %2764 = tail call fast float @air.fast_fmax.f32(float %2763, float 0.000000e+00) #5
  %2765 = tail call fast float @air.fast_pow.f32(float %2764, float 4.800000e+01) #5
  %2766 = shufflevector <4 x float> %2729, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %2767 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 8.000000e-01, float 2.800000e-01, float 5.500000e-02>, <3 x float> <float 1.000000e+00, float 7.800000e-01, float 2.200000e-01>, <3 x float> %2766) #5
  %2768 = fmul fast float %2756, 6.500000e-01
  %2769 = fadd fast float %2768, 1.200000e-01
  %2770 = tail call fast float @air.dot.v3f32(<3 x float> %2720, <3 x float> %2743) #5
  %2771 = tail call fast float @air.fast_fmax.f32(float %2770, float 0.000000e+00) #5
  %2772 = fmul fast float %2771, 2.200000e-01
  %2773 = fadd fast float %2769, %2772
  %2774 = insertelement <3 x float> poison, float %2773, i64 0
  %2775 = shufflevector <3 x float> %2774, <3 x float> poison, <3 x i32> zeroinitializer
  %2776 = fmul fast <3 x float> %2775, %2767
  %2777 = insertelement <3 x float> poison, float %2765, i64 0
  %2778 = shufflevector <3 x float> %2777, <3 x float> poison, <3 x i32> zeroinitializer
  %2779 = fmul fast <3 x float> %2778, <float 6.000000e-01, float 5.640000e-01, float f0x3ED70A3E>
  %2780 = fadd fast <3 x float> %2776, %2779
  %2781 = fmul fast <3 x float> %2780, splat (float 1.200000e+00)
  %2782 = fmul fast float %38, 5.800000e-01
  %2783 = tail call fast float @air.fast_sin.f32(float %2782) #5
  %2784 = fmul fast float %2783, -5.000000e-01
  %2785 = fadd fast float %37, -5.000000e-01
  %2786 = fadd fast float %2785, %2784
  %2787 = extractelement <4 x float> %2729, i64 2
  %2788 = fdiv fast float %2786, %2787
  %2789 = fmul fast float %2788, %2788
  %2790 = fmul fast float %2789, -5.000000e-01
  %2791 = tail call fast float @air.fast_exp.f32(float %2790) #5
  %2792 = fmul fast float %2791, 9.750000e-01
  %2793 = fadd fast float %2792, 2.500000e-02
  %2794 = insertelement <3 x float> poison, float %2793, i64 0
  %2795 = shufflevector <3 x float> %2794, <3 x float> poison, <3 x i32> zeroinitializer
  %2796 = fmul fast <3 x float> %2781, %2795
  br label %2883

2797:                                             ; preds = %137
  %2798 = fmul fast float %38, 8.000000e-02
  %2799 = tail call fast float @air.fast_fract.f32(float %2798) #5
  %2800 = tail call fast float @air.fast_floor.f32(float %2798) #5
  %2801 = fmul fast float %2800, 5.000000e-01
  %2802 = tail call fast float @air.fast_fract.f32(float %2801) #5
  %2803 = fcmp fast oge float %2802, 5.000000e-01
  %2804 = tail call fast float @air.convert.f.f32.u.i1(i1 %2803) #5
  %2805 = fmul fast float %43, 1.100000e+01
  %2806 = fmul fast float %38, 2.800000e-01
  %2807 = fadd fast float %2805, %2806
  %2808 = tail call fast float @air.fast_sin.f32(float %2807) #5
  %2809 = fmul fast float %46, 9.000000e+00
  %2810 = fmul fast float %38, 2.100000e-01
  %2811 = fsub fast float %2809, %2810
  %2812 = tail call fast float @air.fast_sin.f32(float %2811) #5
  %2813 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %2814 = load <4 x float>, ptr addrspace(2) %2813, align 16, !alias.scope !25, !noalias !28
  %2815 = extractelement <4 x float> %2814, i64 3
  %2816 = fmul fast float %2808, 4.500000e-02
  %2817 = fmul fast float %2816, %2812
  %2818 = fmul fast float %2817, %2815
  %2819 = fadd fast float %2818, %2799
  %2820 = extractelement <4 x float> %2814, i64 1
  %2821 = tail call fast float @air.fwidth.f32(float %37) #17
  %2822 = tail call fast float @air.fast_fmax.f32(float %2820, float %2821) #5
  %2823 = fadd fast float %2822, %37
  %2824 = fsub fast float %2823, %2819
  %2825 = fmul fast float %2822, 2.000000e+00
  %2826 = fdiv fast float %2824, %2825
  %2827 = tail call fast float @air.fast_clamp.f32(float %2826, float 0.000000e+00, float 1.000000e+00) #5
  %2828 = fmul fast float %2827, %2827
  %2829 = fmul fast float %2827, 2.000000e+00
  %2830 = fsub fast float 3.000000e+00, %2829
  %2831 = fmul fast float %2828, %2830
  %2832 = fsub fast float %37, %2819
  %2833 = fdiv fast float %2832, %2822
  %2834 = tail call fast float @air.fast_pow.f32(float %2833, float 2.000000e+00) #5
  %2835 = fneg fast float %2834
  %2836 = tail call fast float @air.fast_exp.f32(float %2835) #5
  %2837 = fmul fast float %2799, 2.000000e+01
  %2838 = tail call fast float @air.fast_clamp.f32(float %2837, float 0.000000e+00, float 1.000000e+00) #5
  %2839 = fmul fast float %2838, 2.000000e+00
  %2840 = fsub fast float 3.000000e+00, %2839
  %2841 = fsub fast float 1.000000e+00, %2799
  %2842 = fmul fast float %2841, 2.000000e+01
  %2843 = tail call fast float @air.fast_clamp.f32(float %2842, float 0.000000e+00, float 1.000000e+00) #5
  %2844 = fmul fast float %2843, 2.000000e+00
  %2845 = fsub fast float 3.000000e+00, %2844
  %2846 = fmul fast float %2843, %2838
  %2847 = fmul fast float %2846, %2846
  %2848 = fmul fast float %2847, %2840
  %2849 = fmul fast float %2848, %2845
  %2850 = extractelement <4 x float> %2814, i64 2
  %2851 = fmul fast float %2850, %37
  %2852 = tail call fast fastcc float @_ZL8pde_bandff(float noundef %2851, float noundef 3.800000e-02) #14
  %2853 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %2854 = load <4 x float>, ptr addrspace(2) %2853, align 16, !alias.scope !25, !noalias !28
  %2855 = extractelement <4 x float> %2854, i64 1
  %2856 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2855, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2857 = extractelement <4 x float> %2854, i64 0
  %2858 = tail call fast fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %2857, float noundef 8.500000e-01, float noundef 1.000000e+00) #14
  %2859 = insertelement <3 x float> poison, float %2831, i64 0
  %2860 = shufflevector <3 x float> %2859, <3 x float> poison, <3 x i32> zeroinitializer
  %2861 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %2856, <3 x float> %2858, <3 x float> %2860) #5
  %2862 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %2858, <3 x float> %2856, <3 x float> %2860) #5
  %2863 = insertelement <3 x float> poison, float %2804, i64 0
  %2864 = shufflevector <3 x float> %2863, <3 x float> poison, <3 x i32> zeroinitializer
  %2865 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %2861, <3 x float> %2862, <3 x float> %2864) #5
  %2866 = fmul fast float %2852, 4.500000e-01
  %2867 = fadd fast float %2866, 1.800000e-01
  %2868 = insertelement <3 x float> poison, float %2867, i64 0
  %2869 = shufflevector <3 x float> %2868, <3 x float> poison, <3 x i32> zeroinitializer
  %2870 = fmul fast <3 x float> %2865, %2869
  %2871 = extractelement <4 x float> %2854, i64 2
  %2872 = tail call fast float @air.fast_clamp.f32(float %2871, float 0.000000e+00, float 1.000000e+00) #5
  %2873 = insertelement <3 x float> poison, float %2872, i64 0
  %2874 = shufflevector <3 x float> %2873, <3 x float> poison, <3 x i32> zeroinitializer
  %2875 = fmul fast <3 x float> %2870, %2874
  %2876 = insertelement <3 x float> poison, float %2836, i64 0
  %2877 = shufflevector <3 x float> %2876, <3 x float> poison, <3 x i32> zeroinitializer
  %2878 = insertelement <3 x float> poison, float %2849, i64 0
  %2879 = shufflevector <3 x float> %2878, <3 x float> poison, <3 x i32> zeroinitializer
  %2880 = fmul fast <3 x float> %2877, <float f0x3F666666, float f0x3F4F5C28, float f0x3F666666>
  %2881 = fmul fast <3 x float> %2880, %2879
  %2882 = fadd fast <3 x float> %2875, %2881
  br label %2883

2883:                                             ; preds = %2797, %2696, %2599, %2505, %2440, %2398, %2317, %2236, %2198, %2150, %2085, %2046, %1984, %1935, %1885, %1829, %1764, %1700, %1645, %1584, %1527, %1434, %1294, %1239, %1169, %1099, %1031, %979, %888, %801, %724, %636, %532, %482, %430, %383, %330, %279, %195, %164, %158
  %2884 = phi <3 x float> [ %2882, %2797 ], [ %2796, %2696 ], [ %2695, %2599 ], [ %2598, %2505 ], [ %2504, %2440 ], [ %2439, %2398 ], [ %2397, %2317 ], [ %2316, %2236 ], [ %2235, %2198 ], [ %2197, %2150 ], [ %2149, %2085 ], [ %2084, %2046 ], [ %2045, %1984 ], [ %1983, %1935 ], [ %1934, %1885 ], [ %1884, %1829 ], [ %1828, %1764 ], [ %1763, %1700 ], [ %1699, %1645 ], [ %1644, %1584 ], [ %1583, %1527 ], [ %1526, %1434 ], [ %1433, %1294 ], [ %1293, %1239 ], [ %1238, %1169 ], [ %1168, %1099 ], [ %1098, %1031 ], [ %1030, %979 ], [ %978, %888 ], [ %887, %801 ], [ %800, %724 ], [ %723, %636 ], [ %635, %532 ], [ %531, %482 ], [ %481, %430 ], [ %429, %383 ], [ %382, %330 ], [ %329, %279 ], [ %278, %195 ], [ %194, %164 ], [ %163, %158 ]
  %2885 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %2884, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %2886 = add nsw i32 %40, -21
  %2887 = icmp ult i32 %2886, 16
  br i1 %2887, label %2889, label %2888

2888:                                             ; preds = %2883
  switch i32 %40, label %2902 [
    i32 45, label %2889
    i32 44, label %2889
    i32 43, label %2889
    i32 42, label %2889
    i32 6, label %2889
  ]

2889:                                             ; preds = %2888, %2888, %2888, %2888, %2888, %2883
  %2890 = extractelement <3 x float> %2885, i64 0
  %2891 = extractelement <3 x float> %2885, i64 1
  %2892 = extractelement <3 x float> %2885, i64 2
  %2893 = tail call fast float @air.fast_fmax.f32(float %2891, float %2892) #5
  %2894 = tail call fast float @air.fast_fmax.f32(float %2890, float %2893) #5
  %2895 = fadd fast float %2894, -5.000000e-03
  %2896 = fmul fast float %2895, f0x3FEADCC5
  %2897 = tail call fast float @air.fast_clamp.f32(float %2896, float 0.000000e+00, float 1.000000e+00) #5
  %2898 = fmul fast float %2897, %2897
  %2899 = fmul fast float %2897, 2.000000e+00
  %2900 = fsub fast float 3.000000e+00, %2899
  %2901 = fmul fast float %2898, %2900
  br label %2902

2902:                                             ; preds = %2889, %2888
  %2903 = phi fast float [ %2901, %2889 ], [ 1.000000e+00, %2888 ]
  %2904 = fmul fast float %2903, %32
  %2905 = insertelement <3 x float> poison, float %2904, i64 0
  %2906 = shufflevector <3 x float> %2905, <3 x float> poison, <3 x i32> zeroinitializer
  %2907 = fmul fast <3 x float> %2906, %2885
  %2908 = shufflevector <3 x float> %2907, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %2909 = insertelement <4 x float> %2908, float %2904, i64 3
  br label %2910

2910:                                             ; preds = %2902, %137, %29, %26, %21
  %2911 = phi <4 x float> [ zeroinitializer, %26 ], [ zeroinitializer, %21 ], [ zeroinitializer, %29 ], [ %2909, %2902 ], [ zeroinitializer, %137 ]
  ret <4 x float> %2911
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc <3 x float> @_ZL7pde_hsvfff(float noundef %0, float noundef %1, float noundef %2) unnamed_addr #2 {
  %4 = insertelement <3 x float> poison, float %0, i64 0
  %5 = shufflevector <3 x float> %4, <3 x float> poison, <3 x i32> zeroinitializer
  %6 = fadd fast <3 x float> %5, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %7 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %6, i32 0) #16
  %8 = fmul fast <3 x float> %7, splat (float 6.000000e+00)
  %9 = fadd fast <3 x float> %8, splat (float -3.000000e+00)
  %10 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %9) #5
  %11 = fadd fast <3 x float> %10, splat (float -1.000000e+00)
  %12 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %11, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %13 = insertelement <3 x float> poison, float %1, i64 0
  %14 = shufflevector <3 x float> %13, <3 x float> poison, <3 x i32> zeroinitializer
  %15 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %12, <3 x float> %14) #5
  %16 = insertelement <3 x float> poison, float %2, i64 0
  %17 = shufflevector <3 x float> %16, <3 x float> poison, <3 x i32> zeroinitializer
  %18 = fmul fast <3 x float> %15, %17
  ret <3 x float> %18
}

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #18
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #18
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #18
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
define internal fastcc float @_ZL8pde_bandff(float noundef %0, float noundef %1) unnamed_addr #6 {
  %3 = fadd fast float %0, 5.000000e-01
  %4 = tail call fast float @air.fast_fract.f32(float %3) #5
  %5 = fadd fast float %4, -5.000000e-01
  %6 = tail call fast float @air.fast_fabs.f32(float %5) #5
  %7 = tail call fast float @air.fwidth.f32(float %0) #17
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 3.000000e-03) #5
  %9 = fsub fast float %6, %1
  %10 = fdiv fast float %9, %8
  %11 = tail call fast float @air.fast_clamp.f32(float %10, float 0.000000e+00, float 1.000000e+00) #5
  %12 = fmul fast float %11, %11
  %13 = fmul fast float %11, 2.000000e+00
  %14 = fsub fast float 3.000000e+00, %13
  %15 = fmul fast float %12, %14
  %16 = fsub fast float 1.000000e+00, %15
  ret float %16
}

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #7

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL9pde_noiseDv3_f(<3 x float> noundef %0) unnamed_addr #2 {
  %2 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %0) #5
  %3 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 0) #16
  %4 = fmul fast <3 x float> %3, %3
  %5 = fmul fast <3 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <3 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <3 x float> %4, %6
  %8 = fmul fast <3 x float> %2, splat (float 1.031000e-01)
  %9 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %8, i32 0) #16
  %10 = fadd fast <3 x float> %9, splat (float 3.333000e+01)
  %11 = shufflevector <3 x float> %10, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %12 = tail call fast float @air.dot.v3f32(<3 x float> %9, <3 x float> %11) #5
  %13 = insertelement <3 x float> poison, float %12, i64 0
  %14 = shufflevector <3 x float> %13, <3 x float> poison, <3 x i32> zeroinitializer
  %15 = fadd fast <3 x float> %14, %9
  %16 = extractelement <3 x float> %15, i64 0
  %17 = extractelement <3 x float> %15, i64 1
  %18 = fadd fast float %16, %17
  %19 = extractelement <3 x float> %15, i64 2
  %20 = fmul fast float %18, %19
  %21 = tail call fast float @air.fast_fract.f32(float %20) #5
  %22 = fadd fast <3 x float> %2, <float 1.000000e+00, float 0.000000e+00, float 0.000000e+00>
  %23 = fmul fast <3 x float> %22, splat (float 1.031000e-01)
  %24 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %23, i32 0) #16
  %25 = fadd fast <3 x float> %24, splat (float 3.333000e+01)
  %26 = shufflevector <3 x float> %25, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %27 = tail call fast float @air.dot.v3f32(<3 x float> %24, <3 x float> %26) #5
  %28 = insertelement <3 x float> poison, float %27, i64 0
  %29 = shufflevector <3 x float> %28, <3 x float> poison, <3 x i32> zeroinitializer
  %30 = fadd fast <3 x float> %29, %24
  %31 = extractelement <3 x float> %30, i64 0
  %32 = extractelement <3 x float> %30, i64 1
  %33 = fadd fast float %31, %32
  %34 = extractelement <3 x float> %30, i64 2
  %35 = fmul fast float %33, %34
  %36 = tail call fast float @air.fast_fract.f32(float %35) #5
  %37 = extractelement <3 x float> %7, i64 0
  %38 = tail call fast float @air.mix.f32(float %21, float %36, float %37) #5
  %39 = fadd fast <3 x float> %2, <float 0.000000e+00, float 1.000000e+00, float 0.000000e+00>
  %40 = fmul fast <3 x float> %39, splat (float 1.031000e-01)
  %41 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %40, i32 0) #16
  %42 = fadd fast <3 x float> %41, splat (float 3.333000e+01)
  %43 = shufflevector <3 x float> %42, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %44 = tail call fast float @air.dot.v3f32(<3 x float> %41, <3 x float> %43) #5
  %45 = insertelement <3 x float> poison, float %44, i64 0
  %46 = shufflevector <3 x float> %45, <3 x float> poison, <3 x i32> zeroinitializer
  %47 = fadd fast <3 x float> %46, %41
  %48 = extractelement <3 x float> %47, i64 0
  %49 = extractelement <3 x float> %47, i64 1
  %50 = fadd fast float %48, %49
  %51 = extractelement <3 x float> %47, i64 2
  %52 = fmul fast float %50, %51
  %53 = tail call fast float @air.fast_fract.f32(float %52) #5
  %54 = fadd fast <3 x float> %2, <float 1.000000e+00, float 1.000000e+00, float 0.000000e+00>
  %55 = fmul fast <3 x float> %54, splat (float 1.031000e-01)
  %56 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %55, i32 0) #16
  %57 = fadd fast <3 x float> %56, splat (float 3.333000e+01)
  %58 = shufflevector <3 x float> %57, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %59 = tail call fast float @air.dot.v3f32(<3 x float> %56, <3 x float> %58) #5
  %60 = insertelement <3 x float> poison, float %59, i64 0
  %61 = shufflevector <3 x float> %60, <3 x float> poison, <3 x i32> zeroinitializer
  %62 = fadd fast <3 x float> %61, %56
  %63 = extractelement <3 x float> %62, i64 0
  %64 = extractelement <3 x float> %62, i64 1
  %65 = fadd fast float %63, %64
  %66 = extractelement <3 x float> %62, i64 2
  %67 = fmul fast float %65, %66
  %68 = tail call fast float @air.fast_fract.f32(float %67) #5
  %69 = tail call fast float @air.mix.f32(float %53, float %68, float %37) #5
  %70 = extractelement <3 x float> %7, i64 1
  %71 = tail call fast float @air.mix.f32(float %38, float %69, float %70) #5
  %72 = fadd fast <3 x float> %2, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %73 = fmul fast <3 x float> %72, splat (float 1.031000e-01)
  %74 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %73, i32 0) #16
  %75 = fadd fast <3 x float> %74, splat (float 3.333000e+01)
  %76 = shufflevector <3 x float> %75, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %77 = tail call fast float @air.dot.v3f32(<3 x float> %74, <3 x float> %76) #5
  %78 = insertelement <3 x float> poison, float %77, i64 0
  %79 = shufflevector <3 x float> %78, <3 x float> poison, <3 x i32> zeroinitializer
  %80 = fadd fast <3 x float> %79, %74
  %81 = extractelement <3 x float> %80, i64 0
  %82 = extractelement <3 x float> %80, i64 1
  %83 = fadd fast float %81, %82
  %84 = extractelement <3 x float> %80, i64 2
  %85 = fmul fast float %83, %84
  %86 = tail call fast float @air.fast_fract.f32(float %85) #5
  %87 = fadd fast <3 x float> %2, <float 1.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %88 = fmul fast <3 x float> %87, splat (float 1.031000e-01)
  %89 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %88, i32 0) #16
  %90 = fadd fast <3 x float> %89, splat (float 3.333000e+01)
  %91 = shufflevector <3 x float> %90, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %92 = tail call fast float @air.dot.v3f32(<3 x float> %89, <3 x float> %91) #5
  %93 = insertelement <3 x float> poison, float %92, i64 0
  %94 = shufflevector <3 x float> %93, <3 x float> poison, <3 x i32> zeroinitializer
  %95 = fadd fast <3 x float> %94, %89
  %96 = extractelement <3 x float> %95, i64 0
  %97 = extractelement <3 x float> %95, i64 1
  %98 = fadd fast float %96, %97
  %99 = extractelement <3 x float> %95, i64 2
  %100 = fmul fast float %98, %99
  %101 = tail call fast float @air.fast_fract.f32(float %100) #5
  %102 = tail call fast float @air.mix.f32(float %86, float %101, float %37) #5
  %103 = fadd fast <3 x float> %2, <float 0.000000e+00, float 1.000000e+00, float 1.000000e+00>
  %104 = fmul fast <3 x float> %103, splat (float 1.031000e-01)
  %105 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %104, i32 0) #16
  %106 = fadd fast <3 x float> %105, splat (float 3.333000e+01)
  %107 = shufflevector <3 x float> %106, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %108 = tail call fast float @air.dot.v3f32(<3 x float> %105, <3 x float> %107) #5
  %109 = insertelement <3 x float> poison, float %108, i64 0
  %110 = shufflevector <3 x float> %109, <3 x float> poison, <3 x i32> zeroinitializer
  %111 = fadd fast <3 x float> %110, %105
  %112 = extractelement <3 x float> %111, i64 0
  %113 = extractelement <3 x float> %111, i64 1
  %114 = fadd fast float %112, %113
  %115 = extractelement <3 x float> %111, i64 2
  %116 = fmul fast float %114, %115
  %117 = tail call fast float @air.fast_fract.f32(float %116) #5
  %118 = fadd fast <3 x float> %2, splat (float 1.000000e+00)
  %119 = fmul fast <3 x float> %118, splat (float 1.031000e-01)
  %120 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %119, i32 0) #16
  %121 = fadd fast <3 x float> %120, splat (float 3.333000e+01)
  %122 = shufflevector <3 x float> %121, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %123 = tail call fast float @air.dot.v3f32(<3 x float> %120, <3 x float> %122) #5
  %124 = insertelement <3 x float> poison, float %123, i64 0
  %125 = shufflevector <3 x float> %124, <3 x float> poison, <3 x i32> zeroinitializer
  %126 = fadd fast <3 x float> %125, %120
  %127 = extractelement <3 x float> %126, i64 0
  %128 = extractelement <3 x float> %126, i64 1
  %129 = fadd fast float %127, %128
  %130 = extractelement <3 x float> %126, i64 2
  %131 = fmul fast float %129, %130
  %132 = tail call fast float @air.fast_fract.f32(float %131) #5
  %133 = tail call fast float @air.mix.f32(float %117, float %132, float %37) #5
  %134 = tail call fast float @air.mix.f32(float %102, float %133, float %70) #5
  %135 = extractelement <3 x float> %7, i64 2
  %136 = tail call fast float @air.mix.f32(float %71, float %134, float %135) #5
  ret float %136
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_floor.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL9pde_cloudDv3_f(<3 x float> noundef %0) unnamed_addr #2 {
  %2 = tail call fast fastcc float @_ZL9pde_noiseDv3_f(<3 x float> noundef %0) #14
  %3 = fmul fast float %2, 5.700000e-01
  %4 = fmul fast <3 x float> %0, splat (float 2.030000e+00)
  %5 = fadd fast <3 x float> %4, splat (float 7.100000e+00)
  %6 = tail call fast fastcc float @_ZL9pde_noiseDv3_f(<3 x float> noundef %5) #14
  %7 = fmul fast float %6, 2.800000e-01
  %8 = fadd fast float %7, %3
  %9 = fmul fast <3 x float> %0, splat (float 4.110000e+00)
  %10 = fadd fast <3 x float> %9, splat (float 1.370000e+01)
  %11 = tail call fast fastcc float @_ZL9pde_noiseDv3_f(<3 x float> noundef %10) #14
  %12 = fmul fast float %11, 1.500000e-01
  %13 = fadd fast float %8, %12
  ret float %13
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fabs.v2f32(<2 x float>) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #8 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #8 align 2 {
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

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pde_hashDv3_f(<3 x float> noundef %0) unnamed_addr #2 {
  %2 = fmul fast <3 x float> %0, splat (float 1.031000e-01)
  %3 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %2, i32 0) #16
  %4 = fadd fast <3 x float> %3, splat (float 3.333000e+01)
  %5 = shufflevector <3 x float> %4, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %6 = tail call fast float @air.dot.v3f32(<3 x float> %3, <3 x float> %5) #5
  %7 = insertelement <3 x float> poison, float %6, i64 0
  %8 = shufflevector <3 x float> %7, <3 x float> poison, <3 x i32> zeroinitializer
  %9 = fadd fast <3 x float> %8, %3
  %10 = extractelement <3 x float> %9, i64 0
  %11 = extractelement <3 x float> %9, i64 1
  %12 = fadd fast float %10, %11
  %13 = extractelement <3 x float> %9, i64 2
  %14 = fmul fast float %12, %13
  %15 = tail call fast float @air.fast_fract.f32(float %14) #5
  ret float %15
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define internal fastcc <3 x float> @_ZL12pde_shiftHueDv3_ff(<3 x float> noundef %0, float noundef %1) unnamed_addr #9 {
  %3 = fmul fast float %1, f0x40C90FDB
  %4 = tail call fast float @air.fast_cos.f32(float %3) #5
  %5 = insertelement <3 x float> poison, float %4, i64 0
  %6 = shufflevector <3 x float> %5, <3 x float> poison, <3 x i32> zeroinitializer
  %7 = fmul fast <3 x float> %6, %0
  %8 = extractelement <3 x float> %0, i64 2
  %9 = extractelement <3 x float> %0, i64 1
  %10 = fsub fast float %8, %9
  %11 = fmul fast float %10, f0x3F13CD3A
  %12 = insertelement <3 x float> undef, float %11, i64 0
  %13 = extractelement <3 x float> %0, i64 0
  %14 = fsub fast float %13, %8
  %15 = fmul fast float %14, f0x3F13CD3A
  %16 = insertelement <3 x float> %12, float %15, i64 1
  %17 = fsub fast float %9, %13
  %18 = fmul fast float %17, f0x3F13CD3A
  %19 = insertelement <3 x float> %16, float %18, i64 2
  %20 = tail call fast float @air.fast_sin.f32(float %3) #5
  %21 = insertelement <3 x float> poison, float %20, i64 0
  %22 = shufflevector <3 x float> %21, <3 x float> poison, <3 x i32> zeroinitializer
  %23 = fmul fast <3 x float> %22, %19
  %24 = fadd fast <3 x float> %23, %7
  %25 = tail call fast float @air.dot.v3f32(<3 x float> splat (float f0x3F13CD3A), <3 x float> %0) #5
  %26 = insertelement <3 x float> poison, float %25, i64 0
  %27 = fsub fast float 1.000000e+00, %4
  %28 = insertelement <3 x float> poison, float %27, i64 0
  %29 = fmul fast <3 x float> %28, <float f0x3F13CD3A, float poison, float poison>
  %30 = fmul fast <3 x float> %29, %26
  %31 = shufflevector <3 x float> %30, <3 x float> poison, <3 x i32> zeroinitializer
  %32 = fadd fast <3 x float> %24, %31
  ret <3 x float> %32
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_clamp.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #10

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #11

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #11

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i1 @air.any.v2i1(<2 x i1>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent mustprogress nounwind willreturn "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="0" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #7 = { convergent mustprogress nounwind willreturn }
attributes #8 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #9 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #10 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #11 = { mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #12 = { convergent nounwind willreturn memory(argmem: read) }
attributes #13 = { nounwind willreturn memory(argmem: read) }
attributes #14 = { convergent nobuiltin "no-builtins" }
attributes #15 = { nobuiltin "no-builtins" }
attributes #16 = { nounwind }
attributes #17 = { convergent nounwind willreturn }
attributes #18 = { nounwind memory(none) }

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
!15 = !{ptr @pde_effect_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"depthImage"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pde_Uniforms", !"air.arg_name", !"u"}
!23 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26}
!26 = distinct !{!26, !27, !"air-alias-scope-arg(3)"}
!27 = distinct !{!27, !"air-alias-scopes(pde_effect_fragment)"}
!28 = !{!29}
!29 = distinct !{!29, !27, !"air-alias-scope-textures"}
