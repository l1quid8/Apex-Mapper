; ModuleID = 'air/127.bc'
source_filename = "nf_neon_family_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.NFUniforms = type { float, float, <2 x float>, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @nf_neon_family_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(40) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %8 = fmul fast <2 x float> %7, splat (float 2.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %8, float %13, i64 0
  %15 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %18 = load float, ptr addrspace(2) %17, align 4, !tbaa !32, !alias.scope !26
  %19 = fadd fast float %18, 5.000000e-01
  %20 = tail call i32 @air.convert.s.i32.f.f32(float %19) #4
  switch i32 %20, label %359 [
    i32 0, label %21
    i32 1, label %129
    i32 2, label %223
  ]

21:                                               ; preds = %3
  %22 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %23 = load float, ptr addrspace(2) %22, align 8, !tbaa !33, !alias.scope !26
  %24 = fmul fast float %23, 2.200000e+00
  %25 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %26 = load float, ptr addrspace(2) %25, align 4, !tbaa !34, !alias.scope !26
  %27 = tail call fast float @air.fast_clamp.f32(float %26, float 0.000000e+00, float 1.000000e+00) #4
  %28 = extractelement <2 x float> %8, i64 1
  %29 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %30 = load float, ptr addrspace(2) %29, align 4, !tbaa !35, !alias.scope !26
  %31 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %32 = load float, ptr addrspace(2) %31, align 8, !tbaa !36, !alias.scope !26
  %33 = fmul fast float %32, %30
  %34 = tail call fast float @air.fast_fmax.f32(float %33, float 8.000000e-02) #4
  %35 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %36 = load float, ptr addrspace(2) %35, align 4, !tbaa !37, !alias.scope !26
  %37 = fmul fast float %16, 2.000000e-02
  %38 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %39 = load float, ptr addrspace(2) %38, align 8, !tbaa !38, !alias.scope !26
  br label %40

40:                                               ; preds = %40, %21
  %41 = phi <3 x float> [ zeroinitializer, %21 ], [ %125, %40 ]
  %42 = phi float [ 0.000000e+00, %21 ], [ %126, %40 ]
  %43 = phi i32 [ 0, %21 ], [ %127, %40 ]
  %44 = tail call fast float @air.convert.f.f32.s.i32(i32 %43) #4
  %45 = fmul fast float %44, 1.900000e+00
  %46 = fadd fast float %45, 6.000000e-01
  %47 = tail call fast float @air.fast_cos.f32(float %46) #4
  %48 = insertelement <2 x float> undef, float %47, i64 0
  %49 = fmul fast float %44, 1.300000e+00
  %50 = fadd fast float %49, -4.000000e-01
  %51 = tail call fast float @air.fast_sin.f32(float %50) #4
  %52 = insertelement <2 x float> %48, float %51, i64 1
  %53 = tail call fast float @air.dot.v2f32(<2 x float> %52, <2 x float> %52) #4
  %54 = tail call fast float @air.fast_rsqrt.f32(float %53) #4
  %55 = insertelement <2 x float> poison, float %54, i64 0
  %56 = shufflevector <2 x float> %55, <2 x float> poison, <2 x i32> zeroinitializer
  %57 = fmul fast <2 x float> %56, %52
  %58 = tail call fast float @air.dot.v2f32(<2 x float> %14, <2 x float> %57) #4
  %59 = fmul fast float %44, f0x3F333333
  %60 = fadd fast float %59, %24
  %61 = fmul fast float %58, %60
  %62 = fmul fast float %44, 5.000000e-01
  %63 = fadd fast float %62, 1.300000e+00
  %64 = fmul fast float %63, %28
  %65 = fmul fast float %44, 2.100000e-01
  %66 = fadd fast float %65, 8.000000e-01
  %67 = fmul fast float %66, %16
  %68 = fadd fast float %64, %67
  %69 = tail call fast float @air.fast_sin.f32(float %68) #4
  %70 = fmul fast float %69, 1.400000e+00
  %71 = fmul fast float %44, 4.000000e-01
  %72 = fadd fast float %71, 1.100000e+00
  %73 = fmul fast float %72, %13
  %74 = fmul fast float %44, 1.700000e-01
  %75 = fadd fast float %74, 6.000000e-01
  %76 = fmul fast float %75, %16
  %77 = fsub fast float %73, %76
  %78 = tail call fast float @air.fast_sin.f32(float %77) #4
  %79 = fmul fast float %78, 1.200000e+00
  %80 = fmul fast float %44, 1.300000e-01
  %81 = fadd fast float %80, 5.000000e-01
  %82 = fmul fast float %81, %16
  %83 = fadd fast float %79, %70
  %84 = fmul fast float %83, %27
  %85 = fadd fast float %61, %82
  %86 = fadd fast float %85, %84
  %87 = tail call fast float @air.fast_sin.f32(float %86) #4
  %88 = tail call fast float @air.fast_fabs.f32(float %87) #4
  %89 = fmul fast float %88, -5.500000e+00
  %90 = fdiv fast float %89, %34
  %91 = tail call fast float @air.fast_exp.f32(float %90) #4
  %92 = fmul fast float %44, 1.100000e-01
  %93 = fmul fast float %58, 5.000000e-02
  %94 = fadd fast float %92, %37
  %95 = fadd fast float %94, %93
  %96 = fmul fast float %95, %39
  %97 = fadd fast float %96, %36
  %98 = tail call fast float @air.fast_fract.f32(float %97) #4
  %99 = insertelement <3 x float> poison, float %98, i64 0
  %100 = shufflevector <3 x float> %99, <3 x float> poison, <3 x i32> zeroinitializer
  %101 = fadd fast <3 x float> %100, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %102 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %101, i32 0) #5
  %103 = fmul fast <3 x float> %102, splat (float 6.000000e+00)
  %104 = fadd fast <3 x float> %103, splat (float -3.000000e+00)
  %105 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %104) #4
  %106 = fadd fast <3 x float> %105, splat (float -1.000000e+00)
  %107 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %106, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %108 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %107, <3 x float> splat (float 8.500000e-01)) #4
  %109 = insertelement <3 x float> poison, float %91, i64 0
  %110 = fmul fast <3 x float> %109, <float 8.500000e-01, float poison, float poison>
  %111 = shufflevector <3 x float> %110, <3 x float> poison, <3 x i32> zeroinitializer
  %112 = fmul fast <3 x float> %111, %108
  %113 = fadd fast <3 x float> %112, %41
  %114 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %101, i32 0) #5
  %115 = fmul fast <3 x float> %114, splat (float 6.000000e+00)
  %116 = fadd fast <3 x float> %115, splat (float -3.000000e+00)
  %117 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %116) #4
  %118 = fadd fast <3 x float> %117, splat (float -1.000000e+00)
  %119 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %118, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %120 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %119, <3 x float> splat (float 5.500000e-01)) #4
  %121 = fmul fast <3 x float> %109, %109
  %122 = fmul fast <3 x float> %121, <float 6.000000e-01, float poison, float poison>
  %123 = shufflevector <3 x float> %122, <3 x float> poison, <3 x i32> zeroinitializer
  %124 = fmul fast <3 x float> %123, %120
  %125 = fadd fast <3 x float> %113, %124
  %126 = fadd fast float %91, %42
  %127 = add nuw nsw i32 %43, 1
  %128 = icmp eq i32 %127, 4
  br i1 %128, label %454, label %40, !llvm.loop !39

129:                                              ; preds = %3
  %130 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %131 = load float, ptr addrspace(2) %130, align 4, !tbaa !34, !alias.scope !26
  %132 = fmul fast float %131, %16
  %133 = fneg fast float %132
  %134 = extractelement <2 x float> %8, i64 1
  %135 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %136 = load float, ptr addrspace(2) %135, align 8, !tbaa !33, !alias.scope !26
  %137 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %138 = load float, ptr addrspace(2) %137, align 4, !tbaa !35, !alias.scope !26
  %139 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %140 = load float, ptr addrspace(2) %139, align 8, !tbaa !36, !alias.scope !26
  %141 = fmul fast float %140, %138
  %142 = tail call fast float @air.fast_fmax.f32(float %141, float 8.000000e-02) #4
  %143 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %144 = load float, ptr addrspace(2) %143, align 4, !tbaa !37, !alias.scope !26
  %145 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %146 = load float, ptr addrspace(2) %145, align 8, !tbaa !38, !alias.scope !26
  %147 = fmul fast float %136, f0x40C90FDB
  br label %148

148:                                              ; preds = %148, %129
  %149 = phi <3 x float> [ zeroinitializer, %129 ], [ %219, %148 ]
  %150 = phi float [ 0.000000e+00, %129 ], [ %220, %148 ]
  %151 = phi i32 [ 0, %129 ], [ %221, %148 ]
  %152 = tail call fast float @air.convert.f.f32.s.i32(i32 %151) #4
  %153 = and i32 %151, 1
  %154 = icmp eq i32 %153, 0
  %155 = select fast i1 %154, float %132, float %133
  %156 = fmul fast float %152, 3.000000e-01
  %157 = fadd fast float %156, 5.000000e-01
  %158 = fmul fast float %155, %157
  %159 = fmul fast float %152, 5.000000e-01
  %160 = fadd fast float %158, %159
  %161 = tail call fast float @air.fast_cos.f32(float %160) #4
  %162 = tail call fast float @air.fast_sin.f32(float %160) #4
  %163 = fmul fast float %161, %13
  %164 = fmul fast float %162, %134
  %165 = fsub fast float %163, %164
  %166 = fmul fast float %162, %13
  %167 = fmul fast float %161, %134
  %168 = fadd fast float %166, %167
  %169 = tail call fast float @air.fast_fabs.f32(float %165) #4
  %170 = tail call fast float @air.fast_fabs.f32(float %168) #4
  %171 = tail call fast float @air.fast_fmax.f32(float %169, float %170) #4
  %172 = fmul fast float %152, 3.500000e-01
  %173 = fadd fast float %172, 1.300000e+00
  %174 = fmul fast float %147, %173
  %175 = fmul fast float %174, %171
  %176 = fmul fast float %152, 4.000000e-01
  %177 = fadd fast float %176, 1.200000e+00
  %178 = fmul fast float %177, %16
  %179 = fsub fast float %175, %178
  %180 = tail call fast float @air.fast_sin.f32(float %179) #4
  %181 = tail call fast float @air.fast_fabs.f32(float %180) #4
  %182 = fmul fast float %181, -5.500000e+00
  %183 = fdiv fast float %182, %142
  %184 = tail call fast float @air.fast_exp.f32(float %183) #4
  %185 = fmul fast float %152, 2.200000e-01
  %186 = fsub fast float 1.000000e+00, %185
  %187 = fmul fast float %184, %186
  %188 = fmul fast float %152, 1.600000e-01
  %189 = fmul fast float %171, 2.500000e-01
  %190 = fadd fast float %189, %188
  %191 = fmul fast float %190, %146
  %192 = fadd fast float %191, %144
  %193 = tail call fast float @air.fast_fract.f32(float %192) #4
  %194 = insertelement <3 x float> poison, float %193, i64 0
  %195 = shufflevector <3 x float> %194, <3 x float> poison, <3 x i32> zeroinitializer
  %196 = fadd fast <3 x float> %195, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %197 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %196, i32 0) #5
  %198 = fmul fast <3 x float> %197, splat (float 6.000000e+00)
  %199 = fadd fast <3 x float> %198, splat (float -3.000000e+00)
  %200 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %199) #4
  %201 = fadd fast <3 x float> %200, splat (float -1.000000e+00)
  %202 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %201, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %203 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %202, <3 x float> splat (float 8.500000e-01)) #4
  %204 = insertelement <3 x float> poison, float %187, i64 0
  %205 = shufflevector <3 x float> %204, <3 x float> poison, <3 x i32> zeroinitializer
  %206 = fmul fast <3 x float> %203, %205
  %207 = fadd fast <3 x float> %206, %149
  %208 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %196, i32 0) #5
  %209 = fmul fast <3 x float> %208, splat (float 6.000000e+00)
  %210 = fadd fast <3 x float> %209, splat (float -3.000000e+00)
  %211 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %210) #4
  %212 = fadd fast <3 x float> %211, splat (float -1.000000e+00)
  %213 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %212, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %214 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %213, <3 x float> splat (float 5.000000e-01)) #4
  %215 = fmul fast <3 x float> %204, %204
  %216 = fmul fast <3 x float> %215, <float 5.000000e-01, float poison, float poison>
  %217 = shufflevector <3 x float> %216, <3 x float> poison, <3 x i32> zeroinitializer
  %218 = fmul fast <3 x float> %217, %214
  %219 = fadd fast <3 x float> %207, %218
  %220 = fadd fast float %187, %150
  %221 = add nuw nsw i32 %151, 1
  %222 = icmp eq i32 %221, 3
  br i1 %222, label %454, label %148, !llvm.loop !41

223:                                              ; preds = %3
  %224 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %225 = load float, ptr addrspace(2) %224, align 4, !tbaa !34, !alias.scope !26
  %226 = tail call fast float @air.fast_clamp.f32(float %225, float 3.000000e+00, float 8.000000e+00) #4
  %227 = fmul fast float %16, 3.500000e-01
  %228 = tail call fast float @air.fast_cos.f32(float %227) #4
  %229 = tail call fast float @air.fast_sin.f32(float %227) #4
  %230 = fmul fast float %228, %13
  %231 = extractelement <2 x float> %8, i64 1
  %232 = fmul fast float %229, %231
  %233 = fsub fast float %230, %232
  %234 = insertelement <2 x float> undef, float %233, i64 0
  %235 = fmul fast float %229, %13
  %236 = fmul fast float %228, %231
  %237 = fadd fast float %235, %236
  %238 = insertelement <2 x float> %234, float %237, i64 1
  %239 = tail call fast float @air.fast_atan2.f32(float %237, float %233) #4
  %240 = tail call fast float @air.fast_fmax.f32(float %226, float 3.000000e+00) #4
  %241 = fdiv fast float f0x40C90FDB, %240
  %242 = fadd fast float %239, f0x40C90FDB
  %243 = tail call fast float @air.fast_fmod.f32(float %242, float %241) #4
  %244 = fmul fast float %241, 5.000000e-01
  %245 = fsub fast float %243, %244
  %246 = tail call fast float @air.dot.v2f32(<2 x float> %238, <2 x float> %238) #4
  %247 = tail call fast float @air.fast_sqrt.f32(float %246) #4
  %248 = tail call fast float @air.fast_cos.f32(float %245) #4
  %249 = fmul fast float %248, %247
  %250 = tail call fast float @air.fast_cos.f32(float %244) #4
  %251 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %252 = load float, ptr addrspace(2) %251, align 8, !tbaa !33, !alias.scope !26
  %253 = fmul fast float %249, %252
  %254 = fdiv fast float %253, %250
  %255 = fmul fast float %254, f0x4116CBE4
  %256 = fmul fast float %16, 1.600000e+00
  %257 = fsub fast float %255, %256
  %258 = tail call fast float @air.fast_sin.f32(float %257) #4
  %259 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %260 = load float, ptr addrspace(2) %259, align 4, !tbaa !35, !alias.scope !26
  %261 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %262 = load float, ptr addrspace(2) %261, align 8, !tbaa !36, !alias.scope !26
  %263 = tail call fast float @air.fast_fabs.f32(float %258) #4
  %264 = fmul fast float %262, %260
  %265 = tail call fast float @air.fast_fmax.f32(float %264, float 8.000000e-02) #4
  %266 = fmul fast float %263, -5.500000e+00
  %267 = fdiv fast float %266, %265
  %268 = tail call fast float @air.fast_exp.f32(float %267) #4
  %269 = fmul fast float %254, 1.500000e+00
  %270 = tail call fast float @air.fast_floor.f32(float %269) #4
  %271 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %272 = load float, ptr addrspace(2) %271, align 4, !tbaa !37, !alias.scope !26
  %273 = fmul fast float %270, 1.200000e-01
  %274 = fmul fast float %16, 2.500000e-02
  %275 = fadd fast float %273, %274
  %276 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %277 = load float, ptr addrspace(2) %276, align 8, !tbaa !38, !alias.scope !26
  %278 = fmul fast float %275, %277
  %279 = fadd fast float %278, %272
  %280 = tail call fast float @air.fast_fract.f32(float %279) #4
  %281 = insertelement <3 x float> poison, float %280, i64 0
  %282 = shufflevector <3 x float> %281, <3 x float> poison, <3 x i32> zeroinitializer
  %283 = fadd fast <3 x float> %282, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %284 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %283, i32 0) #5
  %285 = fmul fast <3 x float> %284, splat (float 6.000000e+00)
  %286 = fadd fast <3 x float> %285, splat (float -3.000000e+00)
  %287 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %286) #4
  %288 = fadd fast <3 x float> %287, splat (float -1.000000e+00)
  %289 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %288, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %290 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %289, <3 x float> splat (float 8.500000e-01)) #4
  %291 = insertelement <3 x float> poison, float %268, i64 0
  %292 = shufflevector <3 x float> %291, <3 x float> poison, <3 x i32> zeroinitializer
  %293 = fmul fast <3 x float> %290, %292
  %294 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %283, i32 0) #5
  %295 = fmul fast <3 x float> %294, splat (float 6.000000e+00)
  %296 = fadd fast <3 x float> %295, splat (float -3.000000e+00)
  %297 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %296) #4
  %298 = fadd fast <3 x float> %297, splat (float -1.000000e+00)
  %299 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %298, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %300 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %299, <3 x float> splat (float 5.000000e-01)) #4
  %301 = fmul fast <3 x float> %291, %291
  %302 = fmul fast <3 x float> %301, <float 6.000000e-01, float poison, float poison>
  %303 = shufflevector <3 x float> %302, <3 x float> poison, <3 x i32> zeroinitializer
  %304 = fmul fast <3 x float> %303, %300
  %305 = fadd fast <3 x float> %304, %293
  %306 = fmul fast <2 x float> %14, splat (float 1.600000e+00)
  %307 = fmul fast float %16, -5.000000e-01
  %308 = tail call fast float @air.fast_cos.f32(float %307) #4
  %309 = tail call fast float @air.fast_sin.f32(float %307) #4
  %310 = extractelement <2 x float> %306, i64 0
  %311 = fmul fast float %308, %310
  %312 = extractelement <2 x float> %306, i64 1
  %313 = fmul fast float %309, %312
  %314 = fsub fast float %311, %313
  %315 = insertelement <2 x float> undef, float %314, i64 0
  %316 = fmul fast float %309, %310
  %317 = fmul fast float %308, %312
  %318 = fadd fast float %316, %317
  %319 = insertelement <2 x float> %315, float %318, i64 1
  %320 = tail call fast float @air.fast_atan2.f32(float %318, float %314) #4
  %321 = fadd fast float %320, f0x40C90FDB
  %322 = tail call fast float @air.fast_fmod.f32(float %321, float %241) #4
  %323 = fsub fast float %322, %244
  %324 = tail call fast float @air.dot.v2f32(<2 x float> %319, <2 x float> %319) #4
  %325 = tail call fast float @air.fast_sqrt.f32(float %324) #4
  %326 = tail call fast float @air.fast_cos.f32(float %323) #4
  %327 = fmul fast float %252, f0x40C90FDB
  %328 = fmul fast float %327, %325
  %329 = fmul fast float %328, %326
  %330 = fdiv fast float %329, %250
  %331 = fsub fast float %330, %16
  %332 = tail call fast float @air.fast_sin.f32(float %331) #4
  %333 = tail call fast float @air.fast_fabs.f32(float %332) #4
  %334 = fmul fast float %264, f0x3F333333
  %335 = tail call fast float @air.fast_fmax.f32(float %334, float 8.000000e-02) #4
  %336 = fmul fast float %333, -5.500000e+00
  %337 = fdiv fast float %336, %335
  %338 = tail call fast float @air.fast_exp.f32(float %337) #4
  %339 = fmul fast float %277, 3.000000e-01
  %340 = fadd fast float %280, %339
  %341 = tail call fast float @air.fast_fract.f32(float %340) #4
  %342 = insertelement <3 x float> poison, float %341, i64 0
  %343 = shufflevector <3 x float> %342, <3 x float> poison, <3 x i32> zeroinitializer
  %344 = fadd fast <3 x float> %343, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %345 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %344, i32 0) #5
  %346 = fmul fast <3 x float> %345, splat (float 6.000000e+00)
  %347 = fadd fast <3 x float> %346, splat (float -3.000000e+00)
  %348 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %347) #4
  %349 = fadd fast <3 x float> %348, splat (float -1.000000e+00)
  %350 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %349, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %351 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %350, <3 x float> splat (float 7.500000e-01)) #4
  %352 = insertelement <3 x float> poison, float %338, i64 0
  %353 = fmul fast <3 x float> %352, <float 4.500000e-01, float poison, float poison>
  %354 = shufflevector <3 x float> %353, <3 x float> poison, <3 x i32> zeroinitializer
  %355 = fmul fast <3 x float> %354, %351
  %356 = fadd fast <3 x float> %305, %355
  %357 = fmul fast float %338, 4.500000e-01
  %358 = fadd fast float %357, %268
  br label %454

359:                                              ; preds = %3
  %360 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %361 = load float, ptr addrspace(2) %360, align 4, !tbaa !34, !alias.scope !26
  %362 = tail call fast float @air.fast_clamp.f32(float %361, float 0.000000e+00, float 1.000000e+00) #4
  %363 = extractelement <2 x float> %8, i64 1
  %364 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %365 = load float, ptr addrspace(2) %364, align 8, !tbaa !33, !alias.scope !26
  %366 = fmul fast float %365, %363
  %367 = fadd fast float %362, 4.000000e-01
  %368 = fmul fast float %362, 8.000000e-01
  %369 = fadd fast float %368, 5.000000e-01
  %370 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %371 = load float, ptr addrspace(2) %370, align 4, !tbaa !35, !alias.scope !26
  %372 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %373 = load float, ptr addrspace(2) %372, align 8, !tbaa !36, !alias.scope !26
  %374 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %375 = load float, ptr addrspace(2) %374, align 4, !tbaa !37, !alias.scope !26
  %376 = fmul fast float %13, 4.000000e-02
  %377 = fmul fast float %16, 2.000000e-02
  %378 = getelementptr inbounds %struct.NFUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %379 = load float, ptr addrspace(2) %378, align 8, !tbaa !38, !alias.scope !26
  %380 = fmul fast float %367, %16
  %381 = fmul fast float %373, %371
  %382 = fadd fast float %376, %377
  br label %383

383:                                              ; preds = %383, %359
  %384 = phi <3 x float> [ zeroinitializer, %359 ], [ %449, %383 ]
  %385 = phi float [ 0.000000e+00, %359 ], [ %451, %383 ]
  %386 = phi i32 [ 0, %359 ], [ %452, %383 ]
  %387 = tail call fast float @air.convert.f.f32.s.i32(i32 %386) #4
  %388 = fmul fast float %387, 5.000000e-01
  %389 = fadd fast float %388, 6.000000e-01
  %390 = fmul fast float %387, 4.000000e-01
  %391 = fadd fast float %390, 1.200000e+00
  %392 = fmul fast float %366, %391
  %393 = fmul fast float %387, 6.000000e-01
  %394 = fadd fast float %393, 1.100000e+00
  %395 = fmul fast float %394, %13
  %396 = fmul fast float %387, 2.000000e-01
  %397 = fadd fast float %396, f0x3F333333
  %398 = fmul fast float %380, %397
  %399 = fadd fast float %398, %395
  %400 = tail call fast float @air.fast_sin.f32(float %399) #4
  %401 = fmul fast float %400, %369
  %402 = fadd fast float %392, %401
  %403 = fmul fast float %387, 1.000000e-01
  %404 = fadd fast float %403, 3.500000e-01
  %405 = fmul fast float %404, %16
  %406 = fadd fast float %402, %405
  %407 = fmul fast float %406, f0x40490FDB
  %408 = tail call fast float @air.fast_sin.f32(float %407) #4
  %409 = tail call fast float @air.fast_fabs.f32(float %408) #4
  %410 = fmul fast float %381, %389
  %411 = tail call fast float @air.fast_fmax.f32(float %410, float 8.000000e-02) #4
  %412 = fmul fast float %409, -5.500000e+00
  %413 = fdiv fast float %412, %411
  %414 = tail call fast float @air.fast_exp.f32(float %413) #4
  %415 = fmul fast float %387, 1.400000e-01
  %416 = fadd fast float %382, %415
  %417 = fmul fast float %416, %379
  %418 = fadd fast float %417, %375
  %419 = tail call fast float @air.fast_fract.f32(float %418) #4
  %420 = insertelement <3 x float> poison, float %419, i64 0
  %421 = shufflevector <3 x float> %420, <3 x float> poison, <3 x i32> zeroinitializer
  %422 = fadd fast <3 x float> %421, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %423 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %422, i32 0) #5
  %424 = fmul fast <3 x float> %423, splat (float 6.000000e+00)
  %425 = fadd fast <3 x float> %424, splat (float -3.000000e+00)
  %426 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %425) #4
  %427 = fadd fast <3 x float> %426, splat (float -1.000000e+00)
  %428 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %427, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %429 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %428, <3 x float> splat (float 8.500000e-01)) #4
  %430 = insertelement <3 x float> poison, float %414, i64 0
  %431 = fmul fast float %387, 1.200000e-01
  %432 = fsub fast float f0x3F666666, %431
  %433 = insertelement <3 x float> poison, float %432, i64 0
  %434 = fmul fast <3 x float> %430, %433
  %435 = shufflevector <3 x float> %434, <3 x float> poison, <3 x i32> zeroinitializer
  %436 = fmul fast <3 x float> %435, %429
  %437 = fadd fast <3 x float> %436, %384
  %438 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %422, i32 0) #5
  %439 = fmul fast <3 x float> %438, splat (float 6.000000e+00)
  %440 = fadd fast <3 x float> %439, splat (float -3.000000e+00)
  %441 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %440) #4
  %442 = fadd fast <3 x float> %441, splat (float -1.000000e+00)
  %443 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %442, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %444 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %443, <3 x float> splat (float 5.000000e-01)) #4
  %445 = fmul fast <3 x float> %430, %430
  %446 = fmul fast <3 x float> %445, <float 4.000000e-01, float poison, float poison>
  %447 = shufflevector <3 x float> %446, <3 x float> poison, <3 x i32> zeroinitializer
  %448 = fmul fast <3 x float> %447, %444
  %449 = fadd fast <3 x float> %437, %448
  %450 = fmul fast float %414, %432
  %451 = fadd fast float %450, %385
  %452 = add nuw nsw i32 %386, 1
  %453 = icmp eq i32 %452, 4
  br i1 %453, label %454, label %383, !llvm.loop !42

454:                                              ; preds = %383, %223, %148, %40
  %455 = phi float [ %272, %223 ], [ %375, %383 ], [ %36, %40 ], [ %144, %148 ]
  %456 = phi float [ %358, %223 ], [ %451, %383 ], [ %126, %40 ], [ %220, %148 ]
  %457 = phi <3 x float> [ %356, %223 ], [ %449, %383 ], [ %125, %40 ], [ %219, %148 ]
  %458 = fadd fast float %455, 5.000000e-01
  %459 = tail call fast float @air.fast_fract.f32(float %458) #4
  %460 = insertelement <3 x float> poison, float %459, i64 0
  %461 = shufflevector <3 x float> %460, <3 x float> poison, <3 x i32> zeroinitializer
  %462 = fadd fast <3 x float> %461, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %463 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %462, i32 0) #5
  %464 = fmul fast <3 x float> %463, splat (float 6.000000e+00)
  %465 = fadd fast <3 x float> %464, splat (float -3.000000e+00)
  %466 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %465) #4
  %467 = fadd fast <3 x float> %466, splat (float -1.000000e+00)
  %468 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %467, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %469 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %468, <3 x float> splat (float f0x3F333333)) #4
  %470 = fmul fast <3 x float> %469, splat (float 5.000000e-02)
  %471 = fadd fast <3 x float> %470, %457
  %472 = fadd fast float %456, 8.000000e-02
  %473 = tail call fast float @air.fast_clamp.f32(float %472, float 0.000000e+00, float 1.000000e+00) #4
  %474 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %471, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %475 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %474) #4
  %476 = shufflevector <3 x half> %475, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %477 = fptrunc float %473 to half
  %478 = insertelement <4 x half> %476, half %477, i64 3
  ret <4 x half> %478
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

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
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmod.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @nf_neon_family_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 40, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 40, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"NFUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 4, i32 4, i32 0, !"float", !"style", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"density", i32 20, i32 4, i32 0, !"float", !"thickness", i32 24, i32 4, i32 0, !"float", !"glow", i32 28, i32 4, i32 0, !"float", !"hue", i32 32, i32 4, i32 0, !"float", !"colorSpread", i32 36, i32 4, i32 0, !"float", !"shape"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(nf_neon_family_frag)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS10NFUniforms", !31, i64 0, !31, i64 4, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 4}
!33 = !{!30, !31, i64 16}
!34 = !{!30, !31, i64 36}
!35 = !{!30, !31, i64 20}
!36 = !{!30, !31, i64 24}
!37 = !{!30, !31, i64 28}
!38 = !{!30, !31, i64 32}
!39 = distinct !{!39, !40}
!40 = !{!"llvm.loop.mustprogress"}
!41 = distinct !{!41, !40}
!42 = distinct !{!42, !40}
