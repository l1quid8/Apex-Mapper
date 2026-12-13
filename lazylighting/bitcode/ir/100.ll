; ModuleID = 'air/100.bc'
source_filename = "br_boxray_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BRUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, <3 x float>, float, <3 x float>, float, float, [8 x i8] }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @br_boxray_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(128) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = extractelement <2 x float> %6, i64 0
  %8 = extractelement <2 x float> %6, i64 1
  %9 = fdiv fast float %7, %8
  %10 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %11 = fmul fast <2 x float> %10, splat (float 2.000000e+00)
  %12 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #4
  %13 = tail call fast float @air.fast_fmax.f32(float %8, float 1.000000e+00) #4
  %14 = extractelement <2 x float> %11, i64 0
  %15 = fmul fast float %12, %14
  %16 = fdiv fast float %15, %13
  %17 = insertelement <2 x float> %11, float %16, i64 0
  %18 = shufflevector <2 x float> %17, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %19 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %20 = load float, ptr addrspace(2) %19, align 4, !tbaa !29, !alias.scope !26
  %21 = fmul fast float %20, 2.000000e-02
  %22 = fneg fast float %21
  %23 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %24 = load float, ptr addrspace(2) %23, align 16, !tbaa !32, !alias.scope !26
  %25 = tail call fast float @air.fast_fmax.f32(float %24, float 0.000000e+00) #4
  %26 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %27 = load float, ptr addrspace(2) %26, align 8, !tbaa !33, !alias.scope !26
  %28 = tail call fast float @air.fast_clamp.f32(float %27, float 3.500000e-01, float 6.000000e+00) #4
  %29 = fmul fast float %28, 1.250000e+00
  %30 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %31 = load float, ptr addrspace(2) %30, align 16, !tbaa !34, !alias.scope !26
  %32 = insertelement <3 x float> undef, float %31, i64 0
  %33 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %34 = load float, ptr addrspace(2) %33, align 4, !tbaa !35, !alias.scope !26
  %35 = insertelement <3 x float> %32, float %34, i64 1
  %36 = insertelement <3 x float> %35, float %29, i64 2
  %37 = insertelement <3 x float> %18, float 0.000000e+00, i64 2
  %38 = fsub fast <3 x float> %37, %36
  %39 = tail call fast float @air.dot.v3f32(<3 x float> %38, <3 x float> %38) #4
  %40 = tail call fast float @air.fast_rsqrt.f32(float %39) #4
  %41 = insertelement <3 x float> poison, float %40, i64 0
  %42 = shufflevector <3 x float> %41, <3 x float> poison, <3 x i32> zeroinitializer
  %43 = fmul fast <3 x float> %42, %38
  %44 = extractelement <3 x float> %43, i64 2
  %45 = fcmp fast ult float %44, f0xB727C5AC
  br i1 %45, label %46, label %566

46:                                               ; preds = %3
  %47 = fcmp fast ogt float %21, f0x38D1B717
  %48 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %49 = load float, ptr addrspace(2) %48, align 4, !tbaa !36, !alias.scope !26
  %50 = tail call fast float @air.fast_clamp.f32(float %49, float 0.000000e+00, float 1.000000e+00) #4
  %51 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %52 = load float, ptr addrspace(2) %51, align 8, !tbaa !37, !alias.scope !26
  %53 = tail call fast float @air.fast_clamp.f32(float %52, float 0.000000e+00, float 1.000000e+00) #4
  %54 = fmul fast float %50, %9
  %55 = fmul fast float %54, %53
  %56 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %57 = load float, ptr addrspace(2) %56, align 4, !tbaa !38, !alias.scope !26
  %58 = tail call fast float @air.fast_clamp.f32(float %57, float 0.000000e+00, float 1.000000e+00) #4
  %59 = fmul fast float %58, %50
  %60 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %61 = load float, ptr addrspace(2) %60, align 16, !tbaa !39, !alias.scope !26
  %62 = tail call fast float @air.fast_fract.f32(float %61) #4
  %63 = insertelement <3 x float> poison, float %62, i64 0
  %64 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %65 = load float, ptr addrspace(2) %64, align 4, !tbaa !40, !alias.scope !26
  %66 = tail call fast float @air.fast_fmax.f32(float %65, float 0.000000e+00) #4
  %67 = shufflevector <3 x float> %63, <3 x float> poison, <3 x i32> zeroinitializer
  %68 = fadd fast <3 x float> %67, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %69 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %68, i32 0) #5
  %70 = fmul fast <3 x float> %69, splat (float 6.000000e+00)
  %71 = fadd fast <3 x float> %70, splat (float -3.000000e+00)
  %72 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %71) #4
  %73 = insertelement <3 x float> undef, float %66, i64 0
  %74 = shufflevector <3 x float> %73, <3 x float> poison, <3 x i32> zeroinitializer
  %75 = fadd fast <3 x float> %72, splat (float -1.000000e+00)
  %76 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %75, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %77 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %76, <3 x float> splat (float 5.500000e-01)) #4
  %78 = fmul fast <3 x float> %77, %74
  %79 = tail call fast float @air.fast_fabs.f32(float %44) #4
  %80 = fcmp fast ogt float %79, f0x38D1B717
  br i1 %80, label %81, label %133

81:                                               ; preds = %46
  %82 = fsub fast float %22, %29
  %83 = fdiv fast float %82, %44
  %84 = insertelement <3 x float> poison, float %83, i64 0
  %85 = shufflevector <3 x float> %84, <3 x float> poison, <3 x i32> <i32 0, i32 0, i32 poison>
  %86 = fmul fast <3 x float> %85, %43
  %87 = fadd fast <3 x float> %86, %36
  %88 = extractelement <3 x float> %87, i64 0
  %89 = fneg fast float %9
  %90 = fcmp fast ult float %88, %89
  br i1 %90, label %133, label %91

91:                                               ; preds = %81
  %92 = fcmp fast ole float %88, %9
  %93 = extractelement <3 x float> %87, i64 1
  %94 = fcmp fast oge float %93, -1.000000e+00
  %95 = select i1 %92, i1 %94, i1 false
  %96 = fcmp fast ole float %93, 1.000000e+00
  %97 = select i1 %95, i1 %96, i1 false
  br i1 %97, label %98, label %133

98:                                               ; preds = %91
  %99 = fcmp fast ogt float %50, 0.000000e+00
  br i1 %99, label %100, label %106

100:                                              ; preds = %98
  %101 = tail call fast float @air.fast_fabs.f32(float %88) #4
  %102 = fcmp fast olt float %101, %55
  br i1 %102, label %103, label %106

103:                                              ; preds = %100
  %104 = tail call fast float @air.fast_fabs.f32(float %93) #4
  %105 = fcmp fast olt float %104, %59
  br i1 %105, label %133, label %106

106:                                              ; preds = %103, %100, %98
  %107 = fcmp fast ugt float %83, f0x38D1B717
  %108 = fcmp fast ult float %83, 1.000000e+09
  %109 = select i1 %107, i1 %108, i1 false
  br i1 %109, label %110, label %133

110:                                              ; preds = %106
  %111 = shufflevector <3 x float> %84, <3 x float> poison, <3 x i32> zeroinitializer
  %112 = fmul fast <3 x float> %111, %43
  %113 = fadd fast <3 x float> %112, %36
  %114 = extractelement <3 x float> %113, i64 0
  %115 = fsub fast float f0xB8D1B717, %9
  %116 = fcmp fast olt float %114, %115
  %117 = fadd fast float %9, f0x38D1B717
  %118 = fcmp fast ogt float %114, %117
  %119 = select i1 %116, i1 true, i1 %118
  br i1 %119, label %133, label %120

120:                                              ; preds = %110
  %121 = extractelement <3 x float> %113, i64 1
  %122 = fcmp fast olt float %121, -1.000100e+00
  %123 = fcmp fast ogt float %121, 1.000100e+00
  %124 = select i1 %122, i1 true, i1 %123
  br i1 %124, label %133, label %125

125:                                              ; preds = %120
  %126 = extractelement <3 x float> %113, i64 2
  %127 = fsub fast float f0xB8D1B717, %21
  %128 = fcmp fast olt float %126, %127
  %129 = fsub fast float f0x38D1B717, %21
  %130 = fcmp fast ogt float %126, %129
  %131 = select i1 %128, i1 true, i1 %130
  br i1 %131, label %133, label %132

132:                                              ; preds = %125
  br label %133

133:                                              ; preds = %132, %125, %120, %110, %106, %103, %91, %81, %46
  %134 = phi <3 x float> [ zeroinitializer, %81 ], [ zeroinitializer, %103 ], [ zeroinitializer, %91 ], [ zeroinitializer, %46 ], [ zeroinitializer, %110 ], [ zeroinitializer, %120 ], [ zeroinitializer, %125 ], [ <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>, %132 ], [ zeroinitializer, %106 ]
  %135 = phi float [ 1.000000e+09, %81 ], [ 1.000000e+09, %103 ], [ 1.000000e+09, %91 ], [ 1.000000e+09, %46 ], [ 1.000000e+09, %110 ], [ 1.000000e+09, %120 ], [ 1.000000e+09, %125 ], [ %83, %132 ], [ 1.000000e+09, %106 ]
  %136 = phi <3 x float> [ zeroinitializer, %81 ], [ zeroinitializer, %103 ], [ zeroinitializer, %91 ], [ zeroinitializer, %46 ], [ zeroinitializer, %110 ], [ zeroinitializer, %120 ], [ zeroinitializer, %125 ], [ %113, %132 ], [ zeroinitializer, %106 ]
  br i1 %47, label %137, label %273

137:                                              ; preds = %133
  %138 = extractelement <3 x float> %43, i64 0
  %139 = tail call fast float @air.fast_fabs.f32(float %138) #4
  %140 = fcmp fast ogt float %139, f0x38D1B717
  br i1 %140, label %141, label %171

141:                                              ; preds = %137
  %142 = fadd fast float %31, %9
  %143 = fneg fast float %142
  %144 = fdiv fast float %143, %138
  %145 = fcmp fast ugt float %144, f0x38D1B717
  %146 = fcmp fast ugt float %135, %144
  %147 = select i1 %145, i1 %146, i1 false
  br i1 %147, label %148, label %171

148:                                              ; preds = %141
  %149 = insertelement <3 x float> poison, float %144, i64 0
  %150 = shufflevector <3 x float> %149, <3 x float> poison, <3 x i32> zeroinitializer
  %151 = fmul fast <3 x float> %150, %43
  %152 = fadd fast <3 x float> %151, %36
  %153 = extractelement <3 x float> %152, i64 0
  %154 = fsub fast float f0xB8D1B717, %9
  %155 = fcmp fast olt float %153, %154
  %156 = fsub fast float f0x38D1B717, %9
  %157 = fcmp fast ogt float %153, %156
  %158 = select i1 %155, i1 true, i1 %157
  br i1 %158, label %171, label %159

159:                                              ; preds = %148
  %160 = extractelement <3 x float> %152, i64 1
  %161 = fcmp fast olt float %160, -1.000100e+00
  %162 = fcmp fast ogt float %160, 1.000100e+00
  %163 = select i1 %161, i1 true, i1 %162
  br i1 %163, label %171, label %164

164:                                              ; preds = %159
  %165 = extractelement <3 x float> %152, i64 2
  %166 = fsub fast float f0xB8D1B717, %21
  %167 = fcmp fast olt float %165, %166
  %168 = fcmp fast ogt float %165, f0x38D1B717
  %169 = select i1 %167, i1 true, i1 %168
  br i1 %169, label %171, label %170

170:                                              ; preds = %164
  br label %171

171:                                              ; preds = %170, %164, %159, %148, %141, %137
  %172 = phi <3 x float> [ %134, %137 ], [ %134, %148 ], [ %134, %159 ], [ %134, %164 ], [ <float 1.000000e+00, float 0.000000e+00, float 0.000000e+00>, %170 ], [ %134, %141 ]
  %173 = phi float [ %135, %137 ], [ %135, %148 ], [ %135, %159 ], [ %135, %164 ], [ %144, %170 ], [ %135, %141 ]
  %174 = phi <3 x float> [ %136, %137 ], [ %136, %148 ], [ %136, %159 ], [ %136, %164 ], [ %152, %170 ], [ %136, %141 ]
  br i1 %140, label %175, label %204

175:                                              ; preds = %171
  %176 = fsub fast float %9, %31
  %177 = fdiv fast float %176, %138
  %178 = fcmp fast ugt float %177, f0x38D1B717
  %179 = fcmp fast ugt float %173, %177
  %180 = select i1 %178, i1 %179, i1 false
  br i1 %180, label %181, label %204

181:                                              ; preds = %175
  %182 = insertelement <3 x float> poison, float %177, i64 0
  %183 = shufflevector <3 x float> %182, <3 x float> poison, <3 x i32> zeroinitializer
  %184 = fmul fast <3 x float> %183, %43
  %185 = fadd fast <3 x float> %184, %36
  %186 = extractelement <3 x float> %185, i64 0
  %187 = fadd fast float %9, f0xB8D1B717
  %188 = fcmp fast olt float %186, %187
  %189 = fadd fast float %9, f0x38D1B717
  %190 = fcmp fast ogt float %186, %189
  %191 = select i1 %188, i1 true, i1 %190
  br i1 %191, label %204, label %192

192:                                              ; preds = %181
  %193 = extractelement <3 x float> %185, i64 1
  %194 = fcmp fast olt float %193, -1.000100e+00
  %195 = fcmp fast ogt float %193, 1.000100e+00
  %196 = select i1 %194, i1 true, i1 %195
  br i1 %196, label %204, label %197

197:                                              ; preds = %192
  %198 = extractelement <3 x float> %185, i64 2
  %199 = fsub fast float f0xB8D1B717, %21
  %200 = fcmp fast olt float %198, %199
  %201 = fcmp fast ogt float %198, f0x38D1B717
  %202 = select i1 %200, i1 true, i1 %201
  br i1 %202, label %204, label %203

203:                                              ; preds = %197
  br label %204

204:                                              ; preds = %203, %197, %192, %181, %175, %171
  %205 = phi <3 x float> [ %172, %171 ], [ %172, %181 ], [ %172, %192 ], [ %172, %197 ], [ <float -1.000000e+00, float 0.000000e+00, float 0.000000e+00>, %203 ], [ %172, %175 ]
  %206 = phi float [ %173, %171 ], [ %173, %181 ], [ %173, %192 ], [ %173, %197 ], [ %177, %203 ], [ %173, %175 ]
  %207 = phi <3 x float> [ %174, %171 ], [ %174, %181 ], [ %174, %192 ], [ %174, %197 ], [ %185, %203 ], [ %174, %175 ]
  %208 = extractelement <3 x float> %43, i64 1
  %209 = tail call fast float @air.fast_fabs.f32(float %208) #4
  %210 = fcmp fast ogt float %209, f0x38D1B717
  br i1 %210, label %211, label %240

211:                                              ; preds = %204
  %212 = fsub fast float -1.000000e+00, %34
  %213 = fdiv fast float %212, %208
  %214 = fcmp fast ugt float %213, f0x38D1B717
  %215 = fcmp fast ugt float %206, %213
  %216 = select i1 %214, i1 %215, i1 false
  br i1 %216, label %217, label %240

217:                                              ; preds = %211
  %218 = insertelement <3 x float> poison, float %213, i64 0
  %219 = shufflevector <3 x float> %218, <3 x float> poison, <3 x i32> zeroinitializer
  %220 = fmul fast <3 x float> %219, %43
  %221 = fadd fast <3 x float> %220, %36
  %222 = extractelement <3 x float> %221, i64 0
  %223 = fsub fast float f0xB8D1B717, %9
  %224 = fcmp fast olt float %222, %223
  %225 = fadd fast float %9, f0x38D1B717
  %226 = fcmp fast ogt float %222, %225
  %227 = select i1 %224, i1 true, i1 %226
  br i1 %227, label %240, label %228

228:                                              ; preds = %217
  %229 = extractelement <3 x float> %221, i64 1
  %230 = fcmp fast olt float %229, -1.000100e+00
  %231 = fcmp fast ogt float %229, f0xBF7FF972
  %232 = select i1 %230, i1 true, i1 %231
  br i1 %232, label %240, label %233

233:                                              ; preds = %228
  %234 = extractelement <3 x float> %221, i64 2
  %235 = fsub fast float f0xB8D1B717, %21
  %236 = fcmp fast olt float %234, %235
  %237 = fcmp fast ogt float %234, f0x38D1B717
  %238 = select i1 %236, i1 true, i1 %237
  br i1 %238, label %240, label %239

239:                                              ; preds = %233
  br label %240

240:                                              ; preds = %239, %233, %228, %217, %211, %204
  %241 = phi <3 x float> [ %205, %204 ], [ %205, %217 ], [ %205, %228 ], [ %205, %233 ], [ <float 0.000000e+00, float 1.000000e+00, float 0.000000e+00>, %239 ], [ %205, %211 ]
  %242 = phi float [ %206, %204 ], [ %206, %217 ], [ %206, %228 ], [ %206, %233 ], [ %213, %239 ], [ %206, %211 ]
  %243 = phi <3 x float> [ %207, %204 ], [ %207, %217 ], [ %207, %228 ], [ %207, %233 ], [ %221, %239 ], [ %207, %211 ]
  br i1 %210, label %244, label %273

244:                                              ; preds = %240
  %245 = fsub fast float 1.000000e+00, %34
  %246 = fdiv fast float %245, %208
  %247 = fcmp fast ugt float %246, f0x38D1B717
  %248 = fcmp fast ugt float %242, %246
  %249 = select i1 %247, i1 %248, i1 false
  br i1 %249, label %250, label %273

250:                                              ; preds = %244
  %251 = insertelement <3 x float> poison, float %246, i64 0
  %252 = shufflevector <3 x float> %251, <3 x float> poison, <3 x i32> zeroinitializer
  %253 = fmul fast <3 x float> %252, %43
  %254 = fadd fast <3 x float> %253, %36
  %255 = extractelement <3 x float> %254, i64 0
  %256 = fsub fast float f0xB8D1B717, %9
  %257 = fcmp fast olt float %255, %256
  %258 = fadd fast float %9, f0x38D1B717
  %259 = fcmp fast ogt float %255, %258
  %260 = select i1 %257, i1 true, i1 %259
  br i1 %260, label %273, label %261

261:                                              ; preds = %250
  %262 = extractelement <3 x float> %254, i64 1
  %263 = fcmp fast olt float %262, f0x3F7FF972
  %264 = fcmp fast ogt float %262, 1.000100e+00
  %265 = select i1 %263, i1 true, i1 %264
  br i1 %265, label %273, label %266

266:                                              ; preds = %261
  %267 = extractelement <3 x float> %254, i64 2
  %268 = fsub fast float f0xB8D1B717, %21
  %269 = fcmp fast olt float %267, %268
  %270 = fcmp fast ogt float %267, f0x38D1B717
  %271 = select i1 %269, i1 true, i1 %270
  br i1 %271, label %273, label %272

272:                                              ; preds = %266
  br label %273

273:                                              ; preds = %272, %266, %261, %250, %244, %240, %133
  %274 = phi <3 x float> [ %241, %240 ], [ %134, %133 ], [ %241, %250 ], [ %241, %261 ], [ %241, %266 ], [ <float 0.000000e+00, float -1.000000e+00, float 0.000000e+00>, %272 ], [ %241, %244 ]
  %275 = phi float [ %242, %240 ], [ %135, %133 ], [ %242, %250 ], [ %242, %261 ], [ %242, %266 ], [ %246, %272 ], [ %242, %244 ]
  %276 = phi <3 x float> [ %243, %240 ], [ %136, %133 ], [ %243, %250 ], [ %243, %261 ], [ %243, %266 ], [ %254, %272 ], [ %243, %244 ]
  %277 = fcmp fast ogt float %50, 0.000000e+00
  %278 = fcmp fast ogt float %25, f0x38D1B717
  %279 = select i1 %277, i1 %278, i1 false
  br i1 %279, label %280, label %434

280:                                              ; preds = %273
  %281 = fsub fast float %22, %25
  %282 = fcmp fast ogt float %55, f0x3727C5AC
  br i1 %282, label %283, label %356

283:                                              ; preds = %280
  %284 = extractelement <3 x float> %43, i64 0
  %285 = tail call fast float @air.fast_fabs.f32(float %284) #4
  %286 = fcmp fast ogt float %285, f0x38D1B717
  br i1 %286, label %287, label %320

287:                                              ; preds = %283
  %288 = fadd fast float %55, %31
  %289 = fneg fast float %288
  %290 = fdiv fast float %289, %284
  %291 = fcmp fast ugt float %290, f0x38D1B717
  %292 = fcmp fast ugt float %275, %290
  %293 = select i1 %291, i1 %292, i1 false
  br i1 %293, label %294, label %320

294:                                              ; preds = %287
  %295 = insertelement <3 x float> poison, float %290, i64 0
  %296 = shufflevector <3 x float> %295, <3 x float> poison, <3 x i32> zeroinitializer
  %297 = fmul fast <3 x float> %296, %43
  %298 = fadd fast <3 x float> %297, %36
  %299 = extractelement <3 x float> %298, i64 0
  %300 = fsub fast float f0xB8D1B717, %55
  %301 = fcmp fast olt float %299, %300
  %302 = fsub fast float f0x38D1B717, %55
  %303 = fcmp fast ogt float %299, %302
  %304 = select i1 %301, i1 true, i1 %303
  br i1 %304, label %320, label %305

305:                                              ; preds = %294
  %306 = extractelement <3 x float> %298, i64 1
  %307 = fsub fast float f0xB8D1B717, %59
  %308 = fcmp fast olt float %306, %307
  %309 = fadd fast float %59, f0x38D1B717
  %310 = fcmp fast ogt float %306, %309
  %311 = select i1 %308, i1 true, i1 %310
  br i1 %311, label %320, label %312

312:                                              ; preds = %305
  %313 = extractelement <3 x float> %298, i64 2
  %314 = fadd fast float %281, f0xB8D1B717
  %315 = fcmp fast olt float %313, %314
  %316 = fsub fast float f0x38D1B717, %21
  %317 = fcmp fast ogt float %313, %316
  %318 = select i1 %315, i1 true, i1 %317
  br i1 %318, label %320, label %319

319:                                              ; preds = %312
  br label %320

320:                                              ; preds = %319, %312, %305, %294, %287, %283
  %321 = phi <3 x float> [ %274, %283 ], [ %274, %294 ], [ %274, %305 ], [ %274, %312 ], [ <float 1.000000e+00, float 0.000000e+00, float 0.000000e+00>, %319 ], [ %274, %287 ]
  %322 = phi float [ %275, %283 ], [ %275, %294 ], [ %275, %305 ], [ %275, %312 ], [ %290, %319 ], [ %275, %287 ]
  %323 = phi <3 x float> [ %276, %283 ], [ %276, %294 ], [ %276, %305 ], [ %276, %312 ], [ %298, %319 ], [ %276, %287 ]
  br i1 %286, label %324, label %356

324:                                              ; preds = %320
  %325 = fsub fast float %55, %31
  %326 = fdiv fast float %325, %284
  %327 = fcmp fast ugt float %326, f0x38D1B717
  %328 = fcmp fast ugt float %322, %326
  %329 = select i1 %327, i1 %328, i1 false
  br i1 %329, label %330, label %356

330:                                              ; preds = %324
  %331 = insertelement <3 x float> poison, float %326, i64 0
  %332 = shufflevector <3 x float> %331, <3 x float> poison, <3 x i32> zeroinitializer
  %333 = fmul fast <3 x float> %332, %43
  %334 = fadd fast <3 x float> %333, %36
  %335 = extractelement <3 x float> %334, i64 0
  %336 = fadd fast float %55, f0xB8D1B717
  %337 = fcmp fast olt float %335, %336
  %338 = fadd fast float %55, f0x38D1B717
  %339 = fcmp fast ogt float %335, %338
  %340 = select i1 %337, i1 true, i1 %339
  br i1 %340, label %356, label %341

341:                                              ; preds = %330
  %342 = extractelement <3 x float> %334, i64 1
  %343 = fsub fast float f0xB8D1B717, %59
  %344 = fcmp fast olt float %342, %343
  %345 = fadd fast float %59, f0x38D1B717
  %346 = fcmp fast ogt float %342, %345
  %347 = select i1 %344, i1 true, i1 %346
  br i1 %347, label %356, label %348

348:                                              ; preds = %341
  %349 = extractelement <3 x float> %334, i64 2
  %350 = fadd fast float %281, f0xB8D1B717
  %351 = fcmp fast olt float %349, %350
  %352 = fsub fast float f0x38D1B717, %21
  %353 = fcmp fast ogt float %349, %352
  %354 = select i1 %351, i1 true, i1 %353
  br i1 %354, label %356, label %355

355:                                              ; preds = %348
  br label %356

356:                                              ; preds = %355, %348, %341, %330, %324, %320, %280
  %357 = phi <3 x float> [ %321, %320 ], [ %274, %280 ], [ %321, %330 ], [ %321, %341 ], [ %321, %348 ], [ <float -1.000000e+00, float 0.000000e+00, float 0.000000e+00>, %355 ], [ %321, %324 ]
  %358 = phi float [ %322, %320 ], [ %275, %280 ], [ %322, %330 ], [ %322, %341 ], [ %322, %348 ], [ %326, %355 ], [ %322, %324 ]
  %359 = phi <3 x float> [ %323, %320 ], [ %276, %280 ], [ %323, %330 ], [ %323, %341 ], [ %323, %348 ], [ %334, %355 ], [ %323, %324 ]
  %360 = fcmp fast ogt float %59, f0x3727C5AC
  br i1 %360, label %361, label %434

361:                                              ; preds = %356
  %362 = extractelement <3 x float> %43, i64 1
  %363 = tail call fast float @air.fast_fabs.f32(float %362) #4
  %364 = fcmp fast ogt float %363, f0x38D1B717
  br i1 %364, label %365, label %398

365:                                              ; preds = %361
  %366 = fadd fast float %59, %34
  %367 = fneg fast float %366
  %368 = fdiv fast float %367, %362
  %369 = fcmp fast ugt float %368, f0x38D1B717
  %370 = fcmp fast ugt float %358, %368
  %371 = select i1 %369, i1 %370, i1 false
  br i1 %371, label %372, label %398

372:                                              ; preds = %365
  %373 = insertelement <3 x float> poison, float %368, i64 0
  %374 = shufflevector <3 x float> %373, <3 x float> poison, <3 x i32> zeroinitializer
  %375 = fmul fast <3 x float> %374, %43
  %376 = fadd fast <3 x float> %375, %36
  %377 = extractelement <3 x float> %376, i64 0
  %378 = fsub fast float f0xB8D1B717, %55
  %379 = fcmp fast olt float %377, %378
  %380 = fadd fast float %55, f0x38D1B717
  %381 = fcmp fast ogt float %377, %380
  %382 = select i1 %379, i1 true, i1 %381
  br i1 %382, label %398, label %383

383:                                              ; preds = %372
  %384 = extractelement <3 x float> %376, i64 1
  %385 = fsub fast float f0xB8D1B717, %59
  %386 = fcmp fast olt float %384, %385
  %387 = fsub fast float f0x38D1B717, %59
  %388 = fcmp fast ogt float %384, %387
  %389 = select i1 %386, i1 true, i1 %388
  br i1 %389, label %398, label %390

390:                                              ; preds = %383
  %391 = extractelement <3 x float> %376, i64 2
  %392 = fadd fast float %281, f0xB8D1B717
  %393 = fcmp fast olt float %391, %392
  %394 = fsub fast float f0x38D1B717, %21
  %395 = fcmp fast ogt float %391, %394
  %396 = select i1 %393, i1 true, i1 %395
  br i1 %396, label %398, label %397

397:                                              ; preds = %390
  br label %398

398:                                              ; preds = %397, %390, %383, %372, %365, %361
  %399 = phi <3 x float> [ %357, %361 ], [ %357, %372 ], [ %357, %383 ], [ %357, %390 ], [ <float 0.000000e+00, float 1.000000e+00, float 0.000000e+00>, %397 ], [ %357, %365 ]
  %400 = phi float [ %358, %361 ], [ %358, %372 ], [ %358, %383 ], [ %358, %390 ], [ %368, %397 ], [ %358, %365 ]
  %401 = phi <3 x float> [ %359, %361 ], [ %359, %372 ], [ %359, %383 ], [ %359, %390 ], [ %376, %397 ], [ %359, %365 ]
  br i1 %364, label %402, label %434

402:                                              ; preds = %398
  %403 = fsub fast float %59, %34
  %404 = fdiv fast float %403, %362
  %405 = fcmp fast ugt float %404, f0x38D1B717
  %406 = fcmp fast ugt float %400, %404
  %407 = select i1 %405, i1 %406, i1 false
  br i1 %407, label %408, label %434

408:                                              ; preds = %402
  %409 = insertelement <3 x float> poison, float %404, i64 0
  %410 = shufflevector <3 x float> %409, <3 x float> poison, <3 x i32> zeroinitializer
  %411 = fmul fast <3 x float> %410, %43
  %412 = fadd fast <3 x float> %411, %36
  %413 = extractelement <3 x float> %412, i64 0
  %414 = fsub fast float f0xB8D1B717, %55
  %415 = fcmp fast olt float %413, %414
  %416 = fadd fast float %55, f0x38D1B717
  %417 = fcmp fast ogt float %413, %416
  %418 = select i1 %415, i1 true, i1 %417
  br i1 %418, label %434, label %419

419:                                              ; preds = %408
  %420 = extractelement <3 x float> %412, i64 1
  %421 = fadd fast float %59, f0xB8D1B717
  %422 = fcmp fast olt float %420, %421
  %423 = fadd fast float %59, f0x38D1B717
  %424 = fcmp fast ogt float %420, %423
  %425 = select i1 %422, i1 true, i1 %424
  br i1 %425, label %434, label %426

426:                                              ; preds = %419
  %427 = extractelement <3 x float> %412, i64 2
  %428 = fadd fast float %281, f0xB8D1B717
  %429 = fcmp fast olt float %427, %428
  %430 = fsub fast float f0x38D1B717, %21
  %431 = fcmp fast ogt float %427, %430
  %432 = select i1 %429, i1 true, i1 %431
  br i1 %432, label %434, label %433

433:                                              ; preds = %426
  br label %434

434:                                              ; preds = %433, %426, %419, %408, %402, %398, %356, %273
  %435 = phi <3 x float> [ %399, %398 ], [ %357, %356 ], [ %274, %273 ], [ %399, %408 ], [ %399, %419 ], [ %399, %426 ], [ <float 0.000000e+00, float -1.000000e+00, float 0.000000e+00>, %433 ], [ %399, %402 ]
  %436 = phi float [ %400, %398 ], [ %358, %356 ], [ %275, %273 ], [ %400, %408 ], [ %400, %419 ], [ %400, %426 ], [ %404, %433 ], [ %400, %402 ]
  %437 = phi <3 x float> [ %401, %398 ], [ %359, %356 ], [ %276, %273 ], [ %401, %408 ], [ %401, %419 ], [ %401, %426 ], [ %412, %433 ], [ %401, %402 ]
  %438 = fcmp fast ogt float %436, 9.000000e+08
  br i1 %438, label %566, label %439

439:                                              ; preds = %434
  %440 = tail call fast float @air.dot.v3f32(<3 x float> %435, <3 x float> %435) #4
  %441 = tail call fast float @air.fast_rsqrt.f32(float %440) #4
  %442 = insertelement <3 x float> poison, float %441, i64 0
  %443 = shufflevector <3 x float> %442, <3 x float> poison, <3 x i32> zeroinitializer
  %444 = fmul fast <3 x float> %443, %435
  br i1 %47, label %445, label %452

445:                                              ; preds = %439
  %446 = extractelement <3 x float> %437, i64 2
  %447 = fadd fast float %446, %21
  %448 = fadd fast float %21, f0x3727C5AC
  %449 = fdiv fast float %447, %448
  %450 = tail call fast float @air.fast_clamp.f32(float %449, float 0.000000e+00, float 1.000000e+00) #4
  %451 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.000000e+00, float %450) #4
  br label %452

452:                                              ; preds = %445, %439
  %453 = phi float [ %451, %445 ], [ 1.000000e+00, %439 ]
  %454 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %455 = load float, ptr addrspace(2) %454, align 8, !tbaa !41, !alias.scope !26
  %456 = tail call fast float @air.fast_clamp.f32(float %455, float 0.000000e+00, float 1.000000e+00) #4
  %457 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 17
  %458 = load float, ptr addrspace(2) %457, align 4, !tbaa !42, !alias.scope !26
  %459 = tail call fast float @air.fast_clamp.f32(float %458, float 0.000000e+00, float 1.000000e+00) #4
  %460 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %461 = load <3 x float>, ptr addrspace(2) %460, align 16, !tbaa !23, !alias.scope !26
  %462 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 14
  %463 = load float, ptr addrspace(2) %462, align 16, !tbaa !43, !alias.scope !26
  %464 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 15
  %465 = load <3 x float>, ptr addrspace(2) %464, align 16, !tbaa !23, !alias.scope !26
  %466 = getelementptr inbounds %struct.BRUniforms, ptr addrspace(2) %2, i64 0, i32 16
  %467 = load float, ptr addrspace(2) %466, align 16, !tbaa !44, !alias.scope !26
  %468 = fsub fast <3 x float> %36, %437
  %469 = tail call fast float @air.dot.v3f32(<3 x float> %468, <3 x float> %468) #4
  %470 = tail call fast float @air.fast_rsqrt.f32(float %469) #4
  %471 = insertelement <3 x float> poison, float %470, i64 0
  %472 = shufflevector <3 x float> %471, <3 x float> poison, <3 x i32> zeroinitializer
  %473 = fmul fast <3 x float> %472, %468
  %474 = insertelement <3 x float> poison, float %459, i64 0
  %475 = shufflevector <3 x float> %474, <3 x float> poison, <3 x i32> zeroinitializer
  %476 = fmul fast <3 x float> %475, %78
  %477 = fsub fast <3 x float> %461, %437
  %478 = tail call fast float @air.dot.v3f32(<3 x float> %477, <3 x float> %477) #4
  %479 = tail call fast float @air.fast_sqrt.f32(float %478) #4
  %480 = fcmp fast ogt float %479, f0x3727C5AC
  %481 = insertelement <3 x float> poison, float %479, i64 0
  %482 = shufflevector <3 x float> %481, <3 x float> poison, <3 x i32> zeroinitializer
  %483 = fdiv fast <3 x float> %477, %482
  %484 = select fast i1 %480, <3 x float> %483, <3 x float> zeroinitializer
  %485 = tail call fast float @air.dot.v3f32(<3 x float> %444, <3 x float> %484) #4
  %486 = tail call fast float @air.fast_fmax.f32(float %485, float 0.000000e+00) #4
  %487 = fadd fast <3 x float> %484, %473
  %488 = tail call fast float @air.dot.v3f32(<3 x float> %487, <3 x float> %487) #4
  %489 = tail call fast float @air.fast_rsqrt.f32(float %488) #4
  %490 = insertelement <3 x float> poison, float %489, i64 0
  %491 = shufflevector <3 x float> %490, <3 x float> poison, <3 x i32> zeroinitializer
  %492 = fmul fast <3 x float> %491, %487
  %493 = tail call fast float @air.dot.v3f32(<3 x float> %444, <3 x float> %492) #4
  %494 = tail call fast float @air.fast_fmax.f32(float %493, float 0.000000e+00) #4
  %495 = tail call fast float @air.fast_clamp.f32(float %456, float 0.000000e+00, float 1.000000e+00) #4
  %496 = tail call fast float @air.mix.f32(float 1.800000e+02, float 1.800000e+01, float %495) #4
  %497 = tail call fast float @air.fast_pow.f32(float %494, float %496) #4
  %498 = tail call fast float @air.dot.v3f32(<3 x float> %444, <3 x float> %473) #4
  %499 = tail call fast float @air.fast_fmax.f32(float %498, float 0.000000e+00) #4
  %500 = fsub fast float 1.000000e+00, %499
  %501 = tail call fast float @air.fast_pow.f32(float %500, float 5.000000e+00) #4
  %502 = fmul fast float %479, %479
  %503 = fmul fast float %502, 4.500000e-01
  %504 = fadd fast float %503, 1.000000e+00
  %505 = fmul fast float %501, 8.000000e-01
  %506 = fadd fast float %505, 2.000000e-01
  %507 = fmul fast float %506, %497
  %508 = fdiv fast float %463, %504
  %509 = insertelement <3 x float> poison, float %508, i64 0
  %510 = shufflevector <3 x float> %509, <3 x float> poison, <3 x i32> zeroinitializer
  %511 = insertelement <3 x float> poison, float %486, i64 0
  %512 = shufflevector <3 x float> %511, <3 x float> poison, <3 x i32> zeroinitializer
  %513 = fmul fast <3 x float> %512, %78
  %514 = insertelement <3 x float> poison, float %507, i64 0
  %515 = shufflevector <3 x float> %514, <3 x float> poison, <3 x i32> zeroinitializer
  %516 = fadd fast <3 x float> %515, %513
  %517 = fmul fast <3 x float> %516, %510
  %518 = fadd fast <3 x float> %517, %476
  %519 = fsub fast <3 x float> %465, %437
  %520 = tail call fast float @air.dot.v3f32(<3 x float> %519, <3 x float> %519) #4
  %521 = tail call fast float @air.fast_sqrt.f32(float %520) #4
  %522 = fcmp fast ogt float %521, f0x3727C5AC
  %523 = insertelement <3 x float> poison, float %521, i64 0
  %524 = shufflevector <3 x float> %523, <3 x float> poison, <3 x i32> zeroinitializer
  %525 = fdiv fast <3 x float> %519, %524
  %526 = select fast i1 %522, <3 x float> %525, <3 x float> zeroinitializer
  %527 = tail call fast float @air.dot.v3f32(<3 x float> %444, <3 x float> %526) #4
  %528 = tail call fast float @air.fast_fmax.f32(float %527, float 0.000000e+00) #4
  %529 = fadd fast <3 x float> %526, %473
  %530 = tail call fast float @air.dot.v3f32(<3 x float> %529, <3 x float> %529) #4
  %531 = tail call fast float @air.fast_rsqrt.f32(float %530) #4
  %532 = insertelement <3 x float> poison, float %531, i64 0
  %533 = shufflevector <3 x float> %532, <3 x float> poison, <3 x i32> zeroinitializer
  %534 = fmul fast <3 x float> %533, %529
  %535 = tail call fast float @air.dot.v3f32(<3 x float> %444, <3 x float> %534) #4
  %536 = tail call fast float @air.fast_fmax.f32(float %535, float 0.000000e+00) #4
  %537 = tail call fast float @air.fast_pow.f32(float %536, float %496) #4
  %538 = fmul fast float %521, %521
  %539 = fmul fast float %538, 4.500000e-01
  %540 = fadd fast float %539, 1.000000e+00
  %541 = fmul fast float %537, %506
  %542 = fdiv fast float %467, %540
  %543 = insertelement <3 x float> poison, float %542, i64 0
  %544 = shufflevector <3 x float> %543, <3 x float> poison, <3 x i32> zeroinitializer
  %545 = insertelement <3 x float> poison, float %528, i64 0
  %546 = shufflevector <3 x float> %545, <3 x float> poison, <3 x i32> zeroinitializer
  %547 = fmul fast <3 x float> %546, %78
  %548 = insertelement <3 x float> poison, float %541, i64 0
  %549 = shufflevector <3 x float> %548, <3 x float> poison, <3 x i32> zeroinitializer
  %550 = fadd fast <3 x float> %549, %547
  %551 = fmul fast <3 x float> %550, %544
  %552 = fadd fast <3 x float> %518, %551
  %553 = insertelement <3 x float> poison, float %453, i64 0
  %554 = shufflevector <3 x float> %553, <3 x float> poison, <3 x i32> zeroinitializer
  %555 = fmul fast <3 x float> %552, %554
  %556 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %555, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %557 = extractelement <3 x float> %556, i64 0
  %558 = fptrunc float %557 to half
  %559 = extractelement <3 x float> %556, i64 1
  %560 = fptrunc float %559 to half
  %561 = extractelement <3 x float> %556, i64 2
  %562 = fptrunc float %561 to half
  %563 = insertelement <4 x half> <half poison, half poison, half poison, half 1.000000e+00>, half %558, i64 0
  %564 = insertelement <4 x half> %563, half %560, i64 1
  %565 = insertelement <4 x half> %564, half %562, i64 2
  br label %566

566:                                              ; preds = %452, %434, %3
  %567 = phi <4 x half> [ zeroinitializer, %3 ], [ %565, %452 ], [ zeroinitializer, %434 ]
  ret <4 x half> %567
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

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
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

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
!15 = !{ptr @br_boxray_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 128, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 128, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"BRUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"x", i32 20, i32 4, i32 0, !"float", !"y", i32 24, i32 4, i32 0, !"float", !"focal", i32 28, i32 4, i32 0, !"float", !"z", i32 32, i32 4, i32 0, !"float", !"depth", i32 36, i32 4, i32 0, !"float", !"open", i32 40, i32 4, i32 0, !"float", !"openW", i32 44, i32 4, i32 0, !"float", !"openH", i32 48, i32 4, i32 0, !"float", !"wallHue", i32 52, i32 4, i32 0, !"float", !"wallBrightness", i32 56, i32 4, i32 0, !"float", !"roughness", i32 64, i32 16, i32 0, !"float3", !"light1Pos", i32 80, i32 4, i32 0, !"float", !"light1Intensity", i32 96, i32 16, i32 0, !"float3", !"light2Pos", i32 112, i32 4, i32 0, !"float", !"light2Intensity", i32 116, i32 4, i32 0, !"float", !"ambient"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(br_boxray_frag)"}
!29 = !{!30, !31, i64 28}
!30 = !{!"_ZTS10BRUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !24, i64 64, !31, i64 80, !24, i64 96, !31, i64 112, !31, i64 116}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 32}
!33 = !{!30, !31, i64 24}
!34 = !{!30, !31, i64 16}
!35 = !{!30, !31, i64 20}
!36 = !{!30, !31, i64 36}
!37 = !{!30, !31, i64 40}
!38 = !{!30, !31, i64 44}
!39 = !{!30, !31, i64 48}
!40 = !{!30, !31, i64 52}
!41 = !{!30, !31, i64 56}
!42 = !{!30, !31, i64 116}
!43 = !{!30, !31, i64 80}
!44 = !{!30, !31, i64 112}
