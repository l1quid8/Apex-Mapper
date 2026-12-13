; ModuleID = 'air/048.bc'
source_filename = "pl_lightning_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_lightning_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %11 = extractvalue { <4 x float>, i8 } %10, 0
  %12 = extractelement <4 x float> %11, i64 3
  %13 = fcmp fast olt float %12, 4.000000e-03
  br i1 %13, label %288, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %16 = load <4 x float>, ptr addrspace(2) %15, align 16, !alias.scope !31, !noalias !34
  %17 = extractelement <4 x float> %16, i64 0
  %18 = extractelement <4 x float> %16, i64 1
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !31, !noalias !34
  %21 = extractelement <4 x float> %20, i64 1
  %22 = extractelement <4 x float> %20, i64 3
  %23 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %24 = load <4 x float>, ptr addrspace(2) %23, align 16, !alias.scope !31, !noalias !34
  %25 = extractelement <4 x float> %24, i64 0
  %26 = extractelement <4 x float> %24, i64 1
  %27 = fcmp fast ult float %18, 1.000000e+00
  br i1 %27, label %32, label %28

28:                                               ; preds = %14
  %29 = extractelement <2 x float> %1, i64 1
  %30 = fdiv fast float %29, %18
  %31 = insertelement <2 x float> %1, float %30, i64 1
  br label %36

32:                                               ; preds = %14
  %33 = extractelement <2 x float> %1, i64 0
  %34 = fmul fast float %18, %33
  %35 = insertelement <2 x float> %1, float %34, i64 0
  br label %36

36:                                               ; preds = %32, %28
  %37 = phi fast <2 x float> [ %31, %28 ], [ %35, %32 ]
  %38 = fmul fast float %17, 1.400000e+01
  %39 = tail call fast float @air.fast_floor.f32(float %38) #5
  %40 = fmul fast <2 x float> %37, splat (float 2.200000e+01)
  %41 = fmul fast float %39, 3.100000e+00
  %42 = insertelement <2 x float> poison, float %41, i64 0
  %43 = shufflevector <2 x float> %42, <2 x float> poison, <2 x i32> zeroinitializer
  %44 = fadd fast <2 x float> %43, %40
  br label %45

45:                                               ; preds = %45, %36
  %46 = phi i32 [ 0, %36 ], [ %56, %45 ]
  %47 = phi float [ 5.000000e-01, %36 ], [ %55, %45 ]
  %48 = phi float [ 0.000000e+00, %36 ], [ %52, %45 ]
  %49 = phi <2 x float> [ %44, %36 ], [ %54, %45 ]
  %50 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %49) #11
  %51 = fmul fast float %50, %47
  %52 = fadd fast float %51, %48
  %53 = fmul fast <2 x float> %49, splat (float 2.030000e+00)
  %54 = fadd fast <2 x float> %53, splat (float 1.710000e+01)
  %55 = fmul fast float %47, 5.000000e-01
  %56 = add nuw nsw i32 %46, 1
  %57 = icmp eq i32 %56, 4
  br i1 %57, label %58, label %45, !llvm.loop !36

58:                                               ; preds = %45
  %59 = fadd fast <2 x float> %40, splat (float 5.000000e+01)
  %60 = fmul fast float %39, 1.700000e+00
  %61 = insertelement <2 x float> poison, float %60, i64 0
  %62 = shufflevector <2 x float> %61, <2 x float> poison, <2 x i32> zeroinitializer
  %63 = fadd fast <2 x float> %59, %62
  br label %64

64:                                               ; preds = %64, %58
  %65 = phi i32 [ 0, %58 ], [ %75, %64 ]
  %66 = phi float [ 5.000000e-01, %58 ], [ %74, %64 ]
  %67 = phi float [ 0.000000e+00, %58 ], [ %71, %64 ]
  %68 = phi <2 x float> [ %63, %58 ], [ %73, %64 ]
  %69 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %68) #11
  %70 = fmul fast float %69, %66
  %71 = fadd fast float %70, %67
  %72 = fmul fast <2 x float> %68, splat (float 2.030000e+00)
  %73 = fadd fast <2 x float> %72, splat (float 1.710000e+01)
  %74 = fmul fast float %66, 5.000000e-01
  %75 = add nuw nsw i32 %65, 1
  %76 = icmp eq i32 %75, 4
  br i1 %76, label %77, label %64, !llvm.loop !36

77:                                               ; preds = %64
  %78 = insertelement <2 x float> undef, float %52, i64 0
  %79 = insertelement <2 x float> %78, float %71, i64 1
  %80 = fadd fast <2 x float> %79, splat (float -5.000000e-01)
  %81 = shufflevector <4 x float> %20, <4 x float> undef, <2 x i32> <i32 2, i32 2>
  %82 = fmul fast <2 x float> %81, splat (float 2.000000e-02)
  %83 = fmul fast <2 x float> %82, %80
  br i1 %27, label %88, label %84

84:                                               ; preds = %77
  %85 = extractelement <2 x float> %83, i64 1
  %86 = fmul fast float %85, %18
  %87 = insertelement <2 x float> %83, float %86, i64 1
  br label %92

88:                                               ; preds = %77
  %89 = extractelement <2 x float> %83, i64 0
  %90 = fdiv fast float %89, %18
  %91 = insertelement <2 x float> %83, float %90, i64 0
  br label %92

92:                                               ; preds = %88, %84
  %93 = phi fast <2 x float> [ %87, %84 ], [ %91, %88 ]
  %94 = fadd fast <2 x float> %93, %1
  %95 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %94, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #12
  %96 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %95, 2
  %97 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %95, 5
  %98 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %95, 6
  %99 = fmul fast float %21, 1.600000e+00
  %100 = fadd fast float %99, 4.000000e-01
  %101 = fmul fast float %100, %17
  %102 = fmul fast float %98, 1.370000e+01
  %103 = fadd fast float %102, %101
  %104 = tail call fast float @air.fast_fract.f32(float %103) #5
  %105 = fsub fast float 1.000000e+00, %22
  %106 = tail call fast float @air.fast_floor.f32(float %103) #5
  %107 = fmul fast float %106, 3.700000e+00
  %108 = fmul fast float %98, 9.130000e+01
  %109 = fadd fast float %107, %108
  %110 = fmul fast float %109, 1.271000e+02
  %111 = tail call fast float @air.fast_sin.f32(float %110) #5
  %112 = fmul fast float %111, f0x472AEE8C
  %113 = tail call fast float @air.fast_fract.f32(float %112) #5
  %114 = fcmp fast oge float %113, %105
  %115 = fcmp fast oge float %97, 5.000000e-02
  %116 = tail call fast float @air.convert.f.f32.u.i1(i1 %115) #5
  %117 = fmul fast float %104, -4.000000e+00
  %118 = tail call fast float @air.fast_exp.f32(float %117) #5
  %119 = fmul fast float %104, 2.300000e+01
  %120 = tail call fast float @air.fast_fract.f32(float %119) #5
  %121 = fcmp fast oge float %120, 5.000000e-01
  %122 = tail call fast float @air.convert.f.f32.u.i1(i1 %121) #5
  %123 = fmul fast float %122, 3.000000e-01
  %124 = fadd fast float %123, f0x3F333333
  %125 = tail call fast float @air.fwidth.f32(float %96) #13
  %126 = tail call fast float @air.fast_fmax.f32(float %125, float 4.000000e-04) #5
  %127 = fmul fast float %126, 1.500000e+00
  %128 = fadd fast float %96, -1.600000e-03
  %129 = fdiv fast float %128, %127
  %130 = tail call fast float @air.fast_clamp.f32(float %129, float 0.000000e+00, float 1.000000e+00) #5
  %131 = fmul fast float %130, %130
  %132 = fmul fast float %130, 2.000000e+00
  %133 = fsub fast float 3.000000e+00, %132
  %134 = fmul fast float %131, %133
  %135 = fmul fast float %96, -1.000000e+02
  %136 = fmul fast <2 x float> %37, splat (float 9.000000e+00)
  %137 = fmul fast float %39, 5.300000e+00
  %138 = insertelement <2 x float> poison, float %137, i64 0
  %139 = shufflevector <2 x float> %138, <2 x float> poison, <2 x i32> zeroinitializer
  %140 = fadd fast <2 x float> %136, splat (float 1.100000e+01)
  %141 = fadd fast <2 x float> %140, %139
  br label %142

142:                                              ; preds = %142, %92
  %143 = phi i32 [ 0, %92 ], [ %153, %142 ]
  %144 = phi float [ 5.000000e-01, %92 ], [ %152, %142 ]
  %145 = phi float [ 0.000000e+00, %92 ], [ %149, %142 ]
  %146 = phi <2 x float> [ %141, %92 ], [ %151, %142 ]
  %147 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %146) #11
  %148 = fmul fast float %147, %144
  %149 = fadd fast float %148, %145
  %150 = fmul fast <2 x float> %146, splat (float 2.030000e+00)
  %151 = fadd fast <2 x float> %150, splat (float 1.710000e+01)
  %152 = fmul fast float %144, 5.000000e-01
  %153 = add nuw nsw i32 %143, 1
  %154 = icmp eq i32 %153, 4
  br i1 %154, label %155, label %142, !llvm.loop !36

155:                                              ; preds = %142
  %156 = tail call fast float @air.convert.f.f32.u.i1(i1 %114) #5
  %157 = tail call fast float @air.fast_exp.f32(float %135) #5
  %158 = fmul fast float %39, 2.900000e+00
  %159 = insertelement <2 x float> poison, float %158, i64 0
  %160 = shufflevector <2 x float> %159, <2 x float> poison, <2 x i32> zeroinitializer
  %161 = fadd fast <2 x float> %136, splat (float 2.300000e+01)
  %162 = fadd fast <2 x float> %161, %160
  br label %163

163:                                              ; preds = %163, %155
  %164 = phi i32 [ 0, %155 ], [ %174, %163 ]
  %165 = phi float [ 5.000000e-01, %155 ], [ %173, %163 ]
  %166 = phi float [ 0.000000e+00, %155 ], [ %170, %163 ]
  %167 = phi <2 x float> [ %162, %155 ], [ %172, %163 ]
  %168 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %167) #11
  %169 = fmul fast float %168, %165
  %170 = fadd fast float %169, %166
  %171 = fmul fast <2 x float> %167, splat (float 2.030000e+00)
  %172 = fadd fast <2 x float> %171, splat (float 1.710000e+01)
  %173 = fmul fast float %165, 5.000000e-01
  %174 = add nuw nsw i32 %164, 1
  %175 = icmp eq i32 %174, 4
  br i1 %175, label %176, label %163, !llvm.loop !36

176:                                              ; preds = %163
  %177 = fsub fast float 1.000000e+00, %134
  %178 = insertelement <2 x float> undef, float %149, i64 0
  %179 = insertelement <2 x float> %178, float %170, i64 1
  %180 = fadd fast <2 x float> %179, splat (float -5.000000e-01)
  %181 = shufflevector <4 x float> %24, <4 x float> undef, <2 x i32> zeroinitializer
  %182 = fmul fast <2 x float> %181, splat (float 3.000000e-02)
  %183 = fmul fast <2 x float> %182, %180
  br i1 %27, label %188, label %184

184:                                              ; preds = %176
  %185 = extractelement <2 x float> %183, i64 1
  %186 = fmul fast float %185, %18
  %187 = insertelement <2 x float> %183, float %186, i64 1
  br label %192

188:                                              ; preds = %176
  %189 = extractelement <2 x float> %183, i64 0
  %190 = fdiv fast float %189, %18
  %191 = insertelement <2 x float> %183, float %190, i64 0
  br label %192

192:                                              ; preds = %188, %184
  %193 = phi fast <2 x float> [ %187, %184 ], [ %191, %188 ]
  %194 = fadd fast <2 x float> %193, %1
  %195 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %194, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %196 = extractvalue { <4 x float>, i8 } %195, 0
  %197 = extractelement <4 x float> %196, i64 0
  %198 = fmul fast float %197, 5.000000e-01
  %199 = fadd fast float %198, -1.200000e-03
  %200 = fdiv fast float %199, %127
  %201 = tail call fast float @air.fast_clamp.f32(float %200, float 0.000000e+00, float 1.000000e+00) #5
  %202 = fmul fast float %201, %201
  %203 = fmul fast float %201, 2.000000e+00
  %204 = fsub fast float 3.000000e+00, %203
  %205 = fmul fast float %202, %204
  %206 = fsub fast float 1.000000e+00, %205
  %207 = fmul fast <2 x float> %37, splat (float 3.000000e+01)
  %208 = insertelement <2 x float> poison, float %39, i64 0
  %209 = shufflevector <2 x float> %208, <2 x float> poison, <2 x i32> zeroinitializer
  %210 = fadd fast <2 x float> %209, %207
  %211 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %210) #12
  %212 = fcmp fast oge float %211, 5.500000e-01
  %213 = tail call fast float @air.convert.f.f32.u.i1(i1 %212) #5
  %214 = shufflevector <4 x float> %24, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %215 = fadd fast <3 x float> %214, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %216 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %215, i32 0) #14
  %217 = fmul fast <3 x float> %216, splat (float 6.000000e+00)
  %218 = fadd fast <3 x float> %217, splat (float -3.000000e+00)
  %219 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %218) #5
  %220 = fadd fast <3 x float> %219, splat (float -1.000000e+00)
  %221 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %220, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %222 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %221, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #5
  %223 = fmul fast float %177, 2.000000e+00
  %224 = fmul fast float %157, f0x3F666666
  %225 = fadd fast float %224, %223
  %226 = fmul fast float %25, 1.200000e+00
  %227 = fmul fast float %226, %213
  %228 = fmul fast float %227, %206
  %229 = fadd fast float %225, %228
  %230 = fmul fast float %124, %118
  %231 = fmul fast float %230, %156
  %232 = fmul fast float %231, %229
  %233 = fmul fast float %177, 6.000000e-02
  %234 = fadd fast float %232, %233
  %235 = fmul fast float %234, %116
  %236 = insertelement <3 x float> poison, float %235, i64 0
  %237 = shufflevector <3 x float> %236, <3 x float> poison, <3 x i32> zeroinitializer
  %238 = fmul fast <3 x float> %237, %222
  %239 = tail call fast float @air.fast_floor.f32(float %101) #5
  %240 = fmul fast float %239, f0x44619A3D
  %241 = tail call fast float @air.fast_sin.f32(float %240) #5
  %242 = fmul fast float %241, f0x472AEE8C
  %243 = tail call fast float @air.fast_fract.f32(float %242) #5
  %244 = fcmp fast oge float %243, 6.000000e-01
  %245 = tail call fast float @air.convert.f.f32.u.i1(i1 %244) #5
  %246 = tail call fast float @air.fast_fract.f32(float %101) #5
  %247 = fmul fast float %246, -5.000000e+00
  %248 = tail call fast float @air.fast_exp.f32(float %247) #5
  %249 = fmul fast float %245, %26
  %250 = fmul fast float %249, %248
  %251 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %252 = extractvalue { <4 x float>, i8 } %251, 0
  %253 = extractelement <4 x float> %252, i64 3
  %254 = fcmp fast ogt float %253, f0x3C23D70A
  br i1 %254, label %255, label %260

255:                                              ; preds = %192
  %256 = shufflevector <4 x float> %252, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %257 = shufflevector <4 x float> %252, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %258 = fdiv fast <3 x float> %256, %257
  %259 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %258, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  br label %260

260:                                              ; preds = %255, %192
  %261 = phi fast <3 x float> [ %259, %255 ], [ zeroinitializer, %192 ]
  %262 = tail call fast float @air.dot.v3f32(<3 x float> %261, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #5
  %263 = insertelement <3 x float> poison, float %262, i64 0
  %264 = shufflevector <3 x float> %263, <3 x float> poison, <3 x i32> zeroinitializer
  %265 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %264, <3 x float> %261, <3 x float> splat (float 6.000000e-01)) #5
  %266 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %265, <3 x float> zeroinitializer) #5
  %267 = insertelement <3 x float> poison, float %250, i64 0
  %268 = shufflevector <3 x float> %267, <3 x float> poison, <3 x i32> zeroinitializer
  %269 = fmul fast <3 x float> %266, splat (float 5.000000e-01)
  %270 = fmul fast <3 x float> %222, splat (float 5.000000e-02)
  %271 = fadd fast <3 x float> %269, %270
  %272 = fmul fast <3 x float> %271, %268
  %273 = fadd fast <3 x float> %272, %238
  %274 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %273, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %275 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #5
  %276 = insertelement <3 x float> poison, float %275, i64 0
  %277 = shufflevector <3 x float> %276, <3 x float> poison, <3 x i32> zeroinitializer
  %278 = shufflevector <4 x float> %16, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %279 = fmul fast <3 x float> %274, %278
  %280 = fmul fast <3 x float> %279, %277
  %281 = shufflevector <3 x float> %280, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %282 = extractelement <3 x float> %280, i64 0
  %283 = extractelement <3 x float> %280, i64 1
  %284 = extractelement <3 x float> %280, i64 2
  %285 = tail call fast float @air.fast_fmax.f32(float %283, float %284) #5
  %286 = tail call fast float @air.fast_fmax.f32(float %282, float %285) #5
  %287 = insertelement <4 x float> %281, float %286, i64 3
  br label %288

288:                                              ; preds = %260, %9
  %289 = phi <4 x float> [ %287, %260 ], [ zeroinitializer, %9 ]
  ret <4 x float> %289
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #15
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #15
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #15
  ret float %2
}

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %0) unnamed_addr #6 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #5
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #14
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = fmul fast <2 x float> %2, <float 1.233400e+02, float 4.562100e+02>
  %9 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %8, i32 0) #14
  %10 = fadd fast <2 x float> %9, splat (float 4.532000e+01)
  %11 = tail call fast float @air.dot.v2f32(<2 x float> %9, <2 x float> %10) #5
  %12 = insertelement <2 x float> poison, float %11, i64 0
  %13 = shufflevector <2 x float> %12, <2 x float> poison, <2 x i32> zeroinitializer
  %14 = fadd fast <2 x float> %13, %9
  %15 = extractelement <2 x float> %14, i64 0
  %16 = extractelement <2 x float> %14, i64 1
  %17 = fmul fast float %15, %16
  %18 = tail call fast float @air.fast_fract.f32(float %17) #5
  %19 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %20 = fmul fast <2 x float> %19, <float 1.233400e+02, float 4.562100e+02>
  %21 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %20, i32 0) #14
  %22 = fadd fast <2 x float> %21, splat (float 4.532000e+01)
  %23 = tail call fast float @air.dot.v2f32(<2 x float> %21, <2 x float> %22) #5
  %24 = insertelement <2 x float> poison, float %23, i64 0
  %25 = shufflevector <2 x float> %24, <2 x float> poison, <2 x i32> zeroinitializer
  %26 = fadd fast <2 x float> %25, %21
  %27 = extractelement <2 x float> %26, i64 0
  %28 = extractelement <2 x float> %26, i64 1
  %29 = fmul fast float %27, %28
  %30 = tail call fast float @air.fast_fract.f32(float %29) #5
  %31 = extractelement <2 x float> %7, i64 0
  %32 = tail call fast float @air.mix.f32(float %18, float %30, float %31) #5
  %33 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %34 = fmul fast <2 x float> %33, <float 1.233400e+02, float 4.562100e+02>
  %35 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %34, i32 0) #14
  %36 = fadd fast <2 x float> %35, splat (float 4.532000e+01)
  %37 = tail call fast float @air.dot.v2f32(<2 x float> %35, <2 x float> %36) #5
  %38 = insertelement <2 x float> poison, float %37, i64 0
  %39 = shufflevector <2 x float> %38, <2 x float> poison, <2 x i32> zeroinitializer
  %40 = fadd fast <2 x float> %39, %35
  %41 = extractelement <2 x float> %40, i64 0
  %42 = extractelement <2 x float> %40, i64 1
  %43 = fmul fast float %41, %42
  %44 = tail call fast float @air.fast_fract.f32(float %43) #5
  %45 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %46 = fmul fast <2 x float> %45, <float 1.233400e+02, float 4.562100e+02>
  %47 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %46, i32 0) #14
  %48 = fadd fast <2 x float> %47, splat (float 4.532000e+01)
  %49 = tail call fast float @air.dot.v2f32(<2 x float> %47, <2 x float> %48) #5
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fadd fast <2 x float> %51, %47
  %53 = extractelement <2 x float> %52, i64 0
  %54 = extractelement <2 x float> %52, i64 1
  %55 = fmul fast float %53, %54
  %56 = tail call fast float @air.fast_fract.f32(float %55) #5
  %57 = tail call fast float @air.mix.f32(float %44, float %56, float %31) #5
  %58 = extractelement <2 x float> %7, i64 1
  %59 = tail call fast float @air.mix.f32(float %32, float %57, float %58) #5
  ret float %59
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #7 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #7 align 2 {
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

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #9 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = extractelement <4 x float> %9, i64 3
  %11 = fcmp fast ogt float %10, f0x3C23D70A
  br i1 %11, label %12, label %17

12:                                               ; preds = %6
  %13 = shufflevector <4 x float> %9, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %14 = shufflevector <4 x float> %9, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %15 = fdiv fast <3 x float> %13, %14
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  br label %17

17:                                               ; preds = %12, %6
  %18 = phi fast <3 x float> [ %16, %12 ], [ zeroinitializer, %6 ]
  %19 = extractvalue { <4 x float>, i8 } %7, 0
  %20 = extractelement <4 x float> %19, i64 3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %38 = extractvalue { <4 x float>, i8 } %37, 0
  %39 = extractelement <4 x float> %38, i64 2
  %40 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } undef, float %20, 0
  %41 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %40, <3 x float> %18, 1
  %42 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %41, float %24, 2
  %43 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %42, float %26, 3
  %44 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %43, float %27, 4
  %45 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %44, float %28, 5
  %46 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %45, float %33, 6
  %47 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %46, float %34, 7
  %48 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %47, float %35, 8
  %49 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %48, float %36, 9
  %50 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %49, float %39, 10
  ret { float, <3 x float>, float, float, float, float, float, float, float, float, float } %50
}

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #7 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #8 = { convergent mustprogress nounwind willreturn }
attributes #9 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #10 = { convergent nounwind willreturn memory(argmem: read) }
attributes #11 = { convergent nobuiltin nounwind "no-builtins" }
attributes #12 = { convergent nobuiltin "no-builtins" }
attributes #13 = { convergent nounwind willreturn }
attributes #14 = { nounwind }
attributes #15 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!29, !30}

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
!15 = !{ptr @pl_lightning_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22, !23, !24, !25, !26, !27}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"depthMap"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"photo"}
!23 = !{i32 4, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"fieldMap"}
!24 = !{i32 5, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"infoMap"}
!25 = !{i32 6, !"air.texture", !"air.location_index", i32 4, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"flowMap"}
!26 = !{i32 7, !"air.texture", !"air.location_index", i32 5, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"cornerMap", !"air.arg_unused"}
!27 = !{i32 8, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !28, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pl_Uniforms", !"air.arg_name", !"u"}
!28 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB", i32 48, i32 16, i32 0, !"float4", !"field"}
!29 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!30 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!31 = !{!32}
!32 = distinct !{!32, !33, !"air-alias-scope-arg(8)"}
!33 = distinct !{!33, !"air-alias-scopes(pl_lightning_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
