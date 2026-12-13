; ModuleID = 'air/102.bc'
source_filename = "neon_contour_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @neon_contour_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !alias.scope !23
  %6 = extractelement <2 x float> %5, i64 0
  %7 = tail call fast float @air.fast_fmax.f32(float %6, float 1.000000e+00) #4
  %8 = extractelement <2 x float> %5, i64 1
  %9 = tail call fast float @air.fast_fmax.f32(float %8, float 1.000000e+00) #4
  %10 = fdiv fast float %7, %9
  %11 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %12 = insertelement <2 x float> <float poison, float 1.000000e+00>, float %10, i64 0
  %13 = fmul fast <2 x float> %12, %11
  %14 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !26, !alias.scope !23
  %16 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %17 = load float, ptr addrspace(2) %16, align 8, !tbaa !31, !alias.scope !23
  %18 = tail call fast float @air.fast_clamp.f32(float %17, float 0.000000e+00, float 1.000000e+00) #4
  %19 = tail call fast float @air.mix.f32(float 2.250000e+00, float 7.750000e+00, float %18) #4
  %20 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %21 = load float, ptr addrspace(2) %20, align 8, !tbaa !32, !alias.scope !23
  %22 = tail call fast float @air.fast_clamp.f32(float %21, float 0.000000e+00, float 1.000000e+00) #4
  %23 = insertelement <2 x float> poison, float %19, i64 0
  %24 = shufflevector <2 x float> %23, <2 x float> poison, <2 x i32> zeroinitializer
  %25 = fmul fast <2 x float> %24, %13
  %26 = fmul fast float %15, 1.900000e-01
  %27 = tail call fast float @air.fast_sin.f32(float %26) #4
  %28 = insertelement <2 x float> undef, float %27, i64 0
  %29 = fmul fast float %15, 1.500000e-01
  %30 = tail call fast float @air.fast_cos.f32(float %29) #4
  %31 = insertelement <2 x float> %28, float %30, i64 1
  %32 = insertelement <2 x float> poison, float %22, i64 0
  %33 = fmul fast <2 x float> %32, <float 5.500000e-01, float poison>
  %34 = shufflevector <2 x float> %33, <2 x float> poison, <2 x i32> zeroinitializer
  %35 = fmul fast <2 x float> %34, %31
  %36 = fmul fast <2 x float> %25, splat (float 4.800000e-01)
  %37 = fadd fast <2 x float> %35, %36
  %38 = fmul fast float %15, 3.200000e-01
  %39 = tail call fast fastcc float @_ZL8ncon_fbmDv2_fff(<2 x float> noundef %37, float noundef %38, float noundef %22) #7
  %40 = insertelement <2 x float> undef, float %39, i64 0
  %41 = fmul fast <2 x float> %25, splat (float 5.200000e-01)
  %42 = shufflevector <2 x float> %41, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %43 = fsub fast <2 x float> %42, %35
  %44 = fneg fast float %15
  %45 = fmul fast float %15, -2.600000e-01
  %46 = tail call fast fastcc float @_ZL8ncon_fbmDv2_fff(<2 x float> noundef %43, float noundef %45, float noundef %22) #7
  %47 = insertelement <2 x float> %40, float %46, i64 1
  %48 = fadd fast <2 x float> %47, splat (float -5.000000e-01)
  %49 = tail call fast float @air.mix.f32(float 3.500000e-01, float 2.200000e+00, float %22) #4
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fmul fast <2 x float> %51, %48
  %53 = fadd fast <2 x float> %52, %25
  %54 = tail call fast float @air.mix.f32(float 3.500000e-02, float 1.800000e-01, float %22) #4
  %55 = fmul fast float %54, %15
  %56 = insertelement <2 x float> undef, float %55, i64 0
  %57 = tail call fast float @air.mix.f32(float 2.500000e-02, float 1.300000e-01, float %22) #4
  %58 = fmul fast float %57, %44
  %59 = insertelement <2 x float> %56, float %58, i64 1
  %60 = fadd fast <2 x float> %53, %59
  %61 = fmul fast float %15, 4.200000e-01
  %62 = tail call fast fastcc float @_ZL8ncon_fbmDv2_fff(<2 x float> noundef %60, float noundef %61, float noundef %22) #7
  %63 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %64 = load float, ptr addrspace(2) %63, align 4, !tbaa !33, !alias.scope !23
  %65 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.460000e+00, float %64) #4
  %66 = insertelement <2 x float> poison, float %65, i64 0
  %67 = shufflevector <2 x float> %66, <2 x float> poison, <2 x i32> zeroinitializer
  %68 = fmul fast <2 x float> %67, %60
  %69 = fmul fast <2 x float> %48, splat (float 8.500000e-01)
  %70 = fadd fast <2 x float> %68, %69
  %71 = fmul fast float %15, 5.000000e-01
  %72 = fmul fast float %15, -5.000000e-01
  %73 = fmul fast float %22, 2.300000e-01
  %74 = fsub fast float -4.100000e-01, %73
  br label %75

75:                                               ; preds = %75, %3
  %76 = phi float [ 0.000000e+00, %3 ], [ %171, %75 ]
  %77 = phi float [ 5.000000e-01, %3 ], [ %190, %75 ]
  %78 = phi float [ 0.000000e+00, %3 ], [ %172, %75 ]
  %79 = phi i32 [ 0, %3 ], [ %191, %75 ]
  %80 = phi <2 x float> [ %70, %3 ], [ %189, %75 ]
  %81 = tail call fast float @air.convert.f.f32.s.i32(i32 %79) #4
  %82 = fmul fast float %81, 5.000000e-02
  %83 = fadd fast float %82, 1.000000e-01
  %84 = fmul fast float %72, %83
  %85 = insertelement <2 x float> undef, float %84, i64 0
  %86 = fmul fast float %81, 3.000000e-02
  %87 = fadd fast float %86, 1.900000e-01
  %88 = fmul fast float %87, %71
  %89 = insertelement <2 x float> %85, float %88, i64 1
  %90 = fadd fast <2 x float> %89, %80
  %91 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %90) #4
  %92 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %90, i32 0) #8
  %93 = fmul fast <2 x float> %92, %92
  %94 = fmul fast <2 x float> %92, splat (float 2.000000e+00)
  %95 = fsub fast <2 x float> splat (float 3.000000e+00), %94
  %96 = fmul fast <2 x float> %93, %95
  %97 = shufflevector <2 x float> %91, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %98 = fmul fast <3 x float> %97, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %99 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %98, i32 0) #8
  %100 = fadd fast <3 x float> %99, splat (float 3.131000e+01)
  %101 = shufflevector <3 x float> %100, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %102 = tail call fast float @air.dot.v3f32(<3 x float> %99, <3 x float> %101) #4
  %103 = insertelement <3 x float> poison, float %102, i64 0
  %104 = shufflevector <3 x float> %103, <3 x float> poison, <3 x i32> zeroinitializer
  %105 = fadd fast <3 x float> %104, %99
  %106 = extractelement <3 x float> %105, i64 0
  %107 = extractelement <3 x float> %105, i64 1
  %108 = fadd fast float %106, %107
  %109 = extractelement <3 x float> %105, i64 2
  %110 = fmul fast float %108, %109
  %111 = tail call fast float @air.fast_fract.f32(float %110) #4
  %112 = fadd fast <2 x float> %91, <float 1.000000e+00, float 0.000000e+00>
  %113 = shufflevector <2 x float> %112, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %114 = fmul fast <3 x float> %113, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %115 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %114, i32 0) #8
  %116 = fadd fast <3 x float> %115, splat (float 3.131000e+01)
  %117 = shufflevector <3 x float> %116, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %118 = tail call fast float @air.dot.v3f32(<3 x float> %115, <3 x float> %117) #4
  %119 = insertelement <3 x float> poison, float %118, i64 0
  %120 = shufflevector <3 x float> %119, <3 x float> poison, <3 x i32> zeroinitializer
  %121 = fadd fast <3 x float> %120, %115
  %122 = extractelement <3 x float> %121, i64 0
  %123 = extractelement <3 x float> %121, i64 1
  %124 = fadd fast float %122, %123
  %125 = extractelement <3 x float> %121, i64 2
  %126 = fmul fast float %124, %125
  %127 = tail call fast float @air.fast_fract.f32(float %126) #4
  %128 = fadd fast <2 x float> %91, <float 0.000000e+00, float 1.000000e+00>
  %129 = shufflevector <2 x float> %128, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %130 = fmul fast <3 x float> %129, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %131 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %130, i32 0) #8
  %132 = fadd fast <3 x float> %131, splat (float 3.131000e+01)
  %133 = shufflevector <3 x float> %132, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %134 = tail call fast float @air.dot.v3f32(<3 x float> %131, <3 x float> %133) #4
  %135 = insertelement <3 x float> poison, float %134, i64 0
  %136 = shufflevector <3 x float> %135, <3 x float> poison, <3 x i32> zeroinitializer
  %137 = fadd fast <3 x float> %136, %131
  %138 = extractelement <3 x float> %137, i64 0
  %139 = extractelement <3 x float> %137, i64 1
  %140 = fadd fast float %138, %139
  %141 = extractelement <3 x float> %137, i64 2
  %142 = fmul fast float %140, %141
  %143 = tail call fast float @air.fast_fract.f32(float %142) #4
  %144 = fadd fast <2 x float> %91, splat (float 1.000000e+00)
  %145 = shufflevector <2 x float> %144, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %146 = fmul fast <3 x float> %145, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %147 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %146, i32 0) #8
  %148 = fadd fast <3 x float> %147, splat (float 3.131000e+01)
  %149 = shufflevector <3 x float> %148, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %150 = tail call fast float @air.dot.v3f32(<3 x float> %147, <3 x float> %149) #4
  %151 = insertelement <3 x float> poison, float %150, i64 0
  %152 = shufflevector <3 x float> %151, <3 x float> poison, <3 x i32> zeroinitializer
  %153 = fadd fast <3 x float> %152, %147
  %154 = extractelement <3 x float> %153, i64 0
  %155 = extractelement <3 x float> %153, i64 1
  %156 = fadd fast float %154, %155
  %157 = extractelement <3 x float> %153, i64 2
  %158 = fmul fast float %156, %157
  %159 = tail call fast float @air.fast_fract.f32(float %158) #4
  %160 = extractelement <2 x float> %96, i64 0
  %161 = tail call fast float @air.mix.f32(float %111, float %127, float %160) #4
  %162 = tail call fast float @air.mix.f32(float %143, float %159, float %160) #4
  %163 = extractelement <2 x float> %96, i64 1
  %164 = tail call fast float @air.mix.f32(float %161, float %162, float %163) #4
  %165 = fmul fast float %164, 2.000000e+00
  %166 = fadd fast float %165, -1.000000e+00
  %167 = tail call fast float @air.fast_fabs.f32(float %166) #4
  %168 = fsub fast float 1.000000e+00, %167
  %169 = fmul fast float %168, %168
  %170 = fmul fast float %169, %77
  %171 = fadd fast float %170, %76
  %172 = fadd fast float %78, %77
  %173 = fmul fast float %81, 4.000000e-02
  %174 = fadd fast float %173, 2.070000e+00
  %175 = insertelement <2 x float> poison, float %174, i64 0
  %176 = shufflevector <2 x float> %175, <2 x float> poison, <2 x i32> zeroinitializer
  %177 = fmul fast <2 x float> %176, %80
  %178 = tail call fast float @air.fast_sin.f32(float %74) #4
  %179 = tail call fast float @air.fast_cos.f32(float %74) #4
  %180 = extractelement <2 x float> %177, i64 0
  %181 = fmul fast float %179, %180
  %182 = extractelement <2 x float> %177, i64 1
  %183 = fmul fast float %178, %182
  %184 = fsub fast float %181, %183
  %185 = insertelement <2 x float> undef, float %184, i64 0
  %186 = fmul fast float %178, %180
  %187 = fmul fast float %179, %182
  %188 = fadd fast float %187, %186
  %189 = insertelement <2 x float> %185, float %188, i64 1
  %190 = fmul fast float %77, 4.800000e-01
  %191 = add nuw nsw i32 %79, 1
  %192 = icmp eq i32 %191, 4
  br i1 %192, label %193, label %75, !llvm.loop !34

193:                                              ; preds = %75
  %194 = tail call fast float @air.fast_fmax.f32(float %172, float f0x38D1B717) #4
  %195 = fdiv fast float %171, %194
  %196 = tail call fast float @air.mix.f32(float 1.550000e+00, float 3.250000e+00, float %64) #4
  %197 = insertelement <2 x float> poison, float %196, i64 0
  %198 = shufflevector <2 x float> %197, <2 x float> poison, <2 x i32> zeroinitializer
  %199 = fmul fast <2 x float> %198, %60
  %200 = fmul fast <2 x float> %48, splat (float 6.500000e-01)
  %201 = shufflevector <2 x float> %200, <2 x float> poison, <2 x i32> <i32 1, i32 0>
  %202 = fsub fast <2 x float> %199, %201
  %203 = fmul fast float %15, -3.100000e-01
  %204 = tail call fast fastcc float @_ZL8ncon_fbmDv2_fff(<2 x float> noundef %202, float noundef %203, float noundef %22) #7
  %205 = fmul fast float %62, 5.200000e-01
  %206 = fmul fast float %195, 3.800000e-01
  %207 = fadd fast float %206, %205
  %208 = tail call fast float @air.mix.f32(float 6.000000e-02, float 2.000000e-01, float %64) #4
  %209 = fmul fast float %208, %204
  %210 = fadd fast float %207, %209
  %211 = fadd fast float %195, -5.000000e-01
  %212 = tail call fast float @air.mix.f32(float 5.000000e-02, float 2.800000e-01, float %22) #4
  %213 = fmul fast float %212, %211
  %214 = fadd fast float %210, %213
  %215 = tail call fast float @air.fast_clamp.f32(float %214, float 0.000000e+00, float 1.000000e+00) #4
  %216 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %217 = load float, ptr addrspace(2) %216, align 4, !tbaa !36, !alias.scope !23
  %218 = tail call fast float @air.fast_clamp.f32(float %217, float 0.000000e+00, float 1.000000e+00) #4
  %219 = tail call fast float @air.mix.f32(float 6.000000e+00, float 2.100000e+01, float %218) #4
  %220 = fmul fast float %219, %215
  %221 = tail call fast float @air.fast_floor.f32(float %220) #4
  %222 = tail call fast float @air.fast_fract.f32(float %220) #4
  %223 = fsub fast float 1.000000e+00, %222
  %224 = tail call fast float @air.fast_fmin.f32(float %222, float %223) #4
  %225 = tail call fast float @air.fast_clamp.f32(float %64, float 0.000000e+00, float 1.000000e+00) #4
  %226 = tail call fast float @air.mix.f32(float 1.050000e-01, float 2.400000e-02, float %225) #4
  %227 = fsub fast float %224, %226
  %228 = fmul fast float %227, f0x41E49249
  %229 = tail call fast float @air.fast_clamp.f32(float %228, float 0.000000e+00, float 1.000000e+00) #4
  %230 = fmul fast float %229, %229
  %231 = fmul fast float %229, 2.000000e+00
  %232 = fsub fast float 3.000000e+00, %231
  %233 = fmul fast float %230, %232
  %234 = fsub fast float 1.000000e+00, %233
  %235 = fmul fast float %226, 4.200000e-01
  %236 = fadd fast float %222, -5.000000e-01
  %237 = tail call fast float @air.fast_fabs.f32(float %236) #4
  %238 = fsub fast float %237, %235
  %239 = fmul fast float %238, 5.000000e+01
  %240 = tail call fast float @air.fast_clamp.f32(float %239, float 0.000000e+00, float 1.000000e+00) #4
  %241 = fmul fast float %240, %240
  %242 = fmul fast float %240, 2.000000e+00
  %243 = fsub fast float 3.000000e+00, %242
  %244 = fmul fast float %241, %243
  %245 = fsub fast float 1.000000e+00, %244
  %246 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %247 = load float, ptr addrspace(2) %246, align 8, !tbaa !37, !alias.scope !23
  %248 = tail call fast float @air.fast_fmax.f32(float %219, float 1.000000e+00) #4
  %249 = fdiv fast float %221, %248
  %250 = fadd fast float %249, %247
  %251 = tail call fast float @air.mix.f32(float 1.800000e-01, float 3.800000e-01, float %22) #4
  %252 = fmul fast float %251, %215
  %253 = fadd fast float %250, %252
  %254 = insertelement <3 x float> poison, float %253, i64 0
  %255 = shufflevector <3 x float> %254, <3 x float> poison, <3 x i32> zeroinitializer
  %256 = fadd fast <3 x float> %255, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %257 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %256, i32 0) #8
  %258 = fmul fast <3 x float> %257, splat (float 6.000000e+00)
  %259 = fadd fast <3 x float> %258, splat (float -3.000000e+00)
  %260 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %259) #4
  %261 = fadd fast <3 x float> %260, splat (float -1.000000e+00)
  %262 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %261, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %263 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %262, <3 x float> splat (float 9.200000e-01)) #4
  %264 = fmul fast <3 x float> %263, splat (float 9.200000e-01)
  %265 = fadd fast float %253, 7.500000e-02
  %266 = insertelement <3 x float> poison, float %265, i64 0
  %267 = shufflevector <3 x float> %266, <3 x float> poison, <3 x i32> zeroinitializer
  %268 = fadd fast <3 x float> %267, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %269 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %268, i32 0) #8
  %270 = fmul fast <3 x float> %269, splat (float 6.000000e+00)
  %271 = fadd fast <3 x float> %270, splat (float -3.000000e+00)
  %272 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %271) #4
  %273 = fadd fast <3 x float> %272, splat (float -1.000000e+00)
  %274 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %273, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %275 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %274, <3 x float> splat (float 7.200000e-01)) #4
  %276 = fmul fast <3 x float> %275, splat (float 6.800000e-01)
  %277 = fadd fast float %222, -1.000000e-01
  %278 = fmul fast float %277, f0x3F9C18FA
  %279 = tail call fast float @air.fast_clamp.f32(float %278, float 0.000000e+00, float 1.000000e+00) #4
  %280 = fmul fast float %279, %279
  %281 = fmul fast float %279, 2.000000e+00
  %282 = fsub fast float 3.000000e+00, %281
  %283 = fmul fast float %280, %282
  %284 = insertelement <3 x float> poison, float %283, i64 0
  %285 = shufflevector <3 x float> %284, <3 x float> poison, <3 x i32> zeroinitializer
  %286 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %264, <3 x float> %276, <3 x float> %285) #4
  %287 = tail call fast float @air.mix.f32(float 6.400000e-01, float 9.300000e-01, float %64) #4
  %288 = fmul fast float %287, %234
  %289 = fsub fast float 1.000000e+00, %288
  %290 = insertelement <3 x float> poison, float %289, i64 0
  %291 = insertelement <3 x float> poison, float %245, i64 0
  %292 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %293 = load float, ptr addrspace(2) %292, align 8, !tbaa !38, !alias.scope !23
  %294 = tail call fast float @air.mix.f32(float 1.000000e-01, float 3.000000e-01, float %293) #4
  %295 = insertelement <3 x float> poison, float %294, i64 0
  %296 = fmul fast <3 x float> %295, %291
  %297 = fadd fast float %253, 2.000000e-02
  %298 = fmul fast float %234, 1.450000e+00
  %299 = fmul fast float %298, %293
  %300 = insertelement <3 x float> poison, float %297, i64 0
  %301 = shufflevector <3 x float> %300, <3 x float> poison, <3 x i32> zeroinitializer
  %302 = fadd fast <3 x float> %301, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %303 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %302, i32 0) #8
  %304 = fmul fast <3 x float> %303, splat (float 6.000000e+00)
  %305 = fadd fast <3 x float> %304, splat (float -3.000000e+00)
  %306 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %305) #4
  %307 = insertelement <3 x float> poison, float %299, i64 0
  %308 = shufflevector <3 x float> %307, <3 x float> poison, <3 x i32> zeroinitializer
  %309 = fadd fast <3 x float> %306, splat (float -1.000000e+00)
  %310 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %309, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %311 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %310, <3 x float> splat (float 8.600000e-01)) #4
  %312 = fmul fast <3 x float> %311, %308
  %313 = fadd fast float %253, 1.800000e-01
  %314 = fmul fast float %245, 4.800000e-01
  %315 = fmul fast float %314, %293
  %316 = insertelement <3 x float> poison, float %313, i64 0
  %317 = shufflevector <3 x float> %316, <3 x float> poison, <3 x i32> zeroinitializer
  %318 = fadd fast <3 x float> %317, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %319 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %318, i32 0) #8
  %320 = fmul fast <3 x float> %319, splat (float 6.000000e+00)
  %321 = fadd fast <3 x float> %320, splat (float -3.000000e+00)
  %322 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %321) #4
  %323 = insertelement <3 x float> poison, float %315, i64 0
  %324 = shufflevector <3 x float> %323, <3 x float> poison, <3 x i32> zeroinitializer
  %325 = fadd fast <3 x float> %322, splat (float -1.000000e+00)
  %326 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %325, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %327 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %326, <3 x float> splat (float 7.200000e-01)) #4
  %328 = fmul fast <3 x float> %327, %324
  %329 = fadd fast <3 x float> %296, %290
  %330 = shufflevector <3 x float> %329, <3 x float> poison, <3 x i32> zeroinitializer
  %331 = fmul fast <3 x float> %330, %286
  %332 = fadd fast <3 x float> %331, %312
  %333 = fadd fast <3 x float> %332, %328
  %334 = fmul fast <2 x float> %1, splat (float 4.000000e-01)
  %335 = fmul fast <2 x float> %334, %5
  %336 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %335) #4
  %337 = fmul fast float %15, 1.000000e+01
  %338 = tail call fast float @air.fast_floor.f32(float %337) #4
  %339 = insertelement <2 x float> poison, float %338, i64 0
  %340 = shufflevector <2 x float> %339, <2 x float> poison, <2 x i32> zeroinitializer
  %341 = fadd fast <2 x float> %340, %336
  %342 = shufflevector <2 x float> %341, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %343 = fmul fast <3 x float> %342, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %344 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %343, i32 0) #8
  %345 = fadd fast <3 x float> %344, splat (float 3.131000e+01)
  %346 = shufflevector <3 x float> %345, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %347 = tail call fast float @air.dot.v3f32(<3 x float> %344, <3 x float> %346) #4
  %348 = insertelement <3 x float> poison, float %347, i64 0
  %349 = shufflevector <3 x float> %348, <3 x float> poison, <3 x i32> zeroinitializer
  %350 = fadd fast <3 x float> %349, %344
  %351 = extractelement <3 x float> %350, i64 0
  %352 = extractelement <3 x float> %350, i64 1
  %353 = fadd fast float %351, %352
  %354 = extractelement <3 x float> %350, i64 2
  %355 = fmul fast float %353, %354
  %356 = tail call fast float @air.fast_fract.f32(float %355) #4
  %357 = tail call fast float @air.mix.f32(float 2.000000e-01, float 1.000000e+00, float %22) #4
  %358 = fmul fast float %357, %356
  %359 = tail call fast float @air.mix.f32(float f0x3F70A3D7, float 1.050000e+00, float %358) #4
  %360 = insertelement <3 x float> poison, float %359, i64 0
  %361 = shufflevector <3 x float> %360, <3 x float> poison, <3 x i32> zeroinitializer
  %362 = fmul fast <3 x float> %361, %333
  %363 = tail call fast float @air.dot.v2f32(<2 x float> %13, <2 x float> %13) #4
  %364 = tail call fast float @air.fast_sqrt.f32(float %363) #4
  %365 = fadd fast float %364, -7.200000e-01
  %366 = fmul fast float %365, f0x3FCB2CB3
  %367 = tail call fast float @air.fast_clamp.f32(float %366, float 0.000000e+00, float 1.000000e+00) #4
  %368 = fmul fast float %367, %367
  %369 = fmul fast float %367, 2.000000e+00
  %370 = fsub fast float 3.000000e+00, %369
  %371 = fmul fast float %368, %370
  %372 = fsub fast float 1.000000e+00, %371
  %373 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.000000e+00, float %372) #4
  %374 = insertelement <3 x float> poison, float %373, i64 0
  %375 = shufflevector <3 x float> %374, <3 x float> poison, <3 x i32> zeroinitializer
  %376 = fmul fast <3 x float> %362, %375
  %377 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %376, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %378 = shufflevector <3 x float> %377, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %379 = insertelement <4 x float> %378, float 1.000000e+00, i64 3
  ret <4 x float> %379
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #9
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #9
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #9
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_ZL8ncon_fbmDv2_fff(<2 x float> noundef %0, float noundef %1, float noundef %2) unnamed_addr #5 {
  %4 = fneg fast float %1
  %5 = fmul fast float %2, 2.800000e-01
  %6 = fadd fast float %5, 5.400000e-01
  br label %10

7:                                                ; preds = %10
  %8 = tail call fast float @air.fast_fmax.f32(float %102, float f0x38D1B717) #4
  %9 = fdiv fast float %101, %8
  ret float %9

10:                                               ; preds = %10, %3
  %11 = phi float [ 0.000000e+00, %3 ], [ %101, %10 ]
  %12 = phi i32 [ 0, %3 ], [ %121, %10 ]
  %13 = phi <2 x float> [ %0, %3 ], [ %119, %10 ]
  %14 = phi float [ 0.000000e+00, %3 ], [ %102, %10 ]
  %15 = phi float [ 5.500000e-01, %3 ], [ %120, %10 ]
  %16 = tail call fast float @air.convert.f.f32.s.i32(i32 %12) #4
  %17 = fmul fast float %16, 4.000000e-02
  %18 = fadd fast float %17, 1.700000e-01
  %19 = fmul fast float %18, %1
  %20 = insertelement <2 x float> undef, float %19, i64 0
  %21 = fmul fast float %16, 3.000000e-02
  %22 = fadd fast float %21, 1.100000e-01
  %23 = fmul fast float %22, %4
  %24 = insertelement <2 x float> %20, float %23, i64 1
  %25 = fadd fast <2 x float> %24, %13
  %26 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %25) #4
  %27 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %25, i32 0) #8
  %28 = fmul fast <2 x float> %27, %27
  %29 = fmul fast <2 x float> %27, splat (float 2.000000e+00)
  %30 = fsub fast <2 x float> splat (float 3.000000e+00), %29
  %31 = fmul fast <2 x float> %28, %30
  %32 = shufflevector <2 x float> %26, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %33 = fmul fast <3 x float> %32, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %34 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %33, i32 0) #8
  %35 = fadd fast <3 x float> %34, splat (float 3.131000e+01)
  %36 = shufflevector <3 x float> %35, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %37 = tail call fast float @air.dot.v3f32(<3 x float> %34, <3 x float> %36) #4
  %38 = insertelement <3 x float> poison, float %37, i64 0
  %39 = shufflevector <3 x float> %38, <3 x float> poison, <3 x i32> zeroinitializer
  %40 = fadd fast <3 x float> %39, %34
  %41 = extractelement <3 x float> %40, i64 0
  %42 = extractelement <3 x float> %40, i64 1
  %43 = fadd fast float %41, %42
  %44 = extractelement <3 x float> %40, i64 2
  %45 = fmul fast float %43, %44
  %46 = tail call fast float @air.fast_fract.f32(float %45) #4
  %47 = fadd fast <2 x float> %26, <float 1.000000e+00, float 0.000000e+00>
  %48 = shufflevector <2 x float> %47, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %49 = fmul fast <3 x float> %48, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %50 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %49, i32 0) #8
  %51 = fadd fast <3 x float> %50, splat (float 3.131000e+01)
  %52 = shufflevector <3 x float> %51, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %53 = tail call fast float @air.dot.v3f32(<3 x float> %50, <3 x float> %52) #4
  %54 = insertelement <3 x float> poison, float %53, i64 0
  %55 = shufflevector <3 x float> %54, <3 x float> poison, <3 x i32> zeroinitializer
  %56 = fadd fast <3 x float> %55, %50
  %57 = extractelement <3 x float> %56, i64 0
  %58 = extractelement <3 x float> %56, i64 1
  %59 = fadd fast float %57, %58
  %60 = extractelement <3 x float> %56, i64 2
  %61 = fmul fast float %59, %60
  %62 = tail call fast float @air.fast_fract.f32(float %61) #4
  %63 = fadd fast <2 x float> %26, <float 0.000000e+00, float 1.000000e+00>
  %64 = shufflevector <2 x float> %63, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %65 = fmul fast <3 x float> %64, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %66 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %65, i32 0) #8
  %67 = fadd fast <3 x float> %66, splat (float 3.131000e+01)
  %68 = shufflevector <3 x float> %67, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %69 = tail call fast float @air.dot.v3f32(<3 x float> %66, <3 x float> %68) #4
  %70 = insertelement <3 x float> poison, float %69, i64 0
  %71 = shufflevector <3 x float> %70, <3 x float> poison, <3 x i32> zeroinitializer
  %72 = fadd fast <3 x float> %71, %66
  %73 = extractelement <3 x float> %72, i64 0
  %74 = extractelement <3 x float> %72, i64 1
  %75 = fadd fast float %73, %74
  %76 = extractelement <3 x float> %72, i64 2
  %77 = fmul fast float %75, %76
  %78 = tail call fast float @air.fast_fract.f32(float %77) #4
  %79 = fadd fast <2 x float> %26, splat (float 1.000000e+00)
  %80 = shufflevector <2 x float> %79, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 0>
  %81 = fmul fast <3 x float> %80, <float 1.031000e-01, float 9.730000e-02, float 1.099000e-01>
  %82 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %81, i32 0) #8
  %83 = fadd fast <3 x float> %82, splat (float 3.131000e+01)
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %85 = tail call fast float @air.dot.v3f32(<3 x float> %82, <3 x float> %84) #4
  %86 = insertelement <3 x float> poison, float %85, i64 0
  %87 = shufflevector <3 x float> %86, <3 x float> poison, <3 x i32> zeroinitializer
  %88 = fadd fast <3 x float> %87, %82
  %89 = extractelement <3 x float> %88, i64 0
  %90 = extractelement <3 x float> %88, i64 1
  %91 = fadd fast float %89, %90
  %92 = extractelement <3 x float> %88, i64 2
  %93 = fmul fast float %91, %92
  %94 = tail call fast float @air.fast_fract.f32(float %93) #4
  %95 = extractelement <2 x float> %31, i64 0
  %96 = tail call fast float @air.mix.f32(float %46, float %62, float %95) #4
  %97 = tail call fast float @air.mix.f32(float %78, float %94, float %95) #4
  %98 = extractelement <2 x float> %31, i64 1
  %99 = tail call fast float @air.mix.f32(float %96, float %97, float %98) #4
  %100 = fmul fast float %99, %15
  %101 = fadd fast float %100, %11
  %102 = fadd fast float %15, %14
  %103 = fmul fast float %16, 5.000000e-02
  %104 = fadd fast float %103, 1.830000e+00
  %105 = insertelement <2 x float> poison, float %104, i64 0
  %106 = shufflevector <2 x float> %105, <2 x float> poison, <2 x i32> zeroinitializer
  %107 = fmul fast <2 x float> %106, %13
  %108 = tail call fast float @air.fast_sin.f32(float %6) #4
  %109 = tail call fast float @air.fast_cos.f32(float %6) #4
  %110 = extractelement <2 x float> %107, i64 0
  %111 = fmul fast float %109, %110
  %112 = extractelement <2 x float> %107, i64 1
  %113 = fmul fast float %108, %112
  %114 = fsub fast float %111, %113
  %115 = insertelement <2 x float> undef, float %114, i64 0
  %116 = fmul fast float %108, %110
  %117 = fmul fast float %109, %112
  %118 = fadd fast float %117, %116
  %119 = insertelement <2 x float> %115, float %118, i64 1
  %120 = fmul fast float %15, 5.000000e-01
  %121 = add nuw nsw i32 %12, 1
  %122 = icmp eq i32 %121, 5
  br i1 %122, label %7, label %10, !llvm.loop !39
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #6 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #6 align 2 {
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
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { convergent nobuiltin "no-builtins" }
attributes #8 = { nounwind }
attributes #9 = { nounwind memory(none) }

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
!15 = !{ptr @neon_contour_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"NeonContourUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"speed", i32 24, i32 4, i32 0, !"float", !"scale", i32 28, i32 4, i32 0, !"float", !"bands", i32 32, i32 4, i32 0, !"float", !"flow", i32 36, i32 4, i32 0, !"float", !"sharpness", i32 40, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(neon_contour_fragment)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"_ZTS19NeonContourUniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 24}
!32 = !{!27, !28, i64 32}
!33 = !{!27, !28, i64 36}
!34 = distinct !{!34, !35}
!35 = !{!"llvm.loop.mustprogress"}
!36 = !{!27, !28, i64 28}
!37 = !{!27, !28, i64 16}
!38 = !{!27, !28, i64 40}
!39 = distinct !{!39, !35}
