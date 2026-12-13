; ModuleID = 'air/121.bc'
source_filename = "fl_fairy_lights_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BJ_Uniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x float> @fl_fairy_lights_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 4
  %5 = load float, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !28
  %6 = tail call fast float @air.fast_clamp.f32(float %5, float 1.000000e-01, float 1.000000e+01) #3
  %7 = extractelement <2 x float> %1, i64 0
  %8 = fmul fast float %6, %7
  %9 = extractelement <2 x float> %1, i64 1
  %10 = insertelement <2 x float> %1, float %8, i64 0
  %11 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %12 = load <2 x float>, ptr addrspace(2) %11, align 8, !alias.scope !28
  %13 = extractelement <2 x float> %12, i64 1
  %14 = tail call fast float @air.fast_fmax.f32(float %13, float 1.000000e+00) #3
  %15 = fdiv fast float 1.000000e+00, %14
  %16 = extractelement <2 x float> %12, i64 0
  %17 = tail call fast float @air.fast_fmax.f32(float %16, float 1.000000e+00) #3
  %18 = fdiv fast float %6, %17
  %19 = tail call fast float @air.fast_fmax.f32(float %15, float %18) #3
  %20 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 11
  %21 = load float, ptr addrspace(2) %20, align 4, !tbaa !31, !alias.scope !28
  %22 = tail call fast float @air.fast_clamp.f32(float %21, float 0.000000e+00, float 1.000000e+00) #3
  %23 = fcmp fast olt float %22, 5.000000e-01
  %24 = fmul fast float %22, 2.000000e+00
  br i1 %23, label %25, label %29

25:                                               ; preds = %3
  %26 = insertelement <3 x float> poison, float %24, i64 0
  %27 = shufflevector <3 x float> %26, <3 x float> poison, <3 x i32> zeroinitializer
  %28 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 7.800000e-01, float f0x3F63D70A, float 1.000000e+00>, <3 x float> <float 1.000000e+00, float 8.000000e-01, float 5.200000e-01>, <3 x float> %27) #3
  br label %34

29:                                               ; preds = %3
  %30 = fadd fast float %24, -1.000000e+00
  %31 = insertelement <3 x float> poison, float %30, i64 0
  %32 = shufflevector <3 x float> %31, <3 x float> poison, <3 x i32> zeroinitializer
  %33 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 1.000000e+00, float 8.000000e-01, float 5.200000e-01>, <3 x float> <float 1.000000e+00, float 5.800000e-01, float 2.200000e-01>, <3 x float> %32) #3
  br label %34

34:                                               ; preds = %29, %25
  %35 = phi fast <3 x float> [ %28, %25 ], [ %33, %29 ]
  %36 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %37 = load float, ptr addrspace(2) %36, align 4, !tbaa !32, !alias.scope !28
  %38 = tail call fast float @air.fast_clamp.f32(float %37, float 1.000000e-01, float 1.000000e+01) #3
  %39 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %40 = load float, ptr addrspace(2) %39, align 8, !tbaa !33, !alias.scope !28
  %41 = tail call fast float @air.fast_clamp.f32(float %40, float 8.000000e-02, float 3.000000e+00) #3
  %42 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 9
  %43 = load float, ptr addrspace(2) %42, align 4, !tbaa !34, !alias.scope !28
  %44 = tail call fast float @air.fast_clamp.f32(float %43, float 0.000000e+00, float 2.000000e+00) #3
  %45 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %46 = load float, ptr addrspace(2) %45, align 8, !tbaa !35, !alias.scope !28
  %47 = tail call fast float @air.fast_clamp.f32(float %46, float 0.000000e+00, float 1.000000e+00) #3
  %48 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 12
  %49 = load float, ptr addrspace(2) %48, align 8, !tbaa !36, !alias.scope !28
  %50 = tail call fast float @air.fast_clamp.f32(float %49, float 0.000000e+00, float 1.000000e+00) #3
  %51 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 0
  %52 = load float, ptr addrspace(2) %51, align 8, !tbaa !37, !alias.scope !28
  %53 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 3
  %54 = load float, ptr addrspace(2) %53, align 4, !tbaa !38, !alias.scope !28
  %55 = tail call fast float @air.fast_clamp.f32(float %54, float 0.000000e+00, float 1.000000e+00) #3
  %56 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 2
  %57 = load float, ptr addrspace(2) %56, align 8, !tbaa !39, !alias.scope !28
  %58 = tail call fast float @air.fast_clamp.f32(float %57, float 1.000000e+00, float 8.000000e+00) #3
  %59 = fsub fast float 2.000000e+00, %58
  %60 = tail call fast float @air.fast_clamp.f32(float %59, float 0.000000e+00, float 1.000000e+00) #3
  %61 = fsub fast float 1.000000e+00, %60
  %62 = fcmp fast ogt float %60, 0.000000e+00
  br i1 %62, label %63, label %83

63:                                               ; preds = %34
  %64 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 5
  %65 = load float, ptr addrspace(2) %64, align 4, !tbaa !40, !alias.scope !28
  %66 = tail call i32 @air.convert.s.i32.f.f32(float %65) #3
  %67 = add nsw i32 %66, 4096
  %68 = fmul fast float %55, f0x3F333333
  %69 = fmul fast float %6, 4.000000e-03
  %70 = tail call fast float @air.fast_fmax.f32(float %68, float %69) #3
  %71 = tail call fast float @air.fast_sqrt.f32(float %38) #3
  %72 = fmul fast float %71, 8.500000e-03
  %73 = insertelement <2 x float> <float poison, float 1.400000e-01>, float %6, i64 0
  %74 = fmul fast float %38, f0x3BB2E9CC
  %75 = fmul fast float %19, 1.200000e+00
  %76 = tail call fast float @air.fast_fmax.f32(float %74, float %75) #3
  %77 = fmul fast float %44, 3.000000e+00
  %78 = fadd fast float %77, 4.500000e+00
  %79 = fmul fast float %76, %78
  %80 = fdiv fast float f0x3DA02753, %41
  %81 = tail call fast float @air.fast_fmin.f32(float %79, float %80) #3
  %82 = tail call fastcc <3 x float> @_ZL7fl_swagDv2_f9FL_StrandiS_S_bf7FL_Look(<2 x float> noundef %10, i32 %67, float 1.000000e+00, float %60, float %70, float 1.000000e+00, float %72, i32 noundef 0, <2 x float> noundef <float 0.000000e+00, float 1.400000e-01>, <2 x float> noundef %73, i1 noundef zeroext true, float noundef %81, <3 x float> %35, float %38, float %41, float %44, float %47, float %50, float %52, float %19) #4
  br label %83

83:                                               ; preds = %63, %34
  %84 = phi <3 x float> [ %82, %63 ], [ zeroinitializer, %34 ]
  %85 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %86 = load float, ptr addrspace(2) %85, align 8, !tbaa !41, !alias.scope !28
  %87 = tail call i32 @air.convert.s.i32.f.f32(float %86) #3
  %88 = shl nsw i32 %87, 4
  %89 = fcmp fast ogt float %61, 0.000000e+00
  br i1 %89, label %90, label %424

90:                                               ; preds = %83
  %91 = fmul fast float %6, 5.000000e-01
  %92 = fmul fast float %55, 2.000000e+00
  %93 = fmul fast float %19, 1.200000e+00
  %94 = fmul fast float %44, 3.000000e+00
  %95 = fadd fast float %94, 4.500000e+00
  %96 = fdiv fast float f0x3DA02753, %41
  %97 = fsub fast float %8, %91
  %98 = fmul fast float %38, f0x3BB2E9CC
  br label %99

99:                                               ; preds = %421, %90
  %100 = phi <3 x float> [ %84, %90 ], [ %420, %421 ]
  %101 = phi i32 [ 0, %90 ], [ %422, %421 ]
  %102 = tail call fast float @air.convert.f.f32.s.i32(i32 %101) #3
  %103 = fsub fast float %58, %102
  %104 = tail call fast float @air.fast_clamp.f32(float %103, float 0.000000e+00, float 1.000000e+00) #3
  %105 = fmul fast float %104, %61
  %106 = fcmp fast ugt float %105, 0.000000e+00
  br i1 %106, label %107, label %418

107:                                              ; preds = %99
  %108 = add nuw nsw i32 %101, %88
  %109 = mul i32 %108, -1640531535
  %110 = mul i32 %108, 2042384677
  %111 = add i32 %110, 472682826
  %112 = lshr i32 %111, 28
  %113 = add nuw nsw i32 %112, 4
  %114 = lshr i32 %111, %113
  %115 = xor i32 %114, %111
  %116 = mul i32 %115, 277803737
  %117 = lshr i32 %116, 22
  %118 = and i32 %116, 65535
  %119 = xor i32 %117, %118
  %120 = tail call fast float @air.convert.f.f32.u.i32(i32 %119) #3
  %121 = insertelement <2 x float> undef, float %120, i64 0
  %122 = lshr i32 %116, 16
  %123 = tail call fast float @air.convert.f.f32.u.i32(i32 %122) #3
  %124 = insertelement <2 x float> %121, float %123, i64 1
  %125 = fmul fast <2 x float> %124, splat (float f0x37800080)
  %126 = add i32 %110, -986870214
  %127 = lshr i32 %126, 28
  %128 = add nuw nsw i32 %127, 4
  %129 = lshr i32 %126, %128
  %130 = xor i32 %129, %126
  %131 = mul i32 %130, 277803737
  %132 = lshr i32 %131, 22
  %133 = and i32 %131, 65535
  %134 = xor i32 %132, %133
  %135 = tail call fast float @air.convert.f.f32.u.i32(i32 %134) #3
  %136 = insertelement <2 x float> undef, float %135, i64 0
  %137 = lshr i32 %131, 16
  %138 = tail call fast float @air.convert.f.f32.u.i32(i32 %137) #3
  %139 = insertelement <2 x float> %136, float %138, i64 1
  %140 = fmul fast <2 x float> %139, splat (float f0x37800080)
  %141 = fmul fast float %102, 6.180340e-01
  %142 = fadd fast float %141, 1.200000e-01
  %143 = tail call fast float @air.fast_fract.f32(float %142) #3
  %144 = fmul fast float %143, 6.600000e-01
  %145 = fadd fast float %144, 3.000000e-02
  %146 = extractelement <2 x float> %125, i64 0
  %147 = fadd fast float %146, -5.000000e-01
  %148 = fmul fast float %147, 5.000000e-01
  %149 = extractelement <2 x float> %125, i64 1
  %150 = tail call fast float @air.mix.f32(float 8.500000e-01, float 1.550000e+00, float %149) #3
  %151 = extractelement <2 x float> %140, i64 0
  %152 = fadd fast float %151, 1.000000e+00
  %153 = fmul fast float %152, %150
  %154 = icmp eq i32 %101, 0
  %155 = extractelement <2 x float> %140, i64 1
  %156 = select fast i1 %154, float 1.000000e+00, float %155
  %157 = tail call fast float @air.mix.f32(float 7.400000e-01, float 1.080000e+00, float %156) #3
  %158 = tail call fast float @air.mix.f32(float 6.600000e-01, float 1.000000e+00, float %156) #3
  %159 = fmul fast float %158, %105
  %160 = tail call fast float @air.fast_fmax.f32(float %92, float 8.000000e-02) #3
  %161 = fmul fast float %157, 8.500000e-03
  %162 = fmul fast float %98, %157
  %163 = tail call fast float @air.fast_fmax.f32(float %162, float %93) #3
  %164 = fmul fast float %163, %95
  %165 = tail call fast float @air.fast_fmin.f32(float %164, float %96) #3
  %166 = fmul fast float %157, 1.207000e-02
  %167 = fadd fast float %165, %166
  %168 = fmul fast float %148, %97
  %169 = fadd fast float %168, %145
  %170 = fadd fast float %169, -5.000000e-02
  %171 = fsub fast float %170, %167
  %172 = fcmp fast olt float %9, %171
  br i1 %172, label %418, label %173

173:                                              ; preds = %107
  %174 = fadd fast float %169, 5.000000e-02
  %175 = fmul fast float %150, 2.500000e-01
  %176 = fmul fast float %175, %160
  %177 = fadd fast float %174, %176
  %178 = fadd fast float %177, %167
  %179 = fcmp fast ogt float %9, %178
  br i1 %179, label %418, label %180

180:                                              ; preds = %173
  %181 = fadd fast float %153, %8
  %182 = fdiv fast float %181, %150
  %183 = tail call fast float @air.fast_floor.f32(float %182) #3
  %184 = tail call i32 @air.convert.s.i32.f.f32(float %183) #3
  %185 = mul i32 %184, 917600035
  %186 = add i32 %185, -207925136
  %187 = lshr i32 %186, 28
  %188 = add nuw nsw i32 %187, 4
  %189 = lshr i32 %186, %188
  %190 = xor i32 %189, %186
  %191 = mul i32 %190, 277803737
  %192 = lshr i32 %191, 22
  %193 = xor i32 %192, %191
  %194 = add i32 %193, %109
  %195 = mul i32 %194, 747796405
  %196 = add i32 %195, -1403630843
  %197 = lshr i32 %196, 28
  %198 = add nuw nsw i32 %197, 4
  %199 = lshr i32 %196, %198
  %200 = xor i32 %199, %196
  %201 = mul i32 %200, 277803737
  %202 = lshr i32 %201, 22
  %203 = and i32 %201, 65535
  %204 = xor i32 %202, %203
  %205 = tail call fast float @air.convert.f.f32.u.i32(i32 %204) #3
  %206 = insertelement <2 x float> undef, float %205, i64 0
  %207 = lshr i32 %201, 16
  %208 = tail call fast float @air.convert.f.f32.u.i32(i32 %207) #3
  %209 = insertelement <2 x float> %206, float %208, i64 1
  %210 = fmul fast <2 x float> %209, splat (float f0x37800080)
  %211 = tail call fast float @air.convert.f.f32.s.i32(i32 %184) #3
  %212 = extractelement <2 x float> %210, i64 0
  %213 = fmul fast float %212, 4.500000e-01
  %214 = fadd fast float %213, %211
  %215 = fmul fast float %214, %150
  %216 = fsub fast float %215, %153
  %217 = fsub fast float %216, %91
  %218 = fmul fast float %217, %148
  %219 = extractelement <2 x float> %210, i64 1
  %220 = fadd fast float %219, -5.000000e-01
  %221 = fmul fast float %220, 1.000000e-01
  %222 = fadd fast float %221, %145
  %223 = fadd fast float %222, %218
  %224 = insertelement <2 x float> undef, float %216, i64 0
  %225 = insertelement <2 x float> %224, float %223, i64 1
  %226 = fcmp fast olt float %8, %216
  %227 = sext i1 %226 to i32
  %228 = add nsw i32 %184, %227
  br i1 %226, label %229, label %271

229:                                              ; preds = %180
  %230 = mul i32 %228, 917600035
  %231 = add i32 %230, -207925136
  %232 = lshr i32 %231, 28
  %233 = add nuw nsw i32 %232, 4
  %234 = lshr i32 %231, %233
  %235 = xor i32 %234, %231
  %236 = mul i32 %235, 277803737
  %237 = lshr i32 %236, 22
  %238 = xor i32 %237, %236
  %239 = add i32 %238, %109
  %240 = mul i32 %239, 747796405
  %241 = add i32 %240, -1403630843
  %242 = lshr i32 %241, 28
  %243 = add nuw nsw i32 %242, 4
  %244 = lshr i32 %241, %243
  %245 = xor i32 %244, %241
  %246 = mul i32 %245, 277803737
  %247 = lshr i32 %246, 22
  %248 = and i32 %246, 65535
  %249 = xor i32 %247, %248
  %250 = tail call fast float @air.convert.f.f32.u.i32(i32 %249) #3
  %251 = insertelement <2 x float> undef, float %250, i64 0
  %252 = lshr i32 %246, 16
  %253 = tail call fast float @air.convert.f.f32.u.i32(i32 %252) #3
  %254 = insertelement <2 x float> %251, float %253, i64 1
  %255 = fmul fast <2 x float> %254, splat (float f0x37800080)
  %256 = tail call fast float @air.convert.f.f32.s.i32(i32 %228) #3
  %257 = extractelement <2 x float> %255, i64 0
  %258 = fmul fast float %257, 4.500000e-01
  %259 = fadd fast float %258, %256
  %260 = fmul fast float %259, %150
  %261 = fsub fast float %260, %153
  %262 = fsub fast float %261, %91
  %263 = fmul fast float %262, %148
  %264 = extractelement <2 x float> %255, i64 1
  %265 = fadd fast float %264, -5.000000e-01
  %266 = fmul fast float %265, 1.000000e-01
  %267 = fadd fast float %266, %145
  %268 = fadd fast float %267, %263
  %269 = insertelement <2 x float> undef, float %261, i64 0
  %270 = insertelement <2 x float> %269, float %268, i64 1
  br label %271

271:                                              ; preds = %229, %180
  %272 = phi fast <2 x float> [ %270, %229 ], [ %225, %180 ]
  br i1 %226, label %316, label %273

273:                                              ; preds = %271
  %274 = add nsw i32 %228, 1
  %275 = mul i32 %274, 917600035
  %276 = add i32 %275, -207925136
  %277 = lshr i32 %276, 28
  %278 = add nuw nsw i32 %277, 4
  %279 = lshr i32 %276, %278
  %280 = xor i32 %279, %276
  %281 = mul i32 %280, 277803737
  %282 = lshr i32 %281, 22
  %283 = xor i32 %282, %281
  %284 = add i32 %283, %109
  %285 = mul i32 %284, 747796405
  %286 = add i32 %285, -1403630843
  %287 = lshr i32 %286, 28
  %288 = add nuw nsw i32 %287, 4
  %289 = lshr i32 %286, %288
  %290 = xor i32 %289, %286
  %291 = mul i32 %290, 277803737
  %292 = lshr i32 %291, 22
  %293 = and i32 %291, 65535
  %294 = xor i32 %292, %293
  %295 = tail call fast float @air.convert.f.f32.u.i32(i32 %294) #3
  %296 = insertelement <2 x float> undef, float %295, i64 0
  %297 = lshr i32 %291, 16
  %298 = tail call fast float @air.convert.f.f32.u.i32(i32 %297) #3
  %299 = insertelement <2 x float> %296, float %298, i64 1
  %300 = fmul fast <2 x float> %299, splat (float f0x37800080)
  %301 = tail call fast float @air.convert.f.f32.s.i32(i32 %274) #3
  %302 = extractelement <2 x float> %300, i64 0
  %303 = fmul fast float %302, 4.500000e-01
  %304 = fadd fast float %303, %301
  %305 = fmul fast float %304, %150
  %306 = fsub fast float %305, %153
  %307 = fsub fast float %306, %91
  %308 = fmul fast float %307, %148
  %309 = extractelement <2 x float> %300, i64 1
  %310 = fadd fast float %309, -5.000000e-01
  %311 = fmul fast float %310, 1.000000e-01
  %312 = fadd fast float %311, %145
  %313 = fadd fast float %312, %308
  %314 = insertelement <2 x float> undef, float %306, i64 0
  %315 = insertelement <2 x float> %314, float %313, i64 1
  br label %316

316:                                              ; preds = %273, %271
  %317 = phi fast <2 x float> [ %315, %273 ], [ %225, %271 ]
  %318 = tail call fastcc <3 x float> @_ZL7fl_swagDv2_f9FL_StrandiS_S_bf7FL_Look(<2 x float> noundef %10, i32 %108, float %157, float %159, float -1.000000e+00, float %160, float %161, i32 noundef %228, <2 x float> noundef %272, <2 x float> noundef %317, i1 noundef zeroext true, float noundef %165, <3 x float> %35, float %38, float %41, float %44, float %47, float %50, float %52, float %19) #4
  %319 = fadd fast <3 x float> %318, %100
  %320 = extractelement <2 x float> %272, i64 0
  %321 = fsub fast float %8, %320
  %322 = fcmp fast olt float %321, %167
  br i1 %322, label %323, label %368

323:                                              ; preds = %316
  %324 = add nsw i32 %228, -1
  %325 = mul i32 %324, 917600035
  %326 = add i32 %325, -207925136
  %327 = lshr i32 %326, 28
  %328 = add nuw nsw i32 %327, 4
  %329 = lshr i32 %326, %328
  %330 = xor i32 %329, %326
  %331 = mul i32 %330, 277803737
  %332 = lshr i32 %331, 22
  %333 = xor i32 %332, %331
  %334 = add i32 %333, %109
  %335 = mul i32 %334, 747796405
  %336 = add i32 %335, -1403630843
  %337 = lshr i32 %336, 28
  %338 = add nuw nsw i32 %337, 4
  %339 = lshr i32 %336, %338
  %340 = xor i32 %339, %336
  %341 = mul i32 %340, 277803737
  %342 = lshr i32 %341, 22
  %343 = and i32 %341, 65535
  %344 = xor i32 %342, %343
  %345 = tail call fast float @air.convert.f.f32.u.i32(i32 %344) #3
  %346 = insertelement <2 x float> undef, float %345, i64 0
  %347 = lshr i32 %341, 16
  %348 = tail call fast float @air.convert.f.f32.u.i32(i32 %347) #3
  %349 = insertelement <2 x float> %346, float %348, i64 1
  %350 = fmul fast <2 x float> %349, splat (float f0x37800080)
  %351 = tail call fast float @air.convert.f.f32.s.i32(i32 %324) #3
  %352 = extractelement <2 x float> %350, i64 0
  %353 = fmul fast float %352, 4.500000e-01
  %354 = fadd fast float %353, %351
  %355 = fmul fast float %354, %150
  %356 = fsub fast float %355, %153
  %357 = fsub fast float %356, %91
  %358 = fmul fast float %357, %148
  %359 = extractelement <2 x float> %350, i64 1
  %360 = fadd fast float %359, -5.000000e-01
  %361 = fmul fast float %360, 1.000000e-01
  %362 = fadd fast float %361, %145
  %363 = fadd fast float %362, %358
  %364 = insertelement <2 x float> undef, float %356, i64 0
  %365 = insertelement <2 x float> %364, float %363, i64 1
  %366 = tail call fastcc <3 x float> @_ZL7fl_swagDv2_f9FL_StrandiS_S_bf7FL_Look(<2 x float> noundef %10, i32 %108, float %157, float %159, float -1.000000e+00, float %160, float %161, i32 noundef %324, <2 x float> noundef %365, <2 x float> noundef %272, i1 noundef zeroext false, float noundef %165, <3 x float> %35, float %38, float %41, float %44, float %47, float %50, float %52, float %19) #4
  %367 = fadd fast <3 x float> %366, %319
  br label %418

368:                                              ; preds = %316
  %369 = extractelement <2 x float> %317, i64 0
  %370 = fsub fast float %369, %8
  %371 = fcmp fast olt float %370, %167
  br i1 %371, label %372, label %418

372:                                              ; preds = %368
  %373 = add nsw i32 %228, 1
  %374 = add nsw i32 %228, 2
  %375 = mul i32 %374, 917600035
  %376 = add i32 %375, -207925136
  %377 = lshr i32 %376, 28
  %378 = add nuw nsw i32 %377, 4
  %379 = lshr i32 %376, %378
  %380 = xor i32 %379, %376
  %381 = mul i32 %380, 277803737
  %382 = lshr i32 %381, 22
  %383 = xor i32 %382, %381
  %384 = add i32 %383, %109
  %385 = mul i32 %384, 747796405
  %386 = add i32 %385, -1403630843
  %387 = lshr i32 %386, 28
  %388 = add nuw nsw i32 %387, 4
  %389 = lshr i32 %386, %388
  %390 = xor i32 %389, %386
  %391 = mul i32 %390, 277803737
  %392 = lshr i32 %391, 22
  %393 = and i32 %391, 65535
  %394 = xor i32 %392, %393
  %395 = tail call fast float @air.convert.f.f32.u.i32(i32 %394) #3
  %396 = insertelement <2 x float> undef, float %395, i64 0
  %397 = lshr i32 %391, 16
  %398 = tail call fast float @air.convert.f.f32.u.i32(i32 %397) #3
  %399 = insertelement <2 x float> %396, float %398, i64 1
  %400 = fmul fast <2 x float> %399, splat (float f0x37800080)
  %401 = tail call fast float @air.convert.f.f32.s.i32(i32 %374) #3
  %402 = extractelement <2 x float> %400, i64 0
  %403 = fmul fast float %402, 4.500000e-01
  %404 = fadd fast float %403, %401
  %405 = fmul fast float %404, %150
  %406 = fsub fast float %405, %153
  %407 = fsub fast float %406, %91
  %408 = fmul fast float %407, %148
  %409 = extractelement <2 x float> %400, i64 1
  %410 = fadd fast float %409, -5.000000e-01
  %411 = fmul fast float %410, 1.000000e-01
  %412 = fadd fast float %411, %145
  %413 = fadd fast float %412, %408
  %414 = insertelement <2 x float> undef, float %406, i64 0
  %415 = insertelement <2 x float> %414, float %413, i64 1
  %416 = tail call fastcc <3 x float> @_ZL7fl_swagDv2_f9FL_StrandiS_S_bf7FL_Look(<2 x float> noundef %10, i32 %108, float %157, float %159, float -1.000000e+00, float %160, float %161, i32 noundef %373, <2 x float> noundef %317, <2 x float> noundef %415, i1 noundef zeroext false, float noundef %165, <3 x float> %35, float %38, float %41, float %44, float %47, float %50, float %52, float %19) #4
  %417 = fadd fast <3 x float> %416, %319
  br label %418

418:                                              ; preds = %372, %368, %323, %173, %107, %99
  %419 = phi i32 [ 2, %99 ], [ 4, %173 ], [ 4, %107 ], [ 0, %368 ], [ 0, %372 ], [ 0, %323 ]
  %420 = phi <3 x float> [ %100, %99 ], [ %100, %173 ], [ %100, %107 ], [ %319, %368 ], [ %417, %372 ], [ %367, %323 ]
  switch i32 %419, label %424 [
    i32 0, label %421
    i32 4, label %421
  ]

421:                                              ; preds = %418, %418
  %422 = add nuw nsw i32 %101, 1
  %423 = icmp ult i32 %101, 7
  br i1 %423, label %99, label %424, !llvm.loop !42

424:                                              ; preds = %421, %418, %83
  %425 = phi <3 x float> [ %84, %83 ], [ %420, %421 ], [ %420, %418 ]
  %426 = fmul fast <3 x float> %425, splat (float -1.100000e+00)
  %427 = tail call fast <3 x float> @air.fast_exp.v3f32(<3 x float> %426) #3
  %428 = fsub fast <3 x float> splat (float 1.000000e+00), %427
  %429 = extractelement <3 x float> %428, i64 0
  %430 = extractelement <3 x float> %428, i64 1
  %431 = extractelement <3 x float> %428, i64 2
  %432 = tail call fast float @air.fast_fmax.f32(float %430, float %431) #3
  %433 = tail call fast float @air.fast_fmax.f32(float %429, float %432) #3
  %434 = fcmp fast oge float %433, 2.000000e-03
  %435 = tail call fast float @air.convert.f.f32.u.i1(i1 %434) #3
  %436 = extractelement <4 x float> %0, i64 0
  %437 = tail call i32 @air.convert.u.i32.f.f32(float %436) #3
  %438 = extractelement <4 x float> %0, i64 1
  %439 = tail call i32 @air.convert.u.i32.f.f32(float %438) #3
  %440 = mul i32 %439, 747796405
  %441 = add i32 %440, -1403630843
  %442 = lshr i32 %441, 28
  %443 = add nuw nsw i32 %442, 4
  %444 = lshr i32 %441, %443
  %445 = xor i32 %444, %441
  %446 = mul i32 %445, 277803737
  %447 = lshr i32 %446, 22
  %448 = xor i32 %447, %446
  %449 = add i32 %448, %437
  %450 = mul i32 %449, 747796405
  %451 = add i32 %450, -1403630843
  %452 = lshr i32 %451, 28
  %453 = add nuw nsw i32 %452, 4
  %454 = lshr i32 %451, %453
  %455 = xor i32 %454, %451
  %456 = mul i32 %455, 277803737
  %457 = lshr i32 %456, 22
  %458 = xor i32 %457, %456
  %459 = tail call fast float @air.convert.f.f32.u.i32(i32 %458) #3
  %460 = fmul fast float %459, f0x2F800000
  %461 = fadd fast float %460, -5.000000e-01
  %462 = fmul fast float %435, f0x3B808081
  %463 = fmul fast float %462, %461
  %464 = insertelement <3 x float> poison, float %463, i64 0
  %465 = shufflevector <3 x float> %464, <3 x float> poison, <3 x i32> zeroinitializer
  %466 = fadd fast <3 x float> %465, %428
  %467 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %466, <3 x float> zeroinitializer) #3
  %468 = shufflevector <3 x float> %467, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %469 = extractelement <3 x float> %467, i64 0
  %470 = extractelement <3 x float> %467, i64 1
  %471 = extractelement <3 x float> %467, i64 2
  %472 = tail call fast float @air.fast_fmax.f32(float %470, float %471) #3
  %473 = tail call fast float @air.fast_fmax.f32(float %469, float %472) #3
  %474 = insertelement <4 x float> %468, float %473, i64 3
  ret <4 x float> %474
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.u.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_exp.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define internal fastcc <3 x float> @_ZL7fl_swagDv2_f9FL_StrandiS_S_bf7FL_Look(<2 x float> noundef %0, i32 %1, float %2, float %3, float %4, float %5, float %6, i32 noundef %7, <2 x float> noundef %8, <2 x float> noundef %9, i1 noundef zeroext %10, float noundef %11, <3 x float> %12, float %13, float %14, float %15, float %16, float %17, float %18, float %19) unnamed_addr #2 {
  %21 = extractelement <2 x float> %9, i64 0
  %22 = extractelement <2 x float> %8, i64 0
  %23 = fsub fast float %21, %22
  %24 = tail call fast float @air.fast_fmax.f32(float %23, float 1.000000e-03) #3
  %25 = fdiv fast float 4.600000e-02, %14
  %26 = fmul fast float %6, 1.420000e+00
  %27 = fadd fast float %26, %11
  %28 = extractelement <2 x float> %0, i64 0
  %29 = fsub fast float %22, %27
  %30 = fcmp fast olt float %28, %29
  %31 = fadd fast float %27, %21
  %32 = fcmp fast ogt float %28, %31
  %33 = select i1 %30, i1 true, i1 %32
  br i1 %33, label %480, label %34

34:                                               ; preds = %20
  %35 = fcmp fast ult float %4, 0.000000e+00
  br i1 %35, label %36, label %62

36:                                               ; preds = %34
  %37 = mul i32 %1, -1640531535
  %38 = mul i32 %7, 917600035
  %39 = add i32 %38, 399927474
  %40 = lshr i32 %39, 28
  %41 = add nuw nsw i32 %40, 4
  %42 = lshr i32 %39, %41
  %43 = xor i32 %42, %39
  %44 = mul i32 %43, 277803737
  %45 = lshr i32 %44, 22
  %46 = xor i32 %45, %44
  %47 = add i32 %46, %37
  %48 = mul i32 %47, 747796405
  %49 = add i32 %48, -1403630843
  %50 = lshr i32 %49, 28
  %51 = add nuw nsw i32 %50, 4
  %52 = lshr i32 %49, %51
  %53 = xor i32 %52, %49
  %54 = mul i32 %53, 277803737
  %55 = lshr i32 %54, 22
  %56 = xor i32 %55, %54
  %57 = tail call fast float @air.convert.f.f32.u.i32(i32 %56) #3
  %58 = fmul fast float %57, f0x2F800000
  %59 = tail call fast float @air.mix.f32(float 5.000000e-02, float 1.700000e-01, float %58) #3
  %60 = fmul fast float %24, %5
  %61 = fmul fast float %60, %59
  br label %62

62:                                               ; preds = %36, %34
  %63 = phi fast float [ %61, %36 ], [ %4, %34 ]
  %64 = extractelement <2 x float> %0, i64 1
  %65 = extractelement <2 x float> %8, i64 1
  %66 = extractelement <2 x float> %9, i64 1
  %67 = tail call fast float @air.fast_fmin.f32(float %65, float %66) #3
  %68 = fsub fast float %67, %27
  %69 = fcmp fast olt float %64, %68
  br i1 %69, label %480, label %70

70:                                               ; preds = %62
  %71 = tail call fast float @air.fast_fmax.f32(float %65, float %66) #3
  %72 = fadd fast float %63, %27
  %73 = fadd fast float %72, %71
  %74 = fcmp fast ogt float %64, %73
  br i1 %74, label %480, label %75

75:                                               ; preds = %70
  %76 = fsub fast float %66, %65
  %77 = fdiv fast float %76, %24
  %78 = fmul fast float %63, 4.000000e+00
  %79 = fdiv fast float %78, %24
  %80 = fadd fast float %79, %77
  %81 = fmul fast float %63, -8.000000e+00
  %82 = fmul fast float %24, %24
  %83 = fdiv fast float %81, %82
  %84 = fsub fast float %28, %22
  %85 = tail call fast float @air.fast_clamp.f32(float %84, float 0.000000e+00, float %24) #3
  %86 = fdiv fast float %85, %24
  %87 = fmul fast float %85, %77
  %88 = fadd fast float %87, %65
  %89 = fmul fast float %86, %78
  %90 = fsub fast float 1.000000e+00, %86
  %91 = fmul fast float %89, %90
  %92 = fadd fast float %88, %91
  %93 = fmul fast float %85, %83
  %94 = fadd fast float %93, %80
  %95 = fmul fast float %94, %94
  %96 = fadd fast float %95, 1.000000e+00
  %97 = fdiv fast float 1.000000e+00, %96
  %98 = fsub fast float %64, %92
  %99 = tail call fast float @air.fast_fabs.f32(float %98) #3
  %100 = tail call fast float @air.fast_sqrt.f32(float %97) #3
  %101 = fmul fast float %100, %99
  %102 = fcmp fast oge float %28, %22
  %103 = fcmp fast ole float %28, %21
  %104 = select i1 %102, i1 %103, i1 false
  br i1 %104, label %105, label %107

105:                                              ; preds = %75
  %106 = fcmp fast ogt float %101, %27
  br i1 %106, label %480, label %116

107:                                              ; preds = %75
  %108 = fadd fast float %85, %22
  %109 = insertelement <2 x float> undef, float %108, i64 0
  %110 = insertelement <2 x float> %109, float %92, i64 1
  %111 = fsub fast <2 x float> %0, %110
  %112 = tail call fast float @air.dot.v2f32(<2 x float> %111, <2 x float> %111) #3
  %113 = tail call fast float @air.fast_sqrt.f32(float %112) #3
  %114 = fadd fast float %25, %27
  %115 = fcmp fast ogt float %113, %114
  br i1 %115, label %480, label %116

116:                                              ; preds = %107, %105
  %117 = fmul fast float %80, %80
  %118 = fadd fast float %117, 1.000000e+00
  %119 = tail call fast float @air.fast_sqrt.f32(float %118) #3
  %120 = fmul fast float %119, %80
  %121 = tail call fast float @air.fast_asinh.f32(float %80) #3
  %122 = fadd fast float %120, %121
  %123 = fmul fast float %122, 5.000000e-01
  %124 = fmul fast float %83, %24
  %125 = fadd fast float %80, %124
  %126 = fmul fast float %125, %125
  %127 = fadd fast float %126, 1.000000e+00
  %128 = tail call fast float @air.fast_sqrt.f32(float %127) #3
  %129 = fmul fast float %128, %125
  %130 = tail call fast float @air.fast_asinh.f32(float %125) #3
  %131 = fadd fast float %129, %130
  %132 = fmul fast float %131, 5.000000e-01
  %133 = fsub fast float %132, %123
  %134 = fdiv fast float %133, %83
  %135 = fdiv fast float %134, %25
  %136 = fadd fast float %135, 5.000000e-01
  %137 = tail call fast float @air.fast_floor.f32(float %136) #3
  %138 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %137) #3
  %139 = fdiv fast float %134, %138
  %140 = fmul fast float %98, %94
  %141 = fmul fast float %140, %97
  %142 = fadd fast float %141, %85
  %143 = tail call fast float @air.fast_clamp.f32(float %142, float 0.000000e+00, float %24) #3
  %144 = fmul fast float %143, %83
  %145 = fadd fast float %144, %80
  %146 = fmul fast float %145, %145
  %147 = fadd fast float %146, 1.000000e+00
  %148 = tail call fast float @air.fast_sqrt.f32(float %147) #3
  %149 = fmul fast float %145, %148
  %150 = tail call fast float @air.fast_asinh.f32(float %145) #3
  %151 = fadd fast float %149, %150
  %152 = fmul fast float %151, 5.000000e-01
  %153 = fsub fast float %152, %123
  %154 = fdiv fast float %153, %83
  %155 = fdiv fast float %154, %139
  %156 = tail call fast float @air.fast_floor.f32(float %155) #3
  %157 = fadd fast float %143, %22
  %158 = tail call fast float @air.convert.f.f32.s.i32(i32 %1) #3
  %159 = fmul fast float %158, 3.100000e+00
  %160 = fadd fast float %157, %159
  %161 = fmul fast float %160, 3.100000e+01
  %162 = tail call fast float @air.fast_sin.f32(float %161) #3
  %163 = fmul fast float %162, 2.400000e-01
  %164 = fadd fast float %163, 1.000000e+00
  %165 = fmul fast float %160, 8.300000e+01
  %166 = fadd fast float %165, 1.700000e+00
  %167 = tail call fast float @air.fast_sin.f32(float %166) #3
  %168 = fmul fast float %167, 1.200000e-01
  %169 = fadd fast float %164, %168
  %170 = fmul fast float %169, 2.200000e-03
  %171 = fmul fast float %19, 1.300000e+00
  %172 = tail call fast float @air.fast_fmax.f32(float %170, float %171) #3
  %173 = fcmp fast olt float %101, %172
  %174 = select i1 %10, i1 %104, i1 false
  %175 = select i1 %174, i1 %173, i1 false
  %176 = fadd fast float %138, -1.000000e+00
  %177 = fmul fast float %27, 1.200000e+00
  %178 = fmul fast float %139, 4.000000e-01
  %179 = fadd fast float %178, %177
  %180 = mul i32 %1, -1640531535
  %181 = mul i32 %7, -2048144777
  %182 = fmul fast float %19, 8.000000e-01
  %183 = insertelement <2 x float> poison, float %6, i64 0
  %184 = shufflevector <2 x float> %183, <2 x float> poison, <2 x i32> zeroinitializer
  %185 = insertelement <3 x float> poison, float %17, i64 0
  %186 = shufflevector <3 x float> %185, <3 x float> poison, <3 x i32> zeroinitializer
  %187 = fmul fast float %11, 3.000000e-01
  %188 = fmul fast float %19, f0x3F333333
  %189 = fmul fast float %19, 6.000000e-01
  %190 = fmul fast float %2, 4.200000e-03
  %191 = fmul fast float %190, %13
  br label %193

192:                                              ; preds = %450
  br i1 %175, label %455, label %480

193:                                              ; preds = %450, %116
  %194 = phi <3 x float> [ zeroinitializer, %116 ], [ %452, %450 ]
  %195 = phi float [ 0.000000e+00, %116 ], [ %451, %450 ]
  %196 = phi i32 [ -3, %116 ], [ %453, %450 ]
  %197 = tail call fast float @air.convert.f.f32.s.i32(i32 %196) #3
  %198 = fadd fast float %197, %156
  %199 = fcmp fast olt float %198, 0.000000e+00
  %200 = fcmp fast ogt float %198, %176
  %201 = select i1 %199, i1 true, i1 %200
  br i1 %201, label %450, label %202

202:                                              ; preds = %193
  %203 = fadd fast float %198, 5.000000e-01
  %204 = fmul fast float %203, %139
  %205 = fsub fast float %204, %154
  %206 = tail call fast float @air.fast_fabs.f32(float %205) #3
  %207 = fcmp fast ogt float %206, %179
  br i1 %207, label %450, label %208

208:                                              ; preds = %202
  %209 = tail call i32 @air.convert.s.i32.f.f32(float %198) #3
  %210 = mul i32 %209, -1028477379
  %211 = add i32 %210, %181
  %212 = mul i32 %211, 747796405
  %213 = add i32 %212, -1403630843
  %214 = lshr i32 %213, 28
  %215 = add nuw nsw i32 %214, 4
  %216 = lshr i32 %213, %215
  %217 = xor i32 %216, %213
  %218 = mul i32 %217, 277803737
  %219 = lshr i32 %218, 22
  %220 = xor i32 %219, %218
  %221 = add i32 %220, %180
  %222 = mul i32 %221, 747796405
  %223 = add i32 %222, -1403630843
  %224 = lshr i32 %223, 28
  %225 = add nuw nsw i32 %224, 4
  %226 = lshr i32 %223, %225
  %227 = xor i32 %226, %223
  %228 = mul i32 %227, 277803737
  %229 = lshr i32 %228, 22
  %230 = xor i32 %229, %228
  %231 = mul i32 %230, 747796405
  %232 = add i32 %231, -1403630843
  %233 = lshr i32 %232, 28
  %234 = add nuw nsw i32 %233, 4
  %235 = lshr i32 %232, %234
  %236 = xor i32 %235, %232
  %237 = mul i32 %236, 277803737
  %238 = lshr i32 %237, 22
  %239 = and i32 %230, 65535
  %240 = tail call fast float @air.convert.f.f32.u.i32(i32 %239) #3
  %241 = insertelement <2 x float> undef, float %240, i64 0
  %242 = lshr i32 %228, 16
  %243 = tail call fast float @air.convert.f.f32.u.i32(i32 %242) #3
  %244 = insertelement <2 x float> %241, float %243, i64 1
  %245 = fmul fast <2 x float> %244, splat (float f0x37800080)
  %246 = and i32 %237, 65535
  %247 = xor i32 %238, %246
  %248 = tail call fast float @air.convert.f.f32.u.i32(i32 %247) #3
  %249 = insertelement <2 x float> undef, float %248, i64 0
  %250 = lshr i32 %237, 16
  %251 = tail call fast float @air.convert.f.f32.u.i32(i32 %250) #3
  %252 = insertelement <2 x float> %249, float %251, i64 1
  %253 = extractelement <2 x float> %245, i64 0
  %254 = fadd fast float %253, -5.000000e-01
  %255 = fmul fast float %254, 8.000000e-01
  %256 = fadd fast float %255, %203
  %257 = fmul fast float %256, %139
  %258 = fsub fast float %257, %154
  %259 = fdiv fast float %258, %148
  %260 = fadd fast float %259, %143
  %261 = tail call fast float @air.fast_clamp.f32(float %260, float 0.000000e+00, float %24) #3
  %262 = fmul fast float %261, %83
  %263 = fadd fast float %262, %80
  %264 = fmul fast float %263, %263
  %265 = fadd fast float %264, 1.000000e+00
  %266 = tail call fast float @air.fast_sqrt.f32(float %265) #3
  %267 = fmul fast float %263, %266
  %268 = tail call fast float @air.fast_asinh.f32(float %263) #3
  %269 = fadd fast float %267, %268
  %270 = fmul fast float %269, 5.000000e-01
  %271 = fsub fast float %270, %123
  %272 = fdiv fast float %271, %83
  %273 = fsub fast float %272, %257
  %274 = fdiv fast float %273, %266
  %275 = fsub fast float %261, %274
  %276 = tail call fast float @air.fast_clamp.f32(float %275, float 0.000000e+00, float %24) #3
  %277 = fdiv fast float %276, %24
  %278 = fadd fast float %276, %22
  %279 = insertelement <2 x float> undef, float %278, i64 0
  %280 = fmul fast float %276, %77
  %281 = fadd fast float %280, %65
  %282 = fmul fast float %277, %78
  %283 = fsub fast float 1.000000e+00, %277
  %284 = fmul fast float %282, %283
  %285 = fadd fast float %281, %284
  %286 = insertelement <2 x float> %279, float %285, i64 1
  %287 = extractelement <2 x float> %245, i64 1
  %288 = tail call fast float @air.mix.f32(float 6.200000e-01, float 1.300000e+00, float %287) #3
  %289 = fmul fast float %191, %288
  %290 = tail call fast float @air.fast_fmax.f32(float %289, float %182) #3
  %291 = fmul fast <2 x float> %252, splat (float f0x38000080)
  %292 = fadd fast <2 x float> %291, splat (float -1.000000e+00)
  %293 = fmul fast <2 x float> %292, %184
  %294 = fadd fast <2 x float> %293, %286
  %295 = fsub fast <2 x float> %0, %294
  %296 = tail call fast float @air.dot.v2f32(<2 x float> %295, <2 x float> %295) #3
  %297 = tail call fast float @air.fast_sqrt.f32(float %296) #3
  %298 = fcmp fast ogt float %297, %11
  br i1 %298, label %450, label %299

299:                                              ; preds = %208
  %300 = fmul fast <2 x float> %252, splat (float f0x37800080)
  %301 = fmul fast float %253, 7.310000e+00
  %302 = extractelement <2 x float> %300, i64 1
  %303 = fmul fast float %302, 3.170000e+00
  %304 = fadd fast float %303, %301
  %305 = tail call fast float @air.fast_fract.f32(float %304) #3
  %306 = tail call fast float @air.mix.f32(float 5.500000e-01, float 1.900000e+00, float %305) #3
  %307 = fmul fast float %306, %18
  %308 = extractelement <2 x float> %300, i64 0
  %309 = fmul fast float %308, f0x40C90FDB
  %310 = fadd fast float %307, %309
  %311 = tail call fast float @air.fast_sin.f32(float %310) #3
  %312 = fmul fast float %311, 5.000000e-01
  %313 = fadd fast float %312, 5.000000e-01
  %314 = fmul fast float %307, 2.700000e+00
  %315 = fmul fast float %302, 1.885000e+01
  %316 = fadd fast float %314, %315
  %317 = tail call fast float @air.fast_sin.f32(float %316) #3
  %318 = fmul fast float %287, %287
  %319 = tail call fast float @air.mix.f32(float 5.000000e-01, float 1.200000e+00, float %318) #3
  %320 = fmul fast float %319, %3
  %321 = fmul fast float %313, %313
  %322 = fmul fast float %321, 6.200000e-01
  %323 = fmul fast float %317, 9.000000e-02
  %324 = fadd fast float %323, 9.000000e-02
  %325 = fadd fast float %324, %322
  %326 = fmul fast float %325, %16
  %327 = fsub fast float 1.000000e+00, %326
  %328 = fmul fast float %320, %327
  %329 = fcmp fast olt float %302, 2.000000e-01
  br i1 %329, label %337, label %330

330:                                              ; preds = %299
  %331 = fcmp fast olt float %302, 4.000000e-01
  br i1 %331, label %337, label %332

332:                                              ; preds = %330
  %333 = fcmp fast olt float %302, 6.000000e-01
  br i1 %333, label %337, label %334

334:                                              ; preds = %332
  %335 = fcmp fast olt float %302, 8.000000e-01
  %336 = select i1 %335, <3 x float> <float 1.000000e+00, float 7.400000e-01, float 1.200000e-01>, <3 x float> <float 1.000000e+00, float 2.800000e-01, float f0x3F333333>
  br label %337

337:                                              ; preds = %334, %332, %330, %299
  %338 = phi <3 x float> [ <float 1.000000e+00, float 1.600000e-01, float 1.000000e-01>, %299 ], [ <float 1.600000e-01, float 1.000000e+00, float 2.800000e-01>, %330 ], [ <float 1.800000e-01, float 4.200000e-01, float 1.000000e+00>, %332 ], [ %336, %334 ]
  %339 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %12, <3 x float> %338, <3 x float> %186) #3
  %340 = tail call fast <3 x float> @air.fast_sqrt.v3f32(<3 x float> %339) #3
  %341 = fmul fast <3 x float> %340, %339
  %342 = extractelement <3 x float> %341, i64 0
  %343 = extractelement <3 x float> %341, i64 1
  %344 = tail call fast float @air.fast_fmax.f32(float %342, float %343) #3
  %345 = extractelement <3 x float> %341, i64 2
  %346 = tail call fast float @air.fast_fmax.f32(float %345, float 1.000000e-03) #3
  %347 = tail call fast float @air.fast_fmax.f32(float %344, float %346) #3
  %348 = insertelement <3 x float> poison, float %347, i64 0
  %349 = shufflevector <3 x float> %348, <3 x float> poison, <3 x i32> zeroinitializer
  %350 = fdiv fast float %297, %290
  %351 = fmul fast float %350, %350
  %352 = fsub fast float %297, %187
  %353 = fmul fast float %352, f0x3FB6DB6E
  %354 = fdiv fast float %353, %11
  %355 = tail call fast float @air.fast_clamp.f32(float %354, float 0.000000e+00, float 1.000000e+00) #3
  %356 = fmul fast float %355, %355
  %357 = fmul fast float %355, 2.000000e+00
  %358 = fsub fast float 3.000000e+00, %357
  %359 = fmul fast float %356, %358
  %360 = fsub fast float 1.000000e+00, %359
  %361 = fmul fast float %351, 1.000000e-01
  %362 = fadd fast float %361, 1.000000e+00
  %363 = tail call fast float @air.fast_sqrt.f32(float %362) #3
  %364 = fmul fast float %363, %362
  %365 = fdiv fast float 2.800000e-01, %364
  %366 = fmul fast float %351, f0xBE124925
  %367 = tail call fast float @air.fast_exp.f32(float %366) #3
  %368 = fmul fast float %367, 6.000000e-01
  %369 = fadd fast float %365, %368
  %370 = fcmp fast olt float %350, 5.000000e+00
  br i1 %370, label %373, label %371

371:                                              ; preds = %337
  %372 = fmul fast float %360, %15
  br label %430

373:                                              ; preds = %337
  %374 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %339, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 4.500000e-01)) #3
  %375 = extractelement <2 x float> %295, i64 0
  %376 = fmul fast float %375, f0x3F707ABB
  %377 = extractelement <2 x float> %295, i64 1
  %378 = fmul fast float %377, f0x3EAF904D
  %379 = fsub fast float %376, %378
  %380 = fmul fast float %375, f0x3EAF904D
  %381 = fmul fast float %377, f0x3F707ABB
  %382 = fadd fast float %380, %381
  %383 = fmul fast float %290, 1.600000e-01
  %384 = tail call fast float @air.fast_fmax.f32(float %383, float %188) #3
  %385 = tail call fast float @air.fast_fabs.f32(float %379) #3
  %386 = fneg fast float %385
  %387 = fdiv fast float %386, %384
  %388 = tail call fast float @air.fast_fabs.f32(float %382) #3
  %389 = fmul fast float %290, 4.500000e+00
  %390 = fdiv fast float %388, %389
  %391 = fsub fast float %387, %390
  %392 = tail call fast float @air.fast_exp.f32(float %391) #3
  %393 = fneg fast float %388
  %394 = fdiv fast float %393, %384
  %395 = fdiv fast float %385, %389
  %396 = fsub fast float %394, %395
  %397 = tail call fast float @air.fast_exp.f32(float %396) #3
  %398 = fadd fast float %397, %392
  %399 = fadd fast float %350, -3.000000e+00
  %400 = fmul fast float %399, 5.000000e-01
  %401 = tail call fast float @air.fast_clamp.f32(float %400, float 0.000000e+00, float 1.000000e+00) #3
  %402 = fmul fast float %401, %401
  %403 = fmul fast float %401, 2.000000e+00
  %404 = fsub fast float 3.000000e+00, %403
  %405 = fmul fast float %402, %404
  %406 = fsub fast float 1.000000e+00, %405
  %407 = fmul fast float %290, f0xBF666666
  %408 = fadd fast float %407, %189
  %409 = fadd fast float %408, %297
  %410 = fmul fast float %409, f0x3F555555
  %411 = fdiv fast float %410, %19
  %412 = tail call fast float @air.fast_clamp.f32(float %411, float 0.000000e+00, float 1.000000e+00) #3
  %413 = fmul fast float %412, %412
  %414 = fmul fast float %412, 2.000000e+00
  %415 = fsub fast float 3.000000e+00, %414
  %416 = fmul fast float %413, %415
  %417 = fsub fast float 1.000000e+00, %416
  %418 = fmul fast float %417, 4.500000e+00
  %419 = tail call fast float @air.fast_fmax.f32(float %328, float 3.000000e-01) #3
  %420 = fdiv fast float %418, %419
  %421 = fmul fast float %360, %15
  %422 = fmul fast float %421, 2.200000e-01
  %423 = fmul fast float %422, %328
  %424 = fmul fast float %423, %398
  %425 = fmul fast float %424, %406
  %426 = fadd fast float %425, %420
  %427 = insertelement <3 x float> poison, float %426, i64 0
  %428 = shufflevector <3 x float> %427, <3 x float> poison, <3 x i32> zeroinitializer
  %429 = fmul fast <3 x float> %428, %374
  br label %430

430:                                              ; preds = %373, %371
  %431 = phi float [ %372, %371 ], [ %421, %373 ]
  %432 = phi <3 x float> [ zeroinitializer, %371 ], [ %429, %373 ]
  %433 = insertelement <3 x float> poison, float %328, i64 0
  %434 = shufflevector <3 x float> %433, <3 x float> poison, <3 x i32> zeroinitializer
  %435 = fmul fast float %431, %369
  %436 = insertelement <3 x float> poison, float %435, i64 0
  %437 = shufflevector <3 x float> %436, <3 x float> poison, <3 x i32> zeroinitializer
  %438 = fmul fast <3 x float> %437, %341
  %439 = fdiv fast <3 x float> %438, %349
  %440 = fadd fast <3 x float> %432, %439
  %441 = fmul fast <3 x float> %440, %434
  %442 = fadd fast <3 x float> %441, %194
  br i1 %175, label %443, label %450

443:                                              ; preds = %430
  %444 = fneg fast float %297
  %445 = fmul fast float %290, 5.000000e+00
  %446 = fdiv fast float %444, %445
  %447 = tail call fast float @air.fast_exp.f32(float %446) #3
  %448 = fmul fast float %447, %328
  %449 = fadd fast float %448, %195
  br label %450

450:                                              ; preds = %443, %430, %208, %202, %193
  %451 = phi float [ %195, %193 ], [ %195, %202 ], [ %195, %208 ], [ %449, %443 ], [ %195, %430 ]
  %452 = phi <3 x float> [ %194, %193 ], [ %194, %202 ], [ %194, %208 ], [ %442, %443 ], [ %442, %430 ]
  %453 = add nsw i32 %196, 1
  %454 = icmp eq i32 %453, 4
  br i1 %454, label %192, label %193, !llvm.loop !44

455:                                              ; preds = %192
  %456 = fmul fast float %172, 3.500000e-01
  %457 = fsub fast float %101, %456
  %458 = fmul fast float %172, 6.500000e-01
  %459 = fdiv fast float %457, %458
  %460 = tail call fast float @air.fast_clamp.f32(float %459, float 0.000000e+00, float 1.000000e+00) #3
  %461 = fmul fast float %460, %460
  %462 = fmul fast float %460, 2.000000e+00
  %463 = fsub fast float 3.000000e+00, %462
  %464 = fmul fast float %461, %463
  %465 = fsub fast float 1.000000e+00, %464
  %466 = insertelement <3 x float> poison, float %465, i64 0
  %467 = shufflevector <3 x float> %466, <3 x float> poison, <3 x i32> zeroinitializer
  %468 = tail call fast float @air.fast_fmin.f32(float %451, float 1.200000e+00) #3
  %469 = fmul fast float %468, 3.000000e-01
  %470 = fadd fast float %469, 1.700000e-01
  %471 = insertelement <3 x float> poison, float %470, i64 0
  %472 = shufflevector <3 x float> %471, <3 x float> poison, <3 x i32> zeroinitializer
  %473 = insertelement <3 x float> poison, float %3, i64 0
  %474 = shufflevector <3 x float> %473, <3 x float> poison, <3 x i32> zeroinitializer
  %475 = fmul fast <3 x float> %474, <float 8.000000e-01, float 5.600000e-01, float 3.600000e-01>
  %476 = fmul fast <3 x float> %475, %12
  %477 = fmul fast <3 x float> %476, %472
  %478 = fmul fast <3 x float> %477, %467
  %479 = fadd fast <3 x float> %478, %452
  br label %480

480:                                              ; preds = %455, %192, %107, %105, %70, %62, %20
  %481 = phi <3 x float> [ zeroinitializer, %20 ], [ zeroinitializer, %70 ], [ zeroinitializer, %62 ], [ zeroinitializer, %107 ], [ zeroinitializer, %105 ], [ %479, %455 ], [ %452, %192 ]
  ret <3 x float> %481
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sqrt.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_asinh.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { nounwind willreturn memory(none) }
attributes #4 = { nobuiltin "no-builtins" }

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
!15 = !{ptr @fl_fairy_lights_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"FL_Uniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"strands", i32 20, i32 4, i32 0, !"float", !"drop", i32 24, i32 4, i32 0, !"float", !"aspect", i32 28, i32 4, i32 0, !"float", !"seed", i32 32, i32 4, i32 0, !"float", !"layout", i32 36, i32 4, i32 0, !"float", !"size", i32 40, i32 4, i32 0, !"float", !"density", i32 44, i32 4, i32 0, !"float", !"glow", i32 48, i32 4, i32 0, !"float", !"twinkle", i32 52, i32 4, i32 0, !"float", !"warmth", i32 56, i32 4, i32 0, !"float", !"colorAmount"}
!23 = !{!24, !25, i64 24}
!24 = !{!"_ZTS11FL_Uniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36, !25, i64 40, !25, i64 44, !25, i64 48, !25, i64 52, !25, i64 56}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(fl_fairy_lights_frag)"}
!31 = !{!24, !25, i64 52}
!32 = !{!24, !25, i64 36}
!33 = !{!24, !25, i64 40}
!34 = !{!24, !25, i64 44}
!35 = !{!24, !25, i64 48}
!36 = !{!24, !25, i64 56}
!37 = !{!24, !25, i64 0}
!38 = !{!24, !25, i64 20}
!39 = !{!24, !25, i64 16}
!40 = !{!24, !25, i64 28}
!41 = !{!24, !25, i64 32}
!42 = distinct !{!42, !43}
!43 = !{!"llvm.loop.mustprogress"}
!44 = distinct !{!44, !43}
