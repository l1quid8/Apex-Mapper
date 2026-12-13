; ModuleID = 'air/133.bc'
source_filename = "avj_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SCUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @avj_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %5 = load float, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !28
  %6 = fcmp fast olt float %5, 5.000000e-01
  br i1 %6, label %7, label %126

7:                                                ; preds = %3
  %8 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %9 = load <2 x float>, ptr addrspace(2) %8, align 8, !tbaa !31, !alias.scope !28
  %10 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %11 = fadd fast <2 x float> %10, splat (float -1.000000e+00)
  %12 = extractelement <2 x float> %9, i64 0
  %13 = tail call fast float @air.fast_fmax.f32(float %12, float 1.000000e+00) #6
  %14 = extractelement <2 x float> %9, i64 1
  %15 = tail call fast float @air.fast_fmax.f32(float %14, float 1.000000e+00) #6
  %16 = extractelement <2 x float> %11, i64 0
  %17 = fmul fast float %13, %16
  %18 = fdiv fast float %17, %15
  %19 = insertelement <2 x float> %11, float %18, i64 0
  %20 = fmul fast <2 x float> %19, splat (float 6.600000e-01)
  %21 = tail call fast float @air.dot.v2f32(<2 x float> %20, <2 x float> %20) #6
  %22 = tail call fast float @air.fast_sqrt.f32(float %21) #6
  %23 = extractelement <2 x float> %20, i64 1
  %24 = extractelement <2 x float> %20, i64 0
  %25 = tail call fast float @air.fast_atan2.f32(float %23, float %24) #6
  %26 = fadd fast float %22, 2.050000e-01
  %27 = fdiv fast float 1.000000e+00, %26
  %28 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %29 = load float, ptr addrspace(2) %28, align 8, !tbaa !32, !alias.scope !28
  %30 = fmul fast float %29, 5.200000e-01
  %31 = fadd fast float %30, %27
  %32 = fmul fast <2 x float> %19, splat (float 9.900000e-01)
  %33 = fmul fast float %29, 8.000000e-02
  %34 = insertelement <2 x float> poison, float %33, i64 0
  %35 = shufflevector <2 x float> %34, <2 x float> poison, <2 x i32> zeroinitializer
  %36 = fadd fast <2 x float> %35, %32
  %37 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %36) #8
  %38 = fadd fast float %37, -5.000000e-01
  %39 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %40 = load float, ptr addrspace(2) %39, align 8, !tbaa !33, !alias.scope !28
  %41 = fmul fast float %40, f0x405D2B0B
  %42 = fmul fast float %41, %38
  %43 = fadd fast float %42, %25
  %44 = tail call fast float @air.fast_cos.f32(float %43) #6
  %45 = insertelement <2 x float> undef, float %44, i64 0
  %46 = tail call fast float @air.fast_sin.f32(float %43) #6
  %47 = insertelement <2 x float> %45, float %46, i64 1
  %48 = fmul fast float %44, %44
  %49 = fmul fast float %46, %46
  %50 = fsub fast float %48, %49
  %51 = insertelement <2 x float> undef, float %50, i64 0
  %52 = fmul fast float %44, 2.000000e+00
  %53 = fmul fast float %52, %46
  %54 = insertelement <2 x float> %51, float %53, i64 1
  %55 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %56 = load float, ptr addrspace(2) %55, align 8, !tbaa !34, !alias.scope !28
  %57 = tail call fast float @air.mix.f32(float 1.800000e+00, float 5.400000e+00, float %56) #6
  %58 = tail call fast float @air.mix.f32(float 4.200000e-01, float 1.300000e+00, float %56) #6
  %59 = insertelement <2 x float> poison, float %57, i64 0
  %60 = shufflevector <2 x float> %59, <2 x float> poison, <2 x i32> zeroinitializer
  %61 = fmul fast <2 x float> %60, %47
  %62 = fmul fast float %58, %31
  %63 = insertelement <2 x float> undef, float %62, i64 0
  %64 = fmul fast float %31, 1.800000e-01
  %65 = fsub fast float %33, %64
  %66 = insertelement <2 x float> %63, float %65, i64 1
  %67 = fadd fast <2 x float> %66, %61
  %68 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %67) #8
  %69 = fmul fast <2 x float> %60, splat (float 7.200000e-01)
  %70 = fmul fast <2 x float> %69, %54
  %71 = fmul fast float %62, -4.600000e-01
  %72 = insertelement <2 x float> undef, float %71, i64 0
  %73 = fmul fast float %29, 6.000000e-02
  %74 = fmul fast float %31, 2.700000e-01
  %75 = fadd fast float %74, %73
  %76 = insertelement <2 x float> %72, float %75, i64 1
  %77 = fadd fast <2 x float> %76, splat (float 7.300000e+00)
  %78 = fadd fast <2 x float> %77, %70
  %79 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %78) #8
  %80 = fmul fast float %68, 6.800000e-01
  %81 = fmul fast float %79, 3.200000e-01
  %82 = fadd fast float %81, %80
  %83 = fmul fast float %43, f0x3E22F983
  %84 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %85 = load float, ptr addrspace(2) %84, align 4, !tbaa !35, !alias.scope !28
  %86 = tail call fast float @air.mix.f32(float 1.600000e+00, float f0x40C66666, float %85) #6
  %87 = fmul fast float %86, %31
  %88 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %89 = load float, ptr addrspace(2) %88, align 4, !tbaa !36, !alias.scope !28
  %90 = tail call fast float @air.mix.f32(float 3.500000e-01, float 1.650000e+00, float %89) #6
  %91 = fmul fast float %90, %82
  %92 = fadd fast float %91, %87
  %93 = tail call fast float @air.fast_fract.f32(float %92) #6
  %94 = fadd fast float %93, -1.000000e-01
  %95 = fmul fast float %94, f0x3FA86BCA
  %96 = tail call fast float @air.fast_clamp.f32(float %95, float 0.000000e+00, float 1.000000e+00) #6
  %97 = fmul fast float %96, %96
  %98 = fmul fast float %96, 2.000000e+00
  %99 = fsub fast float 3.000000e+00, %98
  %100 = fmul fast float %97, %99
  %101 = fadd fast float %22, f0xBFB51EB9
  %102 = fmul fast float %101, f0x3F68BA30
  %103 = tail call fast float @air.fast_clamp.f32(float %102, float 0.000000e+00, float 1.000000e+00) #6
  %104 = fmul fast float %103, %103
  %105 = fmul fast float %103, 2.000000e+00
  %106 = fsub fast float 3.000000e+00, %105
  %107 = fmul fast float %104, %106
  %108 = fsub fast float 1.000000e+00, %107
  %109 = fmul fast float %82, f0x3F333333
  %110 = tail call fast float @air.mix.f32(float 2.500000e-01, float 5.800000e-01, float %89) #6
  %111 = fmul fast float %100, %110
  %112 = fadd fast float %111, %109
  %113 = fmul fast float %112, %108
  %114 = tail call fast float @air.fast_clamp.f32(float %113, float 0.000000e+00, float 1.000000e+00) #6
  %115 = fmul fast float %31, 4.500000e-02
  %116 = fadd fast float %83, %115
  %117 = fmul fast float %82, 2.800000e-01
  %118 = fadd fast float %116, %117
  %119 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %118, float noundef %114, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #8
  %120 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %119, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %121 = fmul fast float %114, f0x3F666666
  %122 = fadd fast float %121, 2.000000e-01
  %123 = tail call fast float @air.fast_clamp.f32(float %122, float 0.000000e+00, float 1.000000e+00) #6
  %124 = shufflevector <3 x float> %120, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %125 = insertelement <4 x float> %124, float %123, i64 3
  br label %899

126:                                              ; preds = %3
  %127 = fcmp fast olt float %5, 1.500000e+00
  br i1 %127, label %128, label %303

128:                                              ; preds = %126
  %129 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %130 = load <2 x float>, ptr addrspace(2) %129, align 8, !tbaa !31, !alias.scope !28
  %131 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %132 = fadd fast <2 x float> %131, splat (float -1.000000e+00)
  %133 = extractelement <2 x float> %130, i64 0
  %134 = tail call fast float @air.fast_fmax.f32(float %133, float 1.000000e+00) #6
  %135 = extractelement <2 x float> %130, i64 1
  %136 = tail call fast float @air.fast_fmax.f32(float %135, float 1.000000e+00) #6
  %137 = extractelement <2 x float> %132, i64 0
  %138 = fmul fast float %134, %137
  %139 = fdiv fast float %138, %136
  %140 = insertelement <2 x float> %132, float %139, i64 0
  %141 = fmul fast <2 x float> %140, splat (float f0x3F6147AE)
  %142 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %143 = load float, ptr addrspace(2) %142, align 8, !tbaa !34, !alias.scope !28
  %144 = fmul fast float %143, 5.000000e+00
  %145 = tail call fast float @air.fast_round.f32(float %144) #6
  %146 = tail call i32 @air.convert.s.i32.f.f32(float %145) #6
  %147 = add nsw i32 %146, 3
  %148 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %149 = load float, ptr addrspace(2) %148, align 8, !alias.scope !28
  %150 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %151 = load float, ptr addrspace(2) %150, align 8, !alias.scope !28
  %152 = insertelement <2 x float> poison, float %151, i64 0
  %153 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %154 = load float, ptr addrspace(2) %153, align 4, !alias.scope !28
  %155 = fmul fast float %149, 3.100000e-01
  %156 = fmul fast float %149, 1.300000e-01
  %157 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %158 = load float, ptr addrspace(2) %157, align 4, !alias.scope !28
  %159 = fmul fast <2 x float> %152, <float -2.000000e-01, float poison>
  %160 = shufflevector <2 x float> %159, <2 x float> poison, <2 x i32> zeroinitializer
  br label %161

161:                                              ; preds = %272, %128
  %162 = phi float [ 0.000000e+00, %128 ], [ %274, %272 ]
  %163 = phi float [ 0.000000e+00, %128 ], [ %273, %272 ]
  %164 = phi i32 [ 0, %128 ], [ %275, %272 ]
  %165 = icmp slt i32 %164, %147
  br i1 %165, label %166, label %272

166:                                              ; preds = %161
  %167 = tail call fast float @air.convert.f.f32.s.i32(i32 %164) #6
  %168 = fmul fast float %167, 4.500000e-02
  %169 = fadd fast float %168, 2.200000e-01
  %170 = fmul fast float %167, 3.700000e-02
  %171 = fadd fast float %170, 1.700000e-01
  %172 = insertelement <2 x float> undef, float %167, i64 0
  %173 = insertelement <2 x float> %172, float 4.700000e+00, i64 1
  %174 = shufflevector <2 x float> %173, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %175 = fmul fast <3 x float> %174, splat (float 1.031000e-01)
  %176 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %175, i32 0) #9
  %177 = fadd fast <3 x float> %176, splat (float 3.333000e+01)
  %178 = shufflevector <3 x float> %177, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %179 = tail call fast float @air.dot.v3f32(<3 x float> %176, <3 x float> %178) #6
  %180 = insertelement <3 x float> poison, float %179, i64 0
  %181 = shufflevector <3 x float> %180, <3 x float> poison, <3 x i32> zeroinitializer
  %182 = fadd fast <3 x float> %181, %176
  %183 = extractelement <3 x float> %182, i64 0
  %184 = extractelement <3 x float> %182, i64 1
  %185 = fadd fast float %183, %184
  %186 = extractelement <3 x float> %182, i64 2
  %187 = fmul fast float %185, %186
  %188 = tail call fast float @air.fast_fract.f32(float %187) #6
  %189 = tail call fast float @air.mix.f32(float 1.800000e-01, float 7.800000e-01, float %188) #6
  %190 = fmul fast float %169, %149
  %191 = fmul fast float %167, 1.730000e+00
  %192 = fadd fast float %190, %191
  %193 = tail call fast float @air.fast_sin.f32(float %192) #6
  %194 = insertelement <2 x float> undef, float %193, i64 0
  %195 = fmul fast float %171, %149
  %196 = fmul fast float %167, 2.210000e+00
  %197 = fadd fast float %195, %196
  %198 = tail call fast float @air.fast_cos.f32(float %197) #6
  %199 = insertelement <2 x float> %194, float %198, i64 1
  %200 = insertelement <2 x float> poison, float %189, i64 0
  %201 = shufflevector <2 x float> %200, <2 x float> poison, <2 x i32> zeroinitializer
  %202 = fmul fast float %195, 1.700000e+00
  %203 = fmul fast float %167, 3.100000e+00
  %204 = fadd fast float %202, %203
  %205 = tail call fast float @air.fast_sin.f32(float %204) #6
  %206 = insertelement <2 x float> undef, float %205, i64 0
  %207 = fmul fast float %190, 1.400000e+00
  %208 = fmul fast float %167, 6.000000e-01
  %209 = fadd fast float %207, %208
  %210 = tail call fast float @air.fast_cos.f32(float %209) #6
  %211 = insertelement <2 x float> %206, float %210, i64 1
  %212 = fmul fast <2 x float> %199, %201
  %213 = fmul fast <2 x float> %211, %160
  %214 = fsub fast <2 x float> %141, %212
  %215 = fadd fast <2 x float> %213, %214
  %216 = tail call fast float @air.mix.f32(float 1.000000e+00, float 2.250000e+00, float %154) #6
  %217 = fadd fast float %167, %155
  %218 = tail call fast float @air.fast_sin.f32(float %217) #6
  %219 = fmul fast float %218, 1.800000e-01
  %220 = fadd fast float %219, f0x3F51EB85
  %221 = fmul fast float %220, %216
  %222 = fmul fast float %167, 1.200000e+00
  %223 = fadd fast float %167, %156
  %224 = tail call fast float @air.fast_sin.f32(float %223) #6
  %225 = fmul fast float %224, %158
  %226 = fadd fast float %225, %222
  %227 = tail call fast float @air.fast_sin.f32(float %226) #6
  %228 = tail call fast float @air.fast_cos.f32(float %226) #6
  %229 = extractelement <2 x float> %215, i64 0
  %230 = fmul fast float %228, %229
  %231 = extractelement <2 x float> %215, i64 1
  %232 = fmul fast float %227, %231
  %233 = fsub fast float %230, %232
  %234 = fmul fast float %227, %229
  %235 = fmul fast float %228, %231
  %236 = fadd fast float %235, %234
  %237 = insertelement <2 x float> poison, float %236, i64 1
  %238 = tail call fast float @air.mix.f32(float 1.000000e+00, float %221, float %158) #6
  %239 = fdiv fast float %233, %238
  %240 = insertelement <2 x float> %237, float %239, i64 0
  %241 = tail call fast float @air.dot.v2f32(<2 x float> %240, <2 x float> %240) #6
  %242 = tail call fast float @air.mix.f32(float 1.600000e-01, float 4.200000e-01, float %158) #6
  %243 = insertelement <2 x float> %172, float 9.100000e+00, i64 1
  %244 = shufflevector <2 x float> %243, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %245 = fmul fast <3 x float> %244, splat (float 1.031000e-01)
  %246 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %245, i32 0) #9
  %247 = fadd fast <3 x float> %246, splat (float 3.333000e+01)
  %248 = shufflevector <3 x float> %247, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %249 = tail call fast float @air.dot.v3f32(<3 x float> %246, <3 x float> %248) #6
  %250 = insertelement <3 x float> poison, float %249, i64 0
  %251 = shufflevector <3 x float> %250, <3 x float> poison, <3 x i32> zeroinitializer
  %252 = fadd fast <3 x float> %251, %246
  %253 = extractelement <3 x float> %252, i64 0
  %254 = extractelement <3 x float> %252, i64 1
  %255 = fadd fast float %253, %254
  %256 = extractelement <3 x float> %252, i64 2
  %257 = fmul fast float %255, %256
  %258 = tail call fast float @air.fast_fract.f32(float %257) #6
  %259 = tail call fast float @air.mix.f32(float 7.600000e-01, float 1.240000e+00, float %258) #6
  %260 = fmul fast float %259, %242
  %261 = fneg fast float %241
  %262 = fmul fast float %260, %260
  %263 = tail call fast float @air.fast_fmax.f32(float %262, float 1.000000e-03) #6
  %264 = fdiv fast float %261, %263
  %265 = tail call fast float @air.fast_exp.f32(float %264) #6
  %266 = fadd fast float %265, %162
  %267 = fmul fast float %167, 5.500000e-02
  %268 = fmul fast float %189, 8.000000e-02
  %269 = fadd fast float %268, %267
  %270 = fmul fast float %265, %269
  %271 = fadd fast float %270, %163
  br label %272

272:                                              ; preds = %166, %161
  %273 = phi float [ %163, %161 ], [ %271, %166 ]
  %274 = phi float [ %162, %161 ], [ %266, %166 ]
  %275 = add nuw nsw i32 %164, 1
  %276 = icmp eq i32 %275, 8
  br i1 %276, label %277, label %161, !llvm.loop !37

277:                                              ; preds = %272
  %278 = tail call fast float @air.mix.f32(float 2.000000e+00, float 7.000000e+00, float %154) #6
  %279 = fmul fast float %278, %274
  %280 = fmul fast float %149, 4.500000e-01
  %281 = fsub fast float %279, %280
  %282 = tail call fast float @air.fast_sin.f32(float %281) #6
  %283 = fmul fast float %282, 5.000000e-01
  %284 = fadd fast float %283, 5.000000e-01
  %285 = fneg fast float %274
  %286 = tail call fast float @air.mix.f32(float 4.800000e-01, float 8.600000e-01, float %158) #6
  %287 = fmul fast float %286, %285
  %288 = tail call fast float @air.fast_exp.f32(float %287) #6
  %289 = fsub fast float 1.000000e+00, %288
  %290 = fmul fast float %154, 1.600000e-01
  %291 = fmul fast float %290, %284
  %292 = fadd fast float %289, %291
  %293 = tail call fast float @air.fast_clamp.f32(float %292, float 0.000000e+00, float 1.000000e+00) #6
  %294 = fmul fast float %274, 8.000000e-02
  %295 = fadd fast float %294, %273
  %296 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %295, float noundef %293, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #8
  %297 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %296, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %298 = fmul fast float %293, f0x3F666666
  %299 = fadd fast float %298, 2.000000e-01
  %300 = tail call fast float @air.fast_clamp.f32(float %299, float 0.000000e+00, float 1.000000e+00) #6
  %301 = shufflevector <3 x float> %297, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %302 = insertelement <4 x float> %301, float %300, i64 3
  br label %899

303:                                              ; preds = %126
  %304 = fcmp fast olt float %5, 2.500000e+00
  br i1 %304, label %305, label %584

305:                                              ; preds = %303
  %306 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %307 = load <2 x float>, ptr addrspace(2) %306, align 8, !tbaa !31, !alias.scope !28
  %308 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %309 = fadd fast <2 x float> %308, splat (float -1.000000e+00)
  %310 = extractelement <2 x float> %307, i64 0
  %311 = tail call fast float @air.fast_fmax.f32(float %310, float 1.000000e+00) #6
  %312 = extractelement <2 x float> %307, i64 1
  %313 = tail call fast float @air.fast_fmax.f32(float %312, float 1.000000e+00) #6
  %314 = extractelement <2 x float> %309, i64 0
  %315 = fmul fast float %311, %314
  %316 = fdiv fast float %315, %313
  %317 = insertelement <2 x float> %309, float %316, i64 0
  %318 = fmul fast <2 x float> %317, splat (float 9.200000e-01)
  %319 = fmul fast <2 x float> %317, splat (float f0x3FC83128)
  %320 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %321 = load float, ptr addrspace(2) %320, align 8, !tbaa !32, !alias.scope !28
  %322 = fmul fast float %321, 1.200000e-01
  %323 = insertelement <2 x float> poison, float %322, i64 0
  %324 = shufflevector <2 x float> %323, <2 x float> poison, <2 x i32> zeroinitializer
  %325 = fadd fast <2 x float> %324, %319
  %326 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %325) #8
  %327 = insertelement <2 x float> undef, float %326, i64 0
  %328 = fmul fast <2 x float> %317, splat (float 1.748000e+00)
  %329 = shufflevector <2 x float> %328, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %330 = fmul fast float %321, 1.000000e-01
  %331 = insertelement <2 x float> poison, float %330, i64 0
  %332 = shufflevector <2 x float> %331, <2 x float> poison, <2 x i32> zeroinitializer
  %333 = fsub fast <2 x float> %329, %332
  %334 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %333) #8
  %335 = insertelement <2 x float> %327, float %334, i64 1
  %336 = fadd fast <2 x float> %335, splat (float -5.000000e-01)
  %337 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %338 = load float, ptr addrspace(2) %337, align 8, !tbaa !33, !alias.scope !28
  %339 = insertelement <2 x float> poison, float %338, i64 0
  %340 = shufflevector <2 x float> %339, <2 x float> poison, <2 x i32> zeroinitializer
  %341 = fmul fast <2 x float> %336, splat (float 7.200000e-01)
  %342 = fmul fast <2 x float> %341, %340
  %343 = fadd fast <2 x float> %342, %318
  %344 = tail call fast float @air.dot.v2f32(<2 x float> %343, <2 x float> %343) #6
  %345 = tail call fast float @air.fast_sqrt.f32(float %344) #6
  %346 = extractelement <2 x float> %343, i64 1
  %347 = extractelement <2 x float> %343, i64 0
  %348 = tail call fast float @air.fast_atan2.f32(float %346, float %347) #6
  %349 = fmul fast float %348, f0x3E22F983
  %350 = fadd fast float %349, 5.000000e-01
  %351 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %352 = load float, ptr addrspace(2) %351, align 8, !tbaa !34, !alias.scope !28
  %353 = fmul fast float %352, 1.000000e+01
  %354 = fadd fast float %353, 5.000000e-01
  %355 = tail call fast float @air.fast_floor.f32(float %354) #6
  %356 = fadd fast float %355, 3.000000e+00
  %357 = fmul fast float %356, %350
  %358 = fadd fast float %357, %330
  %359 = fmul fast <2 x float> %343, splat (float 2.400000e+00)
  %360 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %359) #6
  %361 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %359, i32 0) #9
  %362 = fmul fast <2 x float> %361, %361
  %363 = fmul fast <2 x float> %361, splat (float 2.000000e+00)
  %364 = fsub fast <2 x float> splat (float 3.000000e+00), %363
  %365 = fmul fast <2 x float> %362, %364
  %366 = shufflevector <2 x float> %360, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %367 = fmul fast <3 x float> %366, splat (float 1.031000e-01)
  %368 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %367, i32 0) #9
  %369 = fadd fast <3 x float> %368, splat (float 3.333000e+01)
  %370 = shufflevector <3 x float> %369, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %371 = tail call fast float @air.dot.v3f32(<3 x float> %368, <3 x float> %370) #6
  %372 = insertelement <3 x float> poison, float %371, i64 0
  %373 = shufflevector <3 x float> %372, <3 x float> poison, <3 x i32> zeroinitializer
  %374 = fadd fast <3 x float> %373, %368
  %375 = extractelement <3 x float> %374, i64 0
  %376 = extractelement <3 x float> %374, i64 1
  %377 = fadd fast float %375, %376
  %378 = extractelement <3 x float> %374, i64 2
  %379 = fmul fast float %377, %378
  %380 = tail call fast float @air.fast_fract.f32(float %379) #6
  %381 = fadd fast <2 x float> %360, <float 1.000000e+00, float 0.000000e+00>
  %382 = shufflevector <2 x float> %381, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %383 = fmul fast <3 x float> %382, splat (float 1.031000e-01)
  %384 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %383, i32 0) #9
  %385 = fadd fast <3 x float> %384, splat (float 3.333000e+01)
  %386 = shufflevector <3 x float> %385, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %387 = tail call fast float @air.dot.v3f32(<3 x float> %384, <3 x float> %386) #6
  %388 = insertelement <3 x float> poison, float %387, i64 0
  %389 = shufflevector <3 x float> %388, <3 x float> poison, <3 x i32> zeroinitializer
  %390 = fadd fast <3 x float> %389, %384
  %391 = extractelement <3 x float> %390, i64 0
  %392 = extractelement <3 x float> %390, i64 1
  %393 = fadd fast float %391, %392
  %394 = extractelement <3 x float> %390, i64 2
  %395 = fmul fast float %393, %394
  %396 = tail call fast float @air.fast_fract.f32(float %395) #6
  %397 = fadd fast <2 x float> %360, <float 0.000000e+00, float 1.000000e+00>
  %398 = shufflevector <2 x float> %397, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %399 = fmul fast <3 x float> %398, splat (float 1.031000e-01)
  %400 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %399, i32 0) #9
  %401 = fadd fast <3 x float> %400, splat (float 3.333000e+01)
  %402 = shufflevector <3 x float> %401, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %403 = tail call fast float @air.dot.v3f32(<3 x float> %400, <3 x float> %402) #6
  %404 = insertelement <3 x float> poison, float %403, i64 0
  %405 = shufflevector <3 x float> %404, <3 x float> poison, <3 x i32> zeroinitializer
  %406 = fadd fast <3 x float> %405, %400
  %407 = extractelement <3 x float> %406, i64 0
  %408 = extractelement <3 x float> %406, i64 1
  %409 = fadd fast float %407, %408
  %410 = extractelement <3 x float> %406, i64 2
  %411 = fmul fast float %409, %410
  %412 = tail call fast float @air.fast_fract.f32(float %411) #6
  %413 = fadd fast <2 x float> %360, splat (float 1.000000e+00)
  %414 = shufflevector <2 x float> %413, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %415 = fmul fast <3 x float> %414, splat (float 1.031000e-01)
  %416 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %415, i32 0) #9
  %417 = fadd fast <3 x float> %416, splat (float 3.333000e+01)
  %418 = shufflevector <3 x float> %417, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %419 = tail call fast float @air.dot.v3f32(<3 x float> %416, <3 x float> %418) #6
  %420 = insertelement <3 x float> poison, float %419, i64 0
  %421 = shufflevector <3 x float> %420, <3 x float> poison, <3 x i32> zeroinitializer
  %422 = fadd fast <3 x float> %421, %416
  %423 = extractelement <3 x float> %422, i64 0
  %424 = extractelement <3 x float> %422, i64 1
  %425 = fadd fast float %423, %424
  %426 = extractelement <3 x float> %422, i64 2
  %427 = fmul fast float %425, %426
  %428 = tail call fast float @air.fast_fract.f32(float %427) #6
  %429 = extractelement <2 x float> %365, i64 0
  %430 = tail call fast float @air.mix.f32(float %380, float %396, float %429) #6
  %431 = tail call fast float @air.mix.f32(float %412, float %428, float %429) #6
  %432 = extractelement <2 x float> %365, i64 1
  %433 = tail call fast float @air.mix.f32(float %430, float %431, float %432) #6
  %434 = fmul fast float %433, %338
  %435 = fadd fast float %358, %434
  %436 = tail call fast float @air.fast_fract.f32(float %435) #6
  %437 = fadd fast float %436, -5.000000e-01
  %438 = tail call fast float @air.fast_fabs.f32(float %437) #6
  %439 = fmul fast float %438, 2.000000e+00
  %440 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %441 = load float, ptr addrspace(2) %440, align 4, !tbaa !35, !alias.scope !28
  %442 = tail call fast float @air.mix.f32(float 1.600000e-01, float 5.400000e-01, float %441) #6
  %443 = fsub fast float %439, %442
  %444 = fmul fast float %443, f0x40B1C71C
  %445 = tail call fast float @air.fast_clamp.f32(float %444, float 0.000000e+00, float 1.000000e+00) #6
  %446 = fmul fast float %445, %445
  %447 = fmul fast float %445, 2.000000e+00
  %448 = fsub fast float 3.000000e+00, %447
  %449 = fmul fast float %446, %448
  %450 = fsub fast float 1.000000e+00, %449
  %451 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %452 = load float, ptr addrspace(2) %451, align 4, !tbaa !36, !alias.scope !28
  %453 = tail call fast float @air.mix.f32(float 1.600000e-01, float 5.000000e-02, float %452) #6
  %454 = fmul fast float %438, 6.400000e-01
  %455 = fadd fast float %454, %345
  %456 = tail call fast float @air.mix.f32(float 4.000000e+00, float 1.900000e+01, float %452) #6
  %457 = fmul fast float %456, %455
  %458 = fmul fast float %321, 7.200000e-01
  %459 = fsub fast float %457, %458
  %460 = tail call fast float @air.fast_fract.f32(float %459) #6
  %461 = fadd fast float %460, -5.000000e-01
  %462 = tail call fast float @air.fast_fabs.f32(float %461) #6
  %463 = fadd fast float %462, -3.500000e-02
  %464 = fadd fast float %453, -3.500000e-02
  %465 = fdiv fast float %463, %464
  %466 = tail call fast float @air.fast_clamp.f32(float %465, float 0.000000e+00, float 1.000000e+00) #6
  %467 = fmul fast float %466, %466
  %468 = fmul fast float %466, 2.000000e+00
  %469 = fsub fast float 3.000000e+00, %468
  %470 = fmul fast float %467, %469
  %471 = fsub fast float 1.000000e+00, %470
  %472 = tail call fast float @air.mix.f32(float f0x3F51EB85, float 4.600000e-01, float %338) #6
  %473 = tail call fast float @air.mix.f32(float 4.000000e+00, float 1.000000e+01, float %452) #6
  %474 = insertelement <2 x float> poison, float %473, i64 0
  %475 = shufflevector <2 x float> %474, <2 x float> poison, <2 x i32> zeroinitializer
  %476 = fmul fast <2 x float> %475, %343
  %477 = fmul fast float %321, 3.500000e-01
  %478 = insertelement <2 x float> poison, float %477, i64 0
  %479 = shufflevector <2 x float> %478, <2 x float> poison, <2 x i32> zeroinitializer
  %480 = fadd fast <2 x float> %476, %479
  %481 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %480) #6
  %482 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %480, i32 0) #9
  %483 = fmul fast <2 x float> %482, %482
  %484 = fmul fast <2 x float> %482, splat (float 2.000000e+00)
  %485 = fsub fast <2 x float> splat (float 3.000000e+00), %484
  %486 = fmul fast <2 x float> %483, %485
  %487 = shufflevector <2 x float> %481, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %488 = fmul fast <3 x float> %487, splat (float 1.031000e-01)
  %489 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %488, i32 0) #9
  %490 = fadd fast <3 x float> %489, splat (float 3.333000e+01)
  %491 = shufflevector <3 x float> %490, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %492 = tail call fast float @air.dot.v3f32(<3 x float> %489, <3 x float> %491) #6
  %493 = insertelement <3 x float> poison, float %492, i64 0
  %494 = shufflevector <3 x float> %493, <3 x float> poison, <3 x i32> zeroinitializer
  %495 = fadd fast <3 x float> %494, %489
  %496 = extractelement <3 x float> %495, i64 0
  %497 = extractelement <3 x float> %495, i64 1
  %498 = fadd fast float %496, %497
  %499 = extractelement <3 x float> %495, i64 2
  %500 = fmul fast float %498, %499
  %501 = tail call fast float @air.fast_fract.f32(float %500) #6
  %502 = fadd fast <2 x float> %481, <float 1.000000e+00, float 0.000000e+00>
  %503 = shufflevector <2 x float> %502, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %504 = fmul fast <3 x float> %503, splat (float 1.031000e-01)
  %505 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %504, i32 0) #9
  %506 = fadd fast <3 x float> %505, splat (float 3.333000e+01)
  %507 = shufflevector <3 x float> %506, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %508 = tail call fast float @air.dot.v3f32(<3 x float> %505, <3 x float> %507) #6
  %509 = insertelement <3 x float> poison, float %508, i64 0
  %510 = shufflevector <3 x float> %509, <3 x float> poison, <3 x i32> zeroinitializer
  %511 = fadd fast <3 x float> %510, %505
  %512 = extractelement <3 x float> %511, i64 0
  %513 = extractelement <3 x float> %511, i64 1
  %514 = fadd fast float %512, %513
  %515 = extractelement <3 x float> %511, i64 2
  %516 = fmul fast float %514, %515
  %517 = tail call fast float @air.fast_fract.f32(float %516) #6
  %518 = fadd fast <2 x float> %481, <float 0.000000e+00, float 1.000000e+00>
  %519 = shufflevector <2 x float> %518, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %520 = fmul fast <3 x float> %519, splat (float 1.031000e-01)
  %521 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %520, i32 0) #9
  %522 = fadd fast <3 x float> %521, splat (float 3.333000e+01)
  %523 = shufflevector <3 x float> %522, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %524 = tail call fast float @air.dot.v3f32(<3 x float> %521, <3 x float> %523) #6
  %525 = insertelement <3 x float> poison, float %524, i64 0
  %526 = shufflevector <3 x float> %525, <3 x float> poison, <3 x i32> zeroinitializer
  %527 = fadd fast <3 x float> %526, %521
  %528 = extractelement <3 x float> %527, i64 0
  %529 = extractelement <3 x float> %527, i64 1
  %530 = fadd fast float %528, %529
  %531 = extractelement <3 x float> %527, i64 2
  %532 = fmul fast float %530, %531
  %533 = tail call fast float @air.fast_fract.f32(float %532) #6
  %534 = fadd fast <2 x float> %481, splat (float 1.000000e+00)
  %535 = shufflevector <2 x float> %534, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %536 = fmul fast <3 x float> %535, splat (float 1.031000e-01)
  %537 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %536, i32 0) #9
  %538 = fadd fast <3 x float> %537, splat (float 3.333000e+01)
  %539 = shufflevector <3 x float> %538, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %540 = tail call fast float @air.dot.v3f32(<3 x float> %537, <3 x float> %539) #6
  %541 = insertelement <3 x float> poison, float %540, i64 0
  %542 = shufflevector <3 x float> %541, <3 x float> poison, <3 x i32> zeroinitializer
  %543 = fadd fast <3 x float> %542, %537
  %544 = extractelement <3 x float> %543, i64 0
  %545 = extractelement <3 x float> %543, i64 1
  %546 = fadd fast float %544, %545
  %547 = extractelement <3 x float> %543, i64 2
  %548 = fmul fast float %546, %547
  %549 = tail call fast float @air.fast_fract.f32(float %548) #6
  %550 = extractelement <2 x float> %486, i64 0
  %551 = tail call fast float @air.mix.f32(float %501, float %517, float %550) #6
  %552 = tail call fast float @air.mix.f32(float %533, float %549, float %550) #6
  %553 = extractelement <2 x float> %486, i64 1
  %554 = tail call fast float @air.mix.f32(float %551, float %552, float %553) #6
  %555 = fcmp fast oge float %554, %472
  %556 = tail call fast float @air.convert.f.f32.u.i1(i1 %555) #6
  %557 = fadd fast float %345, -1.150000e+00
  %558 = fmul fast float %557, f0x3F8E38E4
  %559 = tail call fast float @air.fast_clamp.f32(float %558, float 0.000000e+00, float 1.000000e+00) #6
  %560 = fmul fast float %559, %559
  %561 = fmul fast float %559, 2.000000e+00
  %562 = fsub fast float 3.000000e+00, %561
  %563 = fmul fast float %560, %562
  %564 = fsub fast float 1.000000e+00, %563
  %565 = fmul fast float %450, f0x3F333333
  %566 = fmul fast float %471, 4.800000e-01
  %567 = fadd fast float %566, %565
  %568 = fmul fast float %338, 2.600000e-01
  %569 = fmul fast float %568, %556
  %570 = fadd fast float %567, %569
  %571 = fmul fast float %564, %570
  %572 = tail call fast float @air.fast_clamp.f32(float %571, float 0.000000e+00, float 1.000000e+00) #6
  %573 = fmul fast float %438, 5.600000e-01
  %574 = fmul fast float %345, 1.200000e-01
  %575 = fadd fast float %350, %574
  %576 = fadd fast float %575, %573
  %577 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %576, float noundef %572, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #8
  %578 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %577, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %579 = fmul fast float %572, f0x3F666666
  %580 = fadd fast float %579, 2.000000e-01
  %581 = tail call fast float @air.fast_clamp.f32(float %580, float 0.000000e+00, float 1.000000e+00) #6
  %582 = shufflevector <3 x float> %578, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %583 = insertelement <4 x float> %582, float %581, i64 3
  br label %899

584:                                              ; preds = %303
  %585 = fcmp fast olt float %5, 3.500000e+00
  br i1 %585, label %586, label %709

586:                                              ; preds = %584
  %587 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %588 = load <2 x float>, ptr addrspace(2) %587, align 8, !tbaa !31, !alias.scope !28
  %589 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %590 = fadd fast <2 x float> %589, splat (float -1.000000e+00)
  %591 = extractelement <2 x float> %588, i64 0
  %592 = tail call fast float @air.fast_fmax.f32(float %591, float 1.000000e+00) #6
  %593 = extractelement <2 x float> %588, i64 1
  %594 = tail call fast float @air.fast_fmax.f32(float %593, float 1.000000e+00) #6
  %595 = extractelement <2 x float> %590, i64 0
  %596 = fmul fast float %592, %595
  %597 = fdiv fast float %596, %594
  %598 = insertelement <2 x float> %590, float %597, i64 0
  %599 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %600 = load float, ptr addrspace(2) %599, align 8, !tbaa !32, !alias.scope !28
  %601 = fmul fast float %600, 2.300000e-01
  %602 = tail call fast float @air.fast_sin.f32(float %601) #6
  %603 = insertelement <2 x float> undef, float %602, i64 0
  %604 = fmul fast float %600, 1.900000e-01
  %605 = tail call fast float @air.fast_cos.f32(float %604) #6
  %606 = insertelement <2 x float> %603, float %605, i64 1
  %607 = tail call fast float @air.dot.v2f32(<2 x float> %598, <2 x float> %598) #6
  %608 = tail call fast float @air.fast_sqrt.f32(float %607) #6
  %609 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %610 = load float, ptr addrspace(2) %609, align 4, !tbaa !35, !alias.scope !28
  %611 = tail call fast float @air.fast_clamp.f32(float %610, float 0.000000e+00, float 1.000000e+00) #6
  %612 = fmul fast float %608, 2.350000e+00
  %613 = fmul fast float %608, 3.100000e+00
  %614 = fmul fast float %600, 3.400000e-01
  %615 = fsub fast float %613, %614
  %616 = tail call fast float @air.fast_sin.f32(float %615) #6
  %617 = fmul fast float %616, 5.200000e-01
  %618 = fmul fast float %600, 1.000000e-01
  %619 = fadd fast float %612, %618
  %620 = fadd fast float %619, %617
  %621 = fmul fast float %620, %611
  %622 = tail call fast float @air.fast_sin.f32(float %621) #6
  %623 = tail call fast float @air.fast_cos.f32(float %621) #6
  %624 = fmul fast float %623, %597
  %625 = extractelement <2 x float> %590, i64 1
  %626 = fmul fast float %622, %625
  %627 = fsub fast float %624, %626
  %628 = insertelement <2 x float> undef, float %627, i64 0
  %629 = fmul fast float %622, %597
  %630 = fmul fast float %623, %625
  %631 = fadd fast float %630, %629
  %632 = insertelement <2 x float> %628, float %631, i64 1
  %633 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %634 = load float, ptr addrspace(2) %633, align 8, !tbaa !34, !alias.scope !28
  %635 = tail call fast float @air.mix.f32(float 1.200000e+00, float 5.200000e+00, float %634) #6
  %636 = insertelement <2 x float> poison, float %635, i64 0
  %637 = shufflevector <2 x float> %636, <2 x float> poison, <2 x i32> zeroinitializer
  %638 = fmul fast <2 x float> %632, %637
  %639 = fmul fast <2 x float> %638, splat (float 7.200000e-01)
  %640 = fmul fast float %600, 5.000000e-02
  %641 = insertelement <2 x float> poison, float %640, i64 0
  %642 = shufflevector <2 x float> %641, <2 x float> poison, <2 x i32> zeroinitializer
  %643 = fadd fast <2 x float> %642, %606
  %644 = fadd fast <2 x float> %643, %639
  %645 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %644) #8
  %646 = insertelement <2 x float> undef, float %645, i64 0
  %647 = fmul fast <2 x float> %638, splat (float 7.800000e-01)
  %648 = shufflevector <2 x float> %647, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %649 = fmul fast float %600, 6.000000e-02
  %650 = insertelement <2 x float> poison, float %649, i64 0
  %651 = shufflevector <2 x float> %650, <2 x float> poison, <2 x i32> zeroinitializer
  %652 = fsub fast <2 x float> %651, %606
  %653 = fadd fast <2 x float> %652, %648
  %654 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %653) #8
  %655 = insertelement <2 x float> %646, float %654, i64 1
  %656 = fadd fast <2 x float> %655, splat (float -5.000000e-01)
  %657 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %658 = load float, ptr addrspace(2) %657, align 8, !tbaa !33, !alias.scope !28
  %659 = tail call fast float @air.mix.f32(float 2.500000e-01, float 2.000000e+00, float %658) #6
  %660 = insertelement <2 x float> poison, float %659, i64 0
  %661 = shufflevector <2 x float> %660, <2 x float> poison, <2 x i32> zeroinitializer
  %662 = fmul fast <2 x float> %661, %656
  %663 = fadd fast <2 x float> %662, %638
  %664 = fmul fast float %600, 9.000000e-02
  %665 = insertelement <2 x float> poison, float %664, i64 0
  %666 = shufflevector <2 x float> %665, <2 x float> poison, <2 x i32> zeroinitializer
  %667 = fadd fast <2 x float> %663, %666
  %668 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %667) #8
  %669 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %670 = load float, ptr addrspace(2) %669, align 4, !tbaa !36, !alias.scope !28
  %671 = tail call fast float @air.mix.f32(float 1.400000e+00, float 3.800000e+00, float %670) #6
  %672 = insertelement <2 x float> poison, float %671, i64 0
  %673 = shufflevector <2 x float> %672, <2 x float> poison, <2 x i32> zeroinitializer
  %674 = fmul fast <2 x float> %673, %663
  %675 = fmul fast float %600, 7.000000e-02
  %676 = insertelement <2 x float> poison, float %675, i64 0
  %677 = shufflevector <2 x float> %676, <2 x float> poison, <2 x i32> zeroinitializer
  %678 = fsub fast <2 x float> %674, %677
  %679 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %678) #8
  %680 = fmul fast float %679, 5.500000e-01
  %681 = fadd fast float %680, %668
  %682 = tail call fast float @air.mix.f32(float 4.000000e+00, float 1.300000e+01, float %670) #6
  %683 = fmul fast float %681, %682
  %684 = fmul fast float %600, 4.200000e-01
  %685 = fadd fast float %683, %684
  %686 = tail call fast float @air.fast_sin.f32(float %685) #6
  %687 = fmul fast float %686, 5.000000e-01
  %688 = fadd fast float %687, 5.000000e-01
  %689 = fmul fast float %668, 5.600000e-01
  %690 = fmul fast float %679, 3.800000e-01
  %691 = fadd fast float %690, %689
  %692 = fmul fast float %670, 2.200000e-01
  %693 = fmul fast float %692, %688
  %694 = fadd fast float %691, %693
  %695 = tail call fast float @air.fast_clamp.f32(float %694, float 0.000000e+00, float 1.000000e+00) #6
  %696 = fmul fast float %668, 4.800000e-01
  %697 = fmul fast float %679, 1.800000e-01
  %698 = fadd fast float %697, %696
  %699 = extractelement <2 x float> %663, i64 0
  %700 = fmul fast float %699, 3.500000e-02
  %701 = fadd fast float %698, %700
  %702 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %701, float noundef %695, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #8
  %703 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %702, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %704 = fmul fast float %695, f0x3F666666
  %705 = fadd fast float %704, 2.000000e-01
  %706 = tail call fast float @air.fast_clamp.f32(float %705, float 0.000000e+00, float 1.000000e+00) #6
  %707 = shufflevector <3 x float> %703, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %708 = insertelement <4 x float> %707, float %706, i64 3
  br label %899

709:                                              ; preds = %584
  %710 = fcmp fast olt float %5, 4.500000e+00
  br i1 %710, label %711, label %877

711:                                              ; preds = %709
  %712 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %713 = load <2 x float>, ptr addrspace(2) %712, align 8, !tbaa !31, !alias.scope !28
  %714 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %715 = fadd fast <2 x float> %714, splat (float -1.000000e+00)
  %716 = extractelement <2 x float> %713, i64 0
  %717 = tail call fast float @air.fast_fmax.f32(float %716, float 1.000000e+00) #6
  %718 = extractelement <2 x float> %713, i64 1
  %719 = tail call fast float @air.fast_fmax.f32(float %718, float 1.000000e+00) #6
  %720 = extractelement <2 x float> %715, i64 0
  %721 = fmul fast float %717, %720
  %722 = fdiv fast float %721, %719
  %723 = insertelement <2 x float> %715, float %722, i64 0
  %724 = fmul fast <2 x float> %723, splat (float 1.300000e+00)
  %725 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %726 = load float, ptr addrspace(2) %725, align 8, !tbaa !32, !alias.scope !28
  %727 = fmul fast float %726, 7.000000e-02
  %728 = insertelement <2 x float> poison, float %727, i64 0
  %729 = shufflevector <2 x float> %728, <2 x float> poison, <2 x i32> zeroinitializer
  %730 = fadd fast <2 x float> %729, %724
  %731 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %730) #8
  %732 = insertelement <2 x float> undef, float %731, i64 0
  %733 = fmul fast <2 x float> %723, splat (float 1.400000e+00)
  %734 = shufflevector <2 x float> %733, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %735 = fmul fast float %726, 6.000000e-02
  %736 = insertelement <2 x float> poison, float %735, i64 0
  %737 = shufflevector <2 x float> %736, <2 x float> poison, <2 x i32> zeroinitializer
  %738 = fsub fast <2 x float> %734, %737
  %739 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %738) #8
  %740 = insertelement <2 x float> %732, float %739, i64 1
  %741 = fadd fast <2 x float> %740, splat (float -5.000000e-01)
  %742 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %743 = load float, ptr addrspace(2) %742, align 8, !tbaa !33, !alias.scope !28
  %744 = insertelement <2 x float> poison, float %743, i64 0
  %745 = shufflevector <2 x float> %744, <2 x float> poison, <2 x i32> zeroinitializer
  %746 = fmul fast <2 x float> %741, splat (float 5.500000e-01)
  %747 = fmul fast <2 x float> %746, %745
  %748 = fadd fast <2 x float> %747, %723
  %749 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %750 = load float, ptr addrspace(2) %749, align 8, !tbaa !34, !alias.scope !28
  %751 = tail call fast float @air.mix.f32(float 2.000000e+00, float f0x41066666, float %750) #6
  %752 = insertelement <2 x float> poison, float %751, i64 0
  %753 = shufflevector <2 x float> %752, <2 x float> poison, <2 x i32> zeroinitializer
  %754 = fmul fast <2 x float> %748, %753
  %755 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %754) #6
  %756 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %754, i32 0) #9
  %757 = fmul fast float %743, 4.400000e-01
  %758 = fadd fast float %757, 1.800000e-01
  %759 = fmul fast float %758, %726
  %760 = insertelement <2 x float> poison, float %759, i64 0
  %761 = shufflevector <2 x float> %760, <2 x float> poison, <2 x i32> zeroinitializer
  %762 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %763 = load float, ptr addrspace(2) %762, align 4, !alias.scope !28
  %764 = fmul fast <2 x float> %745, splat (float 3.000000e-01)
  br label %765

765:                                              ; preds = %771, %711
  %766 = phi float [ 8.000000e+00, %711 ], [ %822, %771 ]
  %767 = phi float [ 8.000000e+00, %711 ], [ %821, %771 ]
  %768 = phi float [ 0.000000e+00, %711 ], [ %820, %771 ]
  %769 = phi i32 [ -1, %711 ], [ %772, %771 ]
  %770 = tail call fast float @air.convert.f.f32.s.i32(i32 %769) #6
  br label %774

771:                                              ; preds = %819
  %772 = add nsw i32 %769, 1
  %773 = icmp eq i32 %772, 2
  br i1 %773, label %825, label %765, !llvm.loop !39

774:                                              ; preds = %819, %765
  %775 = phi float [ %766, %765 ], [ %822, %819 ]
  %776 = phi float [ %767, %765 ], [ %821, %819 ]
  %777 = phi float [ %768, %765 ], [ %820, %819 ]
  %778 = phi i32 [ -1, %765 ], [ %823, %819 ]
  %779 = tail call fast float @air.convert.f.f32.s.i32(i32 %778) #6
  %780 = insertelement <2 x float> undef, float %779, i64 0
  %781 = insertelement <2 x float> %780, float %770, i64 1
  %782 = fadd fast <2 x float> %781, %755
  %783 = shufflevector <2 x float> %782, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %784 = fmul fast <3 x float> %783, <float 1.031000e-01, float 1.030000e-01, float 9.730000e-02>
  %785 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %784, i32 0) #9
  %786 = fadd fast <3 x float> %785, splat (float 3.333000e+01)
  %787 = shufflevector <3 x float> %786, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %788 = tail call fast float @air.dot.v3f32(<3 x float> %785, <3 x float> %787) #6
  %789 = insertelement <3 x float> poison, float %788, i64 0
  %790 = shufflevector <3 x float> %789, <3 x float> poison, <3 x i32> zeroinitializer
  %791 = fadd fast <3 x float> %790, %785
  %792 = shufflevector <3 x float> %791, <3 x float> poison, <2 x i32> zeroinitializer
  %793 = shufflevector <3 x float> %791, <3 x float> poison, <2 x i32> <i32 1, i32 2>
  %794 = fadd fast <2 x float> %792, %793
  %795 = shufflevector <3 x float> %791, <3 x float> poison, <2 x i32> <i32 2, i32 1>
  %796 = fmul fast <2 x float> %794, %795
  %797 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %796, i32 0) #9
  %798 = fmul fast <2 x float> %797, splat (float f0x40C90FDB)
  %799 = fadd fast <2 x float> %798, %761
  %800 = tail call fast <2 x float> @air.fast_sin.v2f32(<2 x float> %799) #6
  %801 = fmul fast <2 x float> %764, %800
  %802 = fsub fast <2 x float> %781, %756
  %803 = fadd fast <2 x float> %802, %797
  %804 = fadd fast <2 x float> %803, %801
  %805 = tail call fast float @air.dot.v2f32(<2 x float> %804, <2 x float> %804) #6
  %806 = tail call fast float @air.fast_sqrt.f32(float %805) #6
  %807 = extractelement <2 x float> %804, i64 0
  %808 = tail call fast float @air.fast_fabs.f32(float %807) #6
  %809 = extractelement <2 x float> %804, i64 1
  %810 = tail call fast float @air.fast_fabs.f32(float %809) #6
  %811 = tail call fast float @air.fast_fmax.f32(float %808, float %810) #6
  %812 = tail call fast float @air.mix.f32(float %806, float %811, float %763) #6
  %813 = fcmp fast olt float %812, %775
  br i1 %813, label %814, label %816

814:                                              ; preds = %774
  %815 = extractelement <2 x float> %797, i64 0
  br label %819

816:                                              ; preds = %774
  %817 = fcmp fast olt float %812, %776
  br i1 %817, label %818, label %819

818:                                              ; preds = %816
  br label %819

819:                                              ; preds = %818, %816, %814
  %820 = phi float [ %815, %814 ], [ %777, %818 ], [ %777, %816 ]
  %821 = phi float [ %775, %814 ], [ %812, %818 ], [ %776, %816 ]
  %822 = phi float [ %812, %814 ], [ %775, %818 ], [ %775, %816 ]
  %823 = add nsw i32 %778, 1
  %824 = icmp eq i32 %823, 2
  br i1 %824, label %771, label %774, !llvm.loop !40

825:                                              ; preds = %771
  %826 = fsub fast float %821, %822
  %827 = tail call fast float @air.mix.f32(float 3.000000e+00, float 1.100000e+01, float %763) #6
  %828 = fmul fast float %827, %826
  %829 = tail call fast float @air.fast_clamp.f32(float %828, float 0.000000e+00, float 1.000000e+00) #6
  %830 = tail call fast float @air.mix.f32(float 5.800000e-01, float 3.000000e-01, float %763) #6
  %831 = fadd fast float %822, -8.000000e-02
  %832 = fadd fast float %830, -8.000000e-02
  %833 = fdiv fast float %831, %832
  %834 = tail call fast float @air.fast_clamp.f32(float %833, float 0.000000e+00, float 1.000000e+00) #6
  %835 = fmul fast float %834, %834
  %836 = fmul fast float %834, 2.000000e+00
  %837 = fsub fast float 3.000000e+00, %836
  %838 = fmul fast float %835, %837
  %839 = fsub fast float 1.000000e+00, %838
  %840 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %841 = load float, ptr addrspace(2) %840, align 4, !tbaa !36, !alias.scope !28
  %842 = tail call fast float @air.mix.f32(float 1.600000e-01, float 6.000000e-02, float %841) #6
  %843 = tail call fast float @air.mix.f32(float 5.000000e+00, float 1.700000e+01, float %841) #6
  %844 = fmul fast float %843, %822
  %845 = fmul fast float %726, 2.800000e-01
  %846 = fsub fast float %844, %845
  %847 = tail call fast float @air.fast_fract.f32(float %846) #6
  %848 = fadd fast float %847, -5.000000e-01
  %849 = tail call fast float @air.fast_fabs.f32(float %848) #6
  %850 = fadd fast float %849, -4.000000e-02
  %851 = fadd fast float %842, -4.000000e-02
  %852 = fdiv fast float %850, %851
  %853 = tail call fast float @air.fast_clamp.f32(float %852, float 0.000000e+00, float 1.000000e+00) #6
  %854 = fmul fast float %853, %853
  %855 = fmul fast float %853, 2.000000e+00
  %856 = fsub fast float 3.000000e+00, %855
  %857 = fmul fast float %854, %856
  %858 = fsub fast float 1.000000e+00, %857
  %859 = fmul fast float %829, 8.000000e-01
  %860 = fmul fast float %839, 3.200000e-01
  %861 = fadd fast float %860, %859
  %862 = fmul fast float %841, 4.000000e-01
  %863 = fmul fast float %862, %858
  %864 = fadd fast float %861, %863
  %865 = tail call fast float @air.fast_clamp.f32(float %864, float 0.000000e+00, float 1.000000e+00) #6
  %866 = fmul fast float %829, 2.300000e-01
  %867 = fadd fast float %866, %820
  %868 = fmul fast float %858, 8.000000e-02
  %869 = fadd fast float %867, %868
  %870 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %869, float noundef %865, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #8
  %871 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %870, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %872 = fmul fast float %865, f0x3F666666
  %873 = fadd fast float %872, 2.000000e-01
  %874 = tail call fast float @air.fast_clamp.f32(float %873, float 0.000000e+00, float 1.000000e+00) #6
  %875 = shufflevector <3 x float> %871, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %876 = insertelement <4 x float> %875, float %874, i64 3
  br label %899

877:                                              ; preds = %709
  %878 = fcmp fast olt float %5, 5.500000e+00
  br i1 %878, label %879, label %881

879:                                              ; preds = %877
  %880 = tail call fast fastcc <4 x float> @_ZL14avj_ink_vortexDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %1, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #10
  br label %899

881:                                              ; preds = %877
  %882 = fcmp fast olt float %5, 6.500000e+00
  br i1 %882, label %883, label %885

883:                                              ; preds = %881
  %884 = tail call fast fastcc <4 x float> @_ZL15avj_pulse_veinsDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %1, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #10
  br label %899

885:                                              ; preds = %881
  %886 = fcmp fast olt float %5, 7.500000e+00
  br i1 %886, label %887, label %889

887:                                              ; preds = %885
  %888 = tail call fast fastcc <4 x float> @_ZL13avj_pulse_webDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %1, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #10
  br label %899

889:                                              ; preds = %885
  %890 = fcmp fast olt float %5, 8.500000e+00
  br i1 %890, label %891, label %893

891:                                              ; preds = %889
  %892 = tail call fast fastcc <4 x float> @_ZL14avj_pulse_coreDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %1, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #10
  br label %899

893:                                              ; preds = %889
  %894 = fcmp fast olt float %5, 9.500000e+00
  br i1 %894, label %895, label %897

895:                                              ; preds = %893
  %896 = tail call fast fastcc <4 x float> @_ZL15avj_liquid_wireDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %1, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #10
  br label %899

897:                                              ; preds = %893
  %898 = tail call fast fastcc <4 x float> @_ZL16avj_ribbon_stormDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %1, ptr addrspace(2) noundef align 8 dereferenceable(48) %2) #10
  br label %899

899:                                              ; preds = %897, %895, %891, %887, %883, %879, %825, %586, %305, %277, %7
  %900 = phi <4 x float> [ %125, %7 ], [ %302, %277 ], [ %583, %305 ], [ %708, %586 ], [ %876, %825 ], [ %880, %879 ], [ %884, %883 ], [ %888, %887 ], [ %892, %891 ], [ %896, %895 ], [ %898, %897 ]
  ret <4 x float> %900
}

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_ZL16avj_ribbon_stormDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %0, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) %1) unnamed_addr #1 {
  %3 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 1
  %4 = load <2 x float>, ptr addrspace(2) %3, align 8, !tbaa !31
  %5 = fmul fast <2 x float> %0, splat (float 2.000000e+00)
  %6 = fadd fast <2 x float> %5, splat (float -1.000000e+00)
  %7 = extractelement <2 x float> %4, i64 0
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #6
  %9 = extractelement <2 x float> %4, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e+00) #6
  %11 = extractelement <2 x float> %6, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 0
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !32
  %16 = fmul fast float %15, 1.600000e-01
  %17 = tail call fast float @air.fast_sin.f32(float %16) #6
  %18 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 7
  %19 = load float, ptr addrspace(2) %18, align 4, !tbaa !35
  %20 = fmul fast float %19, %17
  %21 = tail call fast float @air.fast_sin.f32(float %20) #6
  %22 = tail call fast float @air.fast_cos.f32(float %20) #6
  %23 = fmul fast float %22, %13
  %24 = extractelement <2 x float> %6, i64 1
  %25 = fmul fast float %21, %24
  %26 = fsub fast float %23, %25
  %27 = fmul fast float %21, %13
  %28 = fmul fast float %22, %24
  %29 = fadd fast float %28, %27
  %30 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 6
  %31 = load float, ptr addrspace(2) %30, align 8, !tbaa !34
  %32 = fmul fast float %31, 5.000000e+00
  %33 = tail call fast float @air.fast_round.f32(float %32) #6
  %34 = tail call i32 @air.convert.s.i32.f.f32(float %33) #6
  %35 = add nsw i32 %34, 3
  %36 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 8
  %37 = load float, ptr addrspace(2) %36, align 8
  %38 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 9
  %39 = load float, ptr addrspace(2) %38, align 4
  %40 = add nsw i32 %34, 2
  %41 = fsub fast float %26, %29
  %42 = fmul fast float %15, -3.400000e-01
  %43 = fmul fast float %39, 3.800000e-01
  br label %56

44:                                               ; preds = %130
  %45 = fmul fast float %132, 7.800000e-01
  %46 = tail call fast float @air.fast_clamp.f32(float %45, float 0.000000e+00, float 1.000000e+00) #6
  %47 = fmul fast float %26, 5.000000e-02
  %48 = fadd fast float %131, %47
  %49 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %48, float noundef %46, ptr addrspace(2) noundef align 8 dereferenceable(48) %1) #10
  %50 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %49, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %51 = fmul fast float %46, f0x3F666666
  %52 = fadd fast float %51, 2.000000e-01
  %53 = tail call fast float @air.fast_clamp.f32(float %52, float 0.000000e+00, float 1.000000e+00) #6
  %54 = shufflevector <3 x float> %50, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %55 = insertelement <4 x float> %54, float %53, i64 3
  ret <4 x float> %55

56:                                               ; preds = %130, %2
  %57 = phi float [ 0.000000e+00, %2 ], [ %132, %130 ]
  %58 = phi float [ 0.000000e+00, %2 ], [ %131, %130 ]
  %59 = phi i32 [ 0, %2 ], [ %133, %130 ]
  %60 = icmp slt i32 %59, %35
  br i1 %60, label %61, label %130

61:                                               ; preds = %56
  %62 = tail call fast float @air.convert.f.f32.s.i32(i32 %59) #6
  %63 = tail call fast float @air.mix.f32(float 1.300000e+00, float 5.600000e+00, float %19) #6
  %64 = fmul fast float %63, %26
  %65 = tail call fast float @air.mix.f32(float 4.000000e-01, float 2.400000e+00, float %37) #6
  %66 = fmul fast float %65, %29
  %67 = fmul fast float %62, 1.800000e-01
  %68 = fadd fast float %67, 5.500000e-01
  %69 = fmul fast float %68, %15
  %70 = fadd fast float %64, %62
  %71 = fadd fast float %70, %66
  %72 = fadd fast float %71, %69
  %73 = tail call fast float @air.fast_sin.f32(float %72) #6
  %74 = tail call fast float @air.mix.f32(float 2.000000e+00, float 8.000000e+00, float %39) #6
  %75 = fmul fast float %74, %26
  %76 = fadd fast float %62, %42
  %77 = fadd fast float %76, %75
  %78 = tail call fast float @air.fast_sin.f32(float %77) #6
  %79 = fmul fast float %43, %78
  %80 = fadd fast float %79, %73
  %81 = tail call fast float @air.convert.f.f32.s.i32(i32 %40) #6
  %82 = fmul fast float %81, 5.000000e-01
  %83 = tail call fast float @air.mix.f32(float 3.400000e-01, float 1.500000e-01, float %31) #6
  %84 = tail call fast float @air.mix.f32(float 4.000000e-02, float 1.600000e-01, float %19) #6
  %85 = tail call fast float @air.mix.f32(float 1.300000e-01, float 2.400000e-01, float %19) #6
  %86 = tail call fast float @air.mix.f32(float 1.400000e-01, float 5.800000e-01, float %37) #6
  %87 = fmul fast float %86, %80
  %88 = fsub fast float %82, %62
  %89 = fmul fast float %88, %83
  %90 = fadd fast float %89, %29
  %91 = fadd fast float %90, %87
  %92 = tail call fast float @air.fast_fabs.f32(float %91) #6
  %93 = fsub fast float %92, %84
  %94 = fsub fast float %85, %84
  %95 = fdiv fast float %93, %94
  %96 = tail call fast float @air.fast_clamp.f32(float %95, float 0.000000e+00, float 1.000000e+00) #6
  %97 = fmul fast float %96, %96
  %98 = fmul fast float %96, 2.000000e+00
  %99 = fsub fast float 3.000000e+00, %98
  %100 = fmul fast float %97, %99
  %101 = fsub fast float 1.000000e+00, %100
  %102 = tail call fast float @air.mix.f32(float 2.200000e-01, float 6.000000e-02, float %39) #6
  %103 = tail call fast float @air.mix.f32(float 1.500000e+00, float 7.000000e+00, float %39) #6
  %104 = fmul fast float %103, %41
  %105 = fmul fast float %62, 2.100000e-01
  %106 = fadd fast float %104, %105
  %107 = tail call fast float @air.fast_fract.f32(float %106) #6
  %108 = fadd fast float %107, -5.000000e-01
  %109 = tail call fast float @air.fast_fabs.f32(float %108) #6
  %110 = fadd fast float %109, -5.000000e-02
  %111 = fadd fast float %102, -5.000000e-02
  %112 = fdiv fast float %110, %111
  %113 = tail call fast float @air.fast_clamp.f32(float %112, float 0.000000e+00, float 1.000000e+00) #6
  %114 = fmul fast float %113, %113
  %115 = fmul fast float %113, 2.000000e+00
  %116 = fsub fast float 3.000000e+00, %115
  %117 = fmul fast float %114, %116
  %118 = fsub fast float 1.000000e+00, %117
  %119 = fmul fast float %118, 3.000000e-01
  %120 = fadd fast float %119, 7.600000e-01
  %121 = fmul fast float %120, %101
  %122 = fadd fast float %121, %57
  %123 = fmul fast float %80, 8.000000e-02
  %124 = fmul fast float %62, 5.500000e-02
  %125 = fadd fast float %123, %124
  %126 = fmul fast float %118, 4.000000e-02
  %127 = fadd fast float %125, %126
  %128 = fmul fast float %127, %101
  %129 = fadd fast float %128, %58
  br label %130

130:                                              ; preds = %61, %56
  %131 = phi float [ %58, %56 ], [ %129, %61 ]
  %132 = phi float [ %57, %56 ], [ %122, %61 ]
  %133 = add nuw nsw i32 %59, 1
  %134 = icmp eq i32 %133, 8
  br i1 %134, label %44, label %56, !llvm.loop !41
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #2

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %0, float noundef %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) %2) unnamed_addr #3 {
  %4 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %5 = load float, ptr addrspace(2) %4, align 8, !tbaa !42
  %6 = tail call fast float @air.fast_clamp.f32(float %5, float 0.000000e+00, float 1.000000e+00) #6
  %7 = tail call fast float @air.fast_fract.f32(float %0) #6
  %8 = fcmp fast olt float %6, 1.500000e-02
  br i1 %8, label %9, label %12

9:                                                ; preds = %3
  %10 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %11 = load float, ptr addrspace(2) %10, align 4, !tbaa !43
  br label %39

12:                                               ; preds = %3
  %13 = fcmp fast olt float %6, f0x3F770A3D
  br i1 %13, label %14, label %35

14:                                               ; preds = %12
  %15 = fmul fast float %6, 4.000000e+00
  %16 = tail call fast float @air.fast_floor.f32(float %15) #6
  %17 = fadd fast float %16, 1.000000e+00
  %18 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %17) #6
  %19 = tail call fast float @air.fast_fmin.f32(float 4.000000e+00, float %18) #6
  %20 = fmul fast float %19, %7
  %21 = tail call fast float @air.fast_floor.f32(float %20) #6
  %22 = fadd fast float %21, 5.000000e-01
  %23 = fadd fast float %6, -2.000000e-02
  %24 = fmul fast float %23, f0x3F882B93
  %25 = tail call fast float @air.fast_clamp.f32(float %24, float 0.000000e+00, float 1.000000e+00) #6
  %26 = fmul fast float %25, %25
  %27 = fmul fast float %25, 2.000000e+00
  %28 = fsub fast float 3.000000e+00, %27
  %29 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %30 = load float, ptr addrspace(2) %29, align 4, !tbaa !43
  %31 = fmul fast float %26, %22
  %32 = fmul fast float %31, %28
  %33 = fdiv fast float %32, %19
  %34 = fadd fast float %33, %30
  br label %39

35:                                               ; preds = %12
  %36 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %37 = load float, ptr addrspace(2) %36, align 4, !tbaa !43
  %38 = fadd fast float %37, %7
  br label %39

39:                                               ; preds = %35, %14, %9
  %40 = phi float [ %11, %9 ], [ %34, %14 ], [ %38, %35 ]
  %41 = fmul fast float %1, 2.200000e-01
  %42 = fadd fast float %5, %41
  %43 = tail call fast float @air.fast_clamp.f32(float %42, float 0.000000e+00, float 1.000000e+00) #6
  %44 = tail call fast float @air.mix.f32(float 6.800000e-01, float 9.800000e-01, float %43) #6
  %45 = fmul fast float %1, 1.180000e+00
  %46 = fadd fast float %45, 5.000000e-02
  %47 = tail call fast float @air.fast_clamp.f32(float %46, float 0.000000e+00, float 1.000000e+00) #6
  %48 = insertelement <3 x float> poison, float %40, i64 0
  %49 = shufflevector <3 x float> %48, <3 x float> poison, <3 x i32> zeroinitializer
  %50 = fadd fast <3 x float> %49, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %51 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %50, i32 0) #9
  %52 = fmul fast <3 x float> %51, splat (float 6.000000e+00)
  %53 = fadd fast <3 x float> %52, splat (float -3.000000e+00)
  %54 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %53) #6
  %55 = insertelement <3 x float> poison, float %47, i64 0
  %56 = shufflevector <3 x float> %55, <3 x float> poison, <3 x i32> zeroinitializer
  %57 = fadd fast <3 x float> %54, splat (float -1.000000e+00)
  %58 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %57, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %59 = insertelement <3 x float> poison, float %44, i64 0
  %60 = shufflevector <3 x float> %59, <3 x float> poison, <3 x i32> zeroinitializer
  %61 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %58, <3 x float> %60) #6
  %62 = fmul fast <3 x float> %61, %56
  %63 = fadd fast float %40, 9.000000e-02
  %64 = fmul fast float %1, %1
  %65 = fmul fast float %64, 1.250000e+00
  %66 = tail call fast float @air.fast_clamp.f32(float %65, float 0.000000e+00, float 1.000000e+00) #6
  %67 = insertelement <3 x float> poison, float %63, i64 0
  %68 = shufflevector <3 x float> %67, <3 x float> poison, <3 x i32> zeroinitializer
  %69 = fadd fast <3 x float> %68, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %70 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %69, i32 0) #9
  %71 = fmul fast <3 x float> %70, splat (float 6.000000e+00)
  %72 = fadd fast <3 x float> %71, splat (float -3.000000e+00)
  %73 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %72) #6
  %74 = insertelement <3 x float> poison, float %66, i64 0
  %75 = fadd fast <3 x float> %73, splat (float -1.000000e+00)
  %76 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %75, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %77 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %76, <3 x float> splat (float 4.200000e-01)) #6
  %78 = fadd fast float %1, -7.200000e-01
  %79 = fmul fast float %78, f0x4064924B
  %80 = tail call fast float @air.fast_clamp.f32(float %79, float 0.000000e+00, float 1.000000e+00) #6
  %81 = fmul fast float %80, %80
  %82 = fmul fast float %80, 2.000000e+00
  %83 = fsub fast float 3.000000e+00, %82
  %84 = fmul fast float %81, %83
  %85 = insertelement <3 x float> poison, float %84, i64 0
  %86 = shufflevector <3 x float> %85, <3 x float> poison, <3 x i32> zeroinitializer
  %87 = fmul fast <3 x float> %74, <float 3.400000e-01, float poison, float poison>
  %88 = shufflevector <3 x float> %87, <3 x float> poison, <3 x i32> zeroinitializer
  %89 = fmul fast <3 x float> %88, %77
  %90 = fmul fast <3 x float> %89, %86
  %91 = fadd fast <3 x float> %90, %62
  %92 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %91, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  ret <3 x float> %92
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #2

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #4 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #4 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #5 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #11
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #6

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #5 {
  %2 = tail call float @air.floor.f32(float %0) #11
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #6

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #5 {
  %2 = tail call float @air.fast_fract.f32(float %0) #11
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #2

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_ZL15avj_liquid_wireDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %0, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) %1) unnamed_addr #1 {
  %3 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 1
  %4 = load <2 x float>, ptr addrspace(2) %3, align 8, !tbaa !31
  %5 = fmul fast <2 x float> %0, splat (float 2.000000e+00)
  %6 = fadd fast <2 x float> %5, splat (float -1.000000e+00)
  %7 = extractelement <2 x float> %4, i64 0
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #6
  %9 = extractelement <2 x float> %4, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e+00) #6
  %11 = extractelement <2 x float> %6, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 6
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !34
  %16 = fmul fast float %15, 5.000000e+00
  %17 = tail call fast float @air.fast_round.f32(float %16) #6
  %18 = tail call i32 @air.convert.s.i32.f.f32(float %17) #6
  %19 = add nsw i32 %18, 3
  %20 = add nsw i32 %18, 2
  %21 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 7
  %22 = load float, ptr addrspace(2) %21, align 4
  %23 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 0
  %24 = load float, ptr addrspace(2) %23, align 8
  %25 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 9
  %26 = load float, ptr addrspace(2) %25, align 4
  %27 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 8
  %28 = load float, ptr addrspace(2) %27, align 8
  %29 = extractelement <2 x float> %6, i64 1
  %30 = fmul fast float %24, -4.800000e-01
  %31 = fmul fast float %24, -6.000000e-01
  br label %44

32:                                               ; preds = %117
  %33 = fmul fast float %119, f0x3F51EB85
  %34 = tail call fast float @air.fast_clamp.f32(float %33, float 0.000000e+00, float 1.000000e+00) #6
  %35 = fmul fast float %13, 4.000000e-02
  %36 = fadd fast float %118, %35
  %37 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %36, float noundef %34, ptr addrspace(2) noundef align 8 dereferenceable(48) %1) #10
  %38 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %37, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %39 = fmul fast float %34, f0x3F666666
  %40 = fadd fast float %39, 2.000000e-01
  %41 = tail call fast float @air.fast_clamp.f32(float %40, float 0.000000e+00, float 1.000000e+00) #6
  %42 = shufflevector <3 x float> %38, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %43 = insertelement <4 x float> %42, float %41, i64 3
  ret <4 x float> %43

44:                                               ; preds = %117, %2
  %45 = phi float [ 0.000000e+00, %2 ], [ %119, %117 ]
  %46 = phi float [ 0.000000e+00, %2 ], [ %118, %117 ]
  %47 = phi i32 [ 0, %2 ], [ %120, %117 ]
  %48 = icmp slt i32 %47, %19
  br i1 %48, label %49, label %117

49:                                               ; preds = %44
  %50 = tail call fast float @air.convert.f.f32.s.i32(i32 %47) #6
  %51 = tail call fast float @air.convert.f.f32.s.i32(i32 %20) #6
  %52 = fmul fast float %51, 5.000000e-01
  %53 = tail call fast float @air.mix.f32(float 2.600000e-01, float 1.100000e-01, float %15) #6
  %54 = tail call fast float @air.mix.f32(float 1.800000e+00, float 8.000000e+00, float %22) #6
  %55 = fmul fast float %54, %13
  %56 = fmul fast float %50, 1.200000e-01
  %57 = fadd fast float %56, 6.200000e-01
  %58 = fmul fast float %57, %24
  %59 = fadd fast float %58, %50
  %60 = fadd fast float %59, %55
  %61 = tail call fast float @air.fast_sin.f32(float %60) #6
  %62 = tail call fast float @air.mix.f32(float 1.000000e+00, float 3.500000e+00, float %26) #6
  %63 = fmul fast float %62, %13
  %64 = fmul fast float %50, 2.000000e+00
  %65 = fadd fast float %64, %30
  %66 = fadd fast float %65, %63
  %67 = tail call fast float @air.fast_sin.f32(float %66) #6
  %68 = fmul fast float %67, 5.500000e-01
  %69 = fadd fast float %68, %61
  %70 = tail call fast float @air.mix.f32(float 6.000000e-02, float 3.800000e-01, float %28) #6
  %71 = fmul fast float %69, %70
  %72 = fsub fast float %52, %50
  %73 = fmul fast float %72, %53
  %74 = fadd fast float %73, %29
  %75 = fsub fast float %74, %71
  %76 = tail call fast float @air.mix.f32(float 1.000000e-01, float 2.200000e-02, float %22) #6
  %77 = fmul fast float %76, 5.500000e-01
  %78 = tail call fast float @air.fast_fabs.f32(float %75) #6
  %79 = fsub fast float %78, %77
  %80 = fmul fast float %76, 4.500000e-01
  %81 = fdiv fast float %79, %80
  %82 = tail call fast float @air.fast_clamp.f32(float %81, float 0.000000e+00, float 1.000000e+00) #6
  %83 = fmul fast float %82, %82
  %84 = fmul fast float %82, 2.000000e+00
  %85 = fsub fast float 3.000000e+00, %84
  %86 = fmul fast float %83, %85
  %87 = fsub fast float 1.000000e+00, %86
  %88 = tail call fast float @air.mix.f32(float 4.200000e-01, float 1.500000e-01, float %26) #6
  %89 = tail call fast float @air.mix.f32(float 2.000000e+00, float 9.000000e+00, float %26) #6
  %90 = fmul fast float %89, %13
  %91 = fmul fast float %50, 1.700000e-01
  %92 = fadd fast float %91, %31
  %93 = fadd fast float %92, %90
  %94 = tail call fast float @air.fast_fract.f32(float %93) #6
  %95 = fadd fast float %94, -5.000000e-01
  %96 = tail call fast float @air.fast_fabs.f32(float %95) #6
  %97 = fadd fast float %96, -1.000000e-01
  %98 = fadd fast float %88, -1.000000e-01
  %99 = fdiv fast float %97, %98
  %100 = tail call fast float @air.fast_clamp.f32(float %99, float 0.000000e+00, float 1.000000e+00) #6
  %101 = fmul fast float %100, %100
  %102 = fmul fast float %100, 2.000000e+00
  %103 = fsub fast float 3.000000e+00, %102
  %104 = fmul fast float %101, %103
  %105 = fsub fast float 1.000000e+00, %104
  %106 = fmul fast float %105, 3.500000e-01
  %107 = fadd fast float %106, 7.800000e-01
  %108 = fmul fast float %107, %87
  %109 = fadd fast float %108, %45
  %110 = fmul fast float %50, 5.000000e-02
  %111 = fmul fast float %71, 8.000000e-02
  %112 = fadd fast float %111, %110
  %113 = fmul fast float %105, 7.000000e-02
  %114 = fadd fast float %112, %113
  %115 = fmul fast float %114, %87
  %116 = fadd fast float %115, %46
  br label %117

117:                                              ; preds = %49, %44
  %118 = phi float [ %46, %44 ], [ %116, %49 ]
  %119 = phi float [ %45, %44 ], [ %109, %49 ]
  %120 = add nuw nsw i32 %47, 1
  %121 = icmp eq i32 %120, 8
  br i1 %121, label %32, label %44, !llvm.loop !44
}

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_ZL14avj_pulse_coreDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %0, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) %1) unnamed_addr #1 {
  %3 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 1
  %4 = load <2 x float>, ptr addrspace(2) %3, align 8, !tbaa !31
  %5 = fmul fast <2 x float> %0, splat (float 2.000000e+00)
  %6 = fadd fast <2 x float> %5, splat (float -1.000000e+00)
  %7 = extractelement <2 x float> %4, i64 0
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #6
  %9 = extractelement <2 x float> %4, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e+00) #6
  %11 = extractelement <2 x float> %6, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %6, float %13, i64 0
  %15 = tail call fast float @air.dot.v2f32(<2 x float> %14, <2 x float> %14) #6
  %16 = tail call fast float @air.fast_sqrt.f32(float %15) #6
  %17 = extractelement <2 x float> %6, i64 1
  %18 = tail call fast float @air.fast_atan2.f32(float %17, float %13) #6
  %19 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 6
  %20 = load float, ptr addrspace(2) %19, align 8, !tbaa !34
  %21 = fmul fast float %20, 1.000000e+01
  %22 = fadd fast float %21, 5.000000e-01
  %23 = tail call fast float @air.fast_floor.f32(float %22) #6
  %24 = fadd fast float %23, 4.000000e+00
  %25 = tail call fast float @air.fast_cos.f32(float %18) #6
  %26 = insertelement <2 x float> undef, float %25, i64 0
  %27 = tail call fast float @air.fast_sin.f32(float %18) #6
  %28 = insertelement <2 x float> %26, float %27, i64 1
  %29 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 8
  %30 = load float, ptr addrspace(2) %29, align 8, !tbaa !33
  %31 = tail call fast float @air.mix.f32(float 1.500000e+00, float 6.000000e+00, float %30) #6
  %32 = insertelement <2 x float> poison, float %31, i64 0
  %33 = shufflevector <2 x float> %32, <2 x float> poison, <2 x i32> zeroinitializer
  %34 = fmul fast <2 x float> %33, %28
  %35 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 0
  %36 = load float, ptr addrspace(2) %35, align 8, !tbaa !32
  %37 = fmul fast float %36, 9.000000e-02
  %38 = insertelement <2 x float> poison, float %37, i64 0
  %39 = shufflevector <2 x float> %38, <2 x float> poison, <2 x i32> zeroinitializer
  %40 = fadd fast <2 x float> %39, %34
  %41 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %40) #10
  %42 = fmul fast float %41, %30
  %43 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 9
  %44 = load float, ptr addrspace(2) %43, align 4, !tbaa !36
  %45 = tail call fast float @air.mix.f32(float 4.000000e+00, float 1.600000e+01, float %44) #6
  %46 = fmul fast float %45, %16
  %47 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 7
  %48 = load float, ptr addrspace(2) %47, align 4, !tbaa !35
  %49 = tail call fast float @air.mix.f32(float 8.000000e-01, float 2.400000e+00, float %48) #6
  %50 = fadd fast float %46, %42
  %51 = fmul fast float %49, %36
  %52 = fsub fast float %50, %51
  %53 = tail call fast float @air.mix.f32(float 2.000000e-01, float 5.500000e-02, float %48) #6
  %54 = tail call fast float @air.fast_fract.f32(float %52) #6
  %55 = fadd fast float %54, -5.000000e-01
  %56 = tail call fast float @air.fast_fabs.f32(float %55) #6
  %57 = fadd fast float %56, -4.000000e-02
  %58 = fadd fast float %53, -4.000000e-02
  %59 = fdiv fast float %57, %58
  %60 = tail call fast float @air.fast_clamp.f32(float %59, float 0.000000e+00, float 1.000000e+00) #6
  %61 = fmul fast float %60, %60
  %62 = fmul fast float %60, 2.000000e+00
  %63 = fsub fast float 3.000000e+00, %62
  %64 = fmul fast float %61, %63
  %65 = fsub fast float 1.000000e+00, %64
  %66 = fmul fast float %24, %18
  %67 = fmul fast float %16, 4.000000e+00
  %68 = fsub fast float %67, %36
  %69 = tail call fast float @air.fast_sin.f32(float %68) #6
  %70 = fmul fast float %69, %30
  %71 = fadd fast float %70, %66
  %72 = tail call fast float @air.fast_cos.f32(float %71) #6
  %73 = fmul fast float %72, 5.000000e-01
  %74 = fadd fast float %73, 5.000000e-01
  %75 = tail call fast float @air.mix.f32(float 2.800000e-01, float 7.200000e-01, float %48) #6
  %76 = fsub fast float %74, %75
  %77 = fsub fast float 1.000000e+00, %75
  %78 = fdiv fast float %76, %77
  %79 = tail call fast float @air.fast_clamp.f32(float %78, float 0.000000e+00, float 1.000000e+00) #6
  %80 = fmul fast float %79, 2.000000e+00
  %81 = fsub fast float 3.000000e+00, %80
  %82 = tail call fast float @air.mix.f32(float 3.200000e-01, float 1.000000e-01, float %44) #6
  %83 = fadd fast float %16, -2.000000e-02
  %84 = fadd fast float %82, -2.000000e-02
  %85 = fdiv fast float %83, %84
  %86 = tail call fast float @air.fast_clamp.f32(float %85, float 0.000000e+00, float 1.000000e+00) #6
  %87 = fmul fast float %86, %86
  %88 = fmul fast float %86, 2.000000e+00
  %89 = fsub fast float 3.000000e+00, %88
  %90 = fmul fast float %87, %89
  %91 = fsub fast float 1.000000e+00, %90
  %92 = fadd fast float %16, -1.250000e+00
  %93 = fmul fast float %92, f0x3F969698
  %94 = tail call fast float @air.fast_clamp.f32(float %93, float 0.000000e+00, float 1.000000e+00) #6
  %95 = fmul fast float %94, %94
  %96 = fmul fast float %94, 2.000000e+00
  %97 = fsub fast float 3.000000e+00, %96
  %98 = fmul fast float %95, %97
  %99 = fsub fast float 1.000000e+00, %98
  %100 = fmul fast float %65, 6.200000e-01
  %101 = fmul fast float %79, %79
  %102 = fmul fast float %101, 4.200000e-01
  %103 = fmul fast float %102, %81
  %104 = fadd fast float %103, %100
  %105 = fmul fast float %91, 5.400000e-01
  %106 = fadd fast float %104, %105
  %107 = fmul fast float %106, %99
  %108 = tail call fast float @air.fast_clamp.f32(float %107, float 0.000000e+00, float 1.000000e+00) #6
  %109 = fmul fast float %16, 1.800000e-01
  %110 = fmul fast float %74, 2.200000e-01
  %111 = fadd fast float %110, %109
  %112 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %111, float noundef %108, ptr addrspace(2) noundef align 8 dereferenceable(48) %1) #10
  %113 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %112, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %114 = fmul fast float %108, f0x3F666666
  %115 = fadd fast float %114, 2.000000e-01
  %116 = tail call fast float @air.fast_clamp.f32(float %115, float 0.000000e+00, float 1.000000e+00) #6
  %117 = shufflevector <3 x float> %113, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %118 = insertelement <4 x float> %117, float %116, i64 3
  ret <4 x float> %118
}

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %0) unnamed_addr #3 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #6
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #9
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = shufflevector <2 x float> %2, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %9 = fmul fast <3 x float> %8, splat (float 1.031000e-01)
  %10 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %9, i32 0) #9
  %11 = fadd fast <3 x float> %10, splat (float 3.333000e+01)
  %12 = shufflevector <3 x float> %11, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %13 = tail call fast float @air.dot.v3f32(<3 x float> %10, <3 x float> %12) #6
  %14 = insertelement <3 x float> poison, float %13, i64 0
  %15 = shufflevector <3 x float> %14, <3 x float> poison, <3 x i32> zeroinitializer
  %16 = fadd fast <3 x float> %15, %10
  %17 = extractelement <3 x float> %16, i64 0
  %18 = extractelement <3 x float> %16, i64 1
  %19 = fadd fast float %17, %18
  %20 = extractelement <3 x float> %16, i64 2
  %21 = fmul fast float %19, %20
  %22 = tail call fast float @air.fast_fract.f32(float %21) #6
  %23 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %24 = shufflevector <2 x float> %23, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %25 = fmul fast <3 x float> %24, splat (float 1.031000e-01)
  %26 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %25, i32 0) #9
  %27 = fadd fast <3 x float> %26, splat (float 3.333000e+01)
  %28 = shufflevector <3 x float> %27, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %29 = tail call fast float @air.dot.v3f32(<3 x float> %26, <3 x float> %28) #6
  %30 = insertelement <3 x float> poison, float %29, i64 0
  %31 = shufflevector <3 x float> %30, <3 x float> poison, <3 x i32> zeroinitializer
  %32 = fadd fast <3 x float> %31, %26
  %33 = extractelement <3 x float> %32, i64 0
  %34 = extractelement <3 x float> %32, i64 1
  %35 = fadd fast float %33, %34
  %36 = extractelement <3 x float> %32, i64 2
  %37 = fmul fast float %35, %36
  %38 = tail call fast float @air.fast_fract.f32(float %37) #6
  %39 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %40 = shufflevector <2 x float> %39, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %41 = fmul fast <3 x float> %40, splat (float 1.031000e-01)
  %42 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %41, i32 0) #9
  %43 = fadd fast <3 x float> %42, splat (float 3.333000e+01)
  %44 = shufflevector <3 x float> %43, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %45 = tail call fast float @air.dot.v3f32(<3 x float> %42, <3 x float> %44) #6
  %46 = insertelement <3 x float> poison, float %45, i64 0
  %47 = shufflevector <3 x float> %46, <3 x float> poison, <3 x i32> zeroinitializer
  %48 = fadd fast <3 x float> %47, %42
  %49 = extractelement <3 x float> %48, i64 0
  %50 = extractelement <3 x float> %48, i64 1
  %51 = fadd fast float %49, %50
  %52 = extractelement <3 x float> %48, i64 2
  %53 = fmul fast float %51, %52
  %54 = tail call fast float @air.fast_fract.f32(float %53) #6
  %55 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %56 = shufflevector <2 x float> %55, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %57 = fmul fast <3 x float> %56, splat (float 1.031000e-01)
  %58 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %57, i32 0) #9
  %59 = fadd fast <3 x float> %58, splat (float 3.333000e+01)
  %60 = shufflevector <3 x float> %59, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %61 = tail call fast float @air.dot.v3f32(<3 x float> %58, <3 x float> %60) #6
  %62 = insertelement <3 x float> poison, float %61, i64 0
  %63 = shufflevector <3 x float> %62, <3 x float> poison, <3 x i32> zeroinitializer
  %64 = fadd fast <3 x float> %63, %58
  %65 = extractelement <3 x float> %64, i64 0
  %66 = extractelement <3 x float> %64, i64 1
  %67 = fadd fast float %65, %66
  %68 = extractelement <3 x float> %64, i64 2
  %69 = fmul fast float %67, %68
  %70 = tail call fast float @air.fast_fract.f32(float %69) #6
  %71 = extractelement <2 x float> %7, i64 0
  %72 = tail call fast float @air.mix.f32(float %22, float %38, float %71) #6
  %73 = tail call fast float @air.mix.f32(float %54, float %70, float %71) #6
  %74 = extractelement <2 x float> %7, i64 1
  %75 = tail call fast float @air.mix.f32(float %72, float %73, float %74) #6
  %76 = fmul fast float %75, 5.500000e-01
  %77 = fmul fast <2 x float> %0, splat (float 2.030000e+00)
  %78 = fadd fast <2 x float> %77, splat (float 1.170000e+01)
  %79 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %78) #6
  %80 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %78, i32 0) #9
  %81 = fmul fast <2 x float> %80, %80
  %82 = fmul fast <2 x float> %80, splat (float 2.000000e+00)
  %83 = fsub fast <2 x float> splat (float 3.000000e+00), %82
  %84 = fmul fast <2 x float> %81, %83
  %85 = shufflevector <2 x float> %79, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %86 = fmul fast <3 x float> %85, splat (float 1.031000e-01)
  %87 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %86, i32 0) #9
  %88 = fadd fast <3 x float> %87, splat (float 3.333000e+01)
  %89 = shufflevector <3 x float> %88, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %90 = tail call fast float @air.dot.v3f32(<3 x float> %87, <3 x float> %89) #6
  %91 = insertelement <3 x float> poison, float %90, i64 0
  %92 = shufflevector <3 x float> %91, <3 x float> poison, <3 x i32> zeroinitializer
  %93 = fadd fast <3 x float> %92, %87
  %94 = extractelement <3 x float> %93, i64 0
  %95 = extractelement <3 x float> %93, i64 1
  %96 = fadd fast float %94, %95
  %97 = extractelement <3 x float> %93, i64 2
  %98 = fmul fast float %96, %97
  %99 = tail call fast float @air.fast_fract.f32(float %98) #6
  %100 = fadd fast <2 x float> %79, <float 1.000000e+00, float 0.000000e+00>
  %101 = shufflevector <2 x float> %100, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %102 = fmul fast <3 x float> %101, splat (float 1.031000e-01)
  %103 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %102, i32 0) #9
  %104 = fadd fast <3 x float> %103, splat (float 3.333000e+01)
  %105 = shufflevector <3 x float> %104, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %106 = tail call fast float @air.dot.v3f32(<3 x float> %103, <3 x float> %105) #6
  %107 = insertelement <3 x float> poison, float %106, i64 0
  %108 = shufflevector <3 x float> %107, <3 x float> poison, <3 x i32> zeroinitializer
  %109 = fadd fast <3 x float> %108, %103
  %110 = extractelement <3 x float> %109, i64 0
  %111 = extractelement <3 x float> %109, i64 1
  %112 = fadd fast float %110, %111
  %113 = extractelement <3 x float> %109, i64 2
  %114 = fmul fast float %112, %113
  %115 = tail call fast float @air.fast_fract.f32(float %114) #6
  %116 = fadd fast <2 x float> %79, <float 0.000000e+00, float 1.000000e+00>
  %117 = shufflevector <2 x float> %116, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %118 = fmul fast <3 x float> %117, splat (float 1.031000e-01)
  %119 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %118, i32 0) #9
  %120 = fadd fast <3 x float> %119, splat (float 3.333000e+01)
  %121 = shufflevector <3 x float> %120, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %122 = tail call fast float @air.dot.v3f32(<3 x float> %119, <3 x float> %121) #6
  %123 = insertelement <3 x float> poison, float %122, i64 0
  %124 = shufflevector <3 x float> %123, <3 x float> poison, <3 x i32> zeroinitializer
  %125 = fadd fast <3 x float> %124, %119
  %126 = extractelement <3 x float> %125, i64 0
  %127 = extractelement <3 x float> %125, i64 1
  %128 = fadd fast float %126, %127
  %129 = extractelement <3 x float> %125, i64 2
  %130 = fmul fast float %128, %129
  %131 = tail call fast float @air.fast_fract.f32(float %130) #6
  %132 = fadd fast <2 x float> %79, splat (float 1.000000e+00)
  %133 = shufflevector <2 x float> %132, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %134 = fmul fast <3 x float> %133, splat (float 1.031000e-01)
  %135 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %134, i32 0) #9
  %136 = fadd fast <3 x float> %135, splat (float 3.333000e+01)
  %137 = shufflevector <3 x float> %136, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %138 = tail call fast float @air.dot.v3f32(<3 x float> %135, <3 x float> %137) #6
  %139 = insertelement <3 x float> poison, float %138, i64 0
  %140 = shufflevector <3 x float> %139, <3 x float> poison, <3 x i32> zeroinitializer
  %141 = fadd fast <3 x float> %140, %135
  %142 = extractelement <3 x float> %141, i64 0
  %143 = extractelement <3 x float> %141, i64 1
  %144 = fadd fast float %142, %143
  %145 = extractelement <3 x float> %141, i64 2
  %146 = fmul fast float %144, %145
  %147 = tail call fast float @air.fast_fract.f32(float %146) #6
  %148 = extractelement <2 x float> %84, i64 0
  %149 = tail call fast float @air.mix.f32(float %99, float %115, float %148) #6
  %150 = tail call fast float @air.mix.f32(float %131, float %147, float %148) #6
  %151 = extractelement <2 x float> %84, i64 1
  %152 = tail call fast float @air.mix.f32(float %149, float %150, float %151) #6
  %153 = fmul fast float %152, 3.000000e-01
  %154 = fadd fast float %153, %76
  %155 = fmul fast <2 x float> %0, splat (float 4.010000e+00)
  %156 = fadd fast <2 x float> %155, splat (float f0xC1066666)
  %157 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %156) #6
  %158 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %156, i32 0) #9
  %159 = fmul fast <2 x float> %158, %158
  %160 = fmul fast <2 x float> %158, splat (float 2.000000e+00)
  %161 = fsub fast <2 x float> splat (float 3.000000e+00), %160
  %162 = fmul fast <2 x float> %159, %161
  %163 = shufflevector <2 x float> %157, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %164 = fmul fast <3 x float> %163, splat (float 1.031000e-01)
  %165 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %164, i32 0) #9
  %166 = fadd fast <3 x float> %165, splat (float 3.333000e+01)
  %167 = shufflevector <3 x float> %166, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %168 = tail call fast float @air.dot.v3f32(<3 x float> %165, <3 x float> %167) #6
  %169 = insertelement <3 x float> poison, float %168, i64 0
  %170 = shufflevector <3 x float> %169, <3 x float> poison, <3 x i32> zeroinitializer
  %171 = fadd fast <3 x float> %170, %165
  %172 = extractelement <3 x float> %171, i64 0
  %173 = extractelement <3 x float> %171, i64 1
  %174 = fadd fast float %172, %173
  %175 = extractelement <3 x float> %171, i64 2
  %176 = fmul fast float %174, %175
  %177 = tail call fast float @air.fast_fract.f32(float %176) #6
  %178 = fadd fast <2 x float> %157, <float 1.000000e+00, float 0.000000e+00>
  %179 = shufflevector <2 x float> %178, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %180 = fmul fast <3 x float> %179, splat (float 1.031000e-01)
  %181 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %180, i32 0) #9
  %182 = fadd fast <3 x float> %181, splat (float 3.333000e+01)
  %183 = shufflevector <3 x float> %182, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %184 = tail call fast float @air.dot.v3f32(<3 x float> %181, <3 x float> %183) #6
  %185 = insertelement <3 x float> poison, float %184, i64 0
  %186 = shufflevector <3 x float> %185, <3 x float> poison, <3 x i32> zeroinitializer
  %187 = fadd fast <3 x float> %186, %181
  %188 = extractelement <3 x float> %187, i64 0
  %189 = extractelement <3 x float> %187, i64 1
  %190 = fadd fast float %188, %189
  %191 = extractelement <3 x float> %187, i64 2
  %192 = fmul fast float %190, %191
  %193 = tail call fast float @air.fast_fract.f32(float %192) #6
  %194 = fadd fast <2 x float> %157, <float 0.000000e+00, float 1.000000e+00>
  %195 = shufflevector <2 x float> %194, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %196 = fmul fast <3 x float> %195, splat (float 1.031000e-01)
  %197 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %196, i32 0) #9
  %198 = fadd fast <3 x float> %197, splat (float 3.333000e+01)
  %199 = shufflevector <3 x float> %198, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %200 = tail call fast float @air.dot.v3f32(<3 x float> %197, <3 x float> %199) #6
  %201 = insertelement <3 x float> poison, float %200, i64 0
  %202 = shufflevector <3 x float> %201, <3 x float> poison, <3 x i32> zeroinitializer
  %203 = fadd fast <3 x float> %202, %197
  %204 = extractelement <3 x float> %203, i64 0
  %205 = extractelement <3 x float> %203, i64 1
  %206 = fadd fast float %204, %205
  %207 = extractelement <3 x float> %203, i64 2
  %208 = fmul fast float %206, %207
  %209 = tail call fast float @air.fast_fract.f32(float %208) #6
  %210 = fadd fast <2 x float> %157, splat (float 1.000000e+00)
  %211 = shufflevector <2 x float> %210, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %212 = fmul fast <3 x float> %211, splat (float 1.031000e-01)
  %213 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %212, i32 0) #9
  %214 = fadd fast <3 x float> %213, splat (float 3.333000e+01)
  %215 = shufflevector <3 x float> %214, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %216 = tail call fast float @air.dot.v3f32(<3 x float> %213, <3 x float> %215) #6
  %217 = insertelement <3 x float> poison, float %216, i64 0
  %218 = shufflevector <3 x float> %217, <3 x float> poison, <3 x i32> zeroinitializer
  %219 = fadd fast <3 x float> %218, %213
  %220 = extractelement <3 x float> %219, i64 0
  %221 = extractelement <3 x float> %219, i64 1
  %222 = fadd fast float %220, %221
  %223 = extractelement <3 x float> %219, i64 2
  %224 = fmul fast float %222, %223
  %225 = tail call fast float @air.fast_fract.f32(float %224) #6
  %226 = extractelement <2 x float> %162, i64 0
  %227 = tail call fast float @air.mix.f32(float %177, float %193, float %226) #6
  %228 = tail call fast float @air.mix.f32(float %209, float %225, float %226) #6
  %229 = extractelement <2 x float> %162, i64 1
  %230 = tail call fast float @air.mix.f32(float %227, float %228, float %229) #6
  %231 = fmul fast float %230, 1.500000e-01
  %232 = fadd fast float %154, %231
  ret float %232
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #2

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
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #2

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_ZL13avj_pulse_webDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %0, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) %1) unnamed_addr #1 {
  %3 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 1
  %4 = load <2 x float>, ptr addrspace(2) %3, align 8, !tbaa !31
  %5 = fmul fast <2 x float> %0, splat (float 2.000000e+00)
  %6 = fadd fast <2 x float> %5, splat (float -1.000000e+00)
  %7 = extractelement <2 x float> %4, i64 0
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #6
  %9 = extractelement <2 x float> %4, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e+00) #6
  %11 = extractelement <2 x float> %6, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %6, float %13, i64 0
  %15 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 6
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !34
  %17 = tail call fast float @air.mix.f32(float 3.000000e+00, float 1.000000e+01, float %16) #6
  %18 = insertelement <2 x float> poison, float %17, i64 0
  %19 = shufflevector <2 x float> %18, <2 x float> poison, <2 x i32> zeroinitializer
  %20 = fmul fast <2 x float> %19, %14
  %21 = extractelement <2 x float> %6, i64 1
  %22 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 7
  %23 = load float, ptr addrspace(2) %22, align 4, !tbaa !35
  %24 = tail call fast float @air.mix.f32(float 1.000000e+00, float 5.000000e+00, float %23) #6
  %25 = fmul fast float %24, %21
  %26 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 0
  %27 = load float, ptr addrspace(2) %26, align 8, !tbaa !32
  %28 = fmul fast float %27, 6.500000e-01
  %29 = fadd fast float %28, %25
  %30 = tail call fast float @air.fast_sin.f32(float %29) #6
  %31 = insertelement <2 x float> undef, float %30, i64 0
  %32 = fmul fast float %24, %13
  %33 = fmul fast float %27, 5.500000e-01
  %34 = fsub fast float %32, %33
  %35 = tail call fast float @air.fast_cos.f32(float %34) #6
  %36 = insertelement <2 x float> %31, float %35, i64 1
  %37 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 8
  %38 = load float, ptr addrspace(2) %37, align 8, !tbaa !33
  %39 = insertelement <2 x float> poison, float %38, i64 0
  %40 = shufflevector <2 x float> %39, <2 x float> poison, <2 x i32> zeroinitializer
  %41 = fmul fast <2 x float> %40, %36
  %42 = fadd fast <2 x float> %41, %20
  %43 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %42, i32 0) #9
  %44 = fadd fast <2 x float> %43, splat (float -5.000000e-01)
  %45 = extractelement <2 x float> %44, i64 0
  %46 = fsub fast float 1.000000e+00, %23
  %47 = tail call fast float @air.mix.f32(float 3.500000e-02, float 1.400000e-01, float %46) #6
  %48 = fmul fast float %47, 5.500000e-01
  %49 = tail call fast float @air.fast_fabs.f32(float %45) #6
  %50 = fsub fast float %49, %48
  %51 = fmul fast float %47, 4.500000e-01
  %52 = fdiv fast float %50, %51
  %53 = tail call fast float @air.fast_clamp.f32(float %52, float 0.000000e+00, float 1.000000e+00) #6
  %54 = fmul fast float %53, %53
  %55 = fmul fast float %53, 2.000000e+00
  %56 = fsub fast float 3.000000e+00, %55
  %57 = fmul fast float %54, %56
  %58 = fsub fast float 1.000000e+00, %57
  %59 = extractelement <2 x float> %44, i64 1
  %60 = tail call fast float @air.fast_fabs.f32(float %59) #6
  %61 = fsub fast float %60, %48
  %62 = fdiv fast float %61, %51
  %63 = tail call fast float @air.fast_clamp.f32(float %62, float 0.000000e+00, float 1.000000e+00) #6
  %64 = fmul fast float %63, %63
  %65 = fmul fast float %63, 2.000000e+00
  %66 = fsub fast float 3.000000e+00, %65
  %67 = fmul fast float %64, %66
  %68 = fsub fast float 1.000000e+00, %67
  %69 = tail call fast float @air.fast_fmax.f32(float %58, float %68) #6
  %70 = fadd fast float %45, %59
  %71 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 9
  %72 = load float, ptr addrspace(2) %71, align 4, !tbaa !36
  %73 = fsub fast float 1.000000e+00, %72
  %74 = tail call fast float @air.mix.f32(float 4.000000e-02, float 1.300000e-01, float %73) #6
  %75 = fmul fast float %74, 5.500000e-01
  %76 = tail call fast float @air.fast_fabs.f32(float %70) #6
  %77 = fsub fast float %76, %75
  %78 = fmul fast float %74, 4.500000e-01
  %79 = fdiv fast float %77, %78
  %80 = tail call fast float @air.fast_clamp.f32(float %79, float 0.000000e+00, float 1.000000e+00) #6
  %81 = fmul fast float %80, %80
  %82 = fmul fast float %80, 2.000000e+00
  %83 = fsub fast float 3.000000e+00, %82
  %84 = fmul fast float %81, %83
  %85 = fsub fast float 1.000000e+00, %84
  %86 = extractelement <2 x float> %42, i64 0
  %87 = extractelement <2 x float> %42, i64 1
  %88 = fadd fast float %86, %87
  %89 = tail call fast float @air.mix.f32(float 6.000000e-01, float 2.400000e+00, float %72) #6
  %90 = fmul fast float %89, %88
  %91 = fmul fast float %27, 1.800000e+00
  %92 = fsub fast float %90, %91
  %93 = tail call fast float @air.fast_sin.f32(float %92) #6
  %94 = fmul fast float %93, 5.000000e-01
  %95 = fadd fast float %94, 5.000000e-01
  %96 = fmul fast float %95, 4.200000e-01
  %97 = fadd fast float %96, 6.600000e-01
  %98 = fmul fast float %97, %69
  %99 = fmul fast float %72, 4.500000e-01
  %100 = fmul fast float %99, %85
  %101 = fadd fast float %98, %100
  %102 = tail call fast float @air.fast_clamp.f32(float %101, float 0.000000e+00, float 1.000000e+00) #6
  %103 = fmul fast float %95, 2.400000e-01
  %104 = fmul fast float %86, 2.500000e-02
  %105 = fadd fast float %103, %104
  %106 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %105, float noundef %102, ptr addrspace(2) noundef align 8 dereferenceable(48) %1) #10
  %107 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %106, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %108 = fmul fast float %102, f0x3F666666
  %109 = fadd fast float %108, 2.000000e-01
  %110 = tail call fast float @air.fast_clamp.f32(float %109, float 0.000000e+00, float 1.000000e+00) #6
  %111 = shufflevector <3 x float> %107, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %112 = insertelement <4 x float> %111, float %110, i64 3
  ret <4 x float> %112
}

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_ZL15avj_pulse_veinsDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %0, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) %1) unnamed_addr #1 {
  %3 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 1
  %4 = load <2 x float>, ptr addrspace(2) %3, align 8, !tbaa !31
  %5 = fmul fast <2 x float> %0, splat (float 2.000000e+00)
  %6 = fadd fast <2 x float> %5, splat (float -1.000000e+00)
  %7 = extractelement <2 x float> %4, i64 0
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #6
  %9 = extractelement <2 x float> %4, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e+00) #6
  %11 = extractelement <2 x float> %6, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %6, float %13, i64 0
  %15 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 6
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !34
  %17 = tail call fast float @air.mix.f32(float 3.000000e+00, float 1.300000e+01, float %16) #6
  %18 = fmul fast <2 x float> %14, splat (float 1.700000e+00)
  %19 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 0
  %20 = load float, ptr addrspace(2) %19, align 8, !tbaa !32
  %21 = fmul fast float %20, 1.000000e-01
  %22 = insertelement <2 x float> poison, float %21, i64 0
  %23 = shufflevector <2 x float> %22, <2 x float> poison, <2 x i32> zeroinitializer
  %24 = fadd fast <2 x float> %23, %18
  %25 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %24) #6
  %26 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %24, i32 0) #9
  %27 = fmul fast <2 x float> %26, %26
  %28 = fmul fast <2 x float> %26, splat (float 2.000000e+00)
  %29 = fsub fast <2 x float> splat (float 3.000000e+00), %28
  %30 = fmul fast <2 x float> %27, %29
  %31 = shufflevector <2 x float> %25, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %32 = fmul fast <3 x float> %31, splat (float 1.031000e-01)
  %33 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %32, i32 0) #9
  %34 = fadd fast <3 x float> %33, splat (float 3.333000e+01)
  %35 = shufflevector <3 x float> %34, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %36 = tail call fast float @air.dot.v3f32(<3 x float> %33, <3 x float> %35) #6
  %37 = insertelement <3 x float> poison, float %36, i64 0
  %38 = shufflevector <3 x float> %37, <3 x float> poison, <3 x i32> zeroinitializer
  %39 = fadd fast <3 x float> %38, %33
  %40 = extractelement <3 x float> %39, i64 0
  %41 = extractelement <3 x float> %39, i64 1
  %42 = fadd fast float %40, %41
  %43 = extractelement <3 x float> %39, i64 2
  %44 = fmul fast float %42, %43
  %45 = tail call fast float @air.fast_fract.f32(float %44) #6
  %46 = fadd fast <2 x float> %25, <float 1.000000e+00, float 0.000000e+00>
  %47 = shufflevector <2 x float> %46, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %48 = fmul fast <3 x float> %47, splat (float 1.031000e-01)
  %49 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %48, i32 0) #9
  %50 = fadd fast <3 x float> %49, splat (float 3.333000e+01)
  %51 = shufflevector <3 x float> %50, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %52 = tail call fast float @air.dot.v3f32(<3 x float> %49, <3 x float> %51) #6
  %53 = insertelement <3 x float> poison, float %52, i64 0
  %54 = shufflevector <3 x float> %53, <3 x float> poison, <3 x i32> zeroinitializer
  %55 = fadd fast <3 x float> %54, %49
  %56 = extractelement <3 x float> %55, i64 0
  %57 = extractelement <3 x float> %55, i64 1
  %58 = fadd fast float %56, %57
  %59 = extractelement <3 x float> %55, i64 2
  %60 = fmul fast float %58, %59
  %61 = tail call fast float @air.fast_fract.f32(float %60) #6
  %62 = fadd fast <2 x float> %25, <float 0.000000e+00, float 1.000000e+00>
  %63 = shufflevector <2 x float> %62, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %64 = fmul fast <3 x float> %63, splat (float 1.031000e-01)
  %65 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %64, i32 0) #9
  %66 = fadd fast <3 x float> %65, splat (float 3.333000e+01)
  %67 = shufflevector <3 x float> %66, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %68 = tail call fast float @air.dot.v3f32(<3 x float> %65, <3 x float> %67) #6
  %69 = insertelement <3 x float> poison, float %68, i64 0
  %70 = shufflevector <3 x float> %69, <3 x float> poison, <3 x i32> zeroinitializer
  %71 = fadd fast <3 x float> %70, %65
  %72 = extractelement <3 x float> %71, i64 0
  %73 = extractelement <3 x float> %71, i64 1
  %74 = fadd fast float %72, %73
  %75 = extractelement <3 x float> %71, i64 2
  %76 = fmul fast float %74, %75
  %77 = tail call fast float @air.fast_fract.f32(float %76) #6
  %78 = fadd fast <2 x float> %25, splat (float 1.000000e+00)
  %79 = shufflevector <2 x float> %78, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %80 = fmul fast <3 x float> %79, splat (float 1.031000e-01)
  %81 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %80, i32 0) #9
  %82 = fadd fast <3 x float> %81, splat (float 3.333000e+01)
  %83 = shufflevector <3 x float> %82, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %84 = tail call fast float @air.dot.v3f32(<3 x float> %81, <3 x float> %83) #6
  %85 = insertelement <3 x float> poison, float %84, i64 0
  %86 = shufflevector <3 x float> %85, <3 x float> poison, <3 x i32> zeroinitializer
  %87 = fadd fast <3 x float> %86, %81
  %88 = extractelement <3 x float> %87, i64 0
  %89 = extractelement <3 x float> %87, i64 1
  %90 = fadd fast float %88, %89
  %91 = extractelement <3 x float> %87, i64 2
  %92 = fmul fast float %90, %91
  %93 = tail call fast float @air.fast_fract.f32(float %92) #6
  %94 = extractelement <2 x float> %30, i64 0
  %95 = tail call fast float @air.mix.f32(float %45, float %61, float %94) #6
  %96 = tail call fast float @air.mix.f32(float %77, float %93, float %94) #6
  %97 = extractelement <2 x float> %30, i64 1
  %98 = tail call fast float @air.mix.f32(float %95, float %96, float %97) #6
  %99 = insertelement <2 x float> undef, float %98, i64 0
  %100 = fmul fast <2 x float> %14, splat (float 1.900000e+00)
  %101 = shufflevector <2 x float> %100, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %102 = fmul fast float %20, 8.000000e-02
  %103 = insertelement <2 x float> poison, float %102, i64 0
  %104 = shufflevector <2 x float> %103, <2 x float> poison, <2 x i32> zeroinitializer
  %105 = fsub fast <2 x float> %101, %104
  %106 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %105) #6
  %107 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %105, i32 0) #9
  %108 = fmul fast <2 x float> %107, %107
  %109 = fmul fast <2 x float> %107, splat (float 2.000000e+00)
  %110 = fsub fast <2 x float> splat (float 3.000000e+00), %109
  %111 = fmul fast <2 x float> %108, %110
  %112 = shufflevector <2 x float> %106, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %113 = fmul fast <3 x float> %112, splat (float 1.031000e-01)
  %114 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %113, i32 0) #9
  %115 = fadd fast <3 x float> %114, splat (float 3.333000e+01)
  %116 = shufflevector <3 x float> %115, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %117 = tail call fast float @air.dot.v3f32(<3 x float> %114, <3 x float> %116) #6
  %118 = insertelement <3 x float> poison, float %117, i64 0
  %119 = shufflevector <3 x float> %118, <3 x float> poison, <3 x i32> zeroinitializer
  %120 = fadd fast <3 x float> %119, %114
  %121 = extractelement <3 x float> %120, i64 0
  %122 = extractelement <3 x float> %120, i64 1
  %123 = fadd fast float %121, %122
  %124 = extractelement <3 x float> %120, i64 2
  %125 = fmul fast float %123, %124
  %126 = tail call fast float @air.fast_fract.f32(float %125) #6
  %127 = fadd fast <2 x float> %106, <float 1.000000e+00, float 0.000000e+00>
  %128 = shufflevector <2 x float> %127, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %129 = fmul fast <3 x float> %128, splat (float 1.031000e-01)
  %130 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %129, i32 0) #9
  %131 = fadd fast <3 x float> %130, splat (float 3.333000e+01)
  %132 = shufflevector <3 x float> %131, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %133 = tail call fast float @air.dot.v3f32(<3 x float> %130, <3 x float> %132) #6
  %134 = insertelement <3 x float> poison, float %133, i64 0
  %135 = shufflevector <3 x float> %134, <3 x float> poison, <3 x i32> zeroinitializer
  %136 = fadd fast <3 x float> %135, %130
  %137 = extractelement <3 x float> %136, i64 0
  %138 = extractelement <3 x float> %136, i64 1
  %139 = fadd fast float %137, %138
  %140 = extractelement <3 x float> %136, i64 2
  %141 = fmul fast float %139, %140
  %142 = tail call fast float @air.fast_fract.f32(float %141) #6
  %143 = fadd fast <2 x float> %106, <float 0.000000e+00, float 1.000000e+00>
  %144 = shufflevector <2 x float> %143, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %145 = fmul fast <3 x float> %144, splat (float 1.031000e-01)
  %146 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %145, i32 0) #9
  %147 = fadd fast <3 x float> %146, splat (float 3.333000e+01)
  %148 = shufflevector <3 x float> %147, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %149 = tail call fast float @air.dot.v3f32(<3 x float> %146, <3 x float> %148) #6
  %150 = insertelement <3 x float> poison, float %149, i64 0
  %151 = shufflevector <3 x float> %150, <3 x float> poison, <3 x i32> zeroinitializer
  %152 = fadd fast <3 x float> %151, %146
  %153 = extractelement <3 x float> %152, i64 0
  %154 = extractelement <3 x float> %152, i64 1
  %155 = fadd fast float %153, %154
  %156 = extractelement <3 x float> %152, i64 2
  %157 = fmul fast float %155, %156
  %158 = tail call fast float @air.fast_fract.f32(float %157) #6
  %159 = fadd fast <2 x float> %106, splat (float 1.000000e+00)
  %160 = shufflevector <2 x float> %159, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %161 = fmul fast <3 x float> %160, splat (float 1.031000e-01)
  %162 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %161, i32 0) #9
  %163 = fadd fast <3 x float> %162, splat (float 3.333000e+01)
  %164 = shufflevector <3 x float> %163, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %165 = tail call fast float @air.dot.v3f32(<3 x float> %162, <3 x float> %164) #6
  %166 = insertelement <3 x float> poison, float %165, i64 0
  %167 = shufflevector <3 x float> %166, <3 x float> poison, <3 x i32> zeroinitializer
  %168 = fadd fast <3 x float> %167, %162
  %169 = extractelement <3 x float> %168, i64 0
  %170 = extractelement <3 x float> %168, i64 1
  %171 = fadd fast float %169, %170
  %172 = extractelement <3 x float> %168, i64 2
  %173 = fmul fast float %171, %172
  %174 = tail call fast float @air.fast_fract.f32(float %173) #6
  %175 = extractelement <2 x float> %111, i64 0
  %176 = tail call fast float @air.mix.f32(float %126, float %142, float %175) #6
  %177 = tail call fast float @air.mix.f32(float %158, float %174, float %175) #6
  %178 = extractelement <2 x float> %111, i64 1
  %179 = tail call fast float @air.mix.f32(float %176, float %177, float %178) #6
  %180 = insertelement <2 x float> %99, float %179, i64 1
  %181 = fadd fast <2 x float> %180, splat (float -5.000000e-01)
  %182 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 8
  %183 = load float, ptr addrspace(2) %182, align 8, !tbaa !33
  %184 = insertelement <2 x float> poison, float %183, i64 0
  %185 = shufflevector <2 x float> %184, <2 x float> poison, <2 x i32> zeroinitializer
  %186 = fmul fast <2 x float> %181, splat (float 6.200000e-01)
  %187 = fmul fast <2 x float> %186, %185
  %188 = fadd fast <2 x float> %187, %14
  %189 = extractelement <2 x float> %188, i64 0
  %190 = fmul fast float %189, %17
  %191 = extractelement <2 x float> %188, i64 1
  %192 = fmul fast float %191, %17
  %193 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 7
  %194 = load float, ptr addrspace(2) %193, align 4, !tbaa !35
  %195 = fmul fast float %192, %194
  %196 = fmul fast float %20, 1.600000e+00
  %197 = fadd fast float %190, %196
  %198 = fadd fast float %197, %195
  %199 = tail call fast float @air.fast_sin.f32(float %198) #6
  %200 = tail call fast float @air.mix.f32(float f0x3F333333, float 1.900000e+00, float %194) #6
  %201 = fmul fast float %192, %200
  %202 = fmul fast float %20, -1.080000e+00
  %203 = fmul fast float %190, -4.200000e-01
  %204 = fadd fast float %203, %202
  %205 = fadd fast float %204, %201
  %206 = tail call fast float @air.fast_sin.f32(float %205) #6
  %207 = tail call fast float @air.mix.f32(float 1.900000e-01, float 4.000000e-02, float %194) #6
  %208 = fadd fast float %206, %199
  %209 = tail call fast float @air.fast_fabs.f32(float %208) #6
  %210 = fadd fast float %209, -2.000000e-02
  %211 = fadd fast float %207, -2.000000e-02
  %212 = fdiv fast float %210, %211
  %213 = tail call fast float @air.fast_clamp.f32(float %212, float 0.000000e+00, float 1.000000e+00) #6
  %214 = fmul fast float %213, %213
  %215 = fmul fast float %213, 2.000000e+00
  %216 = fsub fast float 3.000000e+00, %215
  %217 = fmul fast float %214, %216
  %218 = fsub fast float 1.000000e+00, %217
  %219 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 9
  %220 = load float, ptr addrspace(2) %219, align 4, !tbaa !36
  %221 = tail call fast float @air.mix.f32(float 4.200000e-01, float 1.600000e-01, float %220) #6
  %222 = fadd fast float %189, %191
  %223 = tail call fast float @air.mix.f32(float 2.000000e+00, float 8.000000e+00, float %220) #6
  %224 = fmul fast float %223, %222
  %225 = fmul fast float %20, f0x3F666666
  %226 = fsub fast float %224, %225
  %227 = tail call fast float @air.fast_fract.f32(float %226) #6
  %228 = fadd fast float %227, -5.000000e-01
  %229 = tail call fast float @air.fast_fabs.f32(float %228) #6
  %230 = fadd fast float %229, -1.000000e-01
  %231 = fadd fast float %221, -1.000000e-01
  %232 = fdiv fast float %230, %231
  %233 = tail call fast float @air.fast_clamp.f32(float %232, float 0.000000e+00, float 1.000000e+00) #6
  %234 = fmul fast float %233, %233
  %235 = fmul fast float %233, 2.000000e+00
  %236 = fsub fast float 3.000000e+00, %235
  %237 = fmul fast float %234, %236
  %238 = fsub fast float 1.000000e+00, %237
  %239 = fmul fast float %220, 3.000000e-01
  %240 = fadd fast float %239, 4.400000e-01
  %241 = fmul fast float %240, %238
  %242 = fadd fast float %241, 7.600000e-01
  %243 = fmul fast float %242, %218
  %244 = tail call fast float @air.fast_clamp.f32(float %243, float 0.000000e+00, float 1.000000e+00) #6
  %245 = fmul fast float %218, 1.600000e-01
  %246 = fmul fast float %238, 1.700000e-01
  %247 = fmul fast float %199, 2.500000e-02
  %248 = fadd fast float %245, %247
  %249 = fadd fast float %248, %246
  %250 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %249, float noundef %244, ptr addrspace(2) noundef align 8 dereferenceable(48) %1) #10
  %251 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %250, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %252 = fmul fast float %244, f0x3F666666
  %253 = fadd fast float %252, 2.000000e-01
  %254 = tail call fast float @air.fast_clamp.f32(float %253, float 0.000000e+00, float 1.000000e+00) #6
  %255 = shufflevector <3 x float> %251, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %256 = insertelement <4 x float> %255, float %254, i64 3
  ret <4 x float> %256
}

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc <4 x float> @_ZL14avj_ink_vortexDv2_fRU11MTLconstantK18AbstractVJUniforms(<2 x float> noundef %0, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) %1) unnamed_addr #1 {
  %3 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 1
  %4 = load <2 x float>, ptr addrspace(2) %3, align 8, !tbaa !31
  %5 = fmul fast <2 x float> %0, splat (float 2.000000e+00)
  %6 = fadd fast <2 x float> %5, splat (float -1.000000e+00)
  %7 = extractelement <2 x float> %4, i64 0
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e+00) #6
  %9 = extractelement <2 x float> %4, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e+00) #6
  %11 = extractelement <2 x float> %6, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %6, float %13, i64 0
  %15 = fmul fast <2 x float> %14, splat (float 7.200000e-01)
  %16 = tail call fast float @air.dot.v2f32(<2 x float> %15, <2 x float> %15) #6
  %17 = tail call fast float @air.fast_sqrt.f32(float %16) #6
  %18 = fadd fast float %17, 1.000000e-03
  %19 = extractelement <2 x float> %15, i64 1
  %20 = extractelement <2 x float> %15, i64 0
  %21 = tail call fast float @air.fast_atan2.f32(float %19, float %20) #6
  %22 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 6
  %23 = load float, ptr addrspace(2) %22, align 8, !tbaa !34
  %24 = fmul fast float %23, 8.000000e+00
  %25 = fadd fast float %24, 5.000000e-01
  %26 = tail call fast float @air.fast_floor.f32(float %25) #6
  %27 = fadd fast float %26, 2.000000e+00
  %28 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 7
  %29 = load float, ptr addrspace(2) %28, align 4, !tbaa !35
  %30 = tail call fast float @air.mix.f32(float 3.000000e+00, float 1.400000e+01, float %29) #6
  %31 = fmul fast float %30, %18
  %32 = fadd fast float %31, %21
  %33 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 0
  %34 = load float, ptr addrspace(2) %33, align 8, !tbaa !32
  %35 = fmul fast float %34, -1.050000e+00
  %36 = fadd fast float %32, %35
  %37 = tail call fast float @air.fast_cos.f32(float %36) #6
  %38 = insertelement <2 x float> undef, float %37, i64 0
  %39 = tail call fast float @air.fast_sin.f32(float %36) #6
  %40 = insertelement <2 x float> %38, float %39, i64 1
  %41 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 9
  %42 = load float, ptr addrspace(2) %41, align 4, !tbaa !36
  %43 = tail call fast float @air.mix.f32(float 1.800000e+00, float f0x40C66666, float %42) #6
  %44 = insertelement <2 x float> poison, float %43, i64 0
  %45 = shufflevector <2 x float> %44, <2 x float> poison, <2 x i32> zeroinitializer
  %46 = fmul fast <2 x float> %45, %40
  %47 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %1, i64 0, i32 8
  %48 = load float, ptr addrspace(2) %47, align 8, !tbaa !33
  %49 = fmul fast float %48, 2.500000e+00
  %50 = fadd fast float %49, 1.500000e+00
  %51 = fmul fast float %50, %18
  %52 = insertelement <2 x float> poison, float %51, i64 0
  %53 = shufflevector <2 x float> %52, <2 x float> poison, <2 x i32> zeroinitializer
  %54 = fmul fast float %34, 1.100000e-01
  %55 = insertelement <2 x float> poison, float %54, i64 0
  %56 = shufflevector <2 x float> %55, <2 x float> poison, <2 x i32> zeroinitializer
  %57 = fadd fast <2 x float> %46, %56
  %58 = fadd fast <2 x float> %57, %53
  %59 = tail call fast fastcc float @_ZL8avj_fbm3Dv2_f(<2 x float> noundef %58) #10
  %60 = fmul fast float %36, %27
  %61 = tail call fast float @air.fast_cos.f32(float %60) #6
  %62 = fmul fast float %61, 5.000000e-01
  %63 = fadd fast float %62, 5.000000e-01
  %64 = tail call fast float @air.mix.f32(float 1.200000e-01, float 4.400000e-01, float %48) #6
  %65 = fmul fast float %63, %64
  %66 = fadd fast float %59, -3.200000e-01
  %67 = fadd fast float %66, %65
  %68 = fmul fast float %67, f0x40055555
  %69 = tail call fast float @air.fast_clamp.f32(float %68, float 0.000000e+00, float 1.000000e+00) #6
  %70 = fmul fast float %69, 2.000000e+00
  %71 = fsub fast float 3.000000e+00, %70
  %72 = tail call fast float @air.mix.f32(float 2.400000e-01, float 6.000000e-02, float %42) #6
  %73 = tail call fast float @air.fast_fabs.f32(float %62) #6
  %74 = fadd fast float %73, -5.000000e-02
  %75 = fadd fast float %72, -5.000000e-02
  %76 = fdiv fast float %74, %75
  %77 = tail call fast float @air.fast_clamp.f32(float %76, float 0.000000e+00, float 1.000000e+00) #6
  %78 = fmul fast float %77, %77
  %79 = fmul fast float %77, 2.000000e+00
  %80 = fsub fast float 3.000000e+00, %79
  %81 = fmul fast float %78, %80
  %82 = fsub fast float 1.000000e+00, %81
  %83 = fadd fast float %17, f0xBF93126E
  %84 = fmul fast float %83, f0x3F555556
  %85 = tail call fast float @air.fast_clamp.f32(float %84, float 0.000000e+00, float 1.000000e+00) #6
  %86 = fmul fast float %85, %85
  %87 = fmul fast float %85, 2.000000e+00
  %88 = fsub fast float 3.000000e+00, %87
  %89 = fmul fast float %86, %88
  %90 = fsub fast float 1.000000e+00, %89
  %91 = fmul fast float %69, %69
  %92 = fmul fast float %91, 7.800000e-01
  %93 = fmul fast float %92, %71
  %94 = fmul fast float %82, 4.200000e-01
  %95 = fadd fast float %94, %93
  %96 = fmul fast float %95, %90
  %97 = tail call fast float @air.fast_clamp.f32(float %96, float 0.000000e+00, float 1.000000e+00) #6
  %98 = fmul fast float %59, 3.600000e-01
  %99 = fmul fast float %63, 1.800000e-01
  %100 = fmul fast float %18, 5.500000e-02
  %101 = fadd fast float %98, %100
  %102 = fadd fast float %101, %99
  %103 = tail call fast fastcc <3 x float> @_ZL11avj_paletteffRU11MTLconstantK18AbstractVJUniforms(float noundef %102, float noundef %97, ptr addrspace(2) noundef align 8 dereferenceable(48) %1) #10
  %104 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %103, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %105 = fmul fast float %97, f0x3F666666
  %106 = fadd fast float %105, 2.000000e-01
  %107 = tail call fast float @air.fast_clamp.f32(float %106, float 0.000000e+00, float 1.000000e+00) #6
  %108 = shufflevector <3 x float> %104, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %109 = insertelement <4 x float> %108, float %107, i64 3
  ret <4 x float> %109
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_sin.v2f32(<2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #3 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #4 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind willreturn memory(none) }
attributes #7 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #8 = { convergent nobuiltin nounwind "no-builtins" }
attributes #9 = { nounwind }
attributes #10 = { convergent nobuiltin "no-builtins" }
attributes #11 = { nounwind memory(none) }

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
!15 = !{ptr @avj_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"AbstractVJUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"effect", i32 20, i32 4, i32 0, !"float", !"color", i32 24, i32 4, i32 0, !"float", !"rainbow", i32 28, i32 4, i32 0, !"float", !"motion", i32 32, i32 4, i32 0, !"float", !"density", i32 36, i32 4, i32 0, !"float", !"shape", i32 40, i32 4, i32 0, !"float", !"warp", i32 44, i32 4, i32 0, !"float", !"detail"}
!23 = !{!24, !25, i64 16}
!24 = !{!"_ZTS18AbstractVJUniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36, !25, i64 40, !25, i64 44}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(avj_fragment)"}
!31 = !{!26, !26, i64 0}
!32 = !{!24, !25, i64 0}
!33 = !{!24, !25, i64 40}
!34 = !{!24, !25, i64 32}
!35 = !{!24, !25, i64 36}
!36 = !{!24, !25, i64 44}
!37 = distinct !{!37, !38}
!38 = !{!"llvm.loop.mustprogress"}
!39 = distinct !{!39, !38}
!40 = distinct !{!40, !38}
!41 = distinct !{!41, !38}
!42 = !{!24, !25, i64 24}
!43 = !{!24, !25, i64 20}
!44 = distinct !{!44, !38}
