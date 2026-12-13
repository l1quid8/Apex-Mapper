; ModuleID = 'air/160.bc'
source_filename = "psych_candy_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @psych_candy_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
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
  %16 = extractelement <2 x float> %13, i64 1
  %17 = fmul fast float %16, 3.700000e+00
  %18 = fmul fast float %15, 2.800000e-01
  %19 = fadd fast float %17, %18
  %20 = tail call fast float @air.fast_sin.f32(float %19) #4
  %21 = insertelement <2 x float> undef, float %20, i64 0
  %22 = extractelement <2 x float> %13, i64 0
  %23 = fmul fast float %22, 3.200000e+00
  %24 = fmul fast float %15, 2.400000e-01
  %25 = fsub fast float %23, %24
  %26 = tail call fast float @air.fast_cos.f32(float %25) #4
  %27 = insertelement <2 x float> %21, float %26, i64 1
  %28 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %29 = load float, ptr addrspace(2) %28, align 8, !tbaa !31, !alias.scope !23
  %30 = insertelement <2 x float> poison, float %29, i64 0
  %31 = shufflevector <2 x float> %30, <2 x float> poison, <2 x i32> zeroinitializer
  %32 = fmul fast <2 x float> %27, splat (float 1.800000e-01)
  %33 = fmul fast <2 x float> %32, %31
  %34 = fadd fast <2 x float> %33, %13
  %35 = fmul fast float %15, 1.000000e-01
  %36 = tail call fast float @air.dot.v2f32(<2 x float> %13, <2 x float> %13) #4
  %37 = tail call fast float @air.fast_sqrt.f32(float %36) #4
  %38 = fmul fast float %37, 2.000000e+00
  %39 = fadd fast float %38, %35
  %40 = tail call fast float @air.fast_sin.f32(float %39) #4
  %41 = fmul fast float %29, 4.200000e-01
  %42 = fmul fast float %41, %40
  %43 = tail call fast float @air.fast_sin.f32(float %42) #4
  %44 = tail call fast float @air.fast_cos.f32(float %42) #4
  %45 = extractelement <2 x float> %34, i64 0
  %46 = fmul fast float %44, %45
  %47 = extractelement <2 x float> %34, i64 1
  %48 = fmul fast float %47, %43
  %49 = fsub fast float %46, %48
  %50 = insertelement <2 x float> undef, float %49, i64 0
  %51 = fmul fast float %45, %43
  %52 = fmul fast float %44, %47
  %53 = fadd fast float %52, %51
  %54 = insertelement <2 x float> %50, float %53, i64 1
  %55 = tail call fast float @air.dot.v2f32(<2 x float> %54, <2 x float> %54) #4
  %56 = tail call fast float @air.fast_sqrt.f32(float %55) #4
  %57 = fadd fast float %56, 1.000000e-03
  %58 = tail call fast float @air.fast_atan2.f32(float %53, float %49) #4
  %59 = fmul fast float %58, 3.000000e+00
  %60 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %61 = load float, ptr addrspace(2) %60, align 4, !tbaa !32, !alias.scope !23
  %62 = tail call fast float @air.mix.f32(float 3.000000e+00, float 1.000000e+01, float %61) #4
  %63 = fmul fast float %62, %57
  %64 = fmul fast float %15, -4.400000e-01
  %65 = fadd fast float %59, %64
  %66 = fadd fast float %65, %63
  %67 = tail call fast float @air.fast_sin.f32(float %66) #4
  %68 = fmul fast float %53, 4.500000e-01
  %69 = fadd fast float %68, %49
  %70 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %71 = load float, ptr addrspace(2) %70, align 4, !tbaa !33, !alias.scope !23
  %72 = tail call fast float @air.mix.f32(float 2.000000e+00, float 7.000000e+00, float %71) #4
  %73 = fmul fast float %72, %69
  %74 = fmul fast float %15, 2.200000e-01
  %75 = fadd fast float %73, %74
  %76 = tail call fast float @air.fast_sin.f32(float %75) #4
  %77 = tail call fast float @air.mix.f32(float 5.000000e+00, float 1.500000e+01, float %71) #4
  %78 = fmul fast float %77, %57
  %79 = fmul fast float %29, 8.500000e-01
  %80 = fmul fast float %79, %67
  %81 = fmul fast float %61, 3.500000e-01
  %82 = fmul fast float %81, %76
  %83 = fsub fast float %80, %15
  %84 = fadd fast float %83, %82
  %85 = fadd fast float %84, %78
  %86 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %87 = load float, ptr addrspace(2) %86, align 8, !tbaa !34, !alias.scope !23
  %88 = tail call fast float @air.mix.f32(float 2.400000e-01, float 6.000000e-02, float %87) #4
  %89 = tail call fast float @air.fast_fract.f32(float %85) #4
  %90 = fadd fast float %89, -5.000000e-01
  %91 = tail call fast float @air.fast_fabs.f32(float %90) #4
  %92 = fsub fast float %91, %88
  %93 = fmul fast float %92, f0x41F9FFFF
  %94 = tail call fast float @air.fast_clamp.f32(float %93, float 0.000000e+00, float 1.000000e+00) #4
  %95 = fmul fast float %94, %94
  %96 = fmul fast float %94, 2.000000e+00
  %97 = fsub fast float 3.000000e+00, %96
  %98 = fmul fast float %95, %97
  %99 = fsub fast float 1.000000e+00, %98
  %100 = fmul fast float %67, 6.000000e-02
  %101 = fadd fast float %100, 4.800000e-01
  %102 = fadd fast float %101, %85
  %103 = tail call fast float @air.mix.f32(float 1.200000e-01, float 3.000000e-02, float %87) #4
  %104 = tail call fast float @air.fast_fract.f32(float %102) #4
  %105 = fadd fast float %104, -5.000000e-01
  %106 = tail call fast float @air.fast_fabs.f32(float %105) #4
  %107 = fsub fast float %106, %103
  %108 = fmul fast float %107, f0x41F9FFFF
  %109 = tail call fast float @air.fast_clamp.f32(float %108, float 0.000000e+00, float 1.000000e+00) #4
  %110 = fmul fast float %109, %109
  %111 = fmul fast float %109, 2.000000e+00
  %112 = fsub fast float 3.000000e+00, %111
  %113 = fmul fast float %110, %112
  %114 = fsub fast float 1.000000e+00, %113
  %115 = tail call fast float @air.fast_fabs.f32(float %67) #4
  %116 = fmul fast float %115, 5.000000e-01
  %117 = fadd fast float %116, 5.000000e-01
  %118 = tail call fast float @air.mix.f32(float 8.000000e-01, float 3.400000e+00, float %61) #4
  %119 = tail call fast float @air.fast_pow.f32(float %117, float %118) #4
  %120 = fneg fast float %57
  %121 = tail call fast float @air.mix.f32(float 3.500000e+00, float 7.500000e+00, float %87) #4
  %122 = fmul fast float %121, %120
  %123 = tail call fast float @air.fast_exp.f32(float %122) #4
  %124 = fadd fast float %56, f0xBF8645A1
  %125 = fmul fast float %124, f0x3FBF0B75
  %126 = tail call fast float @air.fast_clamp.f32(float %125, float 0.000000e+00, float 1.000000e+00) #4
  %127 = fmul fast float %126, %126
  %128 = fmul fast float %126, 2.000000e+00
  %129 = fsub fast float 3.000000e+00, %128
  %130 = fmul fast float %127, %129
  %131 = fsub fast float 1.000000e+00, %130
  %132 = fmul fast float %85, 5.500000e-02
  %133 = fmul fast float %67, 1.800000e-01
  %134 = fmul fast float %76, 1.000000e-01
  %135 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %136 = load float, ptr addrspace(2) %135, align 8, !tbaa !35, !alias.scope !23
  %137 = fadd fast float %134, %133
  %138 = fadd fast float %137, %132
  %139 = fadd fast float %138, %136
  %140 = fadd fast float %139, 2.000000e-02
  %141 = insertelement <3 x float> poison, float %140, i64 0
  %142 = shufflevector <3 x float> %141, <3 x float> poison, <3 x i32> zeroinitializer
  %143 = fadd fast <3 x float> %142, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %144 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %143, i32 0) #5
  %145 = fmul fast <3 x float> %144, splat (float 6.000000e+00)
  %146 = fadd fast <3 x float> %145, splat (float -3.000000e+00)
  %147 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %146) #4
  %148 = fadd fast <3 x float> %147, splat (float -1.000000e+00)
  %149 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %148, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %150 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %149, <3 x float> splat (float 4.200000e-01)) #4
  %151 = fadd fast float %139, 1.400000e-01
  %152 = insertelement <3 x float> poison, float %151, i64 0
  %153 = shufflevector <3 x float> %152, <3 x float> poison, <3 x i32> zeroinitializer
  %154 = fadd fast <3 x float> %153, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %155 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %154, i32 0) #5
  %156 = fmul fast <3 x float> %155, splat (float 6.000000e+00)
  %157 = fadd fast <3 x float> %156, splat (float -3.000000e+00)
  %158 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %157) #4
  %159 = fadd fast <3 x float> %158, splat (float -1.000000e+00)
  %160 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %159, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %161 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %160, <3 x float> splat (float 6.200000e-01)) #4
  %162 = fadd fast float %139, 5.800000e-01
  %163 = insertelement <3 x float> poison, float %162, i64 0
  %164 = shufflevector <3 x float> %163, <3 x float> poison, <3 x i32> zeroinitializer
  %165 = fadd fast <3 x float> %164, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %166 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %165, i32 0) #5
  %167 = fmul fast <3 x float> %166, splat (float 6.000000e+00)
  %168 = fadd fast <3 x float> %167, splat (float -3.000000e+00)
  %169 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %168) #4
  %170 = fadd fast <3 x float> %169, splat (float -1.000000e+00)
  %171 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %170, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %172 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %171, <3 x float> splat (float 8.000000e-01)) #4
  %173 = fmul fast <3 x float> %172, splat (float 2.800000e-01)
  %174 = fadd fast float %139, f0x3F666666
  %175 = insertelement <3 x float> poison, float %174, i64 0
  %176 = shufflevector <3 x float> %175, <3 x float> poison, <3 x i32> zeroinitializer
  %177 = fadd fast <3 x float> %176, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %178 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %177, i32 0) #5
  %179 = fmul fast <3 x float> %178, splat (float 6.000000e+00)
  %180 = fadd fast <3 x float> %179, splat (float -3.000000e+00)
  %181 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %180) #4
  %182 = fadd fast <3 x float> %181, splat (float -1.000000e+00)
  %183 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %182, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %184 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %183, <3 x float> splat (float 5.200000e-01)) #4
  %185 = fmul fast float %76, 4.000000e-01
  %186 = fadd fast float %67, 4.000000e-01
  %187 = fadd fast float %186, %185
  %188 = fmul fast float %187, f0x3F555555
  %189 = tail call fast float @air.fast_clamp.f32(float %188, float 0.000000e+00, float 1.000000e+00) #4
  %190 = fmul fast float %189, %189
  %191 = fmul fast float %189, 2.000000e+00
  %192 = fsub fast float 3.000000e+00, %191
  %193 = fmul fast float %190, %192
  %194 = insertelement <3 x float> poison, float %193, i64 0
  %195 = shufflevector <3 x float> %194, <3 x float> poison, <3 x i32> zeroinitializer
  %196 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %150, <3 x float> %161, <3 x float> %195) #4
  %197 = fmul fast float %119, %99
  %198 = fadd fast float %197, -6.200000e-01
  %199 = fmul fast float %198, f0x40286BCA
  %200 = tail call fast float @air.fast_clamp.f32(float %199, float 0.000000e+00, float 1.000000e+00) #4
  %201 = fmul fast float %200, %200
  %202 = fmul fast float %200, 2.000000e+00
  %203 = fsub fast float 3.000000e+00, %202
  %204 = fmul fast float %201, %203
  %205 = insertelement <3 x float> poison, float %204, i64 0
  %206 = shufflevector <3 x float> %205, <3 x float> poison, <3 x i32> zeroinitializer
  %207 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %196, <3 x float> %184, <3 x float> %206) #4
  %208 = fmul fast float %99, f0x3F6147AE
  %209 = fmul fast float %119, 4.500000e-01
  %210 = fadd fast float %209, %208
  %211 = insertelement <3 x float> poison, float %210, i64 0
  %212 = shufflevector <3 x float> %211, <3 x float> poison, <3 x i32> zeroinitializer
  %213 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %173, <3 x float> %207, <3 x float> %212) #4
  %214 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %215 = load float, ptr addrspace(2) %214, align 8, !tbaa !36, !alias.scope !23
  %216 = tail call fast float @air.fast_clamp.f32(float %215, float 0.000000e+00, float 1.000000e+00) #4
  %217 = fmul fast float %85, 8.500000e-02
  %218 = fmul fast float %67, 1.400000e-01
  %219 = fmul fast float %76, 8.000000e-02
  %220 = fadd fast float %219, %218
  %221 = fadd fast float %220, %217
  %222 = fadd fast float %221, %136
  %223 = extractelement <3 x float> %213, i64 0
  %224 = extractelement <3 x float> %213, i64 1
  %225 = extractelement <3 x float> %213, i64 2
  %226 = tail call fast float @air.fast_fmax.f32(float %224, float %225) #4
  %227 = tail call fast float @air.fast_fmax.f32(float %223, float %226) #4
  %228 = insertelement <3 x float> poison, float %222, i64 0
  %229 = shufflevector <3 x float> %228, <3 x float> poison, <3 x i32> zeroinitializer
  %230 = fadd fast <3 x float> %229, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %231 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %230, i32 0) #5
  %232 = fmul fast <3 x float> %231, splat (float 6.000000e+00)
  %233 = fadd fast <3 x float> %232, splat (float -3.000000e+00)
  %234 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %233) #4
  %235 = insertelement <3 x float> poison, float %227, i64 0
  %236 = shufflevector <3 x float> %235, <3 x float> poison, <3 x i32> zeroinitializer
  %237 = fadd fast <3 x float> %234, splat (float -1.000000e+00)
  %238 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %237, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %239 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %238, <3 x float> splat (float 9.200000e-01)) #4
  %240 = fmul fast <3 x float> %239, %236
  %241 = insertelement <3 x float> poison, float %216, i64 0
  %242 = shufflevector <3 x float> %241, <3 x float> poison, <3 x i32> zeroinitializer
  %243 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %213, <3 x float> %240, <3 x float> %242) #4
  %244 = fmul fast float %119, 7.400000e-01
  %245 = fadd fast float %244, 4.800000e-01
  %246 = fmul fast float %131, %245
  %247 = insertelement <3 x float> poison, float %246, i64 0
  %248 = shufflevector <3 x float> %247, <3 x float> poison, <3 x i32> zeroinitializer
  %249 = fmul fast <3 x float> %243, %248
  %250 = tail call fast float @air.mix.f32(float 6.600000e-01, float f0x3F733333, float %87) #4
  %251 = fmul fast float %250, %114
  %252 = fsub fast float 1.000000e+00, %251
  %253 = insertelement <3 x float> poison, float %252, i64 0
  %254 = shufflevector <3 x float> %253, <3 x float> poison, <3 x i32> zeroinitializer
  %255 = fmul fast <3 x float> %249, %254
  %256 = fadd fast float %136, 5.000000e-02
  %257 = fadd fast float %222, 8.000000e-02
  %258 = tail call fast float @air.mix.f32(float %256, float %257, float %216) #4
  %259 = tail call fast float @air.mix.f32(float 4.200000e-01, float 9.200000e-01, float %216) #4
  %260 = fmul fast float %87, 5.800000e-01
  %261 = fadd fast float %260, 4.500000e-01
  %262 = fmul fast float %123, %261
  %263 = insertelement <3 x float> poison, float %258, i64 0
  %264 = shufflevector <3 x float> %263, <3 x float> poison, <3 x i32> zeroinitializer
  %265 = fadd fast <3 x float> %264, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %266 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %265, i32 0) #5
  %267 = fmul fast <3 x float> %266, splat (float 6.000000e+00)
  %268 = fadd fast <3 x float> %267, splat (float -3.000000e+00)
  %269 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %268) #4
  %270 = insertelement <3 x float> poison, float %262, i64 0
  %271 = shufflevector <3 x float> %270, <3 x float> poison, <3 x i32> zeroinitializer
  %272 = fadd fast <3 x float> %269, splat (float -1.000000e+00)
  %273 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %272, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %274 = insertelement <3 x float> poison, float %259, i64 0
  %275 = shufflevector <3 x float> %274, <3 x float> poison, <3 x i32> zeroinitializer
  %276 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %273, <3 x float> %275) #4
  %277 = fmul fast <3 x float> %276, %271
  %278 = fadd fast <3 x float> %277, %255
  %279 = fadd fast float %136, f0x3F6147AE
  %280 = fadd fast float %222, 4.200000e-01
  %281 = tail call fast float @air.mix.f32(float %279, float %280, float %216) #4
  %282 = tail call fast float @air.mix.f32(float 5.500000e-01, float f0x3F75C28F, float %216) #4
  %283 = fmul fast float %87, 3.400000e-01
  %284 = fmul fast float %99, %99
  %285 = fmul fast float %284, %283
  %286 = insertelement <3 x float> poison, float %281, i64 0
  %287 = shufflevector <3 x float> %286, <3 x float> poison, <3 x i32> zeroinitializer
  %288 = fadd fast <3 x float> %287, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %289 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %288, i32 0) #5
  %290 = fmul fast <3 x float> %289, splat (float 6.000000e+00)
  %291 = fadd fast <3 x float> %290, splat (float -3.000000e+00)
  %292 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %291) #4
  %293 = insertelement <3 x float> poison, float %285, i64 0
  %294 = shufflevector <3 x float> %293, <3 x float> poison, <3 x i32> zeroinitializer
  %295 = fadd fast <3 x float> %292, splat (float -1.000000e+00)
  %296 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %295, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %297 = insertelement <3 x float> poison, float %282, i64 0
  %298 = shufflevector <3 x float> %297, <3 x float> poison, <3 x i32> zeroinitializer
  %299 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %296, <3 x float> %298) #4
  %300 = fmul fast <3 x float> %299, %294
  %301 = fadd fast <3 x float> %278, %300
  %302 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %301, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %303 = shufflevector <3 x float> %302, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %304 = insertelement <4 x float> %303, float 1.000000e+00, i64 3
  ret <4 x float> %304
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @psych_candy_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PsychedelicCandyWarpUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"speed", i32 24, i32 4, i32 0, !"float", !"rainbow", i32 28, i32 4, i32 0, !"float", !"rings", i32 32, i32 4, i32 0, !"float", !"warp", i32 36, i32 4, i32 0, !"float", !"layers", i32 40, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(psych_candy_fragment)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"_ZTS28PsychedelicCandyWarpUniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 32}
!32 = !{!27, !28, i64 36}
!33 = !{!27, !28, i64 28}
!34 = !{!27, !28, i64 40}
!35 = !{!27, !28, i64 16}
!36 = !{!27, !28, i64 24}
