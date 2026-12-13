; ModuleID = 'air/156.bc'
source_filename = "gr_gift_ribbon_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.AmoebaUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @gr_gift_ribbon_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(72) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = alloca [4 x <2 x float>], align 8
  %5 = alloca [4 x float], align 4
  %6 = alloca [4 x i32], align 4
  %7 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %8 = load float, ptr addrspace(2) %7, align 8, !tbaa !23, !alias.scope !28
  %9 = tail call fast float @air.fast_clamp.f32(float %8, float 1.000000e-01, float 1.000000e+01) #6
  %10 = extractelement <2 x float> %1, i64 0
  %11 = fadd fast float %10, -5.000000e-01
  %12 = fmul fast float %9, %11
  %13 = insertelement <2 x float> undef, float %12, i64 0
  %14 = extractelement <2 x float> %1, i64 1
  %15 = fadd fast float %14, -5.000000e-01
  %16 = insertelement <2 x float> %13, float %15, i64 1
  %17 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %18 = load <2 x float>, ptr addrspace(2) %17, align 8, !alias.scope !28
  %19 = extractelement <2 x float> %18, i64 1
  %20 = tail call fast float @air.fast_fmax.f32(float %19, float 1.000000e+00) #6
  %21 = fdiv fast float 1.000000e+00, %20
  %22 = extractelement <2 x float> %18, i64 0
  %23 = tail call fast float @air.fast_fmax.f32(float %22, float 1.000000e+00) #6
  %24 = fdiv fast float %9, %23
  %25 = tail call fast float @air.fast_fmax.f32(float %21, float %24) #6
  %26 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %27 = load float, ptr addrspace(2) %26, align 4, !tbaa !31, !alias.scope !28
  %28 = tail call fast float @air.fast_fract.f32(float %27) #6
  %29 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %30 = load float, ptr addrspace(2) %29, align 8, !tbaa !32, !alias.scope !28
  %31 = tail call fast float @air.fast_clamp.f32(float %30, float 0.000000e+00, float 1.000000e+00) #6
  %32 = insertelement <3 x float> poison, float %28, i64 0
  %33 = shufflevector <3 x float> %32, <3 x float> poison, <3 x i32> zeroinitializer
  %34 = fadd fast <3 x float> %33, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %35 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %34, i32 0) #8
  %36 = fmul fast <3 x float> %35, splat (float 6.000000e+00)
  %37 = fadd fast <3 x float> %36, splat (float -3.000000e+00)
  %38 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %37) #6
  %39 = fadd fast <3 x float> %38, splat (float -1.000000e+00)
  %40 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %39, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %41 = insertelement <3 x float> poison, float %31, i64 0
  %42 = shufflevector <3 x float> %41, <3 x float> poison, <3 x i32> zeroinitializer
  %43 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %40, <3 x float> %42) #6
  %44 = fmul fast <3 x float> %43, splat (float f0x3F666666)
  %45 = fmul fast float %31, 1.100000e+00
  %46 = tail call fast float @air.fast_fmin.f32(float %45, float 1.000000e+00) #6
  %47 = tail call fast float @air.mix.f32(float 6.200000e-01, float 4.000000e-01, float %31) #6
  %48 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %34, i32 0) #8
  %49 = fmul fast <3 x float> %48, splat (float 6.000000e+00)
  %50 = fadd fast <3 x float> %49, splat (float -3.000000e+00)
  %51 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %50) #6
  %52 = fadd fast <3 x float> %51, splat (float -1.000000e+00)
  %53 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %52, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %54 = insertelement <3 x float> poison, float %47, i64 0
  %55 = shufflevector <3 x float> %54, <3 x float> poison, <3 x i32> zeroinitializer
  %56 = insertelement <3 x float> poison, float %46, i64 0
  %57 = shufflevector <3 x float> %56, <3 x float> poison, <3 x i32> zeroinitializer
  %58 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %53, <3 x float> %57) #6
  %59 = fmul fast <3 x float> %58, %55
  %60 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %61 = load float, ptr addrspace(2) %60, align 4, !tbaa !33, !alias.scope !28
  %62 = tail call fast float @air.fast_fract.f32(float %61) #6
  %63 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %64 = load float, ptr addrspace(2) %63, align 8, !tbaa !34, !alias.scope !28
  %65 = tail call fast float @air.fast_clamp.f32(float %64, float 0.000000e+00, float 1.000000e+00) #6
  %66 = insertelement <3 x float> poison, float %62, i64 0
  %67 = shufflevector <3 x float> %66, <3 x float> poison, <3 x i32> zeroinitializer
  %68 = fadd fast <3 x float> %67, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %69 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %68, i32 0) #8
  %70 = fmul fast <3 x float> %69, splat (float 6.000000e+00)
  %71 = fadd fast <3 x float> %70, splat (float -3.000000e+00)
  %72 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %71) #6
  %73 = fadd fast <3 x float> %72, splat (float -1.000000e+00)
  %74 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %73, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %75 = insertelement <3 x float> poison, float %65, i64 0
  %76 = shufflevector <3 x float> %75, <3 x float> poison, <3 x i32> zeroinitializer
  %77 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %74, <3 x float> %76) #6
  %78 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %79 = load float, ptr addrspace(2) %78, align 8, !tbaa !35, !alias.scope !28
  %80 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %81 = load float, ptr addrspace(2) %80, align 8, !tbaa !36, !alias.scope !28
  %82 = fcmp fast ogt float %81, 5.000000e-01
  %83 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %84 = load float, ptr addrspace(2) %83, align 4, !tbaa !37, !alias.scope !28
  %85 = fcmp fast ogt float %84, 5.000000e-01
  %86 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %87 = load float, ptr addrspace(2) %86, align 4, !tbaa !38, !alias.scope !28
  %88 = fadd fast float %87, 5.000000e-01
  %89 = tail call i32 @air.convert.s.i32.f.f32(float %88) #6
  %90 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %91 = load float, ptr addrspace(2) %90, align 4, !tbaa !39, !alias.scope !28
  %92 = tail call fast float @air.fast_clamp.f32(float %91, float f0x3C23D70A, float 5.000000e-01) #6
  %93 = fmul fast float %92, 5.000000e-01
  br i1 %85, label %94, label %165

94:                                               ; preds = %3
  %95 = tail call fast float @air.fast_fabs.f32(float %15) #6
  %96 = fsub fast float %95, %93
  %97 = tail call fast float @air.fast_fmin.f32(float 1.000000e+03, float %96) #6
  %98 = fdiv fast float %15, %93
  %99 = tail call fastcc <3 x float> @_ZL8gr_clothfff8GR_Paint(float noundef %98, float noundef %12, float noundef %93, <3 x float> %44, <3 x float> %77, float %79) #9
  %100 = fadd fast float %12, 3.100000e-01
  %101 = fmul fast float %92, 2.750000e-01
  %102 = fmul fast float %101, %98
  %103 = fadd fast float %100, %102
  %104 = fmul fast float %103, f0x415A8BAB
  %105 = tail call fast float @air.fast_sin.f32(float %104) #6
  %106 = fmul fast float %105, 2.000000e-01
  %107 = fadd fast float %106, 6.000000e-01
  %108 = fmul fast float %103, f0x42044710
  %109 = fadd fast float %108, 1.300000e+00
  %110 = tail call fast float @air.fast_sin.f32(float %109) #6
  %111 = fmul fast float %110, 1.000000e-01
  %112 = fadd fast float %107, %111
  %113 = tail call fast float @air.fast_clamp.f32(float %112, float 0.000000e+00, float 1.000000e+00) #6
  %114 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %44, <3 x float> splat (float 5.000000e-02)) #6
  %115 = fdiv fast <3 x float> %59, %114
  %116 = fmul fast float %113, f0x3FCE739D
  %117 = tail call fast float @air.fast_clamp.f32(float %116, float 0.000000e+00, float 1.000000e+00) #6
  %118 = fmul fast float %117, %117
  %119 = fmul fast float %117, 2.000000e+00
  %120 = fsub fast float 3.000000e+00, %119
  %121 = fmul fast float %118, %120
  %122 = insertelement <3 x float> poison, float %121, i64 0
  %123 = shufflevector <3 x float> %122, <3 x float> poison, <3 x i32> zeroinitializer
  %124 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %115, <3 x float> splat (float 1.000000e+00), <3 x float> %123) #6
  %125 = fmul fast <3 x float> %124, %99
  %126 = fadd fast float %113, -6.200000e-01
  %127 = fmul fast float %126, f0x40286BCA
  %128 = tail call fast float @air.fast_clamp.f32(float %127, float 0.000000e+00, float 1.000000e+00) #6
  %129 = fmul fast float %128, %128
  %130 = fmul fast float %128, 2.000000e+00
  %131 = fsub fast float 3.000000e+00, %130
  %132 = fmul fast float %129, %131
  %133 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %99, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #6
  %134 = fmul fast float %132, %132
  %135 = fmul fast float %134, 7.500000e-01
  %136 = insertelement <3 x float> poison, float %135, i64 0
  %137 = shufflevector <3 x float> %136, <3 x float> poison, <3 x i32> zeroinitializer
  %138 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %125, <3 x float> %133, <3 x float> %137) #6
  br i1 %82, label %139, label %154

139:                                              ; preds = %94
  %140 = tail call fast float @air.fast_fabs.f32(float %12) #6
  %141 = fsub fast float %140, %93
  %142 = fmul fast float %141, f0x41E49249
  %143 = tail call fast float @air.fast_clamp.f32(float %142, float 0.000000e+00, float 1.000000e+00) #6
  %144 = fmul fast float %143, %143
  %145 = fmul fast float %143, 2.000000e+00
  %146 = fsub fast float 3.000000e+00, %145
  %147 = fmul fast float %144, %146
  %148 = fsub fast float 1.000000e+00, %147
  %149 = fmul fast float %148, 4.000000e-01
  %150 = fsub fast float 1.000000e+00, %149
  %151 = insertelement <3 x float> poison, float %150, i64 0
  %152 = shufflevector <3 x float> %151, <3 x float> poison, <3 x i32> zeroinitializer
  %153 = fmul fast <3 x float> %152, %138
  br label %154

154:                                              ; preds = %139, %94
  %155 = phi <3 x float> [ %153, %139 ], [ %138, %94 ]
  %156 = fmul fast float %25, 2.400000e+00
  %157 = fdiv fast float %96, %156
  %158 = fsub fast float 5.000000e-01, %157
  %159 = tail call fast float @air.fast_clamp.f32(float %158, float 0.000000e+00, float 1.000000e+00) #6
  %160 = insertelement <3 x float> poison, float %159, i64 0
  %161 = shufflevector <3 x float> %160, <3 x float> poison, <3 x i32> zeroinitializer
  %162 = fmul fast <3 x float> %161, %155
  %163 = shufflevector <3 x float> %162, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %164 = insertelement <4 x float> %163, float %159, i64 3
  br label %165

165:                                              ; preds = %154, %3
  %166 = phi float [ %97, %154 ], [ 1.000000e+03, %3 ]
  %167 = phi <4 x float> [ %164, %154 ], [ zeroinitializer, %3 ]
  br i1 %82, label %168, label %229

168:                                              ; preds = %165
  %169 = tail call fast float @air.fast_fabs.f32(float %12) #6
  %170 = fsub fast float %169, %93
  %171 = tail call fast float @air.fast_fmin.f32(float %166, float %170) #6
  %172 = fdiv fast float %12, %93
  %173 = fmul fast float %92, 3.000000e-01
  %174 = fsub fast float %173, %15
  %175 = tail call fastcc <3 x float> @_ZL8gr_clothfff8GR_Paint(float noundef %172, float noundef %174, float noundef %93, <3 x float> %44, <3 x float> %77, float %79) #9
  %176 = fadd fast float %14, -4.300000e-01
  %177 = fmul fast float %92, 2.750000e-01
  %178 = fmul fast float %177, %172
  %179 = fadd fast float %176, %178
  %180 = fmul fast float %179, f0x415A8BAB
  %181 = tail call fast float @air.fast_sin.f32(float %180) #6
  %182 = fmul fast float %181, 2.000000e-01
  %183 = fadd fast float %182, 6.000000e-01
  %184 = fmul fast float %179, f0x42044710
  %185 = fadd fast float %184, 1.300000e+00
  %186 = tail call fast float @air.fast_sin.f32(float %185) #6
  %187 = fmul fast float %186, 1.000000e-01
  %188 = fadd fast float %183, %187
  %189 = tail call fast float @air.fast_clamp.f32(float %188, float 0.000000e+00, float 1.000000e+00) #6
  %190 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %44, <3 x float> splat (float 5.000000e-02)) #6
  %191 = fdiv fast <3 x float> %59, %190
  %192 = fmul fast float %189, f0x3FCE739D
  %193 = tail call fast float @air.fast_clamp.f32(float %192, float 0.000000e+00, float 1.000000e+00) #6
  %194 = fmul fast float %193, %193
  %195 = fmul fast float %193, 2.000000e+00
  %196 = fsub fast float 3.000000e+00, %195
  %197 = fmul fast float %194, %196
  %198 = insertelement <3 x float> poison, float %197, i64 0
  %199 = shufflevector <3 x float> %198, <3 x float> poison, <3 x i32> zeroinitializer
  %200 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %191, <3 x float> splat (float 1.000000e+00), <3 x float> %199) #6
  %201 = fmul fast <3 x float> %200, %175
  %202 = fadd fast float %189, -6.200000e-01
  %203 = fmul fast float %202, f0x40286BCA
  %204 = tail call fast float @air.fast_clamp.f32(float %203, float 0.000000e+00, float 1.000000e+00) #6
  %205 = fmul fast float %204, %204
  %206 = fmul fast float %204, 2.000000e+00
  %207 = fsub fast float 3.000000e+00, %206
  %208 = fmul fast float %205, %207
  %209 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %175, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #6
  %210 = fmul fast float %208, %208
  %211 = fmul fast float %210, 7.500000e-01
  %212 = insertelement <3 x float> poison, float %211, i64 0
  %213 = shufflevector <3 x float> %212, <3 x float> poison, <3 x i32> zeroinitializer
  %214 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %201, <3 x float> %209, <3 x float> %213) #6
  %215 = fmul fast float %25, 2.400000e+00
  %216 = fdiv fast float %170, %215
  %217 = fsub fast float 5.000000e-01, %216
  %218 = tail call fast float @air.fast_clamp.f32(float %217, float 0.000000e+00, float 1.000000e+00) #6
  %219 = insertelement <3 x float> poison, float %218, i64 0
  %220 = shufflevector <3 x float> %219, <3 x float> poison, <3 x i32> zeroinitializer
  %221 = fmul fast <3 x float> %220, %214
  %222 = shufflevector <3 x float> %221, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %223 = insertelement <4 x float> %222, float %218, i64 3
  %224 = fsub fast float 1.000000e+00, %218
  %225 = insertelement <4 x float> poison, float %224, i64 0
  %226 = shufflevector <4 x float> %225, <4 x float> poison, <4 x i32> zeroinitializer
  %227 = fmul fast <4 x float> %226, %167
  %228 = fadd fast <4 x float> %223, %227
  br label %229

229:                                              ; preds = %168, %165
  %230 = phi float [ %171, %168 ], [ %166, %165 ]
  %231 = phi <4 x float> [ %228, %168 ], [ %167, %165 ]
  %232 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 14
  %233 = load float, ptr addrspace(2) %232, align 8, !tbaa !40, !alias.scope !28
  %234 = fadd fast float %233, 5.000000e-01
  %235 = tail call i32 @air.convert.s.i32.f.f32(float %234) #6
  %236 = and i32 %235, 3
  switch i32 %236, label %237 [
    i32 0, label %241
    i32 1, label %240
  ]

237:                                              ; preds = %229
  %238 = icmp eq i32 %236, 2
  %239 = select fast i1 %238, <2 x float> <float -1.000000e+00, float 0.000000e+00>, <2 x float> <float 0.000000e+00, float -1.000000e+00>
  br label %241

240:                                              ; preds = %229
  br label %241

241:                                              ; preds = %240, %237, %229
  %242 = phi fast <2 x float> [ <float 1.000000e+00, float 0.000000e+00>, %229 ], [ %239, %237 ], [ <float 0.000000e+00, float 1.000000e+00>, %240 ]
  %243 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %244 = load float, ptr addrspace(2) %243, align 8, !tbaa !41, !alias.scope !28
  %245 = tail call fast float @air.fast_clamp.f32(float %244, float 2.000000e-02, float 1.000000e+00) #6
  %246 = insertelement <2 x float> poison, float %245, i64 0
  %247 = shufflevector <2 x float> %246, <2 x float> poison, <2 x i32> zeroinitializer
  %248 = fdiv fast <2 x float> %16, %247
  %249 = extractelement <2 x float> %242, i64 0
  %250 = extractelement <2 x float> %248, i64 0
  %251 = fmul fast float %250, %249
  %252 = extractelement <2 x float> %242, i64 1
  %253 = extractelement <2 x float> %248, i64 1
  %254 = fmul fast float %253, %252
  %255 = fadd fast float %251, %254
  %256 = insertelement <2 x float> undef, float %255, i64 0
  %257 = fmul fast float %253, %249
  %258 = fmul fast float %250, %252
  %259 = fsub fast float %257, %258
  %260 = insertelement <2 x float> %256, float %259, i64 1
  %261 = fmul fast float %249, -5.500000e-01
  %262 = fmul fast float %252, f0x3F547AE1
  %263 = fsub fast float %261, %262
  %264 = insertelement <2 x float> undef, float %263, i64 0
  %265 = fmul fast float %249, f0xBF547AE1
  %266 = fmul fast float %252, 5.500000e-01
  %267 = fadd fast float %265, %266
  %268 = insertelement <2 x float> %264, float %267, i64 1
  %269 = icmp eq i32 %89, 1
  br i1 %269, label %270, label %683

270:                                              ; preds = %241
  %271 = tail call fast float @air.dot.v2f32(<2 x float> %260, <2 x float> %260) #6
  %272 = fcmp fast olt float %271, 2.600000e+00
  br i1 %272, label %273, label %683

273:                                              ; preds = %270
  br label %274

274:                                              ; preds = %406, %273
  %275 = phi <4 x float> [ %407, %406 ], [ %231, %273 ]
  %276 = phi float [ %315, %406 ], [ %230, %273 ]
  %277 = phi i1 [ false, %406 ], [ true, %273 ]
  %278 = select fast i1 %277, float -1.000000e+00, float 1.000000e+00
  %279 = fmul fast float %278, 6.600000e-01
  %280 = insertelement <2 x float> <float poison, float 7.500000e-01>, float %279, i64 0
  %281 = tail call fast float @air.dot.v2f32(<2 x float> %280, <2 x float> %280) #6
  %282 = tail call fast float @air.fast_rsqrt.f32(float %281) #6
  %283 = insertelement <2 x float> poison, float %282, i64 0
  %284 = shufflevector <2 x float> %283, <2 x float> poison, <2 x i32> zeroinitializer
  %285 = fmul fast <2 x float> %280, %284
  %286 = extractelement <2 x float> %285, i64 1
  %287 = fmul fast float %286, %278
  %288 = insertelement <2 x float> undef, float %287, i64 0
  %289 = extractelement <2 x float> %285, i64 0
  %290 = fneg fast float %278
  %291 = fmul fast float %289, %290
  %292 = insertelement <2 x float> %288, float %291, i64 1
  %293 = tail call fast float @air.dot.v2f32(<2 x float> %260, <2 x float> %285) #6
  %294 = tail call fast float @air.dot.v2f32(<2 x float> %260, <2 x float> %292) #6
  %295 = fmul fast float %293, f0x3F68BA2E
  %296 = tail call fast float @air.fast_clamp.f32(float %295, float 0.000000e+00, float 1.000000e+00) #6
  %297 = tail call fast float @air.fast_pow.f32(float %296, float 7.500000e-01) #6
  %298 = tail call fast float @air.mix.f32(float 9.000000e-02, float 3.400000e-01, float %297) #6
  %299 = tail call fast float @air.fast_fabs.f32(float %294) #6
  %300 = fsub fast float %299, %298
  %301 = fmul fast float %300, 9.300000e-01
  %302 = fadd fast float %293, -1.100000e+00
  %303 = fmul fast float %294, 3.000000e-01
  %304 = fadd fast float %302, %303
  %305 = fsub fast float %301, %304
  %306 = fmul fast float %305, %305
  %307 = fadd fast float %306, 3.000000e-03
  %308 = tail call fast float @air.fast_sqrt.f32(float %307) #6
  %309 = fadd fast float %308, %304
  %310 = fadd fast float %309, %301
  %311 = fmul fast float %310, 5.000000e-01
  %312 = fsub fast float -3.000000e-02, %293
  %313 = tail call fast float @air.fast_fmax.f32(float %311, float %312) #6
  %314 = fmul fast float %313, %245
  %315 = tail call fast float @air.fast_fmin.f32(float %276, float %314) #6
  %316 = fmul fast float %314, 1.000000e+01
  %317 = fdiv fast float %316, %245
  %318 = tail call fast float @air.fast_clamp.f32(float %317, float 0.000000e+00, float 1.000000e+00) #6
  %319 = fmul fast float %318, %318
  %320 = fmul fast float %318, 2.000000e+00
  %321 = fsub fast float 3.000000e+00, %320
  %322 = fmul fast float %319, %321
  %323 = fsub fast float 1.000000e+00, %322
  %324 = fcmp fast oge float %314, 0.000000e+00
  %325 = tail call fast float @air.convert.f.f32.u.i1(i1 %324) #6
  %326 = fmul fast float %325, 3.500000e-01
  %327 = fmul fast float %326, %323
  %328 = fsub fast float 1.000000e+00, %327
  %329 = insertelement <3 x float> poison, float %328, i64 0
  %330 = shufflevector <3 x float> %329, <3 x float> poison, <3 x i32> zeroinitializer
  %331 = shufflevector <4 x float> %275, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %332 = fmul fast <3 x float> %330, %331
  %333 = shufflevector <3 x float> %332, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %334 = shufflevector <4 x float> %333, <4 x float> %275, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  %335 = fmul fast float %314, f0x3ED55555
  %336 = fdiv fast float %335, %25
  %337 = fsub fast float 5.000000e-01, %336
  %338 = tail call fast float @air.fast_clamp.f32(float %337, float 0.000000e+00, float 1.000000e+00) #6
  %339 = fcmp fast ugt float %338, 0.000000e+00
  br i1 %339, label %340, label %406

340:                                              ; preds = %274
  %341 = fdiv fast float %294, %298
  %342 = fmul fast float %296, 3.600000e+00
  %343 = fadd fast float %342, -5.000000e-01
  %344 = fmul fast float %341, 3.500000e-01
  %345 = fadd fast float %343, %344
  %346 = tail call fast float @air.fast_sin.f32(float %345) #6
  %347 = fmul fast float %346, 3.000000e-01
  %348 = fadd fast float %347, 4.200000e-01
  %349 = fadd fast float %296, -8.500000e-01
  %350 = fmul fast float %349, f0x40D55558
  %351 = tail call fast float @air.fast_clamp.f32(float %350, float 0.000000e+00, float 1.000000e+00) #6
  %352 = fmul fast float %351, 2.000000e+00
  %353 = fsub fast float 3.000000e+00, %352
  %354 = fmul fast float %351, %351
  %355 = fmul fast float %354, 1.000000e-01
  %356 = fmul fast float %355, %353
  %357 = fadd fast float %348, %356
  %358 = fadd fast float %296, -1.800000e-01
  %359 = fmul fast float %358, f0x4011745D
  %360 = tail call fast float @air.fast_clamp.f32(float %359, float 0.000000e+00, float 1.000000e+00) #6
  %361 = fmul fast float %360, %360
  %362 = fmul fast float %360, 2.000000e+00
  %363 = fsub fast float 3.000000e+00, %362
  %364 = fmul fast float %361, %363
  %365 = tail call fast float @air.mix.f32(float 4.500000e-01, float 1.000000e+00, float %364) #6
  %366 = fmul fast float %357, %365
  %367 = fmul fast float %293, %245
  %368 = fmul fast float %298, %245
  %369 = tail call fastcc <3 x float> @_ZL8gr_clothfff8GR_Paint(float noundef %341, float noundef %367, float noundef %368, <3 x float> %44, <3 x float> %77, float %79) #9
  %370 = tail call fast float @air.fast_clamp.f32(float %366, float 0.000000e+00, float 1.000000e+00) #6
  %371 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %44, <3 x float> splat (float 5.000000e-02)) #6
  %372 = fdiv fast <3 x float> %59, %371
  %373 = fmul fast float %370, f0x3FCE739D
  %374 = tail call fast float @air.fast_clamp.f32(float %373, float 0.000000e+00, float 1.000000e+00) #6
  %375 = fmul fast float %374, %374
  %376 = fmul fast float %374, 2.000000e+00
  %377 = fsub fast float 3.000000e+00, %376
  %378 = fmul fast float %375, %377
  %379 = insertelement <3 x float> poison, float %378, i64 0
  %380 = shufflevector <3 x float> %379, <3 x float> poison, <3 x i32> zeroinitializer
  %381 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %372, <3 x float> splat (float 1.000000e+00), <3 x float> %380) #6
  %382 = fmul fast <3 x float> %381, %369
  %383 = fadd fast float %370, -6.200000e-01
  %384 = fmul fast float %383, f0x40286BCA
  %385 = tail call fast float @air.fast_clamp.f32(float %384, float 0.000000e+00, float 1.000000e+00) #6
  %386 = fmul fast float %385, %385
  %387 = fmul fast float %385, 2.000000e+00
  %388 = fsub fast float 3.000000e+00, %387
  %389 = fmul fast float %386, %388
  %390 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %369, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #6
  %391 = fmul fast float %389, %389
  %392 = fmul fast float %391, 7.500000e-01
  %393 = insertelement <3 x float> poison, float %392, i64 0
  %394 = shufflevector <3 x float> %393, <3 x float> poison, <3 x i32> zeroinitializer
  %395 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %382, <3 x float> %390, <3 x float> %394) #6
  %396 = insertelement <3 x float> poison, float %338, i64 0
  %397 = shufflevector <3 x float> %396, <3 x float> poison, <3 x i32> zeroinitializer
  %398 = fmul fast <3 x float> %395, %397
  %399 = shufflevector <3 x float> %398, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %400 = insertelement <4 x float> %399, float %338, i64 3
  %401 = fsub fast float 1.000000e+00, %338
  %402 = insertelement <4 x float> poison, float %401, i64 0
  %403 = shufflevector <4 x float> %402, <4 x float> poison, <4 x i32> zeroinitializer
  %404 = fmul fast <4 x float> %334, %403
  %405 = fadd fast <4 x float> %400, %404
  br label %406

406:                                              ; preds = %340, %274
  %407 = phi <4 x float> [ %405, %340 ], [ %334, %274 ]
  br i1 %277, label %274, label %408, !llvm.loop !42

408:                                              ; preds = %406
  br label %491

409:                                              ; preds = %681
  %410 = tail call fast <2 x float> @air.fast_fabs.v2f32(<2 x float> %260) #6
  %411 = fadd fast <2 x float> %410, <float -6.000000e-02, float -1.250000e-01>
  %412 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %411, <2 x float> zeroinitializer) #6
  %413 = tail call fast float @air.dot.v2f32(<2 x float> %412, <2 x float> %412) #6
  %414 = tail call fast float @air.fast_sqrt.f32(float %413) #6
  %415 = extractelement <2 x float> %411, i64 0
  %416 = extractelement <2 x float> %411, i64 1
  %417 = tail call fast float @air.fast_fmax.f32(float %415, float %416) #6
  %418 = tail call fast float @air.fast_fmin.f32(float %417, float 0.000000e+00) #6
  %419 = fadd fast float %414, -6.000000e-02
  %420 = fadd fast float %419, %418
  %421 = fmul fast float %420, %245
  %422 = tail call fast float @air.fast_fmin.f32(float %537, float %421) #6
  %423 = fmul fast float %245, 8.000000e-02
  %424 = fdiv fast float %421, %423
  %425 = tail call fast float @air.fast_clamp.f32(float %424, float 0.000000e+00, float 1.000000e+00) #6
  %426 = fmul fast float %425, %425
  %427 = fmul fast float %425, 2.000000e+00
  %428 = fsub fast float 3.000000e+00, %427
  %429 = fmul fast float %426, %428
  %430 = fsub fast float 1.000000e+00, %429
  %431 = fcmp fast oge float %421, 0.000000e+00
  %432 = tail call fast float @air.convert.f.f32.u.i1(i1 %431) #6
  %433 = fmul fast float %432, 5.000000e-01
  %434 = fmul fast float %433, %430
  %435 = fsub fast float 1.000000e+00, %434
  %436 = insertelement <3 x float> poison, float %435, i64 0
  %437 = shufflevector <3 x float> %436, <3 x float> poison, <3 x i32> zeroinitializer
  %438 = shufflevector <4 x float> %682, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %439 = fmul fast <3 x float> %437, %438
  %440 = shufflevector <3 x float> %439, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %441 = shufflevector <4 x float> %440, <4 x float> %682, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  %442 = fmul fast float %255, f0x41055556
  %443 = fadd fast float %442, 2.200000e-01
  %444 = fmul fast float %443, %443
  %445 = fmul fast float %444, 5.500000e-01
  %446 = fsub fast float f0x3F733333, %445
  %447 = fmul fast float %259, f0x40ACF915
  %448 = fmul fast float %255, %245
  %449 = fmul fast float %245, 1.850000e-01
  %450 = tail call fastcc <3 x float> @_ZL8gr_clothfff8GR_Paint(float noundef %447, float noundef %448, float noundef %449, <3 x float> %44, <3 x float> %77, float %79) #9
  %451 = tail call fast float @air.fast_clamp.f32(float %446, float 0.000000e+00, float 1.000000e+00) #6
  %452 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %44, <3 x float> splat (float 5.000000e-02)) #6
  %453 = fdiv fast <3 x float> %59, %452
  %454 = fmul fast float %451, f0x3FCE739D
  %455 = tail call fast float @air.fast_clamp.f32(float %454, float 0.000000e+00, float 1.000000e+00) #6
  %456 = fmul fast float %455, %455
  %457 = fmul fast float %455, 2.000000e+00
  %458 = fsub fast float 3.000000e+00, %457
  %459 = fmul fast float %456, %458
  %460 = insertelement <3 x float> poison, float %459, i64 0
  %461 = shufflevector <3 x float> %460, <3 x float> poison, <3 x i32> zeroinitializer
  %462 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %453, <3 x float> splat (float 1.000000e+00), <3 x float> %461) #6
  %463 = fmul fast <3 x float> %462, %450
  %464 = fadd fast float %451, -6.200000e-01
  %465 = fmul fast float %464, f0x40286BCA
  %466 = tail call fast float @air.fast_clamp.f32(float %465, float 0.000000e+00, float 1.000000e+00) #6
  %467 = fmul fast float %466, %466
  %468 = fmul fast float %466, 2.000000e+00
  %469 = fsub fast float 3.000000e+00, %468
  %470 = fmul fast float %467, %469
  %471 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %450, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #6
  %472 = fmul fast float %470, %470
  %473 = fmul fast float %472, 7.500000e-01
  %474 = insertelement <3 x float> poison, float %473, i64 0
  %475 = shufflevector <3 x float> %474, <3 x float> poison, <3 x i32> zeroinitializer
  %476 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %463, <3 x float> %471, <3 x float> %475) #6
  %477 = fmul fast float %25, 2.400000e+00
  %478 = fdiv fast float %421, %477
  %479 = fsub fast float 5.000000e-01, %478
  %480 = tail call fast float @air.fast_clamp.f32(float %479, float 0.000000e+00, float 1.000000e+00) #6
  %481 = insertelement <3 x float> poison, float %480, i64 0
  %482 = shufflevector <3 x float> %481, <3 x float> poison, <3 x i32> zeroinitializer
  %483 = fmul fast <3 x float> %482, %476
  %484 = shufflevector <3 x float> %483, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %485 = insertelement <4 x float> %484, float %480, i64 3
  %486 = fsub fast float 1.000000e+00, %480
  %487 = insertelement <4 x float> poison, float %486, i64 0
  %488 = shufflevector <4 x float> %487, <4 x float> poison, <4 x i32> zeroinitializer
  %489 = fmul fast <4 x float> %488, %441
  %490 = fadd fast <4 x float> %485, %489
  br label %683

491:                                              ; preds = %681, %408
  %492 = phi <4 x float> [ %682, %681 ], [ %407, %408 ]
  %493 = phi float [ %537, %681 ], [ %315, %408 ]
  %494 = phi i1 [ false, %681 ], [ true, %408 ]
  %495 = select fast i1 %494, float -1.000000e+00, float 1.000000e+00
  %496 = fmul fast float %495, 9.800000e-01
  %497 = insertelement <2 x float> <float poison, float -2.000000e-01>, float %496, i64 0
  %498 = tail call fast float @air.dot.v2f32(<2 x float> %497, <2 x float> %497) #6
  %499 = tail call fast float @air.fast_rsqrt.f32(float %498) #6
  %500 = insertelement <2 x float> poison, float %499, i64 0
  %501 = shufflevector <2 x float> %500, <2 x float> poison, <2 x i32> zeroinitializer
  %502 = fmul fast <2 x float> %497, %501
  %503 = extractelement <2 x float> %502, i64 1
  %504 = fneg fast float %495
  %505 = fmul fast float %503, %504
  %506 = insertelement <2 x float> undef, float %505, i64 0
  %507 = extractelement <2 x float> %502, i64 0
  %508 = fmul fast float %507, %495
  %509 = insertelement <2 x float> %506, float %508, i64 1
  %510 = tail call fast float @air.dot.v2f32(<2 x float> %509, <2 x float> %509) #6
  %511 = tail call fast float @air.fast_rsqrt.f32(float %510) #6
  %512 = insertelement <2 x float> poison, float %511, i64 0
  %513 = shufflevector <2 x float> %512, <2 x float> poison, <2 x i32> zeroinitializer
  %514 = fmul fast <2 x float> %509, %513
  %515 = tail call fast float @air.dot.v2f32(<2 x float> %260, <2 x float> %502) #6
  %516 = tail call fast float @air.dot.v2f32(<2 x float> %260, <2 x float> %514) #6
  %517 = tail call fast float @air.fast_clamp.f32(float %515, float 0.000000e+00, float 1.000000e+00) #6
  %518 = tail call fast float @air.fast_pow.f32(float %517, float 7.500000e-01) #6
  %519 = tail call fast float @air.mix.f32(float 1.000000e-01, float 4.300000e-01, float %518) #6
  %520 = tail call fast float @air.fast_fabs.f32(float %516) #6
  %521 = fsub fast float %520, %519
  %522 = fmul fast float %521, 9.300000e-01
  %523 = fadd fast float %515, -1.000000e+00
  %524 = fmul fast float %516, %516
  %525 = fmul fast float %524, f0x3F33FD3B
  %526 = fadd fast float %523, %525
  %527 = fsub fast float %522, %526
  %528 = fmul fast float %527, %527
  %529 = fadd fast float %528, 3.000000e-03
  %530 = tail call fast float @air.fast_sqrt.f32(float %529) #6
  %531 = fadd fast float %530, %526
  %532 = fadd fast float %531, %522
  %533 = fmul fast float %532, 5.000000e-01
  %534 = fsub fast float -3.000000e-02, %515
  %535 = tail call fast float @air.fast_fmax.f32(float %533, float %534) #6
  %536 = fmul fast float %535, %245
  %537 = tail call fast float @air.fast_fmin.f32(float %493, float %536) #6
  %538 = fmul fast float %536, f0x41055556
  %539 = fdiv fast float %538, %245
  %540 = tail call fast float @air.fast_clamp.f32(float %539, float 0.000000e+00, float 1.000000e+00) #6
  %541 = fmul fast float %540, %540
  %542 = fmul fast float %540, 2.000000e+00
  %543 = fsub fast float 3.000000e+00, %542
  %544 = fmul fast float %541, %543
  %545 = fsub fast float 1.000000e+00, %544
  %546 = fcmp fast oge float %536, 0.000000e+00
  %547 = tail call fast float @air.convert.f.f32.u.i1(i1 %546) #6
  %548 = fmul fast float %547, 4.200000e-01
  %549 = fmul fast float %548, %545
  %550 = fsub fast float 1.000000e+00, %549
  %551 = insertelement <3 x float> poison, float %550, i64 0
  %552 = shufflevector <3 x float> %551, <3 x float> poison, <3 x i32> zeroinitializer
  %553 = shufflevector <4 x float> %492, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %554 = fmul fast <3 x float> %552, %553
  %555 = shufflevector <3 x float> %554, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %556 = shufflevector <4 x float> %555, <4 x float> %492, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  %557 = fmul fast float %536, f0x3ED55555
  %558 = fdiv fast float %557, %25
  %559 = fsub fast float 5.000000e-01, %558
  %560 = tail call fast float @air.fast_clamp.f32(float %559, float 0.000000e+00, float 1.000000e+00) #6
  %561 = fcmp fast ogt float %560, 0.000000e+00
  br i1 %561, label %562, label %681

562:                                              ; preds = %491
  %563 = tail call fast float @air.dot.v2f32(<2 x float> %502, <2 x float> %268) #6
  %564 = fdiv fast float %516, %519
  %565 = fmul fast float %517, 1.080000e+00
  %566 = tail call fast float @air.fast_clamp.f32(float %565, float 0.000000e+00, float 1.000000e+00) #6
  %567 = fmul fast float %566, f0x40490FDB
  %568 = tail call fast float @air.fast_sin.f32(float %567) #6
  %569 = fmul fast float %563, 1.200000e-01
  %570 = fadd fast float %569, 5.600000e-01
  %571 = tail call fast float @air.fast_pow.f32(float %568, float 8.000000e-01) #6
  %572 = fmul fast float %571, %570
  %573 = fmul fast float %564, -1.000000e-01
  %574 = fmul fast float %564, %564
  %575 = fmul fast float %574, 1.300000e-01
  %576 = fadd fast float %517, -9.300000e-01
  %577 = fadd fast float %576, %575
  %578 = fmul fast float %577, f0x41762763
  %579 = tail call fast float @air.fast_clamp.f32(float %578, float 0.000000e+00, float 1.000000e+00) #6
  %580 = fmul fast float %579, 2.000000e+00
  %581 = fsub fast float 3.000000e+00, %580
  %582 = fmul fast float %579, %579
  %583 = fmul fast float %582, 3.000000e-01
  %584 = fmul fast float %583, %581
  %585 = fadd fast float %573, 2.000000e-01
  %586 = fadd fast float %585, %572
  %587 = fadd fast float %586, %584
  %588 = fadd fast float %517, -3.000000e-02
  %589 = fmul fast float %588, f0x406D097B
  %590 = tail call fast float @air.fast_clamp.f32(float %589, float 0.000000e+00, float 1.000000e+00) #6
  %591 = fmul fast float %590, %590
  %592 = fmul fast float %590, 2.000000e+00
  %593 = fsub fast float 3.000000e+00, %592
  %594 = fmul fast float %591, %593
  %595 = tail call fast float @air.mix.f32(float 4.000000e-01, float 1.000000e+00, float %594) #6
  %596 = fmul fast float %587, %595
  %597 = fmul fast float %515, %245
  %598 = fmul fast float %519, %245
  %599 = tail call fastcc <3 x float> @_ZL8gr_clothfff8GR_Paint(float noundef %564, float noundef %597, float noundef %598, <3 x float> %44, <3 x float> %77, float %79) #9
  %600 = tail call fast float @air.fast_clamp.f32(float %596, float 0.000000e+00, float 1.000000e+00) #6
  %601 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %44, <3 x float> splat (float 5.000000e-02)) #6
  %602 = fdiv fast <3 x float> %59, %601
  %603 = fmul fast float %600, f0x3FCE739D
  %604 = tail call fast float @air.fast_clamp.f32(float %603, float 0.000000e+00, float 1.000000e+00) #6
  %605 = fmul fast float %604, %604
  %606 = fmul fast float %604, 2.000000e+00
  %607 = fsub fast float 3.000000e+00, %606
  %608 = fmul fast float %605, %607
  %609 = insertelement <3 x float> poison, float %608, i64 0
  %610 = shufflevector <3 x float> %609, <3 x float> poison, <3 x i32> zeroinitializer
  %611 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %602, <3 x float> splat (float 1.000000e+00), <3 x float> %610) #6
  %612 = fmul fast <3 x float> %611, %599
  %613 = fadd fast float %600, -6.200000e-01
  %614 = fmul fast float %613, f0x40286BCA
  %615 = tail call fast float @air.fast_clamp.f32(float %614, float 0.000000e+00, float 1.000000e+00) #6
  %616 = fmul fast float %615, %615
  %617 = fmul fast float %615, 2.000000e+00
  %618 = fsub fast float 3.000000e+00, %617
  %619 = fmul fast float %616, %618
  %620 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %599, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #6
  %621 = fmul fast float %619, %619
  %622 = fmul fast float %621, 7.500000e-01
  %623 = insertelement <3 x float> poison, float %622, i64 0
  %624 = shufflevector <3 x float> %623, <3 x float> poison, <3 x i32> zeroinitializer
  %625 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %612, <3 x float> %620, <3 x float> %624) #6
  %626 = fmul fast float %515, 1.870000e-01
  %627 = fsub fast float %516, %626
  %628 = tail call fast float @air.fast_fabs.f32(float %627) #6
  %629 = fadd fast float %628, -1.200000e-02
  %630 = fmul fast float %629, f0x41F26C9B
  %631 = tail call fast float @air.fast_clamp.f32(float %630, float 0.000000e+00, float 1.000000e+00) #6
  %632 = fmul fast float %631, %631
  %633 = fmul fast float %631, 2.000000e+00
  %634 = fsub fast float 3.000000e+00, %633
  %635 = fmul fast float %632, %634
  %636 = fsub fast float 1.000000e+00, %635
  %637 = fmul fast float %515, 1.700000e-01
  %638 = fadd fast float %516, %637
  %639 = tail call fast float @air.fast_fabs.f32(float %638) #6
  %640 = fadd fast float %639, -1.200000e-02
  %641 = fmul fast float %640, f0x41F26C9B
  %642 = tail call fast float @air.fast_clamp.f32(float %641, float 0.000000e+00, float 1.000000e+00) #6
  %643 = fmul fast float %642, %642
  %644 = fmul fast float %642, 2.000000e+00
  %645 = fsub fast float 3.000000e+00, %644
  %646 = fmul fast float %643, %645
  %647 = fsub fast float 1.000000e+00, %646
  %648 = tail call fast float @air.fast_fmax.f32(float %636, float %647) #6
  %649 = fadd fast float %517, -8.000000e-02
  %650 = fmul fast float %649, 1.250000e+01
  %651 = tail call fast float @air.fast_clamp.f32(float %650, float 0.000000e+00, float 1.000000e+00) #6
  %652 = fmul fast float %651, 2.000000e+00
  %653 = fsub fast float 3.000000e+00, %652
  %654 = fadd fast float %517, -3.000000e-01
  %655 = fmul fast float %654, 3.125000e+00
  %656 = tail call fast float @air.fast_clamp.f32(float %655, float 0.000000e+00, float 1.000000e+00) #6
  %657 = fmul fast float %656, %656
  %658 = fmul fast float %656, 2.000000e+00
  %659 = fsub fast float 3.000000e+00, %658
  %660 = fmul fast float %657, %659
  %661 = fsub fast float 1.000000e+00, %660
  %662 = fmul fast float %648, 3.000000e-01
  %663 = fmul fast float %651, %651
  %664 = fmul fast float %663, %662
  %665 = fmul fast float %664, %653
  %666 = fmul fast float %665, %661
  %667 = fsub fast float 1.000000e+00, %666
  %668 = insertelement <3 x float> poison, float %667, i64 0
  %669 = shufflevector <3 x float> %668, <3 x float> poison, <3 x i32> zeroinitializer
  %670 = insertelement <3 x float> poison, float %560, i64 0
  %671 = shufflevector <3 x float> %670, <3 x float> poison, <3 x i32> zeroinitializer
  %672 = fmul fast <3 x float> %625, %671
  %673 = fmul fast <3 x float> %672, %669
  %674 = shufflevector <3 x float> %673, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %675 = insertelement <4 x float> %674, float %560, i64 3
  %676 = fsub fast float 1.000000e+00, %560
  %677 = insertelement <4 x float> poison, float %676, i64 0
  %678 = shufflevector <4 x float> %677, <4 x float> poison, <4 x i32> zeroinitializer
  %679 = fmul fast <4 x float> %556, %678
  %680 = fadd fast <4 x float> %675, %679
  br label %681

681:                                              ; preds = %562, %491
  %682 = phi <4 x float> [ %680, %562 ], [ %556, %491 ]
  br i1 %494, label %491, label %409, !llvm.loop !44

683:                                              ; preds = %409, %270, %241
  %684 = phi float [ %422, %409 ], [ %230, %270 ], [ %230, %241 ]
  %685 = phi <4 x float> [ %490, %409 ], [ %231, %270 ], [ %231, %241 ]
  %686 = icmp sgt i32 %89, 1
  br i1 %686, label %687, label %1015

687:                                              ; preds = %683
  %688 = tail call fast float @air.dot.v2f32(<2 x float> %260, <2 x float> %260) #6
  %689 = fcmp fast olt float %688, 2.000000e+00
  br i1 %689, label %690, label %1015

690:                                              ; preds = %687
  %691 = fadd fast <2 x float> %248, <float -4.000000e-02, float -1.000000e-01>
  %692 = tail call fast float @air.dot.v2f32(<2 x float> %691, <2 x float> %691) #6
  %693 = tail call fast float @air.fast_sqrt.f32(float %692) #6
  %694 = fadd fast float %693, -5.500000e-01
  %695 = fmul fast float %694, f0x3FCB2CB4
  %696 = tail call fast float @air.fast_clamp.f32(float %695, float 0.000000e+00, float 1.000000e+00) #6
  %697 = fmul fast float %696, %696
  %698 = fmul fast float %696, 2.000000e+00
  %699 = fsub fast float 3.000000e+00, %698
  %700 = fmul fast float %697, %699
  %701 = fsub fast float 1.000000e+00, %700
  %702 = fmul fast float %701, 5.500000e-01
  %703 = fsub fast float 1.000000e+00, %702
  %704 = insertelement <3 x float> poison, float %703, i64 0
  %705 = shufflevector <3 x float> %704, <3 x float> poison, <3 x i32> zeroinitializer
  %706 = shufflevector <4 x float> %685, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %707 = fmul fast <3 x float> %705, %706
  %708 = extractelement <4 x float> %685, i64 3
  %709 = tail call fast float @air.fast_fmax.f32(float %708, float %702) #6
  %710 = fmul fast float %25, 2.500000e-01
  %711 = fdiv fast float %710, %245
  %712 = fmul fast float %252, f0x3EA1E89C
  %713 = fmul fast float %249, f0x3EA1E89C
  %714 = insertelement <3 x float> <float poison, float poison, float f0x3F72DCE9>, float %712, i64 0
  %715 = insertelement <3 x float> %714, float %713, i64 1
  %716 = fadd fast float %249, %252
  %717 = fmul fast float %716, f0xBED105EC
  %718 = insertelement <3 x float> <float poison, float poison, float f0x3F5105EC>, float %717, i64 0
  %719 = fmul fast float %252, 4.940000e-02
  %720 = fmul fast float %249, 4.940000e-02
  %721 = bitcast ptr %4 to ptr
  call void @llvm.lifetime.start.p0(ptr %4)
  %722 = getelementptr inbounds [4 x <2 x float>], ptr %4, i64 0, i64 0
  store <2 x float> <float 5.000000e-01, float 1.500000e+00>, ptr %722, align 8
  %723 = getelementptr inbounds [4 x <2 x float>], ptr %4, i64 0, i64 1
  store <2 x float> <float -1.500000e+00, float 5.000000e-01>, ptr %723, align 8
  %724 = getelementptr inbounds [4 x <2 x float>], ptr %4, i64 0, i64 2
  store <2 x float> <float 1.500000e+00, float -5.000000e-01>, ptr %724, align 8
  %725 = getelementptr inbounds [4 x <2 x float>], ptr %4, i64 0, i64 3
  store <2 x float> <float -5.000000e-01, float -1.500000e+00>, ptr %725, align 8
  %726 = bitcast ptr %5 to ptr
  call void @llvm.lifetime.start.p0(ptr %5)
  %727 = getelementptr inbounds [4 x float], ptr %5, i64 0, i64 0
  store float -3.000000e-02, ptr %727, align 4
  %728 = getelementptr inbounds [4 x float], ptr %5, i64 0, i64 1
  store float -3.000000e-02, ptr %728, align 4
  %729 = getelementptr inbounds [4 x float], ptr %5, i64 0, i64 2
  store float -3.000000e-02, ptr %729, align 4
  %730 = getelementptr inbounds [4 x float], ptr %5, i64 0, i64 3
  store float -3.000000e-02, ptr %730, align 4
  %731 = bitcast ptr %6 to ptr
  call void @llvm.lifetime.start.p0(ptr %6)
  %732 = getelementptr inbounds [4 x i32], ptr %6, i64 0, i64 0
  store i32 -1, ptr %732, align 4
  %733 = getelementptr inbounds [4 x i32], ptr %6, i64 0, i64 1
  store i32 -1, ptr %733, align 4
  %734 = getelementptr inbounds [4 x i32], ptr %6, i64 0, i64 2
  store i32 -1, ptr %734, align 4
  %735 = getelementptr inbounds [4 x i32], ptr %6, i64 0, i64 3
  store i32 -1, ptr %735, align 4
  %736 = shufflevector <3 x float> %715, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %737 = insertelement <2 x float> poison, float %711, i64 0
  %738 = shufflevector <2 x float> %737, <2 x float> poison, <2 x i32> zeroinitializer
  br label %751

739:                                              ; preds = %758
  %740 = shufflevector <3 x float> %707, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %741 = fsub fast float %249, %252
  %742 = fmul fast float %249, -2.190000e-01
  %743 = fsub fast float %742, %719
  %744 = insertelement <3 x float> <float poison, float poison, float 9.745000e-01>, float %743, i64 0
  %745 = fmul fast float %741, f0xBED105EC
  %746 = insertelement <3 x float> %718, float %745, i64 1
  %747 = fmul fast float %252, 2.190000e-01
  %748 = fsub fast float %747, %720
  %749 = insertelement <3 x float> %744, float %748, i64 1
  %750 = fmul fast float %245, 2.900000e-01
  br label %851

751:                                              ; preds = %758, %690
  %752 = phi i32 [ 0, %690 ], [ %759, %758 ]
  %753 = icmp eq i32 %752, 0
  %754 = icmp eq i32 %752, 1
  %755 = select i1 %754, i32 6, i32 3
  %756 = select i1 %753, i32 8, i32 %755
  %757 = shl nsw i32 %752, 4
  br label %761

758:                                              ; preds = %848
  %759 = add nuw nsw i32 %752, 1
  %760 = icmp eq i32 %759, 3
  br i1 %760, label %739, label %751, !llvm.loop !45

761:                                              ; preds = %848, %751
  %762 = phi i32 [ 0, %751 ], [ %849, %848 ]
  %763 = tail call fastcc { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } @_ZL7gr_loopii(i32 noundef %752, i32 noundef %762) #10
  %764 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %763, 0
  %765 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %763, 1
  %766 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %763, 2
  %767 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %763, 3
  %768 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %763, 4
  %769 = shufflevector <3 x float> %767, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %770 = extractelement <3 x float> %767, i64 2
  %771 = fmul fast float %770, f0x3F86EC81
  %772 = insertelement <2 x float> poison, float %771, i64 0
  %773 = shufflevector <2 x float> %772, <2 x float> poison, <2 x i32> zeroinitializer
  %774 = fmul fast <2 x float> %773, %736
  %775 = fmul fast float %768, %768
  %776 = fadd fast float %775, f0x3DAC3C9E
  %777 = tail call fast float @air.fast_sqrt.f32(float %776) #6
  %778 = fmul fast float %777, 1.060000e+00
  %779 = fadd fast float %778, 3.000000e-02
  %780 = fsub fast <2 x float> %774, %769
  %781 = fadd fast <2 x float> %780, %260
  %782 = tail call fast float @air.dot.v2f32(<2 x float> %781, <2 x float> %781) #6
  %783 = fmul fast float %779, %779
  %784 = fcmp fast ogt float %782, %783
  br i1 %784, label %848, label %785

785:                                              ; preds = %761
  %786 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %763, 5
  %787 = tail call fast float @air.dot.v3f32(<3 x float> %715, <3 x float> %764) #6
  %788 = fdiv fast float %787, %768
  %789 = insertelement <2 x float> undef, float %788, i64 0
  %790 = tail call fast float @air.dot.v3f32(<3 x float> %715, <3 x float> %765) #6
  %791 = fdiv fast float %790, %786
  %792 = insertelement <2 x float> %789, float %791, i64 1
  %793 = tail call fast float @air.dot.v3f32(<3 x float> %715, <3 x float> %766) #6
  %794 = tail call fast float @air.dot.v2f32(<2 x float> %792, <2 x float> %792) #6
  %795 = add nuw nsw i32 %762, %757
  br label %796

796:                                              ; preds = %845, %785
  %797 = phi i32 [ 0, %785 ], [ %846, %845 ]
  %798 = zext i32 %797 to i64
  %799 = getelementptr inbounds [4 x <2 x float>], ptr %4, i64 0, i64 %798
  %800 = load <2 x float>, ptr %799, align 8, !tbaa !46
  %801 = fmul fast <2 x float> %800, %738
  %802 = fadd fast <2 x float> %801, %260
  %803 = shufflevector <2 x float> %802, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %804 = insertelement <3 x float> %803, float 0.000000e+00, i64 2
  %805 = fsub fast <3 x float> %804, %767
  %806 = tail call fast float @air.dot.v3f32(<3 x float> %805, <3 x float> %764) #6
  %807 = fdiv fast float %806, %768
  %808 = insertelement <2 x float> undef, float %807, i64 0
  %809 = tail call fast float @air.dot.v3f32(<3 x float> %805, <3 x float> %765) #6
  %810 = fdiv fast float %809, %786
  %811 = insertelement <2 x float> %808, float %810, i64 1
  %812 = tail call fast float @air.dot.v3f32(<3 x float> %805, <3 x float> %766) #6
  %813 = tail call fast float @air.dot.v2f32(<2 x float> %811, <2 x float> %792) #6
  %814 = fmul fast float %813, %813
  %815 = tail call fast float @air.dot.v2f32(<2 x float> %811, <2 x float> %811) #6
  %816 = fadd fast float %815, -1.000000e+00
  %817 = fmul fast float %816, %794
  %818 = fsub fast float %814, %817
  %819 = fcmp fast olt float %818, 0.000000e+00
  br i1 %819, label %845, label %820

820:                                              ; preds = %796
  %821 = tail call fast float @air.fast_sqrt.f32(float %818) #6
  %822 = fsub fast float %821, %813
  %823 = fdiv fast float %822, %794
  %824 = fmul fast float %823, %793
  %825 = fadd fast float %824, %812
  %826 = tail call fast float @air.fast_fabs.f32(float %825) #6
  %827 = fcmp fast ugt float %826, 2.900000e-01
  br i1 %827, label %828, label %836

828:                                              ; preds = %820
  %829 = fadd fast float %821, %813
  %830 = fneg fast float %829
  %831 = fdiv fast float %830, %794
  %832 = fmul fast float %831, %793
  %833 = fadd fast float %832, %812
  %834 = tail call fast float @air.fast_fabs.f32(float %833) #6
  %835 = fcmp fast ogt float %834, 2.900000e-01
  br i1 %835, label %845, label %836

836:                                              ; preds = %828, %820
  %837 = phi i32 [ 64, %828 ], [ 0, %820 ]
  %838 = phi float [ %831, %828 ], [ %823, %820 ]
  %839 = getelementptr inbounds [4 x float], ptr %5, i64 0, i64 %798
  %840 = load float, ptr %839, align 4, !tbaa !47
  %841 = fcmp fast ugt float %838, %840
  br i1 %841, label %842, label %845

842:                                              ; preds = %836
  %843 = add nuw nsw i32 %795, %837
  %844 = getelementptr inbounds [4 x i32], ptr %6, i64 0, i64 %798
  store float %838, ptr %839, align 4, !tbaa !47
  store i32 %843, ptr %844, align 4, !tbaa !48
  br label %845

845:                                              ; preds = %842, %836, %828, %796
  %846 = add nuw nsw i32 %797, 1
  %847 = icmp eq i32 %846, 4
  br i1 %847, label %848, label %796, !llvm.loop !50

848:                                              ; preds = %845, %761
  %849 = add nuw nsw i32 %762, 1
  %850 = icmp eq i32 %849, %756
  br i1 %850, label %758, label %761, !llvm.loop !51

851:                                              ; preds = %1002, %739
  %852 = phi <4 x float> [ zeroinitializer, %739 ], [ %1003, %1002 ]
  %853 = phi i32 [ 0, %739 ], [ %1004, %1002 ]
  %854 = zext i32 %853 to i64
  %855 = getelementptr inbounds [4 x i32], ptr %6, i64 0, i64 %854
  %856 = load i32, ptr %855, align 4, !tbaa !48
  %857 = icmp slt i32 %856, 0
  br i1 %857, label %1002, label %858

858:                                              ; preds = %851
  %859 = icmp ult i32 %856, 64
  %860 = add nsw i32 %856, -64
  %861 = select i1 %859, i32 %856, i32 %860
  %862 = lshr i32 %861, 4
  %863 = and i32 %861, 15
  %864 = tail call fastcc { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } @_ZL7gr_loopii(i32 noundef %862, i32 noundef %863) #10
  %865 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %864, 0
  %866 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %864, 1
  %867 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %864, 2
  %868 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %864, 3
  %869 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %864, 4
  %870 = extractvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %864, 5
  %871 = getelementptr inbounds [4 x <2 x float>], ptr %4, i64 0, i64 %854
  %872 = load <2 x float>, ptr %871, align 8, !tbaa !46
  %873 = fmul fast <2 x float> %872, %738
  %874 = fadd fast <2 x float> %873, %260
  %875 = shufflevector <2 x float> %874, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %876 = insertelement <3 x float> %875, float 0.000000e+00, i64 2
  %877 = getelementptr inbounds [4 x float], ptr %5, i64 0, i64 %854
  %878 = load float, ptr %877, align 4, !tbaa !47
  %879 = insertelement <3 x float> poison, float %878, i64 0
  %880 = shufflevector <3 x float> %879, <3 x float> poison, <3 x i32> zeroinitializer
  %881 = fmul fast <3 x float> %880, %715
  %882 = fsub fast <3 x float> %881, %868
  %883 = fadd fast <3 x float> %882, %876
  %884 = tail call fast float @air.dot.v3f32(<3 x float> %883, <3 x float> %865) #6
  %885 = fdiv fast float %884, %869
  %886 = tail call fast float @air.dot.v3f32(<3 x float> %883, <3 x float> %866) #6
  %887 = fdiv fast float %886, %870
  %888 = tail call fast float @air.dot.v3f32(<3 x float> %883, <3 x float> %867) #6
  %889 = fmul fast float %888, f0x405CB08E
  %890 = tail call fast float @air.fast_atan2.f32(float %887, float %885) #6
  %891 = fmul fast float %869, %245
  %892 = fmul fast float %891, %890
  %893 = tail call fastcc <3 x float> @_ZL8gr_clothfff8GR_Paint(float noundef %889, float noundef %892, float noundef %750, <3 x float> %44, <3 x float> %77, float %79) #10
  %894 = fmul fast float %878, f0x40108FAF
  %895 = tail call fast float @air.fast_clamp.f32(float %894, float 0.000000e+00, float 1.000000e+00) #6
  %896 = fmul fast float %895, %895
  %897 = fmul fast float %895, 2.000000e+00
  %898 = fsub fast float 3.000000e+00, %897
  %899 = fmul fast float %896, %898
  %900 = tail call fast float @air.mix.f32(float 5.000000e-01, float 1.000000e+00, float %899) #6
  br i1 %859, label %901, label %960

901:                                              ; preds = %858
  %902 = fdiv fast float %885, %869
  %903 = insertelement <3 x float> poison, float %902, i64 0
  %904 = shufflevector <3 x float> %903, <3 x float> poison, <3 x i32> zeroinitializer
  %905 = fmul fast <3 x float> %904, %865
  %906 = fdiv fast float %887, %870
  %907 = insertelement <3 x float> poison, float %906, i64 0
  %908 = shufflevector <3 x float> %907, <3 x float> poison, <3 x i32> zeroinitializer
  %909 = fmul fast <3 x float> %908, %866
  %910 = fadd fast <3 x float> %909, %905
  %911 = tail call fast float @air.dot.v3f32(<3 x float> %910, <3 x float> %910) #6
  %912 = tail call fast float @air.fast_rsqrt.f32(float %911) #6
  %913 = insertelement <3 x float> poison, float %912, i64 0
  %914 = shufflevector <3 x float> %913, <3 x float> poison, <3 x i32> zeroinitializer
  %915 = fmul fast <3 x float> %914, %910
  %916 = tail call fast float @air.dot.v3f32(<3 x float> %915, <3 x float> %746) #6
  %917 = fmul fast float %916, 5.000000e-01
  %918 = fadd fast float %917, 5.000000e-01
  %919 = tail call fast float @air.fast_clamp.f32(float %918, float 0.000000e+00, float 1.000000e+00) #6
  %920 = tail call fast float @air.dot.v3f32(<3 x float> %915, <3 x float> %749) #6
  %921 = tail call fast float @air.fast_fmax.f32(float %920, float 0.000000e+00) #6
  %922 = tail call fast float @air.fast_pow.f32(float %921, float 9.000000e+00) #6
  %923 = fadd fast float %919, -1.500000e-01
  %924 = fmul fast float %923, f0x3FA00001
  %925 = tail call fast float @air.fast_clamp.f32(float %924, float 0.000000e+00, float 1.000000e+00) #6
  %926 = fmul fast float %925, 2.000000e+00
  %927 = fsub fast float 3.000000e+00, %926
  %928 = fmul fast float %925, %925
  %929 = fmul fast float %928, 6.000000e-01
  %930 = fmul fast float %929, %927
  %931 = fmul fast float %922, 4.000000e-01
  %932 = fadd fast float %930, %931
  %933 = fmul fast float %932, %900
  %934 = tail call fast float @air.fast_clamp.f32(float %933, float 0.000000e+00, float 1.000000e+00) #6
  %935 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %44, <3 x float> splat (float 5.000000e-02)) #6
  %936 = fdiv fast <3 x float> %59, %935
  %937 = fmul fast float %934, f0x3FCE739D
  %938 = tail call fast float @air.fast_clamp.f32(float %937, float 0.000000e+00, float 1.000000e+00) #6
  %939 = fmul fast float %938, %938
  %940 = fmul fast float %938, 2.000000e+00
  %941 = fsub fast float 3.000000e+00, %940
  %942 = fmul fast float %939, %941
  %943 = insertelement <3 x float> poison, float %942, i64 0
  %944 = shufflevector <3 x float> %943, <3 x float> poison, <3 x i32> zeroinitializer
  %945 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %936, <3 x float> splat (float 1.000000e+00), <3 x float> %944) #6
  %946 = fmul fast <3 x float> %945, %893
  %947 = fadd fast float %934, -6.200000e-01
  %948 = fmul fast float %947, f0x40286BCA
  %949 = tail call fast float @air.fast_clamp.f32(float %948, float 0.000000e+00, float 1.000000e+00) #6
  %950 = fmul fast float %949, %949
  %951 = fmul fast float %949, 2.000000e+00
  %952 = fsub fast float 3.000000e+00, %951
  %953 = fmul fast float %950, %952
  %954 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %893, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #6
  %955 = fmul fast float %953, %953
  %956 = fmul fast float %955, 7.500000e-01
  %957 = insertelement <3 x float> poison, float %956, i64 0
  %958 = shufflevector <3 x float> %957, <3 x float> poison, <3 x i32> zeroinitializer
  %959 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %946, <3 x float> %954, <3 x float> %958) #6
  br label %997

960:                                              ; preds = %858
  %961 = tail call fast float @air.fast_fabs.f32(float %889) #6
  %962 = fadd fast float %961, -3.500000e-01
  %963 = fmul fast float %962, f0x3FC4EC4F
  %964 = tail call fast float @air.fast_clamp.f32(float %963, float 0.000000e+00, float 1.000000e+00) #6
  %965 = fmul fast float %964, 2.000000e+00
  %966 = fsub fast float 3.000000e+00, %965
  %967 = fmul fast float %900, 2.000000e-01
  %968 = fmul fast float %964, %964
  %969 = fmul fast float %968, %967
  %970 = fmul fast float %969, %966
  %971 = fadd fast float %970, 1.000000e-01
  %972 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %44, <3 x float> splat (float 5.000000e-02)) #6
  %973 = fdiv fast <3 x float> %59, %972
  %974 = fmul fast float %971, f0x3FCE739D
  %975 = tail call fast float @air.fast_clamp.f32(float %974, float 0.000000e+00, float 1.000000e+00) #6
  %976 = fmul fast float %975, %975
  %977 = fmul fast float %975, 2.000000e+00
  %978 = fsub fast float 3.000000e+00, %977
  %979 = fmul fast float %976, %978
  %980 = insertelement <3 x float> poison, float %979, i64 0
  %981 = shufflevector <3 x float> %980, <3 x float> poison, <3 x i32> zeroinitializer
  %982 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %973, <3 x float> splat (float 1.000000e+00), <3 x float> %981) #6
  %983 = fmul fast <3 x float> %982, %893
  %984 = fadd fast float %970, -5.200000e-01
  %985 = fmul fast float %984, f0x40286BCA
  %986 = tail call fast float @air.fast_clamp.f32(float %985, float 0.000000e+00, float 1.000000e+00) #6
  %987 = fmul fast float %986, %986
  %988 = fmul fast float %986, 2.000000e+00
  %989 = fsub fast float 3.000000e+00, %988
  %990 = fmul fast float %987, %989
  %991 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %893, <3 x float> splat (float 1.000000e+00), <3 x float> splat (float 5.500000e-01)) #6
  %992 = fmul fast float %990, %990
  %993 = fmul fast float %992, 7.500000e-01
  %994 = insertelement <3 x float> poison, float %993, i64 0
  %995 = shufflevector <3 x float> %994, <3 x float> poison, <3 x i32> zeroinitializer
  %996 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %983, <3 x float> %991, <3 x float> %995) #6
  br label %997

997:                                              ; preds = %960, %901
  %998 = phi <3 x float> [ %959, %901 ], [ %996, %960 ]
  %999 = shufflevector <3 x float> %998, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %1000 = insertelement <4 x float> %999, float 1.000000e+00, i64 3
  %1001 = fadd fast <4 x float> %1000, %852
  br label %1002

1002:                                             ; preds = %997, %851
  %1003 = phi <4 x float> [ %852, %851 ], [ %1001, %997 ]
  %1004 = add nuw nsw i32 %853, 1
  %1005 = icmp eq i32 %1004, 4
  br i1 %1005, label %1006, label %851, !llvm.loop !52

1006:                                             ; preds = %1002
  %1007 = insertelement <4 x float> %740, float %709, i64 3
  %1008 = fmul fast <4 x float> %1003, splat (float 2.500000e-01)
  call void @llvm.lifetime.end.p0(ptr %6)
  call void @llvm.lifetime.end.p0(ptr %5)
  call void @llvm.lifetime.end.p0(ptr %4)
  %1009 = extractelement <4 x float> %1008, i64 3
  %1010 = fsub fast float 1.000000e+00, %1009
  %1011 = insertelement <4 x float> poison, float %1010, i64 0
  %1012 = shufflevector <4 x float> %1011, <4 x float> poison, <4 x i32> zeroinitializer
  %1013 = fmul fast <4 x float> %1012, %1007
  %1014 = fadd fast <4 x float> %1013, %1008
  br label %1015

1015:                                             ; preds = %1006, %687, %683
  %1016 = phi <4 x float> [ %1014, %1006 ], [ %685, %687 ], [ %685, %683 ]
  %1017 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %1018 = load float, ptr addrspace(2) %1017, align 4, !tbaa !53, !alias.scope !28
  %1019 = tail call fast float @air.fast_clamp.f32(float %1018, float 0.000000e+00, float 1.000000e+00) #6
  %1020 = fcmp fast ogt float %1019, 0.000000e+00
  %1021 = extractelement <4 x float> %1016, i64 3
  %1022 = fcmp fast ogt float %1021, 0.000000e+00
  %1023 = select i1 %1020, i1 %1022, i1 false
  br i1 %1023, label %1024, label %1048

1024:                                             ; preds = %1015
  %1025 = fadd fast float %9, 1.000000e+00
  %1026 = fmul fast float %1025, 7.500000e-01
  %1027 = fneg fast float %1026
  %1028 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %1029 = load float, ptr addrspace(2) %1028, align 8, !tbaa !54, !alias.scope !28
  %1030 = fmul fast float %1029, 1.600000e-01
  %1031 = tail call fast float @air.fast_fract.f32(float %1030) #6
  %1032 = tail call fast float @air.mix.f32(float %1027, float %1026, float %1031) #6
  %1033 = tail call fast float @air.dot.v2f32(<2 x float> %16, <2 x float> <float 8.000000e-01, float 6.000000e-01>) #6
  %1034 = fsub fast float %1033, %1032
  %1035 = fmul fast float %1034, %1034
  %1036 = fmul fast float %1035, f0xC2CC14E6
  %1037 = tail call fast float @air.fast_exp.f32(float %1036) #6
  %1038 = fmul fast float %1019, 4.500000e-01
  %1039 = fmul fast float %1038, %1037
  %1040 = shufflevector <4 x float> %1016, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %1041 = shufflevector <4 x float> %1016, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %1042 = insertelement <3 x float> poison, float %1039, i64 0
  %1043 = shufflevector <3 x float> %1042, <3 x float> poison, <3 x i32> zeroinitializer
  %1044 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %1040, <3 x float> %1041, <3 x float> %1043) #6
  %1045 = shufflevector <3 x float> %1044, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %1046 = shufflevector <4 x float> %1045, <4 x float> %1016, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  %1047 = extractelement <4 x float> %1016, i64 3
  br label %1048

1048:                                             ; preds = %1024, %1015
  %1049 = phi float [ %1047, %1024 ], [ %1021, %1015 ]
  %1050 = phi <4 x float> [ %1046, %1024 ], [ %1016, %1015 ]
  %1051 = fmul fast float %684, 2.500000e+01
  %1052 = tail call fast float @air.fast_clamp.f32(float %1051, float 0.000000e+00, float 1.000000e+00) #6
  %1053 = fmul fast float %1052, %1052
  %1054 = fmul fast float %1052, 2.000000e+00
  %1055 = fsub fast float 3.000000e+00, %1054
  %1056 = fmul fast float %1053, %1055
  %1057 = fsub fast float 1.000000e+00, %1056
  %1058 = fcmp fast oge float %684, 0.000000e+00
  %1059 = tail call fast float @air.convert.f.f32.u.i1(i1 %1058) #6
  %1060 = fmul fast float %1059, 4.000000e-01
  %1061 = fmul fast float %1060, %1057
  %1062 = insertelement <4 x float> <float 0.000000e+00, float 0.000000e+00, float 0.000000e+00, float poison>, float %1061, i64 3
  %1063 = fsub fast float 1.000000e+00, %1049
  %1064 = insertelement <4 x float> poison, float %1063, i64 0
  %1065 = shufflevector <4 x float> %1064, <4 x float> poison, <4 x i32> zeroinitializer
  %1066 = fmul fast <4 x float> %1062, %1065
  %1067 = fadd fast <4 x float> %1066, %1050
  ret <4 x float> %1067
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define internal fastcc <3 x float> @_ZL8gr_clothfff8GR_Paint(float noundef %0, float noundef %1, float noundef %2, <3 x float> %3, <3 x float> %4, float %5) unnamed_addr #2 {
  %7 = fcmp fast ogt float %5, 1.500000e+00
  br i1 %7, label %8, label %32

8:                                                ; preds = %6
  %9 = fmul fast float %2, %0
  %10 = fadd fast float %9, %1
  %11 = fmul fast float %2, 1.600000e+00
  %12 = fdiv fast float %10, %11
  %13 = tail call fast float @air.fast_fract.f32(float %12) #6
  %14 = fmul fast float %13, f0x41855556
  %15 = tail call fast float @air.fast_clamp.f32(float %14, float 0.000000e+00, float 1.000000e+00) #6
  %16 = fmul fast float %15, %15
  %17 = fmul fast float %15, 2.000000e+00
  %18 = fsub fast float 3.000000e+00, %17
  %19 = fmul fast float %16, %18
  %20 = fadd fast float %13, -5.000000e-01
  %21 = fmul fast float %20, f0x41855555
  %22 = tail call fast float @air.fast_clamp.f32(float %21, float 0.000000e+00, float 1.000000e+00) #6
  %23 = fmul fast float %22, %22
  %24 = fmul fast float %22, 2.000000e+00
  %25 = fsub fast float 3.000000e+00, %24
  %26 = fmul fast float %23, %25
  %27 = fsub fast float 1.000000e+00, %26
  %28 = fmul fast float %19, %27
  %29 = insertelement <3 x float> poison, float %28, i64 0
  %30 = shufflevector <3 x float> %29, <3 x float> poison, <3 x i32> zeroinitializer
  %31 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %3, <3 x float> %4, <3 x float> %30) #6
  br label %55

32:                                               ; preds = %6
  %33 = fcmp fast ogt float %5, 5.000000e-01
  br i1 %33, label %34, label %55

34:                                               ; preds = %32
  %35 = tail call fast float @air.fast_fabs.f32(float %0) #6
  %36 = fadd fast float %35, -6.000000e-01
  %37 = fmul fast float %36, f0x41C8000D
  %38 = tail call fast float @air.fast_clamp.f32(float %37, float 0.000000e+00, float 1.000000e+00) #6
  %39 = fmul fast float %38, %38
  %40 = fmul fast float %38, 2.000000e+00
  %41 = fsub fast float 3.000000e+00, %40
  %42 = fmul fast float %39, %41
  %43 = fadd fast float %35, f0xBF51EB85
  %44 = fmul fast float %43, f0x41C7FFF9
  %45 = tail call fast float @air.fast_clamp.f32(float %44, float 0.000000e+00, float 1.000000e+00) #6
  %46 = fmul fast float %45, %45
  %47 = fmul fast float %45, 2.000000e+00
  %48 = fsub fast float 3.000000e+00, %47
  %49 = fmul fast float %46, %48
  %50 = fsub fast float 1.000000e+00, %49
  %51 = fmul fast float %42, %50
  %52 = insertelement <3 x float> poison, float %51, i64 0
  %53 = shufflevector <3 x float> %52, <3 x float> poison, <3 x i32> zeroinitializer
  %54 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %3, <3 x float> %4, <3 x float> %53) #6
  br label %55

55:                                               ; preds = %34, %32, %8
  %56 = phi <3 x float> [ %31, %8 ], [ %54, %34 ], [ %3, %32 ]
  ret <3 x float> %56
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define internal fastcc { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } @_ZL7gr_loopii(i32 noundef %0, i32 noundef %1) unnamed_addr #3 {
  %3 = icmp eq i32 %0, 0
  %4 = icmp eq i32 %0, 1
  %5 = select i1 %4, i32 6, i32 3
  %6 = select i1 %3, i32 8, i32 %5
  %7 = select fast i1 %4, float f0x3F733333, float 1.700000e+00
  %8 = select fast i1 %3, float 2.000000e-01, float %7
  %9 = mul i32 %0, -1640531535
  %10 = mul i32 %1, -2048144777
  %11 = add i32 %10, %9
  %12 = mul i32 %11, 747796405
  %13 = add i32 %12, 258269778
  %14 = lshr i32 %13, 28
  %15 = add nuw nsw i32 %14, 4
  %16 = lshr i32 %13, %15
  %17 = xor i32 %16, %13
  %18 = mul i32 %17, 277803737
  %19 = lshr i32 %18, 22
  %20 = xor i32 %19, %18
  %21 = tail call fast float @air.convert.f.f32.u.i32(i32 %20) #6
  %22 = add i32 %9, 1401181143
  %23 = add i32 %22, %10
  %24 = mul i32 %23, 747796405
  %25 = add i32 %24, 258269778
  %26 = lshr i32 %25, 28
  %27 = add nuw nsw i32 %26, 4
  %28 = lshr i32 %25, %27
  %29 = xor i32 %28, %25
  %30 = mul i32 %29, 277803737
  %31 = lshr i32 %30, 22
  %32 = xor i32 %31, %30
  %33 = tail call fast float @air.convert.f.f32.u.i32(i32 %32) #6
  %34 = add i32 %9, 147926525
  %35 = add i32 %34, %10
  %36 = mul i32 %35, 747796405
  %37 = add i32 %36, 258269778
  %38 = lshr i32 %37, 28
  %39 = add nuw nsw i32 %38, 4
  %40 = lshr i32 %37, %39
  %41 = xor i32 %40, %37
  %42 = mul i32 %41, 277803737
  %43 = lshr i32 %42, 22
  %44 = xor i32 %43, %42
  %45 = tail call fast float @air.convert.f.f32.u.i32(i32 %44) #6
  %46 = select fast i1 %4, float 4.200000e-01, float 3.300000e-01
  %47 = select fast i1 %3, float 5.200000e-01, float %46
  %48 = select fast i1 %4, float 2.400000e-01, float 2.200000e-01
  %49 = select fast i1 %3, float 2.500000e-01, float %48
  %50 = fmul fast float %45, f0x2DF5C28F
  %51 = fadd fast float %50, f0x3F70A3D7
  %52 = fmul fast float %51, %47
  %53 = tail call fast float @air.convert.f.f32.s.i32(i32 %1) #6
  %54 = fmul fast float %21, f0x2EAE147B
  %55 = fadd fast float %54, -1.700000e-01
  %56 = fadd fast float %55, %53
  %57 = fmul fast float %56, f0x40C90FDB
  %58 = tail call fast float @air.convert.f.f32.s.i32(i32 %6) #6
  %59 = fdiv fast float %57, %58
  %60 = fadd fast float %59, %8
  %61 = fmul fast float %33, f0x2ECCCCCD
  %62 = fadd fast float %61, -2.000000e-01
  %63 = fadd fast float %62, %60
  %64 = fmul fast float %45, f0x2E6147AE
  %65 = select i1 %4, float f0x3F30A3D7, float 1.010000e+00
  %66 = select i1 %3, float f0x3E428F5D, float %65
  %67 = fadd fast float %66, %64
  %68 = tail call fast float @air.fast_cos.f32(float %63) #6
  %69 = tail call fast float @air.fast_sin.f32(float %63) #6
  %70 = insertelement <3 x float> <float poison, float poison, float 0.000000e+00>, float %68, i64 0
  %71 = insertelement <3 x float> %70, float %69, i64 1
  %72 = fneg fast float %69
  %73 = insertelement <3 x float> <float poison, float poison, float 0.000000e+00>, float %72, i64 0
  %74 = insertelement <3 x float> %73, float %68, i64 1
  %75 = tail call fast float @air.fast_cos.f32(float %67) #6
  %76 = insertelement <3 x float> poison, float %75, i64 0
  %77 = shufflevector <3 x float> %76, <3 x float> poison, <3 x i32> zeroinitializer
  %78 = fmul fast <3 x float> %77, %71
  %79 = tail call fast float @air.fast_sin.f32(float %67) #6
  %80 = insertelement <3 x float> <float 0.000000e+00, float 0.000000e+00, float poison>, float %79, i64 2
  %81 = fadd fast <3 x float> %78, %80
  %82 = insertelement <3 x float> <float 0.000000e+00, float 0.000000e+00, float poison>, float %75, i64 2
  %83 = insertelement <3 x float> poison, float %79, i64 0
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> zeroinitializer
  %85 = fmul fast <3 x float> %84, %71
  %86 = fsub fast <3 x float> %82, %85
  %87 = fmul fast float %52, 9.300000e-01
  %88 = insertelement <3 x float> poison, float %87, i64 0
  %89 = shufflevector <3 x float> %88, <3 x float> poison, <3 x i32> zeroinitializer
  %90 = fmul fast <3 x float> %81, %89
  %91 = tail call fast float @air.fast_cos.f32(float %60) #6
  %92 = tail call fast float @air.fast_sin.f32(float %60) #6
  %93 = insertelement <3 x float> <float poison, float poison, float 0.000000e+00>, float %91, i64 0
  %94 = insertelement <3 x float> %93, float %92, i64 1
  %95 = icmp eq i32 %0, 2
  %96 = select fast i1 %95, float 7.000000e-02, float 0.000000e+00
  %97 = insertelement <3 x float> poison, float %96, i64 0
  %98 = shufflevector <3 x float> %97, <3 x float> poison, <3 x i32> zeroinitializer
  %99 = fmul fast <3 x float> %94, %98
  %100 = fadd fast <3 x float> %99, <float 0.000000e+00, float 0.000000e+00, float 3.000000e-02>
  %101 = fadd fast <3 x float> %100, %90
  %102 = insertvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } undef, <3 x float> %81, 0
  %103 = insertvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %102, <3 x float> %86, 1
  %104 = insertvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %103, <3 x float> %74, 2
  %105 = insertvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %104, <3 x float> %101, 3
  %106 = insertvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %105, float %52, 4
  %107 = insertvalue { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %106, float %49, 5
  ret { <3 x float>, <3 x float>, <3 x float>, <3 x float>, float, float } %107
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fabs.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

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

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #7

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="0" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #4 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind willreturn memory(none) }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { nounwind }
attributes #9 = { nobuiltin "no-builtins" }
attributes #10 = { nobuiltin nounwind "no-builtins" }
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
!15 = !{ptr @gr_gift_ribbon_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 72, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 72, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"GR_Uniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"aspect", i32 20, i32 4, i32 0, !"float", !"bow", i32 24, i32 4, i32 0, !"float", !"style", i32 28, i32 4, i32 0, !"float", !"thickness", i32 32, i32 4, i32 0, !"float", !"size", i32 36, i32 4, i32 0, !"float", !"hue", i32 40, i32 4, i32 0, !"float", !"saturation", i32 44, i32 4, i32 0, !"float", !"accentHue", i32 48, i32 4, i32 0, !"float", !"accentSaturation", i32 52, i32 4, i32 0, !"float", !"shine", i32 56, i32 4, i32 0, !"float", !"vertical", i32 60, i32 4, i32 0, !"float", !"horizontal", i32 64, i32 4, i32 0, !"float", !"rotation"}
!23 = !{!24, !25, i64 16}
!24 = !{!"_ZTS11GR_Uniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36, !25, i64 40, !25, i64 44, !25, i64 48, !25, i64 52, !25, i64 56, !25, i64 60, !25, i64 64}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(gr_gift_ribbon_frag)"}
!31 = !{!24, !25, i64 36}
!32 = !{!24, !25, i64 40}
!33 = !{!24, !25, i64 44}
!34 = !{!24, !25, i64 48}
!35 = !{!24, !25, i64 24}
!36 = !{!24, !25, i64 56}
!37 = !{!24, !25, i64 60}
!38 = !{!24, !25, i64 20}
!39 = !{!24, !25, i64 28}
!40 = !{!24, !25, i64 64}
!41 = !{!24, !25, i64 32}
!42 = distinct !{!42, !43}
!43 = !{!"llvm.loop.mustprogress"}
!44 = distinct !{!44, !43}
!45 = distinct !{!45, !43}
!46 = !{!26, !26, i64 0}
!47 = !{!25, !25, i64 0}
!48 = !{!49, !49, i64 0}
!49 = !{!"int", !26, i64 0}
!50 = distinct !{!50, !43}
!51 = distinct !{!51, !43}
!52 = distinct !{!52, !43}
!53 = !{!24, !25, i64 52}
!54 = !{!24, !25, i64 0}
