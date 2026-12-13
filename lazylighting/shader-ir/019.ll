; ModuleID = 'air/019.bc'
source_filename = "psych_velvet_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @psych_velvet_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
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
  %16 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %17 = load float, ptr addrspace(2) %16, align 4, !tbaa !31, !alias.scope !23
  %18 = tail call fast float @air.fast_clamp.f32(float %17, float 0.000000e+00, float 1.000000e+00) #4
  %19 = fmul fast float %18, %18
  %20 = fmul fast float %18, 2.000000e+00
  %21 = fsub fast float 3.000000e+00, %20
  %22 = fmul fast float %19, %21
  %23 = fmul fast float %15, 1.100000e-01
  %24 = tail call fast float @air.fast_sin.f32(float %23) #4
  %25 = fmul fast float %24, %22
  %26 = fmul fast float %25, 1.292000e-01
  %27 = tail call fast float @air.fast_sin.f32(float %26) #4
  %28 = tail call fast float @air.fast_cos.f32(float %26) #4
  %29 = extractelement <2 x float> %13, i64 0
  %30 = fmul fast float %28, %29
  %31 = extractelement <2 x float> %13, i64 1
  %32 = fmul fast float %27, %31
  %33 = fsub fast float %30, %32
  %34 = insertelement <2 x float> undef, float %33, i64 0
  %35 = fmul fast float %27, %29
  %36 = fmul fast float %28, %31
  %37 = fadd fast float %36, %35
  %38 = insertelement <2 x float> %34, float %37, i64 1
  %39 = tail call fast float @air.dot.v2f32(<2 x float> %38, <2 x float> %38) #4
  %40 = tail call fast float @air.fast_sqrt.f32(float %39) #4
  %41 = fadd fast float %40, 8.000000e-04
  %42 = tail call fast float @air.fast_atan2.f32(float %37, float %33) #4
  %43 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %44 = load float, ptr addrspace(2) %43, align 4, !tbaa !32, !alias.scope !23
  %45 = fadd fast float %44, -2.000000e+00
  %46 = fmul fast float %45, 5.000000e-01
  %47 = tail call fast float @air.fast_round.f32(float %46) #4
  %48 = tail call fast float @air.fast_clamp.f32(float %47, float 0.000000e+00, float 4.000000e+00) #4
  %49 = fmul fast float %48, 2.000000e+00
  %50 = fadd fast float %49, 2.000000e+00
  %51 = fmul fast float %48, 2.500000e-01
  %52 = fmul fast float %50, %42
  %53 = fmul fast float %41, 5.000000e+00
  %54 = fmul fast float %15, 4.500000e-01
  %55 = fsub fast float %53, %54
  %56 = tail call fast float @air.fast_sin.f32(float %55) #4
  %57 = fmul fast float %22, 5.700000e-01
  %58 = fmul fast float %57, %56
  %59 = fadd fast float %52, %58
  %60 = tail call fast float @air.fast_cos.f32(float %59) #4
  %61 = tail call fast float @air.mix.f32(float 1.200000e-01, float 4.200000e-01, float %51) #4
  %62 = fmul fast float %61, %60
  %63 = fadd fast float %62, 1.000000e+00
  %64 = fmul fast float %63, %41
  %65 = fdiv fast float f0x40C90FDB, %50
  %66 = fdiv fast float %42, %65
  %67 = fadd fast float %66, 5.000000e-01
  %68 = tail call fast float @air.fast_fract.f32(float %67) #4
  %69 = fadd fast float %68, -5.000000e-01
  %70 = fmul fast float %69, %65
  %71 = tail call fast float @air.fast_cos.f32(float %70) #4
  %72 = fmul fast float %71, %41
  %73 = tail call fast float @air.fast_fabs.f32(float %70) #4
  %74 = fmul fast float %73, 4.000000e+00
  %75 = fdiv fast float %74, %65
  %76 = fsub fast float 1.000000e+00, %75
  %77 = tail call fast float @air.mix.f32(float 0.000000e+00, float 4.200000e-01, float %51) #4
  %78 = fmul fast float %76, %77
  %79 = fadd fast float %78, 1.000000e+00
  %80 = fmul fast float %72, %79
  %81 = tail call fast float @air.mix.f32(float %80, float %64, float %22) #4
  %82 = tail call fast float @air.mix.f32(float %80, float %41, float %22) #4
  %83 = tail call fast float @air.mix.f32(float %76, float %60, float %22) #4
  %84 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %85 = load float, ptr addrspace(2) %84, align 8, !tbaa !33, !alias.scope !23
  %86 = tail call fast float @air.mix.f32(float 4.000000e+00, float 1.200000e+01, float %85) #4
  %87 = fmul fast float %86, %81
  %88 = fsub fast float %87, %15
  %89 = fmul fast float %50, 5.000000e-01
  %90 = fadd fast float %89, 1.000000e+00
  %91 = fmul fast float %90, %42
  %92 = fmul fast float %15, 5.200000e-01
  %93 = fsub fast float %91, %92
  %94 = tail call fast float @air.fast_sin.f32(float %93) #4
  %95 = fmul fast float %22, f0x3E236E2E
  %96 = fmul fast float %95, %94
  %97 = fadd fast float %88, %96
  %98 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %99 = load float, ptr addrspace(2) %98, align 8, !tbaa !34, !alias.scope !23
  %100 = tail call fast float @air.mix.f32(float 2.000000e-01, float 5.500000e-02, float %99) #4
  %101 = tail call fast float @air.fast_fract.f32(float %97) #4
  %102 = fadd fast float %101, -5.000000e-01
  %103 = tail call fast float @air.fast_fabs.f32(float %102) #4
  %104 = fsub fast float %103, %100
  %105 = fmul fast float %104, f0x42055556
  %106 = tail call fast float @air.fast_clamp.f32(float %105, float 0.000000e+00, float 1.000000e+00) #4
  %107 = fmul fast float %106, %106
  %108 = fmul fast float %106, 2.000000e+00
  %109 = fsub fast float 3.000000e+00, %108
  %110 = fmul fast float %107, %109
  %111 = fsub fast float 1.000000e+00, %110
  %112 = fadd fast float %97, 5.000000e-01
  %113 = tail call fast float @air.mix.f32(float 8.000000e-02, float 2.800000e-02, float %99) #4
  %114 = tail call fast float @air.fast_fract.f32(float %112) #4
  %115 = fadd fast float %114, -5.000000e-01
  %116 = tail call fast float @air.fast_fabs.f32(float %115) #4
  %117 = fsub fast float %116, %113
  %118 = fmul fast float %117, f0x42055556
  %119 = tail call fast float @air.fast_clamp.f32(float %118, float 0.000000e+00, float 1.000000e+00) #4
  %120 = fmul fast float %119, %119
  %121 = fmul fast float %119, 2.000000e+00
  %122 = fsub fast float 3.000000e+00, %121
  %123 = fmul fast float %120, %122
  %124 = fsub fast float 1.000000e+00, %123
  %125 = tail call fast float @air.fast_fabs.f32(float %83) #4
  %126 = fmul fast float %125, 5.000000e-01
  %127 = fadd fast float %126, 5.000000e-01
  %128 = tail call fast float @air.fast_pow.f32(float %127, float 1.200000e+00) #4
  %129 = fneg fast float %82
  %130 = tail call fast float @air.mix.f32(float 3.000000e+00, float 8.000000e+00, float %99) #4
  %131 = fmul fast float %130, %129
  %132 = tail call fast float @air.fast_exp.f32(float %131) #4
  %133 = fadd fast float %82, -1.450000e+00
  %134 = fmul fast float %133, -7.299270e-01
  %135 = tail call fast float @air.fast_clamp.f32(float %134, float 0.000000e+00, float 1.000000e+00) #4
  %136 = fmul fast float %135, 2.000000e+00
  %137 = fsub fast float 3.000000e+00, %136
  %138 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %139 = load float, ptr addrspace(2) %138, align 4, !tbaa !35, !alias.scope !23
  %140 = tail call fast float @air.fast_clamp.f32(float %139, float 0.000000e+00, float 1.000000e+00) #4
  %141 = fmul fast float %97, 5.500000e-02
  %142 = fmul fast float %83, 1.500000e-01
  %143 = fmul fast float %82, 1.400000e-01
  %144 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %145 = load float, ptr addrspace(2) %144, align 8, !tbaa !36, !alias.scope !23
  %146 = fadd fast float %142, %143
  %147 = fadd fast float %146, %141
  %148 = fadd fast float %147, %145
  %149 = fadd fast float %148, 1.000000e-01
  %150 = insertelement <3 x float> poison, float %149, i64 0
  %151 = shufflevector <3 x float> %150, <3 x float> poison, <3 x i32> zeroinitializer
  %152 = fadd fast <3 x float> %151, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %153 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %152, i32 0) #5
  %154 = fmul fast <3 x float> %153, splat (float 6.000000e+00)
  %155 = fadd fast <3 x float> %154, splat (float -3.000000e+00)
  %156 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %155) #4
  %157 = fadd fast <3 x float> %156, splat (float -1.000000e+00)
  %158 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %157, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %159 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %158, <3 x float> splat (float 5.800000e-01)) #4
  %160 = fadd fast float %148, 9.200000e-01
  %161 = insertelement <3 x float> poison, float %160, i64 0
  %162 = shufflevector <3 x float> %161, <3 x float> poison, <3 x i32> zeroinitializer
  %163 = fadd fast <3 x float> %162, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %164 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %163, i32 0) #5
  %165 = fmul fast <3 x float> %164, splat (float 6.000000e+00)
  %166 = fadd fast <3 x float> %165, splat (float -3.000000e+00)
  %167 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %166) #4
  %168 = fadd fast <3 x float> %167, splat (float -1.000000e+00)
  %169 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %168, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %170 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %169, <3 x float> splat (float 7.800000e-01)) #4
  %171 = fadd fast float %148, 5.800000e-01
  %172 = insertelement <3 x float> poison, float %171, i64 0
  %173 = shufflevector <3 x float> %172, <3 x float> poison, <3 x i32> zeroinitializer
  %174 = fadd fast <3 x float> %173, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %175 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %174, i32 0) #5
  %176 = fmul fast <3 x float> %175, splat (float 6.000000e+00)
  %177 = fadd fast <3 x float> %176, splat (float -3.000000e+00)
  %178 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %177) #4
  %179 = fadd fast <3 x float> %178, splat (float -1.000000e+00)
  %180 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %179, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %181 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %180, <3 x float> splat (float 7.200000e-01)) #4
  %182 = fmul fast <3 x float> %181, splat (float 2.400000e-01)
  %183 = fmul fast float %97, f0x40C90FDB
  %184 = fmul fast float %83, 2.000000e+00
  %185 = fadd fast float %183, %184
  %186 = tail call fast float @air.fast_sin.f32(float %185) #4
  %187 = fadd fast float %186, 4.500000e-01
  %188 = fmul fast float %187, f0x3F68BA30
  %189 = tail call fast float @air.fast_clamp.f32(float %188, float 0.000000e+00, float 1.000000e+00) #4
  %190 = fmul fast float %189, %189
  %191 = fmul fast float %189, 2.000000e+00
  %192 = fsub fast float 3.000000e+00, %191
  %193 = fmul fast float %190, %192
  %194 = insertelement <3 x float> poison, float %193, i64 0
  %195 = shufflevector <3 x float> %194, <3 x float> poison, <3 x i32> zeroinitializer
  %196 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %159, <3 x float> %170, <3 x float> %195) #4
  %197 = insertelement <3 x float> poison, float %111, i64 0
  %198 = shufflevector <3 x float> %197, <3 x float> poison, <3 x i32> zeroinitializer
  %199 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %182, <3 x float> %196, <3 x float> %198) #4
  %200 = tail call fast float @air.mix.f32(float 2.400000e-01, float 1.000000e+00, float %111) #4
  %201 = tail call fast float @air.mix.f32(float f0x3F6147AE, float 1.000000e+00, float %193) #4
  %202 = fmul fast float %201, %200
  %203 = insertelement <3 x float> poison, float %145, i64 0
  %204 = shufflevector <3 x float> %203, <3 x float> poison, <3 x i32> zeroinitializer
  %205 = fadd fast <3 x float> %204, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %206 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %205, i32 0) #5
  %207 = fmul fast <3 x float> %206, splat (float 6.000000e+00)
  %208 = fadd fast <3 x float> %207, splat (float -3.000000e+00)
  %209 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %208) #4
  %210 = insertelement <3 x float> poison, float %202, i64 0
  %211 = shufflevector <3 x float> %210, <3 x float> poison, <3 x i32> zeroinitializer
  %212 = fadd fast <3 x float> %209, splat (float -1.000000e+00)
  %213 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %212, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %214 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %213, <3 x float> splat (float 7.200000e-01)) #4
  %215 = fmul fast <3 x float> %214, %211
  %216 = insertelement <3 x float> poison, float %140, i64 0
  %217 = shufflevector <3 x float> %216, <3 x float> poison, <3 x i32> zeroinitializer
  %218 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %215, <3 x float> %199, <3 x float> %217) #4
  %219 = fmul fast float %128, f0x3F333333
  %220 = fadd fast float %219, 4.800000e-01
  %221 = fmul fast float %135, %135
  %222 = fmul fast float %221, %220
  %223 = fmul fast float %222, %137
  %224 = insertelement <3 x float> poison, float %223, i64 0
  %225 = shufflevector <3 x float> %224, <3 x float> poison, <3 x i32> zeroinitializer
  %226 = fmul fast <3 x float> %218, %225
  %227 = tail call fast float @air.mix.f32(float 6.400000e-01, float f0x3F70A3D7, float %99) #4
  %228 = fmul fast float %227, %124
  %229 = fsub fast float 1.000000e+00, %228
  %230 = insertelement <3 x float> poison, float %229, i64 0
  %231 = shufflevector <3 x float> %230, <3 x float> poison, <3 x i32> zeroinitializer
  %232 = fmul fast <3 x float> %226, %231
  %233 = fmul fast float %140, 2.000000e-02
  %234 = fadd fast float %145, %233
  %235 = fadd fast float %99, 6.500000e-01
  %236 = fmul fast float %132, %235
  %237 = insertelement <3 x float> poison, float %234, i64 0
  %238 = shufflevector <3 x float> %237, <3 x float> poison, <3 x i32> zeroinitializer
  %239 = fadd fast <3 x float> %238, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %240 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %239, i32 0) #5
  %241 = fmul fast <3 x float> %240, splat (float 6.000000e+00)
  %242 = fadd fast <3 x float> %241, splat (float -3.000000e+00)
  %243 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %242) #4
  %244 = insertelement <3 x float> poison, float %236, i64 0
  %245 = fadd fast <3 x float> %243, splat (float -1.000000e+00)
  %246 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %245, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %247 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %246, <3 x float> splat (float 4.000000e-01)) #4
  %248 = fadd fast float %128, 5.500000e-01
  %249 = insertelement <3 x float> poison, float %248, i64 0
  %250 = fmul fast <3 x float> %244, %249
  %251 = shufflevector <3 x float> %250, <3 x float> poison, <3 x i32> zeroinitializer
  %252 = fmul fast <3 x float> %251, %247
  %253 = fadd fast <3 x float> %252, %232
  %254 = fmul fast float %140, f0x3F6147AE
  %255 = fadd fast float %145, %254
  %256 = fmul fast float %99, 4.200000e-01
  %257 = fmul fast float %111, %111
  %258 = fmul fast float %257, %256
  %259 = insertelement <3 x float> poison, float %255, i64 0
  %260 = shufflevector <3 x float> %259, <3 x float> poison, <3 x i32> zeroinitializer
  %261 = fadd fast <3 x float> %260, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %262 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %261, i32 0) #5
  %263 = fmul fast <3 x float> %262, splat (float 6.000000e+00)
  %264 = fadd fast <3 x float> %263, splat (float -3.000000e+00)
  %265 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %264) #4
  %266 = insertelement <3 x float> poison, float %258, i64 0
  %267 = shufflevector <3 x float> %266, <3 x float> poison, <3 x i32> zeroinitializer
  %268 = fadd fast <3 x float> %265, splat (float -1.000000e+00)
  %269 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %268, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %270 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %269, <3 x float> splat (float 7.200000e-01)) #4
  %271 = fmul fast <3 x float> %270, %267
  %272 = fadd fast <3 x float> %253, %271
  %273 = fadd fast float %82, -8.000000e-01
  %274 = fmul fast float %273, f0x3FD55556
  %275 = tail call fast float @air.fast_clamp.f32(float %274, float 0.000000e+00, float 1.000000e+00) #4
  %276 = fmul fast float %275, %275
  %277 = fmul fast float %275, 2.000000e+00
  %278 = fsub fast float 3.000000e+00, %277
  %279 = fmul fast float %276, %278
  %280 = fsub fast float 1.000000e+00, %279
  %281 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.000000e+00, float %280) #4
  %282 = insertelement <3 x float> poison, float %281, i64 0
  %283 = shufflevector <3 x float> %282, <3 x float> poison, <3 x i32> zeroinitializer
  %284 = fmul fast <3 x float> %283, %272
  %285 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %284, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %286 = shufflevector <3 x float> %285, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %287 = insertelement <4 x float> %286, float 1.000000e+00, i64 3
  ret <4 x float> %287
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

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
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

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
!15 = !{ptr @psych_velvet_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PsychedelicVelvetStarUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"rainbow", i32 24, i32 4, i32 0, !"float", !"speed", i32 28, i32 4, i32 0, !"float", !"petals", i32 32, i32 4, i32 0, !"float", !"rings", i32 36, i32 4, i32 0, !"float", !"curve", i32 40, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(psych_velvet_fragment)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"_ZTS29PsychedelicVelvetStarUniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 36}
!32 = !{!27, !28, i64 28}
!33 = !{!27, !28, i64 32}
!34 = !{!27, !28, i64 40}
!35 = !{!27, !28, i64 20}
!36 = !{!27, !28, i64 16}
