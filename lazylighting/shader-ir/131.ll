; ModuleID = 'air/131.bc'
source_filename = "ps_pie_shape_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BJ_Uniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @ps_pie_shape_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = fdiv fast <2 x float> splat (float 1.000000e+00), %6
  %8 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %9 = fmul fast <2 x float> %8, splat (float 2.000000e+00)
  %10 = extractelement <2 x float> %7, i64 0
  %11 = extractelement <2 x float> %7, i64 1
  %12 = tail call fast float @air.fast_fmin.f32(float %10, float %11) #4
  %13 = fmul fast float %12, 3.500000e+00
  %14 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !29, !alias.scope !26
  %16 = tail call fast float @air.fast_clamp.f32(float %15, float 0.000000e+00, float 1.000000e+00) #4
  %17 = fmul fast float %16, f0x40C90FDB
  %18 = tail call fast float @air.fast_sin.f32(float %17) #4
  %19 = tail call fast float @air.fast_cos.f32(float %17) #4
  %20 = extractelement <2 x float> %9, i64 0
  %21 = fmul fast float %19, %20
  %22 = extractelement <2 x float> %9, i64 1
  %23 = fmul fast float %18, %22
  %24 = fsub fast float %21, %23
  %25 = fmul fast float %18, %20
  %26 = fmul fast float %19, %22
  %27 = fadd fast float %26, %25
  %28 = extractelement <2 x float> %6, i64 0
  %29 = extractelement <2 x float> %6, i64 1
  %30 = fmul fast float %28, %20
  %31 = fdiv fast float %30, %29
  %32 = fmul fast float %19, %31
  %33 = fsub fast float %32, %23
  %34 = insertelement <2 x float> undef, float %33, i64 0
  %35 = fmul fast float %18, %31
  %36 = fadd fast float %26, %35
  %37 = insertelement <2 x float> %34, float %36, i64 1
  %38 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 2
  %39 = load float, ptr addrspace(2) %38, align 8, !tbaa !32, !alias.scope !26
  %40 = tail call fast float @air.fast_fmax.f32(float %39, float f0x38D1B717) #4
  %41 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 3
  %42 = load float, ptr addrspace(2) %41, align 4, !tbaa !33, !alias.scope !26
  %43 = tail call fast float @air.fast_fmax.f32(float %42, float f0x3727C5AC) #4
  %44 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 4
  %45 = load float, ptr addrspace(2) %44, align 8, !tbaa !34, !alias.scope !26
  %46 = tail call fast float @air.fast_clamp.f32(float %45, float 0.000000e+00, float 1.000000e+00) #4
  %47 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 5
  %48 = load float, ptr addrspace(2) %47, align 4, !tbaa !35, !alias.scope !26
  %49 = tail call fast float @air.fast_clamp.f32(float %48, float 0.000000e+00, float 1.000000e+00) #4
  %50 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 11
  %51 = load float, ptr addrspace(2) %50, align 4, !tbaa !36, !alias.scope !26
  %52 = tail call fast float @air.fast_clamp.f32(float %51, float 0.000000e+00, float 1.000000e+00) #4
  %53 = tail call fast float @air.dot.v2f32(<2 x float> %37, <2 x float> %37) #4
  %54 = tail call fast float @air.fast_sqrt.f32(float %53) #4
  %55 = fsub fast float %54, %40
  %56 = tail call fast float @air.fast_fabs.f32(float %33) #4
  %57 = tail call fast float @air.fast_fabs.f32(float %36) #4
  %58 = tail call fast float @air.fast_fmax.f32(float %56, float %57) #4
  %59 = fsub fast float %58, %40
  %60 = tail call fast float @air.mix.f32(float %55, float %59, float %52) #4
  %61 = tail call fast float @air.fast_fabs.f32(float %60) #4
  %62 = fsub fast float %61, %43
  %63 = fdiv fast float %62, %13
  %64 = tail call fast float @air.fast_clamp.f32(float %63, float 0.000000e+00, float 1.000000e+00) #4
  %65 = fmul fast float %64, %64
  %66 = fmul fast float %64, 2.000000e+00
  %67 = fsub fast float 3.000000e+00, %66
  %68 = fmul fast float %65, %67
  %69 = fsub fast float 1.000000e+00, %68
  %70 = fdiv fast float %60, %13
  %71 = tail call fast float @air.fast_clamp.f32(float %70, float 0.000000e+00, float 1.000000e+00) #4
  %72 = fmul fast float %71, %71
  %73 = fmul fast float %71, 2.000000e+00
  %74 = fsub fast float 3.000000e+00, %73
  %75 = fmul fast float %72, %74
  %76 = fsub fast float 1.000000e+00, %75
  %77 = tail call fast float @air.mix.f32(float %54, float %58, float %52) #4
  %78 = tail call fast float @air.fast_atan2.f32(float %27, float %24) #4
  %79 = fadd fast float %78, f0x40490FDB
  %80 = fmul fast float %79, f0x3E22F983
  %81 = fadd fast float %80, -2.500000e-01
  %82 = tail call fast float @air.fast_fract.f32(float %81) #4
  %83 = fmul fast float %46, 2.000000e+00
  %84 = fadd fast float %83, -1.000000e+00
  %85 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %84) #4
  %86 = tail call fast float @air.fast_fmin.f32(float 1.000000e+00, float %83) #4
  %87 = fsub fast float %86, %85
  %88 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %87) #4
  %89 = fmul fast float %12, 1.400000e+01
  %90 = fdiv fast float %88, %89
  %91 = tail call fast float @air.fast_clamp.f32(float %90, float 0.000000e+00, float 1.000000e+00) #4
  %92 = fmul fast float %91, %91
  %93 = fmul fast float %91, 2.000000e+00
  %94 = fsub fast float 3.000000e+00, %93
  %95 = fmul fast float %92, %94
  %96 = fmul fast float %12, 2.100000e+01
  %97 = fadd fast float %96, -1.000000e+00
  %98 = fadd fast float %97, %88
  %99 = fdiv fast float %98, %96
  %100 = tail call fast float @air.fast_clamp.f32(float %99, float 0.000000e+00, float 1.000000e+00) #4
  %101 = fmul fast float %100, %100
  %102 = fmul fast float %100, 2.000000e+00
  %103 = fsub fast float 3.000000e+00, %102
  %104 = fmul fast float %101, %103
  %105 = fmul fast float %82, f0x40C90FDB
  %106 = fmul fast float %85, f0x40C90FDB
  %107 = fmul fast float %86, f0x40C90FDB
  %108 = fsub fast float %105, %106
  %109 = fsub fast float %107, %105
  %110 = fmul fast float %12, 4.375000e+00
  %111 = fmul fast float %108, %77
  %112 = fmul fast float %109, %77
  %113 = fdiv fast float %111, %110
  %114 = tail call fast float @air.fast_clamp.f32(float %113, float 0.000000e+00, float 1.000000e+00) #4
  %115 = fmul fast float %114, 2.000000e+00
  %116 = fsub fast float 3.000000e+00, %115
  %117 = fdiv fast float %112, %110
  %118 = tail call fast float @air.fast_clamp.f32(float %117, float 0.000000e+00, float 1.000000e+00) #4
  %119 = fmul fast float %118, 2.000000e+00
  %120 = fsub fast float 3.000000e+00, %119
  %121 = fmul fast float %118, %114
  %122 = fmul fast float %121, %121
  %123 = fmul fast float %122, %116
  %124 = fmul fast float %123, %120
  %125 = tail call fast float @air.mix.f32(float %124, float 1.000000e+00, float %104) #4
  %126 = fmul fast float %49, %40
  %127 = fmul fast float %12, 7.000000e+00
  %128 = fsub fast float %77, %126
  %129 = fdiv fast float %128, %127
  %130 = tail call fast float @air.fast_clamp.f32(float %129, float 0.000000e+00, float 1.000000e+00) #4
  %131 = fmul fast float %130, %130
  %132 = fmul fast float %130, 2.000000e+00
  %133 = fsub fast float 3.000000e+00, %132
  %134 = fmul fast float %131, %133
  %135 = fsub fast float 1.000000e+00, %134
  %136 = fmul fast float %95, %76
  %137 = fmul fast float %136, %125
  %138 = fmul fast float %135, %137
  %139 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %140 = load float, ptr addrspace(2) %139, align 8, !tbaa !37, !alias.scope !26
  %141 = tail call fast float @air.fast_clamp.f32(float %140, float 0.000000e+00, float 1.000000e+00) #4
  %142 = fmul fast float %141, 9.200000e-01
  %143 = tail call fast float @air.fast_fract.f32(float %142) #4
  %144 = insertelement <3 x float> poison, float %143, i64 0
  %145 = shufflevector <3 x float> %144, <3 x float> poison, <3 x i32> zeroinitializer
  %146 = fadd fast <3 x float> %145, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %147 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %146, i32 0) #5
  %148 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %149 = load float, ptr addrspace(2) %148, align 4, !tbaa !38, !alias.scope !26
  %150 = tail call fast float @air.fast_clamp.f32(float %149, float 0.000000e+00, float 1.000000e+00) #4
  %151 = fmul fast float %150, 9.200000e-01
  %152 = tail call fast float @air.fast_fract.f32(float %151) #4
  %153 = insertelement <3 x float> poison, float %152, i64 0
  %154 = shufflevector <3 x float> %153, <3 x float> poison, <3 x i32> zeroinitializer
  %155 = fadd fast <3 x float> %154, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %156 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %155, i32 0) #5
  %157 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %158 = load float, ptr addrspace(2) %157, align 8, !tbaa !39, !alias.scope !26
  %159 = tail call fast float @air.fast_clamp.f32(float %158, float 0.000000e+00, float 1.000000e+00) #4
  %160 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 9
  %161 = load float, ptr addrspace(2) %160, align 4, !tbaa !40, !alias.scope !26
  %162 = tail call fast float @air.fast_clamp.f32(float %161, float 0.000000e+00, float 1.000000e+00) #4
  %163 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 12
  %164 = load float, ptr addrspace(2) %163, align 8, !tbaa !41, !alias.scope !26
  %165 = tail call fast float @air.fast_fmax.f32(float %164, float 0.000000e+00) #4
  %166 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %62) #4
  %167 = fmul fast float %166, -1.800000e+01
  %168 = tail call fast float @air.fast_exp.f32(float %167) #4
  %169 = fmul fast float %168, %165
  %170 = fdiv fast float %49, %89
  %171 = tail call fast float @air.fast_clamp.f32(float %170, float 0.000000e+00, float 1.000000e+00) #4
  %172 = fmul fast float %171, 2.000000e+00
  %173 = fsub fast float 3.000000e+00, %172
  %174 = tail call fast float @air.fast_fabs.f32(float %128) #4
  %175 = fmul fast float %174, -2.200000e+01
  %176 = tail call fast float @air.fast_exp.f32(float %175) #4
  %177 = tail call fast float @air.fast_fabs.f32(float %108) #4
  %178 = fsub fast float f0x40C90FDB, %177
  %179 = tail call fast float @air.fast_fmin.f32(float %177, float %178) #4
  %180 = fsub fast float %105, %107
  %181 = tail call fast float @air.fast_fabs.f32(float %180) #4
  %182 = fsub fast float f0x40C90FDB, %181
  %183 = tail call fast float @air.fast_fmin.f32(float %181, float %182) #4
  %184 = fmul fast float %77, -2.000000e+01
  %185 = fmul fast float %184, %179
  %186 = tail call fast float @air.fast_exp.f32(float %185) #4
  %187 = fmul fast float %184, %183
  %188 = tail call fast float @air.fast_exp.f32(float %187) #4
  %189 = fmul fast float %137, f0x3F333333
  %190 = fmul fast float %189, %176
  %191 = fadd fast float %188, %186
  %192 = fmul fast float %76, f0x3F666666
  %193 = fmul fast float %192, %135
  %194 = fmul fast float %193, %191
  %195 = fadd fast float %194, %190
  %196 = fmul fast float %165, %95
  %197 = fmul fast float %171, %171
  %198 = fmul fast float %197, %196
  %199 = fmul fast float %198, %173
  %200 = fmul fast float %199, %195
  %201 = fmul fast float %138, %162
  %202 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %201) #4
  %203 = fmul fast float %159, %69
  %204 = tail call fast float @air.fast_fmax.f32(float %202, float %203) #4
  %205 = fmul fast float %169, 4.500000e-01
  %206 = tail call fast float @air.fast_fmin.f32(float 1.000000e+00, float %205) #4
  %207 = fmul fast float %206, %159
  %208 = tail call fast float @air.fast_fmax.f32(float %204, float %207) #4
  %209 = fmul fast float %200, 3.500000e-01
  %210 = tail call fast float @air.fast_fmin.f32(float 1.000000e+00, float %209) #4
  %211 = fmul fast float %210, %162
  %212 = tail call fast float @air.fast_fmax.f32(float %208, float %211) #4
  %213 = tail call fast float @air.fast_clamp.f32(float %212, float 0.000000e+00, float 1.000000e+00) #4
  %214 = fcmp fast ugt float %213, 5.000000e-05
  br i1 %214, label %215, label %295

215:                                              ; preds = %3
  %216 = fmul fast <3 x float> %156, splat (float 6.000000e+00)
  %217 = fadd fast <3 x float> %216, splat (float -3.000000e+00)
  %218 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %217) #4
  %219 = fadd fast <3 x float> %218, splat (float -1.000000e+00)
  %220 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %219, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %221 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %220, <3 x float> splat (float f0x3F666666)) #4
  %222 = fmul fast float %150, 1.250000e+01
  %223 = tail call fast float @air.fast_clamp.f32(float %222, float 0.000000e+00, float 1.000000e+00) #4
  %224 = fmul fast float %223, %223
  %225 = fmul fast float %223, 2.000000e+00
  %226 = fsub fast float 3.000000e+00, %225
  %227 = fmul fast float %224, %226
  %228 = insertelement <3 x float> poison, float %227, i64 0
  %229 = shufflevector <3 x float> %228, <3 x float> poison, <3 x i32> zeroinitializer
  %230 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> zeroinitializer, <3 x float> %221, <3 x float> %229) #4
  %231 = fadd fast float %150, -9.200000e-01
  %232 = fmul fast float %231, f0x41480003
  %233 = tail call fast float @air.fast_clamp.f32(float %232, float 0.000000e+00, float 1.000000e+00) #4
  %234 = fmul fast float %233, %233
  %235 = fmul fast float %233, 2.000000e+00
  %236 = fsub fast float 3.000000e+00, %235
  %237 = fmul fast float %234, %236
  %238 = insertelement <3 x float> poison, float %237, i64 0
  %239 = shufflevector <3 x float> %238, <3 x float> poison, <3 x i32> zeroinitializer
  %240 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %230, <3 x float> splat (float 1.000000e+00), <3 x float> %239) #4
  %241 = fmul fast <3 x float> %147, splat (float 6.000000e+00)
  %242 = fadd fast <3 x float> %241, splat (float -3.000000e+00)
  %243 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %242) #4
  %244 = fadd fast <3 x float> %243, splat (float -1.000000e+00)
  %245 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %244, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %246 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %245, <3 x float> splat (float f0x3F666666)) #4
  %247 = fmul fast float %141, 1.250000e+01
  %248 = tail call fast float @air.fast_clamp.f32(float %247, float 0.000000e+00, float 1.000000e+00) #4
  %249 = fmul fast float %248, %248
  %250 = fmul fast float %248, 2.000000e+00
  %251 = fsub fast float 3.000000e+00, %250
  %252 = fmul fast float %249, %251
  %253 = insertelement <3 x float> poison, float %252, i64 0
  %254 = shufflevector <3 x float> %253, <3 x float> poison, <3 x i32> zeroinitializer
  %255 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> zeroinitializer, <3 x float> %246, <3 x float> %254) #4
  %256 = fadd fast float %141, -9.200000e-01
  %257 = fmul fast float %256, f0x41480003
  %258 = tail call fast float @air.fast_clamp.f32(float %257, float 0.000000e+00, float 1.000000e+00) #4
  %259 = fmul fast float %258, %258
  %260 = fmul fast float %258, 2.000000e+00
  %261 = fsub fast float 3.000000e+00, %260
  %262 = fmul fast float %259, %261
  %263 = insertelement <3 x float> poison, float %262, i64 0
  %264 = shufflevector <3 x float> %263, <3 x float> poison, <3 x i32> zeroinitializer
  %265 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %255, <3 x float> splat (float 1.000000e+00), <3 x float> %264) #4
  %266 = insertelement <3 x float> poison, float %201, i64 0
  %267 = insertelement <3 x float> poison, float %203, i64 0
  %268 = fmul fast float %169, 6.500000e-01
  %269 = insertelement <3 x float> poison, float %268, i64 0
  %270 = insertelement <3 x float> poison, float %159, i64 0
  %271 = fmul fast <3 x float> %269, %270
  %272 = fmul fast float %200, 7.500000e-01
  %273 = insertelement <3 x float> poison, float %272, i64 0
  %274 = insertelement <3 x float> poison, float %162, i64 0
  %275 = fmul fast <3 x float> %273, %274
  %276 = fadd fast <3 x float> %271, %267
  %277 = shufflevector <3 x float> %276, <3 x float> poison, <3 x i32> zeroinitializer
  %278 = fmul fast <3 x float> %277, %265
  %279 = fadd fast <3 x float> %275, %266
  %280 = shufflevector <3 x float> %279, <3 x float> poison, <3 x i32> zeroinitializer
  %281 = fmul fast <3 x float> %280, %240
  %282 = fadd fast <3 x float> %278, %281
  %283 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %282, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %284 = extractelement <3 x float> %283, i64 0
  %285 = fptrunc float %284 to half
  %286 = insertelement <4 x half> undef, half %285, i64 0
  %287 = extractelement <3 x float> %283, i64 1
  %288 = fptrunc float %287 to half
  %289 = insertelement <4 x half> %286, half %288, i64 1
  %290 = extractelement <3 x float> %283, i64 2
  %291 = fptrunc float %290 to half
  %292 = insertelement <4 x half> %289, half %291, i64 2
  %293 = fptrunc float %213 to half
  %294 = insertelement <4 x half> %292, half %293, i64 3
  br label %295

295:                                              ; preds = %215, %3
  %296 = phi <4 x half> [ %294, %215 ], [ zeroinitializer, %3 ]
  ret <4 x half> %296
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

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
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @ps_pie_shape_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PSUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"size", i32 20, i32 4, i32 0, !"float", !"border", i32 24, i32 4, i32 0, !"float", !"pieFill", i32 28, i32 4, i32 0, !"float", !"radialFill", i32 32, i32 4, i32 0, !"float", !"borderColor", i32 36, i32 4, i32 0, !"float", !"fillColor", i32 40, i32 4, i32 0, !"float", !"borderOpacity", i32 44, i32 4, i32 0, !"float", !"fillOpacity", i32 48, i32 4, i32 0, !"float", !"rotation", i32 52, i32 4, i32 0, !"float", !"morph", i32 56, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(ps_pie_shape_frag)"}
!29 = !{!30, !31, i64 48}
!30 = !{!"_ZTS10PSUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 16}
!33 = !{!30, !31, i64 20}
!34 = !{!30, !31, i64 24}
!35 = !{!30, !31, i64 28}
!36 = !{!30, !31, i64 52}
!37 = !{!30, !31, i64 32}
!38 = !{!30, !31, i64 36}
!39 = !{!30, !31, i64 40}
!40 = !{!30, !31, i64 44}
!41 = !{!30, !31, i64 56}
