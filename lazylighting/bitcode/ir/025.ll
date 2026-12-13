; ModuleID = 'air/025.bc'
source_filename = "frag_solid_color_masked"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.WarpParams = type { %"struct.metal::matrix", <4 x float>, <4 x float>, <2 x float>, float, float, <4 x float>, <4 x float>, <4 x float> }
%"struct.metal::matrix" = type { [3 x <3 x float>] }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @frag_solid_color_masked(<4 x float> noundef %0, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(144) "air-buffer-no-alias" %1, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(16) "air-buffer-no-alias" %2, ptr addrspace(1) %3, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) "air-buffer-no-alias" %4, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) "air-buffer-no-alias" %5, ptr addrspace(2) noundef readonly captures(none) "air-buffer-no-alias" %6, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) "air-buffer-no-alias" %7, ptr addrspace(2) readonly captures(none) %8, ptr addrspace(2) readonly captures(none) %9) local_unnamed_addr #0 {
  %11 = shufflevector <4 x float> %0, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %12 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 0, i32 0, i64 0
  %13 = load <3 x float>, ptr addrspace(2) %12, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %14 = shufflevector <4 x float> %0, <4 x float> undef, <3 x i32> zeroinitializer
  %15 = fmul fast <3 x float> %13, %14
  %16 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 0, i32 0, i64 1
  %17 = load <3 x float>, ptr addrspace(2) %16, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %18 = shufflevector <4 x float> %0, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %19 = fmul fast <3 x float> %17, %18
  %20 = fadd fast <3 x float> %19, %15
  %21 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 0, i32 0, i64 2
  %22 = load <3 x float>, ptr addrspace(2) %21, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %23 = fadd fast <3 x float> %20, %22
  %24 = extractelement <3 x float> %23, i64 2
  %25 = tail call fast float @air.fast_fabs.f32(float %24) #7
  %26 = fcmp fast olt float %25, f0x358637BD
  br i1 %26, label %700, label %27

27:                                               ; preds = %10
  %28 = shufflevector <3 x float> %23, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %29 = shufflevector <3 x float> %23, <3 x float> undef, <2 x i32> <i32 2, i32 2>
  %30 = fdiv fast <2 x float> %28, %29
  %31 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 5
  %32 = load float, ptr addrspace(2) %31, align 4, !tbaa !44, !alias.scope !33, !noalias !36
  %33 = fcmp fast ogt float %32, 0.000000e+00
  br i1 %33, label %34, label %668

34:                                               ; preds = %27
  %35 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %3, i32 0) #8, !alias.scope !48, !noalias !49
  %36 = icmp eq i32 %35, 0
  br i1 %36, label %668, label %37

37:                                               ; preds = %34
  %38 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 6
  %39 = load <4 x float>, ptr addrspace(2) %38, align 16, !alias.scope !33, !noalias !36
  %40 = extractelement <4 x float> %39, i64 1
  %41 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 7
  %42 = load <4 x float>, ptr addrspace(2) %41, align 16, !alias.scope !33, !noalias !36
  %43 = extractelement <4 x float> %42, i64 0
  %44 = tail call fast float @air.fast_fmax.f32(float %43, float 5.000000e-02) #7
  %45 = extractelement <4 x float> %42, i64 1
  %46 = tail call fast float @air.fast_fmax.f32(float %45, float 5.000000e-02) #7
  %47 = extractelement <4 x float> %42, i64 2
  %48 = tail call fast float @air.fast_fmax.f32(float %47, float 0.000000e+00) #7
  %49 = extractelement <4 x float> %42, i64 3
  %50 = tail call fast float @air.fast_clamp.f32(float %49, float -1.000000e+00, float 1.000000e+00) #7
  %51 = tail call fast float @air.fast_clamp.f32(float %48, float 0.000000e+00, float 1.000000e+00) #7
  %52 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) %8, <2 x float> %30, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9, !alias.scope !50, !noalias !51
  %53 = extractvalue { <4 x float>, i8 } %52, 0
  %54 = extractelement <4 x float> %53, i64 1
  %55 = fcmp fast ugt float %54, 3.000000e-03
  br i1 %55, label %56, label %700

56:                                               ; preds = %37
  %57 = extractelement <4 x float> %39, i64 2
  %58 = fadd fast float %57, 5.000000e-01
  %59 = tail call i32 @air.convert.s.i32.f.f32(float %58) #7
  switch i32 %59, label %531 [
    i32 1, label %60
    i32 2, label %259
    i32 3, label %337
    i32 4, label %412
  ]

60:                                               ; preds = %56
  %61 = fmul fast float %40, 3.000000e+00
  %62 = tail call fast float @air.fast_clamp.f32(float %45, float 0.000000e+00, float 1.000000e+00) #7
  %63 = fmul fast float %62, 4.000000e+00
  %64 = tail call fast float @air.fast_round.f32(float %63) #7
  %65 = tail call i32 @air.convert.s.i32.f.f32(float %64) #7
  %66 = fmul fast float %50, 7.200000e-01
  %67 = fmul fast float %48, f0x3C23D70A
  %68 = insertelement <2 x float> poison, float %67, i64 0
  %69 = shufflevector <2 x float> %68, <2 x float> poison, <2 x i32> zeroinitializer
  %70 = extractelement <2 x float> %30, i64 1
  %71 = fmul fast float %70, 1.400000e+01
  %72 = fmul fast float %40, 1.500000e+00
  %73 = fadd fast float %72, %71
  %74 = tail call fast float @air.fast_sin.f32(float %73) #7
  %75 = fmul fast float %70, 3.300000e+01
  %76 = fmul fast float %40, f0x3F30A3D7
  %77 = fsub fast float %75, %76
  %78 = tail call fast float @air.fast_sin.f32(float %77) #7
  %79 = fmul fast float %78, 5.000000e-01
  %80 = fadd fast float %79, %74
  %81 = insertelement <2 x float> undef, float %80, i64 0
  %82 = extractelement <2 x float> %30, i64 0
  %83 = fmul fast float %82, 1.200000e+01
  %84 = fmul fast float %40, 1.200000e+00
  %85 = fsub fast float %83, %84
  %86 = tail call fast float @air.fast_cos.f32(float %85) #7
  %87 = fmul fast float %82, 2.900000e+01
  %88 = fmul fast float %40, 9.300000e-01
  %89 = fadd fast float %88, %87
  %90 = tail call fast float @air.fast_cos.f32(float %89) #7
  %91 = fmul fast float %90, 5.000000e-01
  %92 = fadd fast float %91, %86
  %93 = insertelement <2 x float> %81, float %92, i64 1
  %94 = fmul fast <2 x float> %93, %69
  %95 = fmul fast <2 x float> %94, splat (float 1.800000e+00)
  %96 = shufflevector <2 x float> %95, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %97 = fmul fast float %48, 1.200000e-02
  %98 = insertelement <2 x float> poison, float %97, i64 0
  %99 = shufflevector <2 x float> %98, <2 x float> poison, <2 x i32> zeroinitializer
  %100 = fmul fast float %40, f0x3F4F5C2A
  %101 = fmul fast float %70, 9.000000e+00
  %102 = fadd fast float %100, %101
  %103 = tail call fast float @air.fast_sin.f32(float %102) #7
  %104 = insertelement <2 x float> undef, float %103, i64 0
  %105 = fmul fast float %40, f0x3F28F5C2
  %106 = fmul fast float %82, 8.000000e+00
  %107 = fadd fast float %105, %106
  %108 = tail call fast float @air.fast_cos.f32(float %107) #7
  %109 = insertelement <2 x float> %104, float %108, i64 1
  %110 = fmul fast <2 x float> %109, %99
  %111 = fadd fast <2 x float> %96, %110
  %112 = icmp slt i32 %65, 0
  br i1 %112, label %204, label %113

113:                                              ; preds = %60
  %114 = fdiv fast float 1.000000e+00, %44
  %115 = call i32 @llvm.umin.i32(i32 %65, i32 4)
  br label %116

116:                                              ; preds = %200, %113
  %117 = phi float [ 0.000000e+00, %113 ], [ %201, %200 ]
  %118 = phi i32 [ 0, %113 ], [ %202, %200 ]
  switch i32 %118, label %120 [
    i32 0, label %170
    i32 1, label %119
  ]

119:                                              ; preds = %116
  br label %170

120:                                              ; preds = %116
  %121 = tail call fast float @air.convert.f.f32.s.i32(i32 %118) #7
  %122 = fmul fast float %121, 2.800000e-03
  %123 = fadd fast float %122, 7.000000e-03
  %124 = fmul fast float %123, %48
  %125 = insertelement <2 x float> poison, float %124, i64 0
  %126 = shufflevector <2 x float> %125, <2 x float> poison, <2 x i32> zeroinitializer
  %127 = fmul fast float %121, 4.700000e+00
  %128 = fadd fast float %127, 1.000000e+01
  %129 = fmul fast float %128, %70
  %130 = fmul fast float %121, 7.000000e-02
  %131 = fadd fast float %130, 3.000000e-01
  %132 = fmul fast float %131, %61
  %133 = fmul fast float %121, 2.100000e+00
  %134 = fadd fast float %132, %133
  %135 = fadd fast float %134, %129
  %136 = tail call fast float @air.fast_sin.f32(float %135) #7
  %137 = fmul fast float %121, 5.300000e+00
  %138 = fadd fast float %137, 2.400000e+01
  %139 = fmul fast float %138, %70
  %140 = fmul fast float %121, 4.000000e-02
  %141 = fadd fast float %140, 1.800000e-01
  %142 = fmul fast float %141, %61
  %143 = fsub fast float %139, %142
  %144 = tail call fast float @air.fast_sin.f32(float %143) #7
  %145 = fmul fast float %144, 4.500000e-01
  %146 = fadd fast float %145, %136
  %147 = insertelement <2 x float> undef, float %146, i64 0
  %148 = fmul fast float %121, 4.200000e+00
  %149 = fadd fast float %148, 9.000000e+00
  %150 = fmul fast float %149, %82
  %151 = fmul fast float %121, 6.000000e-02
  %152 = fsub fast float -2.600000e-01, %151
  %153 = fmul fast float %152, %61
  %154 = fmul fast float %121, 1.700000e+00
  %155 = fadd fast float %150, %154
  %156 = fadd fast float %155, %153
  %157 = tail call fast float @air.fast_cos.f32(float %156) #7
  %158 = fmul fast float %121, 4.800000e+00
  %159 = fadd fast float %158, 2.200000e+01
  %160 = fmul fast float %159, %82
  %161 = fmul fast float %121, 5.000000e-02
  %162 = fadd fast float %161, 2.000000e-01
  %163 = fmul fast float %162, %61
  %164 = fadd fast float %160, %163
  %165 = tail call fast float @air.fast_cos.f32(float %164) #7
  %166 = fmul fast float %165, 4.500000e-01
  %167 = fadd fast float %166, %157
  %168 = insertelement <2 x float> %147, float %167, i64 1
  %169 = fmul fast <2 x float> %168, %126
  br label %170

170:                                              ; preds = %120, %119, %116
  %171 = phi <2 x float> [ %111, %119 ], [ %169, %120 ], [ %94, %116 ]
  %172 = fadd fast <2 x float> %171, %30
  %173 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) %8, <2 x float> %172, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9, !alias.scope !50, !noalias !51
  %174 = extractvalue { <4 x float>, i8 } %173, 0
  %175 = extractelement <4 x float> %174, i64 0
  %176 = fcmp fast ugt float %175, 4.500000e-02
  br i1 %176, label %177, label %200

177:                                              ; preds = %170
  %178 = fadd fast float %175, -5.000000e-02
  %179 = fmul fast float %178, f0x3F86BCA2
  %180 = tail call fast float @air.fast_clamp.f32(float %179, float 0.000000e+00, float 1.000000e+00) #7
  %181 = tail call fast float @air.fast_sqrt.f32(float %180) #7
  %182 = fsub fast float 1.000000e+00, %181
  %183 = extractelement <4 x float> %174, i64 2
  %184 = fcmp fast oge float %183, 5.000000e-01
  %185 = fneg fast float %182
  %186 = select fast i1 %184, float %185, float %182
  %187 = fsub fast float %186, %66
  %188 = tail call fast float @air.fast_fabs.f32(float %187) #7
  %189 = fsub fast float 1.000000e+00, %188
  %190 = tail call fast float @air.fast_fmax.f32(float %189, float 0.000000e+00) #7
  %191 = tail call fast float @air.fast_pow.f32(float %190, float 2.000000e+00) #7
  %192 = fmul fast float %191, f0x3F733333
  %193 = fadd fast float %192, 5.000000e-02
  %194 = tail call fast float @air.fast_pow.f32(float %193, float %114) #7
  %195 = tail call fast float @air.convert.f.f32.s.i32(i32 %118) #7
  %196 = fmul fast float %195, 2.500000e-01
  %197 = tail call fast float @air.mix.f32(float 1.000000e+00, float f0x3F51EB85, float %196) #7
  %198 = fmul fast float %197, %194
  %199 = tail call fast float @air.fast_fmax.f32(float %117, float %198) #7
  br label %200

200:                                              ; preds = %177, %170
  %201 = phi float [ %199, %177 ], [ %117, %170 ]
  %202 = add nuw nsw i32 %118, 1
  %203 = icmp eq i32 %118, %115
  br i1 %203, label %204, label %116, !llvm.loop !52

204:                                              ; preds = %200, %60
  %205 = phi float [ 0.000000e+00, %60 ], [ %201, %200 ]
  %206 = fcmp fast ugt float %205, 4.000000e-03
  br i1 %206, label %207, label %700

207:                                              ; preds = %204
  %208 = fmul fast float %82, 1.700000e+01
  %209 = fmul fast float %40, f0x3FE66667
  %210 = fadd fast float %209, %208
  %211 = tail call fast float @air.fast_sin.f32(float %210) #7
  %212 = fmul fast float %211, 4.500000e-01
  %213 = fmul fast float %70, 1.300000e+01
  %214 = fmul fast float %40, f0x3FACCCCC
  %215 = fsub fast float %213, %214
  %216 = tail call fast float @air.fast_cos.f32(float %215) #7
  %217 = fmul fast float %212, %216
  %218 = fadd fast float %217, 5.500000e-01
  %219 = fadd fast float %205, f0xBF51EB85
  %220 = fmul fast float %219, f0x40B6DB6D
  %221 = tail call fast float @air.fast_clamp.f32(float %220, float 0.000000e+00, float 1.000000e+00) #7
  %222 = fmul fast float %221, %221
  %223 = fmul fast float %221, 2.000000e+00
  %224 = fsub fast float 3.000000e+00, %223
  %225 = fmul fast float %222, %224
  %226 = tail call fast float @air.fast_pow.f32(float %205, float 1.150000e+00) #7
  %227 = fmul fast float %218, 4.500000e-01
  %228 = fadd fast float %227, 5.500000e-01
  %229 = tail call fast float @air.mix.f32(float 1.000000e+00, float %228, float %51) #7
  %230 = fmul fast float %229, %226
  %231 = load <4 x float>, ptr addrspace(2) %2, align 16, !alias.scope !54, !noalias !55
  %232 = shufflevector <4 x float> %231, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %233 = fmul fast float %32, 1.600000e+00
  %234 = fmul fast float %233, %230
  %235 = fadd fast float %234, 3.500000e-01
  %236 = insertelement <3 x float> poison, float %235, i64 0
  %237 = shufflevector <3 x float> %236, <3 x float> poison, <3 x i32> zeroinitializer
  %238 = fmul fast <3 x float> %237, %232
  %239 = insertelement <3 x float> poison, float %225, i64 0
  %240 = fmul fast <3 x float> %239, <float f0x3F733333, float poison, float poison>
  %241 = fmul fast float %40, 2.400000e+00
  %242 = tail call fast float @air.fast_sin.f32(float %241) #7
  %243 = fmul fast float %242, 1.000000e-01
  %244 = fadd fast float %243, f0x3F666666
  %245 = insertelement <3 x float> poison, float %244, i64 0
  %246 = fmul fast <3 x float> %240, %245
  %247 = shufflevector <3 x float> %246, <3 x float> poison, <3 x i32> zeroinitializer
  %248 = fadd fast <3 x float> %238, %247
  %249 = fmul fast float %230, f0x3F666666
  %250 = fadd fast float %249, %225
  %251 = tail call fast float @air.fast_clamp.f32(float %250, float 0.000000e+00, float 1.000000e+00) #7
  %252 = load float, ptr addrspace(2) %5, align 4, !tbaa !56, !alias.scope !57, !noalias !58
  %253 = extractelement <4 x float> %231, i64 3
  %254 = fmul fast float %253, %54
  %255 = fmul fast float %254, %251
  %256 = fmul fast float %255, %252
  %257 = shufflevector <3 x float> %248, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %258 = insertelement <4 x float> %257, float %256, i64 3
  br label %700

259:                                              ; preds = %56
  %260 = tail call fast float @air.fast_clamp.f32(float %47, float 0.000000e+00, float 1.000000e+00) #7
  %261 = tail call fast fastcc float @_ZL28neon_shifted_outline_falloffDv4_ff(<4 x float> noundef %53, float noundef %50) #10
  %262 = fdiv fast float 1.000000e+00, %44
  %263 = tail call fast float @air.fast_pow.f32(float %261, float %262) #7
  %264 = fcmp fast ugt float %263, 4.000000e-03
  br i1 %264, label %265, label %700

265:                                              ; preds = %259
  %266 = load i32, ptr addrspace(2) %7, align 4, !tbaa !59, !alias.scope !61, !noalias !62
  %267 = icmp eq i32 %266, 0
  br i1 %267, label %271, label %268

268:                                              ; preds = %265
  %269 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 3
  %270 = load <2 x float>, ptr addrspace(2) %269, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  br label %316

271:                                              ; preds = %316, %265
  %272 = phi float [ 0.000000e+00, %265 ], [ %334, %316 ]
  %273 = fadd fast float %263, -7.200000e-01
  %274 = fmul fast float %273, f0x40762763
  %275 = tail call fast float @air.fast_clamp.f32(float %274, float 0.000000e+00, float 1.000000e+00) #7
  %276 = fmul fast float %275, %275
  %277 = fmul fast float %275, 2.000000e+00
  %278 = fsub fast float 3.000000e+00, %277
  %279 = fmul fast float %276, %278
  %280 = tail call fast float @air.fast_pow.f32(float %263, float 1.600000e+00) #7
  %281 = fmul fast float %260, 3.500000e-01
  %282 = fmul fast float %272, 1.600000e+00
  %283 = fadd fast float %282, %281
  %284 = load <4 x float>, ptr addrspace(2) %2, align 16, !alias.scope !54, !noalias !55
  %285 = shufflevector <4 x float> %284, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %286 = fmul fast float %32, 2.800000e+00
  %287 = fmul fast float %286, %283
  %288 = fmul fast float %287, %280
  %289 = fadd fast float %288, 3.000000e-01
  %290 = insertelement <3 x float> poison, float %289, i64 0
  %291 = shufflevector <3 x float> %290, <3 x float> poison, <3 x i32> zeroinitializer
  %292 = fmul fast <3 x float> %291, %285
  %293 = fmul fast float %260, 3.000000e-01
  %294 = fmul fast float %272, 1.150000e+00
  %295 = fadd fast float %294, %293
  %296 = fmul fast float %279, %295
  %297 = insertelement <3 x float> poison, float %296, i64 0
  %298 = shufflevector <3 x float> %297, <3 x float> poison, <3 x i32> zeroinitializer
  %299 = fmul fast <3 x float> %298, <float f0x3F733333, float 1.000000e+00, float 1.000000e+00>
  %300 = fadd fast <3 x float> %292, %299
  %301 = fmul fast float %260, 5.500000e-01
  %302 = fadd fast float %272, %301
  %303 = fmul fast float %280, %302
  %304 = fmul fast float %260, 5.000000e-01
  %305 = fadd fast float %272, %304
  %306 = fmul fast float %279, %305
  %307 = fadd fast float %306, %303
  %308 = tail call fast float @air.fast_clamp.f32(float %307, float 0.000000e+00, float 1.000000e+00) #7
  %309 = load float, ptr addrspace(2) %5, align 4, !tbaa !56, !alias.scope !57, !noalias !58
  %310 = extractelement <4 x float> %284, i64 3
  %311 = fmul fast float %308, %54
  %312 = fmul fast float %311, %310
  %313 = fmul fast float %312, %309
  %314 = shufflevector <3 x float> %300, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %315 = insertelement <4 x float> %314, float %313, i64 3
  br label %700

316:                                              ; preds = %316, %268
  %317 = phi float [ 0.000000e+00, %268 ], [ %334, %316 ]
  %318 = phi i32 [ 0, %268 ], [ %335, %316 ]
  %319 = zext i32 %318 to i64
  %320 = getelementptr inbounds <4 x float>, ptr addrspace(2) %6, i64 %319
  %321 = load <4 x float>, ptr addrspace(2) %320, align 16, !tbaa !30, !alias.scope !63, !noalias !64
  %322 = shufflevector <4 x float> %321, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %323 = fsub fast <2 x float> %30, %322
  %324 = fmul fast <2 x float> %323, %270
  %325 = extractelement <4 x float> %321, i64 3
  %326 = tail call fast float @air.fast_fmax.f32(float %325, float 1.000000e+00) #7
  %327 = extractelement <4 x float> %321, i64 2
  %328 = tail call fast float @air.dot.v2f32(<2 x float> %324, <2 x float> %324) #7
  %329 = fneg fast float %328
  %330 = fmul fast float %326, %326
  %331 = fdiv fast float %329, %330
  %332 = tail call fast float @air.fast_exp.f32(float %331) #7
  %333 = fmul fast float %332, %327
  %334 = tail call fast float @air.fast_fmax.f32(float %317, float %333) #7
  %335 = add nuw i32 %318, 1
  %336 = icmp eq i32 %335, %266
  br i1 %336, label %271, label %316, !llvm.loop !65

337:                                              ; preds = %56
  %338 = tail call fast fastcc float @_ZL28neon_shifted_outline_falloffDv4_ff(<4 x float> noundef %53, float noundef %50) #10
  %339 = fdiv fast float 1.000000e+00, %44
  %340 = tail call fast float @air.fast_pow.f32(float %338, float %339) #7
  %341 = fcmp fast ugt float %340, 4.000000e-03
  br i1 %341, label %342, label %700

342:                                              ; preds = %337
  %343 = fmul fast float %40, 1.600000e+00
  %344 = fmul fast float %40, 4.000000e-01
  %345 = tail call fast float @air.fast_sin.f32(float %344) #7
  %346 = fadd fast float %345, %343
  %347 = tail call fast float @air.fast_sin.f32(float %346) #7
  %348 = fmul fast float %347, 5.000000e-01
  %349 = fadd fast float %348, 5.000000e-01
  %350 = fmul fast float %347, 1.500000e-01
  %351 = fadd fast float %340, -2.700000e-01
  %352 = fadd fast float %351, %350
  %353 = fadd fast float %350, 7.300000e-01
  %354 = fdiv fast float %352, %353
  %355 = tail call fast float @air.fast_clamp.f32(float %354, float 0.000000e+00, float 1.000000e+00) #7
  %356 = fmul fast float %355, %355
  %357 = fmul fast float %355, 2.000000e+00
  %358 = fsub fast float 3.000000e+00, %357
  %359 = fmul fast float %356, %358
  %360 = fadd fast float %340, -7.500000e-01
  %361 = fmul fast float %360, f0x408B2163
  %362 = tail call fast float @air.fast_clamp.f32(float %361, float 0.000000e+00, float 1.000000e+00) #7
  %363 = fmul fast float %362, %362
  %364 = fmul fast float %362, 2.000000e+00
  %365 = fsub fast float 3.000000e+00, %364
  %366 = fmul fast float %363, %365
  %367 = tail call fast float @air.fast_sin.f32(float %343) #7
  %368 = fmul fast float %367, 3.000000e-01
  %369 = fadd fast float %368, f0x3F333333
  %370 = fmul fast float %366, %369
  %371 = extractelement <2 x float> %30, i64 0
  %372 = extractelement <2 x float> %30, i64 1
  %373 = fadd fast float %371, %372
  %374 = fmul fast float %373, 2.400000e+01
  %375 = fmul fast float %40, 2.600000e+00
  %376 = fsub fast float %374, %375
  %377 = tail call fast float @air.fast_sin.f32(float %376) #7
  %378 = fdiv fast float 1.400000e+00, %46
  %379 = tail call fast float @air.fast_pow.f32(float %359, float %378) #7
  %380 = fmul fast float %349, 5.000000e-01
  %381 = fadd fast float %380, 5.000000e-01
  %382 = fmul fast float %377, 2.000000e-01
  %383 = fadd fast float %382, 8.000000e-01
  %384 = tail call fast float @air.mix.f32(float 1.000000e+00, float %383, float %51) #7
  %385 = load <4 x float>, ptr addrspace(2) %2, align 16, !alias.scope !54, !noalias !55
  %386 = shufflevector <4 x float> %385, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %387 = fmul fast float %32, 2.600000e+00
  %388 = fmul fast float %387, %381
  %389 = fmul fast float %388, %379
  %390 = fmul fast float %389, %384
  %391 = fadd fast float %390, 4.000000e-01
  %392 = insertelement <3 x float> poison, float %391, i64 0
  %393 = shufflevector <3 x float> %392, <3 x float> poison, <3 x i32> zeroinitializer
  %394 = fmul fast <3 x float> %393, %386
  %395 = insertelement <3 x float> poison, float %370, i64 0
  %396 = shufflevector <3 x float> %395, <3 x float> poison, <3 x i32> zeroinitializer
  %397 = fmul fast <3 x float> %396, <float 1.000000e+00, float 8.500000e-01, float f0x3F733333>
  %398 = fadd fast <3 x float> %394, %397
  %399 = tail call fast float @air.fast_pow.f32(float %359, float 1.200000e+00) #7
  %400 = fmul fast float %349, 4.000000e-01
  %401 = fadd fast float %400, 6.000000e-01
  %402 = fmul fast float %399, %401
  %403 = fadd fast float %402, %370
  %404 = tail call fast float @air.fast_clamp.f32(float %403, float 0.000000e+00, float 1.000000e+00) #7
  %405 = load float, ptr addrspace(2) %5, align 4, !tbaa !56, !alias.scope !57, !noalias !58
  %406 = extractelement <4 x float> %385, i64 3
  %407 = fmul fast float %406, %54
  %408 = fmul fast float %407, %404
  %409 = fmul fast float %408, %405
  %410 = shufflevector <3 x float> %398, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %411 = insertelement <4 x float> %410, float %409, i64 3
  br label %700

412:                                              ; preds = %56
  %413 = tail call fast float @air.fast_clamp.f32(float %45, float 0.000000e+00, float 2.000000e+00) #7
  %414 = fcmp fast ugt float %413, 1.000000e+00
  br i1 %414, label %417, label %415

415:                                              ; preds = %412
  %416 = tail call fast float @air.mix.f32(float 7.200000e+01, float 1.800000e+01, float %413) #7
  br label %420

417:                                              ; preds = %412
  %418 = fadd fast float %413, -1.000000e+00
  %419 = tail call fast float @air.mix.f32(float 1.800000e+01, float 6.000000e+00, float %418) #7
  br label %420

420:                                              ; preds = %417, %415
  %421 = phi fast float [ %416, %415 ], [ %419, %417 ]
  %422 = fmul fast float %421, 2.150000e+00
  %423 = fmul fast float %48, 2.000000e-03
  %424 = insertelement <2 x float> poison, float %423, i64 0
  %425 = shufflevector <2 x float> %424, <2 x float> poison, <2 x i32> zeroinitializer
  %426 = extractelement <2 x float> %30, i64 1
  %427 = fmul fast float %421, %426
  %428 = fmul fast float %40, 5.000000e+00
  %429 = fadd fast float %427, %428
  %430 = tail call fast float @air.fast_sin.f32(float %429) #7
  %431 = fmul fast float %422, %426
  %432 = fmul fast float %40, 9.000000e+00
  %433 = fsub fast float %431, %432
  %434 = tail call fast float @air.fast_sin.f32(float %433) #7
  %435 = fmul fast float %434, 6.000000e-01
  %436 = fadd fast float %435, %430
  %437 = insertelement <2 x float> undef, float %436, i64 0
  %438 = extractelement <2 x float> %30, i64 0
  %439 = fmul fast float %438, f0x3F70A3D7
  %440 = fmul fast float %439, %421
  %441 = fmul fast float %40, 4.400000e+00
  %442 = fsub fast float %440, %441
  %443 = tail call fast float @air.fast_cos.f32(float %442) #7
  %444 = fmul fast float %438, f0x3F733333
  %445 = fmul fast float %444, %422
  %446 = fmul fast float %40, 8.000000e+00
  %447 = fadd fast float %445, %446
  %448 = tail call fast float @air.fast_cos.f32(float %447) #7
  %449 = fmul fast float %448, 6.000000e-01
  %450 = fadd fast float %449, %443
  %451 = insertelement <2 x float> %437, float %450, i64 1
  %452 = fmul fast <2 x float> %451, %425
  %453 = fadd fast <2 x float> %452, %30
  %454 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) %8, <2 x float> %453, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9, !alias.scope !50, !noalias !51
  %455 = extractvalue { <4 x float>, i8 } %454, 0
  %456 = extractelement <4 x float> %455, i64 0
  %457 = fcmp fast ugt float %456, 4.500000e-02
  br i1 %457, label %458, label %700

458:                                              ; preds = %420
  %459 = fadd fast float %456, -5.000000e-02
  %460 = fmul fast float %459, f0x3F86BCA2
  %461 = tail call fast float @air.fast_clamp.f32(float %460, float 0.000000e+00, float 1.000000e+00) #7
  %462 = tail call fast float @air.fast_sqrt.f32(float %461) #7
  %463 = fsub fast float 1.000000e+00, %462
  %464 = extractelement <4 x float> %455, i64 2
  %465 = fcmp fast oge float %464, 5.000000e-01
  %466 = fneg fast float %463
  %467 = select fast i1 %465, float %466, float %463
  %468 = fmul fast float %50, 7.200000e-01
  %469 = fadd fast float %44, -3.000000e-01
  %470 = fmul fast float %469, f0x3EE8BA2E
  %471 = tail call fast float @air.fast_clamp.f32(float %470, float 0.000000e+00, float 1.000000e+00) #7
  %472 = tail call fast float @air.mix.f32(float 2.500000e-02, float 2.000000e-01, float %471) #7
  %473 = tail call fast float @air.fwidth.f32(float %467) #11
  %474 = fmul fast float %473, 1.250000e+00
  %475 = tail call fast float @air.fast_clamp.f32(float %474, float 4.000000e-03, float 1.200000e-02) #7
  %476 = fsub fast float %467, %468
  %477 = tail call fast float @air.fast_fabs.f32(float %476) #7
  %478 = fsub fast float %477, %472
  %479 = fdiv fast float %478, %475
  %480 = tail call fast float @air.fast_clamp.f32(float %479, float 0.000000e+00, float 1.000000e+00) #7
  %481 = fmul fast float %480, %480
  %482 = fmul fast float %480, 2.000000e+00
  %483 = fsub fast float 3.000000e+00, %482
  %484 = fmul fast float %481, %483
  %485 = fsub fast float f0x3F51EB85, %484
  %486 = fmul fast float %485, f0x402CF915
  %487 = tail call fast float @air.fast_clamp.f32(float %486, float 0.000000e+00, float 1.000000e+00) #7
  %488 = fmul fast float %487, %487
  %489 = fmul fast float %487, 2.000000e+00
  %490 = fsub fast float 3.000000e+00, %489
  %491 = fmul fast float %488, %490
  %492 = fcmp fast ugt float %491, 4.000000e-03
  br i1 %492, label %493, label %700

493:                                              ; preds = %458
  %494 = fmul fast float %40, 7.300000e+00
  %495 = fmul fast float %438, 9.000000e+01
  %496 = fadd fast float %494, %495
  %497 = tail call fast float @air.fast_sin.f32(float %496) #7
  %498 = fmul fast float %497, 4.500000e-01
  %499 = fmul fast float %40, 5.100000e+00
  %500 = fmul fast float %426, 7.000000e+01
  %501 = fsub fast float %499, %500
  %502 = tail call fast float @air.fast_sin.f32(float %501) #7
  %503 = fmul fast float %498, %502
  %504 = fadd fast float %503, 5.500000e-01
  %505 = fmul fast float %504, %504
  %506 = fmul fast float %505, 4.000000e-01
  %507 = fadd fast float %506, 6.000000e-01
  %508 = tail call fast float @air.mix.f32(float 1.000000e+00, float %507, float %51) #7
  %509 = load <4 x float>, ptr addrspace(2) %2, align 16, !alias.scope !54, !noalias !55
  %510 = shufflevector <4 x float> %509, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %511 = fmul fast float %40, 2.700000e+00
  %512 = tail call fast float @air.fast_sin.f32(float %511) #7
  %513 = fmul fast float %512, 3.000000e-01
  %514 = fadd fast float %513, 3.000000e-01
  %515 = insertelement <3 x float> poison, float %514, i64 0
  %516 = shufflevector <3 x float> %515, <3 x float> poison, <3 x i32> zeroinitializer
  %517 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %510, <3 x float> <float 1.000000e+00, float 8.500000e-01, float 3.000000e-01>, <3 x float> %516) #7
  %518 = fmul fast float %491, 2.200000e+00
  %519 = fmul fast float %518, %508
  %520 = insertelement <3 x float> poison, float %519, i64 0
  %521 = shufflevector <3 x float> %520, <3 x float> poison, <3 x i32> zeroinitializer
  %522 = fmul fast <3 x float> %517, %521
  %523 = tail call fast float @air.fast_clamp.f32(float %491, float 0.000000e+00, float 1.000000e+00) #7
  %524 = load float, ptr addrspace(2) %5, align 4, !tbaa !56, !alias.scope !57, !noalias !58
  %525 = extractelement <4 x float> %509, i64 3
  %526 = fmul fast float %525, %54
  %527 = fmul fast float %526, %523
  %528 = fmul fast float %527, %524
  %529 = shufflevector <3 x float> %522, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %530 = insertelement <4 x float> %529, float %528, i64 3
  br label %700

531:                                              ; preds = %56
  %532 = extractelement <2 x float> %30, i64 1
  %533 = fmul fast float %532, 9.000000e+01
  %534 = fmul fast float %40, 7.000000e+00
  %535 = fadd fast float %534, %533
  %536 = tail call fast float @air.fast_sin.f32(float %535) #7
  %537 = fmul fast float %532, 2.170000e+02
  %538 = fmul fast float %40, 1.300000e+01
  %539 = fsub fast float %537, %538
  %540 = tail call fast float @air.fast_sin.f32(float %539) #7
  %541 = fmul fast float %540, 6.000000e-01
  %542 = fadd fast float %541, %536
  %543 = insertelement <2 x float> undef, float %542, i64 0
  %544 = extractelement <2 x float> %30, i64 0
  %545 = fmul fast float %544, 9.000000e+01
  %546 = fmul fast float %40, 6.000000e+00
  %547 = fsub fast float %545, %546
  %548 = tail call fast float @air.fast_cos.f32(float %547) #7
  %549 = fmul fast float %544, 1.910000e+02
  %550 = fmul fast float %40, 1.100000e+01
  %551 = fadd fast float %550, %549
  %552 = tail call fast float @air.fast_cos.f32(float %551) #7
  %553 = fmul fast float %552, 6.000000e-01
  %554 = fadd fast float %553, %548
  %555 = insertelement <2 x float> %543, float %554, i64 1
  %556 = fmul fast float %48, 3.500000e-03
  %557 = insertelement <2 x float> poison, float %556, i64 0
  %558 = shufflevector <2 x float> %557, <2 x float> poison, <2 x i32> zeroinitializer
  %559 = fmul fast <2 x float> %555, %558
  %560 = fadd fast <2 x float> %559, %30
  %561 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) %8, <2 x float> %560, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9, !alias.scope !50, !noalias !51
  %562 = extractvalue { <4 x float>, i8 } %561, 0
  %563 = tail call fast fastcc float @_ZL28neon_shifted_outline_falloffDv4_ff(<4 x float> noundef %562, float noundef %50) #10
  %564 = insertelement <2 x float> poison, float %48, i64 0
  %565 = shufflevector <2 x float> %564, <2 x float> poison, <2 x i32> zeroinitializer
  %566 = fmul fast <2 x float> %555, splat (float -5.000000e-03)
  %567 = shufflevector <2 x float> %566, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %568 = fmul fast float %40, 3.100000e+00
  %569 = fmul fast float %532, 4.700000e+01
  %570 = fadd fast float %568, %569
  %571 = tail call fast float @air.fast_sin.f32(float %570) #7
  %572 = fmul fast float %571, 4.000000e-03
  %573 = insertelement <2 x float> undef, float %572, i64 0
  %574 = fmul fast float %40, 2.600000e+00
  %575 = fmul fast float %544, 4.300000e+01
  %576 = fadd fast float %574, %575
  %577 = tail call fast float @air.fast_cos.f32(float %576) #7
  %578 = fmul fast float %577, 4.000000e-03
  %579 = insertelement <2 x float> %573, float %578, i64 1
  %580 = fadd fast <2 x float> %579, %567
  %581 = fmul fast <2 x float> %580, %565
  %582 = fadd fast <2 x float> %581, %30
  %583 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) %8, <2 x float> %582, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9, !alias.scope !50, !noalias !51
  %584 = extractvalue { <4 x float>, i8 } %583, 0
  %585 = tail call fast fastcc float @_ZL28neon_shifted_outline_falloffDv4_ff(<4 x float> noundef %584, float noundef %50) #10
  %586 = fmul fast float %585, 8.000000e-01
  %587 = tail call fast float @air.fast_fmax.f32(float %563, float %586) #7
  %588 = fdiv fast float 1.000000e+00, %44
  %589 = tail call fast float @air.fast_pow.f32(float %587, float %588) #7
  %590 = fcmp fast ugt float %589, 4.000000e-03
  br i1 %590, label %591, label %700

591:                                              ; preds = %531
  %592 = fadd fast float %589, f0xBF333333
  %593 = fmul fast float %592, f0x40649247
  %594 = tail call fast float @air.fast_clamp.f32(float %593, float 0.000000e+00, float 1.000000e+00) #7
  %595 = fmul fast float %594, %594
  %596 = fmul fast float %594, 2.000000e+00
  %597 = fsub fast float 3.000000e+00, %596
  %598 = fmul fast float %595, %597
  %599 = fdiv fast float 1.700000e+00, %46
  %600 = tail call fast float @air.fast_pow.f32(float %589, float %599) #7
  %601 = fadd fast float %544, %532
  %602 = fmul fast float %601, 4.000000e+01
  %603 = fmul fast float %40, 3.000000e+00
  %604 = fadd fast float %603, %602
  %605 = tail call fast float @air.fast_sin.f32(float %604) #7
  %606 = fmul fast float %605, 5.000000e-01
  %607 = fsub fast float %544, %532
  %608 = fmul fast float %607, 3.100000e+01
  %609 = fmul fast float %40, 2.200000e+00
  %610 = fsub fast float %608, %609
  %611 = tail call fast float @air.fast_sin.f32(float %610) #7
  %612 = fmul fast float %606, %611
  %613 = fadd fast float %612, 5.000000e-01
  %614 = fmul fast float %40, 9.000000e+00
  %615 = fmul fast float %601, 1.600000e+02
  %616 = fadd fast float %614, %615
  %617 = tail call fast float @air.fast_sin.f32(float %616) #7
  %618 = fmul fast float %617, 3.500000e-01
  %619 = fmul fast float %40, 6.300000e+00
  %620 = fmul fast float %607, 1.320000e+02
  %621 = fsub fast float %619, %620
  %622 = tail call fast float @air.fast_sin.f32(float %621) #7
  %623 = fmul fast float %618, %622
  %624 = fadd fast float %623, 8.000000e-01
  %625 = load <4 x float>, ptr addrspace(2) %2, align 16, !alias.scope !54, !noalias !55
  %626 = shufflevector <4 x float> %625, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %627 = fmul fast float %40, 6.000000e-01
  %628 = tail call fast float @air.fast_sin.f32(float %627) #7
  %629 = fmul fast float %628, 2.000000e-01
  %630 = fadd fast float %629, 2.000000e-01
  %631 = insertelement <3 x float> poison, float %630, i64 0
  %632 = shufflevector <3 x float> %631, <3 x float> poison, <3 x i32> zeroinitializer
  %633 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %626, <3 x float> <float 2.000000e-01, float f0x3F666666, float 1.000000e+00>, <3 x float> %632) #7
  %634 = fmul fast float %613, 4.500000e-01
  %635 = fadd fast float %634, 5.500000e-01
  %636 = fmul fast float %635, %624
  %637 = tail call fast float @air.mix.f32(float 1.000000e+00, float %636, float %51) #7
  %638 = fmul fast float %32, 2.400000e+00
  %639 = fmul fast float %638, %600
  %640 = fmul fast float %639, %637
  %641 = fadd fast float %640, 5.000000e-01
  %642 = insertelement <3 x float> poison, float %641, i64 0
  %643 = shufflevector <3 x float> %642, <3 x float> poison, <3 x i32> zeroinitializer
  %644 = fmul fast <3 x float> %643, %633
  %645 = insertelement <3 x float> poison, float %598, i64 0
  %646 = shufflevector <3 x float> %645, <3 x float> poison, <3 x i32> zeroinitializer
  %647 = fmul fast <3 x float> %646, <float 9.200000e-01, float 1.000000e+00, float f0x3F733333>
  %648 = fmul fast float %40, 5.000000e+00
  %649 = fmul fast float %544, 3.000000e+01
  %650 = fadd fast float %648, %649
  %651 = tail call fast float @air.fast_sin.f32(float %650) #7
  %652 = fmul fast float %651, 2.500000e-01
  %653 = fadd fast float %652, 8.500000e-01
  %654 = insertelement <3 x float> poison, float %653, i64 0
  %655 = shufflevector <3 x float> %654, <3 x float> poison, <3 x i32> zeroinitializer
  %656 = fmul fast <3 x float> %647, %655
  %657 = fadd fast <3 x float> %644, %656
  %658 = fmul fast float %600, 1.250000e+00
  %659 = fadd fast float %598, %658
  %660 = tail call fast float @air.fast_clamp.f32(float %659, float 0.000000e+00, float 1.000000e+00) #7
  %661 = load float, ptr addrspace(2) %5, align 4, !tbaa !56, !alias.scope !57, !noalias !58
  %662 = extractelement <4 x float> %625, i64 3
  %663 = fmul fast float %662, %54
  %664 = fmul fast float %663, %660
  %665 = fmul fast float %664, %661
  %666 = shufflevector <3 x float> %657, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %667 = insertelement <4 x float> %666, float %665, i64 3
  br label %700

668:                                              ; preds = %34, %27
  %669 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 6
  %670 = load <4 x float>, ptr addrspace(2) %669, align 16, !alias.scope !33, !noalias !36
  %671 = extractelement <4 x float> %670, i64 3
  %672 = fcmp fast ogt float %671, 5.000000e-01
  br i1 %672, label %673, label %678

673:                                              ; preds = %668
  %674 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 3
  %675 = load <2 x float>, ptr addrspace(2) %674, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %676 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %675, <2 x float> splat (float 1.000000e+00)) #7
  %677 = fdiv fast <2 x float> %11, %676
  br label %678

678:                                              ; preds = %673, %668
  %679 = phi fast <2 x float> [ %677, %673 ], [ %30, %668 ]
  %680 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %3, i32 0) #8, !alias.scope !48, !noalias !49
  %681 = icmp eq i32 %680, 0
  br i1 %681, label %686, label %682

682:                                              ; preds = %678
  %683 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) %9, <2 x float> %679, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9, !alias.scope !50, !noalias !51
  %684 = extractvalue { <4 x float>, i8 } %683, 0
  %685 = extractelement <4 x float> %684, i64 0
  br label %686

686:                                              ; preds = %682, %678
  %687 = phi float [ %685, %682 ], [ 1.000000e+00, %678 ]
  %688 = load i32, ptr addrspace(2) %4, align 4, !tbaa !59, !alias.scope !66, !noalias !67
  %689 = icmp eq i32 %688, 0
  %690 = fsub fast float 1.000000e+00, %687
  %691 = select i1 %689, float %687, float %690
  %692 = fcmp fast ugt float %691, 1.000000e-03
  br i1 %692, label %693, label %700

693:                                              ; preds = %686
  %694 = load <4 x float>, ptr addrspace(2) %2, align 16, !tbaa !30, !alias.scope !54, !noalias !55
  %695 = extractelement <4 x float> %694, i64 3
  %696 = fmul fast float %695, %691
  %697 = load float, ptr addrspace(2) %5, align 4, !tbaa !56, !alias.scope !57, !noalias !58
  %698 = fmul fast float %696, %697
  %699 = insertelement <4 x float> %694, float %698, i64 3
  br label %700

700:                                              ; preds = %693, %686, %591, %531, %493, %458, %420, %342, %337, %271, %259, %207, %204, %37, %10
  %701 = phi <4 x float> [ zeroinitializer, %10 ], [ zeroinitializer, %37 ], [ %258, %207 ], [ zeroinitializer, %204 ], [ %315, %271 ], [ zeroinitializer, %259 ], [ %411, %342 ], [ zeroinitializer, %337 ], [ zeroinitializer, %420 ], [ %530, %493 ], [ zeroinitializer, %458 ], [ %667, %591 ], [ zeroinitializer, %531 ], [ %699, %693 ], [ zeroinitializer, %686 ]
  ret <4 x float> %701
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #3

; Function Attrs: inlinehint mustprogress nofree nosync nounwind willreturn memory(none)
define internal fastcc float @_ZL28neon_shifted_outline_falloffDv4_ff(<4 x float> noundef %0, float noundef %1) unnamed_addr #4 {
  %3 = extractelement <4 x float> %0, i64 0
  %4 = fcmp fast ugt float %3, 4.500000e-02
  br i1 %4, label %5, label %24

5:                                                ; preds = %2
  %6 = fadd fast float %3, -5.000000e-02
  %7 = fmul fast float %6, f0x3F86BCA2
  %8 = tail call fast float @air.fast_clamp.f32(float %7, float 0.000000e+00, float 1.000000e+00) #7
  %9 = tail call fast float @air.fast_sqrt.f32(float %8) #7
  %10 = fsub fast float 1.000000e+00, %9
  %11 = extractelement <4 x float> %0, i64 2
  %12 = fcmp fast oge float %11, 5.000000e-01
  %13 = fneg fast float %10
  %14 = select fast i1 %12, float %13, float %10
  %15 = tail call fast float @air.fast_clamp.f32(float %1, float -1.000000e+00, float 1.000000e+00) #7
  %16 = fmul fast float %15, 7.200000e-01
  %17 = fsub fast float %14, %16
  %18 = tail call fast float @air.fast_fabs.f32(float %17) #7
  %19 = fsub fast float 1.000000e+00, %18
  %20 = tail call fast float @air.fast_fmax.f32(float %19, float 0.000000e+00) #7
  %21 = tail call fast float @air.fast_pow.f32(float %20, float 2.000000e+00) #7
  %22 = fmul fast float %21, f0x3F733333
  %23 = fadd fast float %22, 5.000000e-02
  br label %24

24:                                               ; preds = %5, %2
  %25 = phi float [ %23, %5 ], [ 0.000000e+00, %2 ]
  ret float %25
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #3

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #3

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #3

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #2 = { mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #4 = { inlinehint mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #7 = { nounwind willreturn memory(none) }
attributes #8 = { nounwind willreturn memory(argmem: read) }
attributes #9 = { convergent nounwind willreturn memory(argmem: read) }
attributes #10 = { nobuiltin "no-builtins" }
attributes #11 = { convergent nounwind willreturn }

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
!15 = !{ptr @frag_solid_color_masked, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !22, !23, !24, !25, !26, !27, !28, !29}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"inPos"}
!20 = !{i32 1, !"air.buffer", !"air.buffer_size", i32 144, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !21, !"air.arg_type_size", i32 144, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"WarpParams", !"air.arg_name", !"p"}
!21 = !{i32 0, i32 48, i32 0, !"float3x3", !"H", i32 48, i32 16, i32 0, !"float4", !"crop", i32 64, i32 16, i32 0, !"float4", !"sphere", i32 80, i32 8, i32 0, !"float2", !"renderSize", i32 88, i32 4, i32 0, !"float", !"sampleMode", i32 92, i32 4, i32 0, !"float", !"glow", i32 96, i32 16, i32 0, !"float4", !"warpField", i32 112, i32 16, i32 0, !"float4", !"glowParams", i32 128, i32 16, i32 0, !"float4", !"key"}
!22 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 16, !"air.location_index", i32 1, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 16, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"float4", !"air.arg_name", !"color"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"maskTex"}
!24 = !{i32 4, !"air.buffer", !"air.buffer_size", i32 4, !"air.location_index", i32 2, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"uint", !"air.arg_name", !"invertMask"}
!25 = !{i32 5, !"air.buffer", !"air.buffer_size", i32 4, !"air.location_index", i32 3, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"float", !"air.arg_name", !"opacity"}
!26 = !{i32 6, !"air.buffer", !"air.location_index", i32 4, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 16, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"float4", !"air.arg_name", !"glowHeads"}
!27 = !{i32 7, !"air.buffer", !"air.buffer_size", i32 4, !"air.location_index", i32 5, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"uint", !"air.arg_name", !"glowHeadCount"}
!28 = !{i32 8, !"air.sampler", !"air.location_index", i32 0, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"texSamp"}
!29 = !{i32 9, !"air.sampler", !"air.location_index", i32 1, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"maskSamp"}
!30 = !{!31, !31, i64 0}
!31 = !{!"omnipotent char", !32, i64 0}
!32 = !{!"Simple C++ TBAA"}
!33 = !{!34}
!34 = distinct !{!34, !35, !"air-alias-scope-arg(1)"}
!35 = distinct !{!35, !"air-alias-scopes(frag_solid_color_masked)"}
!36 = !{!37, !38, !39, !40, !41, !42, !43}
!37 = distinct !{!37, !35, !"air-alias-scope-arg(2)"}
!38 = distinct !{!38, !35, !"air-alias-scope-textures"}
!39 = distinct !{!39, !35, !"air-alias-scope-arg(4)"}
!40 = distinct !{!40, !35, !"air-alias-scope-arg(5)"}
!41 = distinct !{!41, !35, !"air-alias-scope-arg(6)"}
!42 = distinct !{!42, !35, !"air-alias-scope-arg(7)"}
!43 = distinct !{!43, !35, !"air-alias-scope-samplers"}
!44 = !{!45, !47, i64 92}
!45 = !{!"_ZTS10WarpParams", !46, i64 0, !31, i64 48, !31, i64 64, !31, i64 80, !47, i64 88, !47, i64 92, !31, i64 96, !31, i64 112, !31, i64 128}
!46 = !{!"_ZTSN5metal6matrixIfLi3ELi3EvEE", !31, i64 0}
!47 = !{!"float", !31, i64 0}
!48 = !{!38}
!49 = !{!34, !37, !39, !40, !41, !42, !43}
!50 = !{!38, !43}
!51 = !{!34, !37, !39, !40, !41, !42}
!52 = distinct !{!52, !53}
!53 = !{!"llvm.loop.mustprogress"}
!54 = !{!37}
!55 = !{!34, !38, !39, !40, !41, !42, !43}
!56 = !{!47, !47, i64 0}
!57 = !{!40}
!58 = !{!34, !37, !38, !39, !41, !42, !43}
!59 = !{!60, !60, i64 0}
!60 = !{!"int", !31, i64 0}
!61 = !{!42}
!62 = !{!34, !37, !38, !39, !40, !41, !43}
!63 = !{!41}
!64 = !{!34, !37, !38, !39, !40, !42, !43}
!65 = distinct !{!65, !53}
!66 = !{!39}
!67 = !{!34, !37, !38, !40, !41, !42, !43}
