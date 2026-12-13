; ModuleID = 'air/085.bc'
source_filename = "bg_box_grid_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BGUniforms = type { float, <2 x float>, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @bg_box_grid_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(32) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.BGUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #5
  %7 = extractelement <2 x float> %6, i64 0
  %8 = extractelement <2 x float> %6, i64 1
  %9 = fdiv fast float %7, %8
  %10 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %11 = fmul fast <2 x float> %10, splat (float 2.000000e+00)
  %12 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #5
  %13 = tail call fast float @air.fast_fmax.f32(float %8, float 1.000000e+00) #5
  %14 = extractelement <2 x float> %11, i64 0
  %15 = fmul fast float %12, %14
  %16 = fdiv fast float %15, %13
  %17 = insertelement <2 x float> %11, float %16, i64 0
  %18 = shufflevector <2 x float> %17, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %19 = getelementptr inbounds %struct.BGUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %20 = load float, ptr addrspace(2) %19, align 8, !tbaa !29, !alias.scope !26
  %21 = tail call fast float @air.fast_fmax.f32(float %20, float 5.000000e-02) #5
  %22 = getelementptr inbounds %struct.BGUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %23 = load float, ptr addrspace(2) %22, align 4, !tbaa !32, !alias.scope !26
  %24 = tail call fast float @air.fast_fmax.f32(float %23, float 5.000000e-02) #5
  %25 = getelementptr inbounds %struct.BGUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %26 = load float, ptr addrspace(2) %25, align 8, !tbaa !33, !alias.scope !26
  %27 = insertelement <3 x float> undef, float %26, i64 0
  %28 = getelementptr inbounds %struct.BGUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %29 = load float, ptr addrspace(2) %28, align 4, !tbaa !34, !alias.scope !26
  %30 = insertelement <3 x float> %27, float %29, i64 1
  %31 = insertelement <3 x float> %30, float %21, i64 2
  %32 = insertelement <3 x float> %18, float 0.000000e+00, i64 2
  %33 = fsub fast <3 x float> %32, %31
  %34 = tail call fast float @air.dot.v3f32(<3 x float> %33, <3 x float> %33) #5
  %35 = tail call fast float @air.fast_rsqrt.f32(float %34) #5
  %36 = insertelement <3 x float> poison, float %35, i64 0
  %37 = shufflevector <3 x float> %36, <3 x float> poison, <3 x i32> zeroinitializer
  %38 = fmul fast <3 x float> %37, %33
  %39 = extractelement <3 x float> %38, i64 2
  %40 = fcmp fast ult float %39, f0xB727C5AC
  br i1 %40, label %41, label %372

41:                                               ; preds = %3
  %42 = tail call fast float @air.fast_fabs.f32(float %39) #5
  %43 = fcmp fast ogt float %42, f0x38D1B717
  br i1 %43, label %44, label %88

44:                                               ; preds = %41
  %45 = fadd fast float %24, %21
  %46 = fneg fast float %45
  %47 = fdiv fast float %46, %39
  %48 = insertelement <3 x float> poison, float %47, i64 0
  %49 = shufflevector <3 x float> %48, <3 x float> poison, <3 x i32> <i32 0, i32 0, i32 poison>
  %50 = fmul fast <3 x float> %49, %38
  %51 = fadd fast <3 x float> %50, %31
  %52 = extractelement <3 x float> %51, i64 0
  %53 = fneg fast float %9
  %54 = fcmp fast ult float %52, %53
  br i1 %54, label %88, label %55

55:                                               ; preds = %44
  %56 = fcmp fast ole float %52, %9
  %57 = extractelement <3 x float> %51, i64 1
  %58 = fcmp fast oge float %57, -1.000000e+00
  %59 = select i1 %56, i1 %58, i1 false
  %60 = fcmp fast ole float %57, 1.000000e+00
  %61 = select i1 %59, i1 %60, i1 false
  br i1 %61, label %62, label %88

62:                                               ; preds = %55
  %63 = fcmp fast ugt float %47, f0x38D1B717
  %64 = fcmp fast ult float %47, 1.000000e+09
  %65 = select i1 %63, i1 %64, i1 false
  br i1 %65, label %66, label %88

66:                                               ; preds = %62
  %67 = shufflevector <3 x float> %48, <3 x float> poison, <3 x i32> zeroinitializer
  %68 = fmul fast <3 x float> %67, %38
  %69 = fadd fast <3 x float> %68, %31
  %70 = extractelement <3 x float> %69, i64 2
  %71 = fcmp fast oge float %70, f0xB8D1B717
  %72 = fsub fast float f0xB8D1B717, %24
  %73 = fcmp fast olt float %70, %72
  %74 = select i1 %71, i1 true, i1 %73
  br i1 %74, label %88, label %75

75:                                               ; preds = %66
  %76 = extractelement <3 x float> %69, i64 0
  %77 = fsub fast float f0xB8D1B717, %9
  %78 = fcmp fast olt float %76, %77
  %79 = fadd fast float %9, f0x38D1B717
  %80 = fcmp fast ogt float %76, %79
  %81 = select i1 %78, i1 true, i1 %80
  br i1 %81, label %88, label %82

82:                                               ; preds = %75
  %83 = extractelement <3 x float> %69, i64 1
  %84 = fcmp fast olt float %83, -1.000100e+00
  %85 = fcmp fast ogt float %83, 1.000100e+00
  %86 = select i1 %84, i1 true, i1 %85
  br i1 %86, label %88, label %87

87:                                               ; preds = %82
  br label %88

88:                                               ; preds = %87, %82, %75, %66, %62, %55, %44, %41
  %89 = phi i32 [ -1, %44 ], [ -1, %55 ], [ -1, %41 ], [ -1, %66 ], [ -1, %75 ], [ -1, %82 ], [ 0, %87 ], [ -1, %62 ]
  %90 = phi float [ 1.000000e+09, %44 ], [ 1.000000e+09, %55 ], [ 1.000000e+09, %41 ], [ 1.000000e+09, %66 ], [ 1.000000e+09, %75 ], [ 1.000000e+09, %82 ], [ %47, %87 ], [ 1.000000e+09, %62 ]
  %91 = phi <3 x float> [ zeroinitializer, %44 ], [ zeroinitializer, %55 ], [ zeroinitializer, %41 ], [ zeroinitializer, %66 ], [ zeroinitializer, %75 ], [ zeroinitializer, %82 ], [ %69, %87 ], [ zeroinitializer, %62 ]
  %92 = extractelement <3 x float> %38, i64 0
  %93 = tail call fast float @air.fast_fabs.f32(float %92) #5
  %94 = fcmp fast ogt float %93, f0x38D1B717
  br i1 %94, label %95, label %139

95:                                               ; preds = %88
  %96 = fadd fast float %26, %9
  %97 = fneg fast float %96
  %98 = fdiv fast float %97, %92
  %99 = insertelement <3 x float> poison, float %98, i64 0
  %100 = shufflevector <3 x float> %99, <3 x float> poison, <3 x i32> <i32 poison, i32 0, i32 0>
  %101 = fmul fast <3 x float> %100, %38
  %102 = fadd fast <3 x float> %101, %31
  %103 = extractelement <3 x float> %102, i64 1
  %104 = fcmp fast ult float %103, -1.000000e+00
  %105 = fcmp fast ugt float %103, 1.000000e+00
  %106 = select i1 %104, i1 true, i1 %105
  %107 = extractelement <3 x float> %102, i64 2
  %108 = fcmp fast ugt float %107, f0xB8D1B717
  %109 = select i1 %106, i1 true, i1 %108
  %110 = fneg fast float %24
  %111 = fcmp fast ult float %107, %110
  %112 = select i1 %109, i1 true, i1 %111
  br i1 %112, label %139, label %113

113:                                              ; preds = %95
  %114 = fcmp fast ugt float %98, f0x38D1B717
  %115 = fcmp fast ugt float %90, %98
  %116 = select i1 %114, i1 %115, i1 false
  br i1 %116, label %117, label %139

117:                                              ; preds = %113
  %118 = shufflevector <3 x float> %99, <3 x float> poison, <3 x i32> zeroinitializer
  %119 = fmul fast <3 x float> %118, %38
  %120 = fadd fast <3 x float> %119, %31
  %121 = extractelement <3 x float> %120, i64 2
  %122 = fcmp fast oge float %121, f0xB8D1B717
  %123 = fsub fast float f0xB8D1B717, %24
  %124 = fcmp fast olt float %121, %123
  %125 = select i1 %122, i1 true, i1 %124
  br i1 %125, label %139, label %126

126:                                              ; preds = %117
  %127 = extractelement <3 x float> %120, i64 0
  %128 = fsub fast float f0xB8D1B717, %9
  %129 = fcmp fast olt float %127, %128
  %130 = fadd fast float %9, f0x38D1B717
  %131 = fcmp fast ogt float %127, %130
  %132 = select i1 %129, i1 true, i1 %131
  br i1 %132, label %139, label %133

133:                                              ; preds = %126
  %134 = extractelement <3 x float> %120, i64 1
  %135 = fcmp fast olt float %134, -1.000100e+00
  %136 = fcmp fast ogt float %134, 1.000100e+00
  %137 = select i1 %135, i1 true, i1 %136
  br i1 %137, label %139, label %138

138:                                              ; preds = %133
  br label %139

139:                                              ; preds = %138, %133, %126, %117, %113, %95, %88
  %140 = phi i32 [ %89, %95 ], [ %89, %88 ], [ %89, %117 ], [ %89, %126 ], [ %89, %133 ], [ 1, %138 ], [ %89, %113 ]
  %141 = phi float [ %90, %95 ], [ %90, %88 ], [ %90, %117 ], [ %90, %126 ], [ %90, %133 ], [ %98, %138 ], [ %90, %113 ]
  %142 = phi <3 x float> [ %91, %95 ], [ %91, %88 ], [ %91, %117 ], [ %91, %126 ], [ %91, %133 ], [ %120, %138 ], [ %91, %113 ]
  br i1 %94, label %143, label %186

143:                                              ; preds = %139
  %144 = fsub fast float %9, %26
  %145 = fdiv fast float %144, %92
  %146 = insertelement <3 x float> poison, float %145, i64 0
  %147 = shufflevector <3 x float> %146, <3 x float> poison, <3 x i32> <i32 poison, i32 0, i32 0>
  %148 = fmul fast <3 x float> %147, %38
  %149 = fadd fast <3 x float> %148, %31
  %150 = extractelement <3 x float> %149, i64 1
  %151 = fcmp fast ult float %150, -1.000000e+00
  %152 = fcmp fast ugt float %150, 1.000000e+00
  %153 = select i1 %151, i1 true, i1 %152
  %154 = extractelement <3 x float> %149, i64 2
  %155 = fcmp fast ugt float %154, f0xB8D1B717
  %156 = select i1 %153, i1 true, i1 %155
  %157 = fneg fast float %24
  %158 = fcmp fast ult float %154, %157
  %159 = select i1 %156, i1 true, i1 %158
  br i1 %159, label %186, label %160

160:                                              ; preds = %143
  %161 = fcmp fast ugt float %145, f0x38D1B717
  %162 = fcmp fast ugt float %141, %145
  %163 = select i1 %161, i1 %162, i1 false
  br i1 %163, label %164, label %186

164:                                              ; preds = %160
  %165 = shufflevector <3 x float> %146, <3 x float> poison, <3 x i32> zeroinitializer
  %166 = fmul fast <3 x float> %165, %38
  %167 = fadd fast <3 x float> %166, %31
  %168 = extractelement <3 x float> %167, i64 2
  %169 = fcmp fast oge float %168, f0xB8D1B717
  %170 = fsub fast float f0xB8D1B717, %24
  %171 = fcmp fast olt float %168, %170
  %172 = select i1 %169, i1 true, i1 %171
  br i1 %172, label %186, label %173

173:                                              ; preds = %164
  %174 = extractelement <3 x float> %167, i64 0
  %175 = fsub fast float f0xB8D1B717, %9
  %176 = fcmp fast olt float %174, %175
  %177 = fadd fast float %9, f0x38D1B717
  %178 = fcmp fast ogt float %174, %177
  %179 = select i1 %176, i1 true, i1 %178
  br i1 %179, label %186, label %180

180:                                              ; preds = %173
  %181 = extractelement <3 x float> %167, i64 1
  %182 = fcmp fast olt float %181, -1.000100e+00
  %183 = fcmp fast ogt float %181, 1.000100e+00
  %184 = select i1 %182, i1 true, i1 %183
  br i1 %184, label %186, label %185

185:                                              ; preds = %180
  br label %186

186:                                              ; preds = %185, %180, %173, %164, %160, %143, %139
  %187 = phi i32 [ %140, %143 ], [ %140, %139 ], [ %140, %164 ], [ %140, %173 ], [ %140, %180 ], [ 2, %185 ], [ %140, %160 ]
  %188 = phi float [ %141, %143 ], [ %141, %139 ], [ %141, %164 ], [ %141, %173 ], [ %141, %180 ], [ %145, %185 ], [ %141, %160 ]
  %189 = phi <3 x float> [ %142, %143 ], [ %142, %139 ], [ %142, %164 ], [ %142, %173 ], [ %142, %180 ], [ %167, %185 ], [ %142, %160 ]
  %190 = extractelement <3 x float> %38, i64 1
  %191 = tail call fast float @air.fast_fabs.f32(float %190) #5
  %192 = fcmp fast ogt float %191, f0x38D1B717
  br i1 %192, label %193, label %237

193:                                              ; preds = %186
  %194 = fsub fast float -1.000000e+00, %29
  %195 = fdiv fast float %194, %190
  %196 = insertelement <3 x float> poison, float %195, i64 0
  %197 = shufflevector <3 x float> %196, <3 x float> poison, <3 x i32> <i32 0, i32 poison, i32 0>
  %198 = fmul fast <3 x float> %197, %38
  %199 = fadd fast <3 x float> %198, %31
  %200 = extractelement <3 x float> %199, i64 0
  %201 = fneg fast float %9
  %202 = fcmp fast ult float %200, %201
  br i1 %202, label %237, label %203

203:                                              ; preds = %193
  %204 = fcmp fast ugt float %200, %9
  %205 = extractelement <3 x float> %199, i64 2
  %206 = fcmp fast ugt float %205, f0xB8D1B717
  %207 = select i1 %204, i1 true, i1 %206
  %208 = fneg fast float %24
  %209 = fcmp fast ult float %205, %208
  %210 = select i1 %207, i1 true, i1 %209
  br i1 %210, label %237, label %211

211:                                              ; preds = %203
  %212 = fcmp fast ugt float %195, f0x38D1B717
  %213 = fcmp fast ugt float %188, %195
  %214 = select i1 %212, i1 %213, i1 false
  br i1 %214, label %215, label %237

215:                                              ; preds = %211
  %216 = shufflevector <3 x float> %196, <3 x float> poison, <3 x i32> zeroinitializer
  %217 = fmul fast <3 x float> %216, %38
  %218 = fadd fast <3 x float> %217, %31
  %219 = extractelement <3 x float> %218, i64 2
  %220 = fcmp fast oge float %219, f0xB8D1B717
  %221 = fsub fast float f0xB8D1B717, %24
  %222 = fcmp fast olt float %219, %221
  %223 = select i1 %220, i1 true, i1 %222
  br i1 %223, label %237, label %224

224:                                              ; preds = %215
  %225 = extractelement <3 x float> %218, i64 0
  %226 = fsub fast float f0xB8D1B717, %9
  %227 = fcmp fast olt float %225, %226
  %228 = fadd fast float %9, f0x38D1B717
  %229 = fcmp fast ogt float %225, %228
  %230 = select i1 %227, i1 true, i1 %229
  br i1 %230, label %237, label %231

231:                                              ; preds = %224
  %232 = extractelement <3 x float> %218, i64 1
  %233 = fcmp fast olt float %232, -1.000100e+00
  %234 = fcmp fast ogt float %232, 1.000100e+00
  %235 = select i1 %233, i1 true, i1 %234
  br i1 %235, label %237, label %236

236:                                              ; preds = %231
  br label %237

237:                                              ; preds = %236, %231, %224, %215, %211, %203, %193, %186
  %238 = phi i32 [ %187, %193 ], [ %187, %203 ], [ %187, %186 ], [ %187, %215 ], [ %187, %224 ], [ %187, %231 ], [ 3, %236 ], [ %187, %211 ]
  %239 = phi float [ %188, %193 ], [ %188, %203 ], [ %188, %186 ], [ %188, %215 ], [ %188, %224 ], [ %188, %231 ], [ %195, %236 ], [ %188, %211 ]
  %240 = phi <3 x float> [ %189, %193 ], [ %189, %203 ], [ %189, %186 ], [ %189, %215 ], [ %189, %224 ], [ %189, %231 ], [ %218, %236 ], [ %189, %211 ]
  br i1 %192, label %241, label %285

241:                                              ; preds = %237
  %242 = fsub fast float 1.000000e+00, %29
  %243 = fdiv fast float %242, %190
  %244 = insertelement <3 x float> poison, float %243, i64 0
  %245 = shufflevector <3 x float> %244, <3 x float> poison, <3 x i32> <i32 0, i32 poison, i32 0>
  %246 = fmul fast <3 x float> %245, %38
  %247 = fadd fast <3 x float> %246, %31
  %248 = extractelement <3 x float> %247, i64 0
  %249 = fneg fast float %9
  %250 = fcmp fast ult float %248, %249
  br i1 %250, label %285, label %251

251:                                              ; preds = %241
  %252 = fcmp fast ugt float %248, %9
  %253 = extractelement <3 x float> %247, i64 2
  %254 = fcmp fast ugt float %253, f0xB8D1B717
  %255 = select i1 %252, i1 true, i1 %254
  %256 = fneg fast float %24
  %257 = fcmp fast ult float %253, %256
  %258 = select i1 %255, i1 true, i1 %257
  br i1 %258, label %285, label %259

259:                                              ; preds = %251
  %260 = fcmp fast ugt float %243, f0x38D1B717
  %261 = fcmp fast ugt float %239, %243
  %262 = select i1 %260, i1 %261, i1 false
  br i1 %262, label %263, label %285

263:                                              ; preds = %259
  %264 = shufflevector <3 x float> %244, <3 x float> poison, <3 x i32> zeroinitializer
  %265 = fmul fast <3 x float> %264, %38
  %266 = fadd fast <3 x float> %265, %31
  %267 = extractelement <3 x float> %266, i64 2
  %268 = fcmp fast oge float %267, f0xB8D1B717
  %269 = fsub fast float f0xB8D1B717, %24
  %270 = fcmp fast olt float %267, %269
  %271 = select i1 %268, i1 true, i1 %270
  br i1 %271, label %285, label %272

272:                                              ; preds = %263
  %273 = extractelement <3 x float> %266, i64 0
  %274 = fsub fast float f0xB8D1B717, %9
  %275 = fcmp fast olt float %273, %274
  %276 = fadd fast float %9, f0x38D1B717
  %277 = fcmp fast ogt float %273, %276
  %278 = select i1 %275, i1 true, i1 %277
  br i1 %278, label %285, label %279

279:                                              ; preds = %272
  %280 = extractelement <3 x float> %266, i64 1
  %281 = fcmp fast olt float %280, -1.000100e+00
  %282 = fcmp fast ogt float %280, 1.000100e+00
  %283 = select i1 %281, i1 true, i1 %282
  br i1 %283, label %285, label %284

284:                                              ; preds = %279
  br label %285

285:                                              ; preds = %284, %279, %272, %263, %259, %251, %241, %237
  %286 = phi i32 [ %238, %241 ], [ %238, %251 ], [ %238, %237 ], [ %238, %263 ], [ %238, %272 ], [ %238, %279 ], [ 4, %284 ], [ %238, %259 ]
  %287 = phi float [ %239, %241 ], [ %239, %251 ], [ %239, %237 ], [ %239, %263 ], [ %239, %272 ], [ %239, %279 ], [ %243, %284 ], [ %239, %259 ]
  %288 = phi <3 x float> [ %240, %241 ], [ %240, %251 ], [ %240, %237 ], [ %240, %263 ], [ %240, %272 ], [ %240, %279 ], [ %266, %284 ], [ %240, %259 ]
  %289 = icmp slt i32 %286, 0
  br i1 %289, label %372, label %290

290:                                              ; preds = %285
  %291 = icmp eq i32 %286, 0
  br i1 %291, label %292, label %302

292:                                              ; preds = %290
  %293 = extractelement <3 x float> %288, i64 0
  %294 = fmul fast float %293, 5.000000e-01
  %295 = fdiv fast float %294, %9
  %296 = fadd fast float %295, 5.000000e-01
  %297 = insertelement <2 x float> undef, float %296, i64 0
  %298 = extractelement <3 x float> %288, i64 1
  %299 = fmul fast float %298, 5.000000e-01
  %300 = fadd fast float %299, 5.000000e-01
  %301 = insertelement <2 x float> %297, float %300, i64 1
  br label %324

302:                                              ; preds = %290
  %303 = add nsw i32 %286, -1
  %304 = icmp ult i32 %303, 2
  br i1 %304, label %305, label %314

305:                                              ; preds = %302
  %306 = extractelement <3 x float> %288, i64 2
  %307 = fadd fast float %306, %24
  %308 = fdiv fast float %307, %24
  %309 = extractelement <3 x float> %288, i64 1
  %310 = fmul fast float %309, 5.000000e-01
  %311 = fadd fast float %310, 5.000000e-01
  %312 = insertelement <2 x float> undef, float %308, i64 0
  %313 = insertelement <2 x float> %312, float %311, i64 1
  br label %324

314:                                              ; preds = %302
  %315 = extractelement <3 x float> %288, i64 0
  %316 = fmul fast float %315, 5.000000e-01
  %317 = fdiv fast float %316, %9
  %318 = fadd fast float %317, 5.000000e-01
  %319 = extractelement <3 x float> %288, i64 2
  %320 = fadd fast float %319, %24
  %321 = fdiv fast float %320, %24
  %322 = insertelement <2 x float> undef, float %318, i64 0
  %323 = insertelement <2 x float> %322, float %321, i64 1
  br label %324

324:                                              ; preds = %314, %305, %292
  %325 = phi i32 [ %303, %305 ], [ %303, %314 ], [ -1, %292 ]
  %326 = phi <2 x float> [ %313, %305 ], [ %323, %314 ], [ %301, %292 ]
  %327 = icmp ult i32 %325, 2
  %328 = fmul fast float %9, 8.000000e+00
  %329 = insertelement <2 x float> <float poison, float 8.000000e+00>, float %328, i64 0
  %330 = select fast i1 %327, <2 x float> splat (float 8.000000e+00), <2 x float> %329
  %331 = fmul fast <2 x float> %326, %330
  %332 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %331, i32 0) #6
  %333 = fsub fast <2 x float> splat (float 1.000000e+00), %332
  %334 = tail call fast <2 x float> @air.fast_fmin.v2f32(<2 x float> %332, <2 x float> %333) #5
  %335 = tail call fast <2 x float> @air.fwidth.v2f32(<2 x float> %331) #7
  %336 = fmul fast <2 x float> %330, splat (float f0x3C23D70A)
  %337 = extractelement <2 x float> %336, i64 0
  %338 = extractelement <2 x float> %335, i64 0
  %339 = extractelement <2 x float> %334, i64 0
  %340 = fsub fast float %339, %337
  %341 = fdiv fast float %340, %338
  %342 = tail call fast float @air.fast_clamp.f32(float %341, float 0.000000e+00, float 1.000000e+00) #5
  %343 = fmul fast float %342, %342
  %344 = fmul fast float %342, 2.000000e+00
  %345 = fsub fast float 3.000000e+00, %344
  %346 = fmul fast float %343, %345
  %347 = fsub fast float 1.000000e+00, %346
  %348 = extractelement <2 x float> %336, i64 1
  %349 = extractelement <2 x float> %335, i64 1
  %350 = extractelement <2 x float> %334, i64 1
  %351 = fsub fast float %350, %348
  %352 = fdiv fast float %351, %349
  %353 = tail call fast float @air.fast_clamp.f32(float %352, float 0.000000e+00, float 1.000000e+00) #5
  %354 = fmul fast float %353, %353
  %355 = fmul fast float %353, 2.000000e+00
  %356 = fsub fast float 3.000000e+00, %355
  %357 = fmul fast float %354, %356
  %358 = fsub fast float 1.000000e+00, %357
  %359 = tail call fast float @air.fast_fmax.f32(float %347, float %358) #5
  %360 = tail call fast float @air.fast_clamp.f32(float %359, float 0.000000e+00, float 1.000000e+00) #5
  %361 = fadd fast float %24, %21
  %362 = fadd fast float %361, 1.000000e-03
  %363 = fmul fast float %287, 3.500000e-01
  %364 = fdiv fast float %363, %362
  %365 = fsub fast float 1.000000e+00, %364
  %366 = tail call fast float @air.fast_clamp.f32(float %365, float 0.000000e+00, float 1.000000e+00) #5
  %367 = fmul fast float %366, %360
  %368 = fcmp fast ugt float %367, 5.000000e-05
  %369 = fptrunc float %367 to half
  %370 = insertelement <4 x half> <half 1.000000e+00, half 1.000000e+00, half 1.000000e+00, half poison>, half %369, i64 3
  %371 = select i1 %368, <4 x half> %370, <4 x half> zeroinitializer
  br label %372

372:                                              ; preds = %324, %285, %3
  %373 = phi <4 x half> [ zeroinitializer, %3 ], [ %371, %324 ], [ zeroinitializer, %285 ]
  ret <4 x half> %373
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare <2 x float> @air.fwidth.v2f32(<2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmin.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #3 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #3 align 2 {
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

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #4 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #8
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #8
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #8
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind willreturn }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { nounwind }
attributes #7 = { convergent nounwind willreturn }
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
!15 = !{ptr @bg_box_grid_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 32, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 32, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"BGUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"x", i32 20, i32 4, i32 0, !"float", !"y", i32 24, i32 4, i32 0, !"float", !"z", i32 28, i32 4, i32 0, !"float", !"depth"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(bg_box_grid_frag)"}
!29 = !{!30, !31, i64 24}
!30 = !{!"_ZTS10BGUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 28}
!33 = !{!30, !31, i64 16}
!34 = !{!30, !31, i64 20}
