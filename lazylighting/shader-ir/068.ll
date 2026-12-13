; ModuleID = 'air/068.bc'
source_filename = "or_oscillo_ring_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.AmoebaSmooth_Uniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @or_oscillo_ring_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = fdiv fast <2 x float> splat (float 1.000000e+00), %6
  %8 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %9 = fmul fast <2 x float> %8, splat (float 2.000000e+00)
  %10 = extractelement <2 x float> %6, i64 0
  %11 = extractelement <2 x float> %6, i64 1
  %12 = extractelement <2 x float> %9, i64 0
  %13 = fmul fast float %10, %12
  %14 = fdiv fast float %13, %11
  %15 = insertelement <2 x float> %9, float %14, i64 0
  %16 = tail call fast float @air.dot.v2f32(<2 x float> %15, <2 x float> %15) #4
  %17 = tail call fast float @air.fast_sqrt.f32(float %16) #4
  %18 = extractelement <2 x float> %9, i64 1
  %19 = tail call fast float @air.fast_atan2.f32(float %18, float %14) #4
  %20 = fadd fast float %19, f0x40490FDB
  %21 = fmul fast float %20, f0x3E22F983
  %22 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 0
  %23 = load float, ptr addrspace(2) %22, align 8, !tbaa !29, !alias.scope !26
  %24 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 2
  %25 = load float, ptr addrspace(2) %24, align 8, !tbaa !32, !alias.scope !26
  %26 = tail call fast float @air.fast_fmax.f32(float %25, float 0.000000e+00) #4
  %27 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 3
  %28 = load float, ptr addrspace(2) %27, align 4, !tbaa !33, !alias.scope !26
  %29 = tail call fast float @air.fast_fmax.f32(float %28, float f0x38D1B717) #4
  %30 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 4
  %31 = load float, ptr addrspace(2) %30, align 8, !tbaa !34, !alias.scope !26
  %32 = tail call fast float @air.fast_fmax.f32(float %31, float 0.000000e+00) #4
  %33 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %34 = load float, ptr addrspace(2) %33, align 8, !tbaa !35, !alias.scope !26
  %35 = tail call fast float @air.fast_fmax.f32(float %34, float 0.000000e+00) #4
  %36 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %37 = load float, ptr addrspace(2) %36, align 4, !tbaa !36, !alias.scope !26
  %38 = tail call fast float @air.fast_fmax.f32(float %37, float 1.000000e+00) #4
  %39 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %40 = load float, ptr addrspace(2) %39, align 8, !tbaa !37, !alias.scope !26
  %41 = tail call fast float @air.fast_fmax.f32(float %40, float 0.000000e+00) #4
  %42 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 9
  %43 = load float, ptr addrspace(2) %42, align 4, !tbaa !38, !alias.scope !26
  %44 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %45 = load float, ptr addrspace(2) %44, align 8, !tbaa !39, !alias.scope !26
  %46 = tail call fast float @air.fast_fract.f32(float %45) #4
  %47 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 12
  %48 = load float, ptr addrspace(2) %47, align 8, !tbaa !40, !alias.scope !26
  %49 = fmul fast float %19, 6.000000e+00
  %50 = fmul fast float %48, 2.200000e+00
  %51 = fadd fast float %50, %49
  %52 = tail call fast float @air.fast_sin.f32(float %51) #4
  %53 = fmul fast float %52, 3.000000e-02
  %54 = fmul fast float %19, 1.300000e+01
  %55 = fmul fast float %48, 1.300000e+00
  %56 = fsub fast float %54, %55
  %57 = tail call fast float @air.fast_sin.f32(float %56) #4
  %58 = fmul fast float %57, 1.600000e-02
  %59 = fadd fast float %58, %53
  %60 = fmul fast float %19, 2.900000e+01
  %61 = fmul fast float %48, f0x3F333333
  %62 = fadd fast float %61, %60
  %63 = tail call fast float @air.fast_sin.f32(float %62) #4
  %64 = fmul fast float %63, f0x3C23D70A
  %65 = fadd fast float %59, %64
  %66 = fmul fast float %20, f0x4122F983
  %67 = fmul fast float %48, 8.000000e-01
  %68 = fadd fast float %67, %66
  %69 = fmul fast float %68, 1.031000e-01
  %70 = tail call fast float @air.fast_fract.f32(float %69) #4
  %71 = fadd fast float %70, 3.333000e+01
  %72 = fmul fast float %71, %70
  %73 = fmul fast float %72, %72
  %74 = fmul fast float %73, 2.000000e+00
  %75 = tail call fast float @air.fast_fract.f32(float %74) #4
  %76 = fadd fast float %75, -5.000000e-01
  %77 = fmul fast float %76, 1.200000e-02
  %78 = fadd fast float %65, %77
  %79 = fmul fast float %78, %32
  %80 = fadd fast float %79, %26
  %81 = fsub fast float %17, %80
  %82 = tail call fast float @air.fast_fabs.f32(float %81) #4
  %83 = fsub fast float %82, %29
  %84 = extractelement <2 x float> %7, i64 0
  %85 = extractelement <2 x float> %7, i64 1
  %86 = tail call fast float @air.fast_fmin.f32(float %84, float %85) #4
  %87 = fmul fast float %86, 3.500000e+00
  %88 = fdiv fast float %83, %87
  %89 = tail call fast float @air.fast_clamp.f32(float %88, float 0.000000e+00, float 1.000000e+00) #4
  %90 = fmul fast float %89, %89
  %91 = fmul fast float %89, 2.000000e+00
  %92 = fsub fast float 3.000000e+00, %91
  %93 = fmul fast float %90, %92
  %94 = fsub fast float 1.000000e+00, %93
  %95 = fneg fast float %82
  %96 = fmul fast float %38, %95
  %97 = fmul fast float %96, 1.600000e+00
  %98 = tail call fast float @air.fast_exp.f32(float %97) #4
  %99 = fmul fast float %96, 6.000000e-01
  %100 = tail call fast float @air.fast_exp.f32(float %99) #4
  %101 = fmul fast float %98, f0x3F666666
  %102 = fmul fast float %100, 3.500000e-01
  %103 = fadd fast float %102, %101
  %104 = fmul fast float %103, %35
  %105 = fadd fast float %46, %21
  %106 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 13
  %107 = load float, ptr addrspace(2) %106, align 4, !tbaa !41, !alias.scope !26
  %108 = fadd fast float %105, %107
  %109 = tail call fast float @air.fast_fract.f32(float %108) #4
  %110 = insertelement <3 x float> poison, float %109, i64 0
  %111 = shufflevector <3 x float> %110, <3 x float> poison, <3 x i32> zeroinitializer
  %112 = fadd fast <3 x float> %111, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %113 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %112, i32 0) #7
  %114 = fmul fast <3 x float> %113, splat (float 6.000000e+00)
  %115 = fadd fast <3 x float> %114, splat (float -3.000000e+00)
  %116 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %115) #4
  %117 = fadd fast <3 x float> %116, splat (float -1.000000e+00)
  %118 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %117, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %119 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %118, <3 x float> splat (float 8.500000e-01)) #4
  %120 = tail call fast float @air.dfdx.f32(float %81) #8
  %121 = insertelement <2 x float> undef, float %120, i64 0
  %122 = tail call fast float @air.dfdy.f32(float %81) #8
  %123 = insertelement <2 x float> %121, float %122, i64 1
  %124 = fadd fast <2 x float> %123, splat (float f0x3727C5AC)
  %125 = tail call fast float @air.dot.v2f32(<2 x float> %124, <2 x float> %124) #4
  %126 = tail call fast float @air.fast_rsqrt.f32(float %125) #4
  %127 = insertelement <2 x float> poison, float %126, i64 0
  %128 = shufflevector <2 x float> %127, <2 x float> poison, <2 x i32> zeroinitializer
  %129 = fmul fast <2 x float> %128, %124
  %130 = tail call fast float @air.dot.v2f32(<2 x float> <float 6.500000e-01, float 7.500000e-01>, <2 x float> <float 6.500000e-01, float 7.500000e-01>) #4
  %131 = tail call fast float @air.fast_rsqrt.f32(float %130) #4
  %132 = insertelement <2 x float> poison, float %131, i64 0
  %133 = shufflevector <2 x float> %132, <2 x float> poison, <2 x i32> zeroinitializer
  %134 = fmul fast <2 x float> %133, <float 6.500000e-01, float 7.500000e-01>
  %135 = tail call fast float @air.dot.v2f32(<2 x float> %129, <2 x float> %134) #4
  %136 = tail call fast float @air.fast_clamp.f32(float %135, float -1.000000e+00, float 1.000000e+00) #4
  %137 = fmul fast float %136, 5.000000e-01
  %138 = fadd fast float %137, 5.000000e-01
  %139 = tail call fast float @air.fast_clamp.f32(float %138, float 0.000000e+00, float 1.000000e+00) #4
  %140 = tail call fast float @air.fast_pow.f32(float %139, float 1.800000e+00) #4
  %141 = fsub fast float 5.000000e-01, %137
  %142 = tail call fast float @air.fast_clamp.f32(float %141, float 0.000000e+00, float 1.000000e+00) #4
  %143 = tail call fast float @air.fast_pow.f32(float %142, float 2.200000e+00) #4
  %144 = fmul fast float %140, 6.000000e-01
  %145 = fadd fast float %144, 8.500000e-01
  %146 = insertelement <3 x float> poison, float %145, i64 0
  %147 = shufflevector <3 x float> %146, <3 x float> poison, <3 x i32> zeroinitializer
  %148 = fmul fast <3 x float> %147, %119
  %149 = insertelement <3 x float> poison, float %143, i64 0
  %150 = fmul fast <3 x float> %149, <float 1.000000e-01, float poison, float poison>
  %151 = shufflevector <3 x float> %150, <3 x float> poison, <3 x i32> zeroinitializer
  %152 = fsub fast <3 x float> %148, %151
  %153 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %152, <3 x float> zeroinitializer) #4
  %154 = fmul fast float %94, 1.150000e+00
  %155 = insertelement <3 x float> poison, float %154, i64 0
  %156 = fmul fast float %104, 8.500000e-01
  %157 = insertelement <3 x float> poison, float %156, i64 0
  %158 = fadd fast <3 x float> %157, %155
  %159 = shufflevector <3 x float> %158, <3 x float> poison, <3 x i32> zeroinitializer
  %160 = fmul fast <3 x float> %153, %159
  %161 = fcmp fast ogt float %41, f0x38D1B717
  br i1 %161, label %162, label %360

162:                                              ; preds = %3
  %163 = tail call fast float @air.fast_fmax.f32(float %43, float f0x38D1B717) #4
  %164 = insertelement <2 x float> poison, float %163, i64 0
  %165 = shufflevector <2 x float> %164, <2 x float> poison, <2 x i32> zeroinitializer
  %166 = fmul fast <2 x float> %165, %15
  %167 = fmul fast float %23, 8.000000e-02
  %168 = insertelement <2 x float> undef, float %167, i64 0
  %169 = fmul fast float %23, -5.000000e-02
  %170 = insertelement <2 x float> %168, float %169, i64 1
  %171 = fadd fast <2 x float> %166, %170
  %172 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %171) #4
  %173 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %171, i32 0) #7
  %174 = shufflevector <2 x float> %172, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %175 = fmul fast <3 x float> %174, splat (float 1.031000e-01)
  %176 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %175, i32 0) #7
  %177 = fadd fast <3 x float> %176, splat (float 3.333000e+01)
  %178 = shufflevector <3 x float> %177, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %179 = tail call fast float @air.dot.v3f32(<3 x float> %176, <3 x float> %178) #4
  %180 = insertelement <3 x float> poison, float %179, i64 0
  %181 = shufflevector <3 x float> %180, <3 x float> poison, <3 x i32> zeroinitializer
  %182 = fadd fast <3 x float> %181, %176
  %183 = extractelement <3 x float> %182, i64 0
  %184 = extractelement <3 x float> %182, i64 1
  %185 = fadd fast float %183, %184
  %186 = extractelement <3 x float> %182, i64 2
  %187 = fmul fast float %185, %186
  %188 = tail call fast float @air.fast_fract.f32(float %187) #4
  %189 = fadd fast <2 x float> %172, <float 1.000000e+00, float 0.000000e+00>
  %190 = shufflevector <2 x float> %189, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %191 = fmul fast <3 x float> %190, splat (float 1.031000e-01)
  %192 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %191, i32 0) #7
  %193 = fadd fast <3 x float> %192, splat (float 3.333000e+01)
  %194 = shufflevector <3 x float> %193, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %195 = tail call fast float @air.dot.v3f32(<3 x float> %192, <3 x float> %194) #4
  %196 = insertelement <3 x float> poison, float %195, i64 0
  %197 = shufflevector <3 x float> %196, <3 x float> poison, <3 x i32> zeroinitializer
  %198 = fadd fast <3 x float> %197, %192
  %199 = extractelement <3 x float> %198, i64 0
  %200 = extractelement <3 x float> %198, i64 1
  %201 = fadd fast float %199, %200
  %202 = extractelement <3 x float> %198, i64 2
  %203 = fmul fast float %201, %202
  %204 = tail call fast float @air.fast_fract.f32(float %203) #4
  %205 = fadd fast <2 x float> %172, <float 0.000000e+00, float 1.000000e+00>
  %206 = shufflevector <2 x float> %205, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %207 = fmul fast <3 x float> %206, splat (float 1.031000e-01)
  %208 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %207, i32 0) #7
  %209 = fadd fast <3 x float> %208, splat (float 3.333000e+01)
  %210 = shufflevector <3 x float> %209, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %211 = tail call fast float @air.dot.v3f32(<3 x float> %208, <3 x float> %210) #4
  %212 = insertelement <3 x float> poison, float %211, i64 0
  %213 = shufflevector <3 x float> %212, <3 x float> poison, <3 x i32> zeroinitializer
  %214 = fadd fast <3 x float> %213, %208
  %215 = extractelement <3 x float> %214, i64 0
  %216 = extractelement <3 x float> %214, i64 1
  %217 = fadd fast float %215, %216
  %218 = extractelement <3 x float> %214, i64 2
  %219 = fmul fast float %217, %218
  %220 = tail call fast float @air.fast_fract.f32(float %219) #4
  %221 = fadd fast <2 x float> %172, splat (float 1.000000e+00)
  %222 = shufflevector <2 x float> %221, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %223 = fmul fast <3 x float> %222, splat (float 1.031000e-01)
  %224 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %223, i32 0) #7
  %225 = fadd fast <3 x float> %224, splat (float 3.333000e+01)
  %226 = shufflevector <3 x float> %225, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %227 = tail call fast float @air.dot.v3f32(<3 x float> %224, <3 x float> %226) #4
  %228 = insertelement <3 x float> poison, float %227, i64 0
  %229 = shufflevector <3 x float> %228, <3 x float> poison, <3 x i32> zeroinitializer
  %230 = fadd fast <3 x float> %229, %224
  %231 = extractelement <3 x float> %230, i64 0
  %232 = extractelement <3 x float> %230, i64 1
  %233 = fadd fast float %231, %232
  %234 = extractelement <3 x float> %230, i64 2
  %235 = fmul fast float %233, %234
  %236 = tail call fast float @air.fast_fract.f32(float %235) #4
  %237 = fmul fast <2 x float> %173, %173
  %238 = fmul fast <2 x float> %173, splat (float 2.000000e+00)
  %239 = fsub fast <2 x float> splat (float 3.000000e+00), %238
  %240 = fmul fast <2 x float> %237, %239
  %241 = extractelement <2 x float> %240, i64 0
  %242 = tail call fast float @air.mix.f32(float %188, float %204, float %241) #4
  %243 = tail call fast float @air.mix.f32(float %220, float %236, float %241) #4
  %244 = extractelement <2 x float> %240, i64 1
  %245 = tail call fast float @air.mix.f32(float %242, float %243, float %244) #4
  %246 = fmul fast float %245, 7.500000e-01
  %247 = fmul fast <2 x float> %171, splat (float 5.000000e-01)
  %248 = fadd fast <2 x float> %247, splat (float 7.300000e+00)
  %249 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %248) #4
  %250 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %248, i32 0) #7
  %251 = shufflevector <2 x float> %249, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %252 = fmul fast <3 x float> %251, splat (float 1.031000e-01)
  %253 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %252, i32 0) #7
  %254 = fadd fast <3 x float> %253, splat (float 3.333000e+01)
  %255 = shufflevector <3 x float> %254, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %256 = tail call fast float @air.dot.v3f32(<3 x float> %253, <3 x float> %255) #4
  %257 = insertelement <3 x float> poison, float %256, i64 0
  %258 = shufflevector <3 x float> %257, <3 x float> poison, <3 x i32> zeroinitializer
  %259 = fadd fast <3 x float> %258, %253
  %260 = extractelement <3 x float> %259, i64 0
  %261 = extractelement <3 x float> %259, i64 1
  %262 = fadd fast float %260, %261
  %263 = extractelement <3 x float> %259, i64 2
  %264 = fmul fast float %262, %263
  %265 = tail call fast float @air.fast_fract.f32(float %264) #4
  %266 = fadd fast <2 x float> %249, <float 1.000000e+00, float 0.000000e+00>
  %267 = shufflevector <2 x float> %266, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %268 = fmul fast <3 x float> %267, splat (float 1.031000e-01)
  %269 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %268, i32 0) #7
  %270 = fadd fast <3 x float> %269, splat (float 3.333000e+01)
  %271 = shufflevector <3 x float> %270, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %272 = tail call fast float @air.dot.v3f32(<3 x float> %269, <3 x float> %271) #4
  %273 = insertelement <3 x float> poison, float %272, i64 0
  %274 = shufflevector <3 x float> %273, <3 x float> poison, <3 x i32> zeroinitializer
  %275 = fadd fast <3 x float> %274, %269
  %276 = extractelement <3 x float> %275, i64 0
  %277 = extractelement <3 x float> %275, i64 1
  %278 = fadd fast float %276, %277
  %279 = extractelement <3 x float> %275, i64 2
  %280 = fmul fast float %278, %279
  %281 = tail call fast float @air.fast_fract.f32(float %280) #4
  %282 = fadd fast <2 x float> %249, <float 0.000000e+00, float 1.000000e+00>
  %283 = shufflevector <2 x float> %282, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %284 = fmul fast <3 x float> %283, splat (float 1.031000e-01)
  %285 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %284, i32 0) #7
  %286 = fadd fast <3 x float> %285, splat (float 3.333000e+01)
  %287 = shufflevector <3 x float> %286, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %288 = tail call fast float @air.dot.v3f32(<3 x float> %285, <3 x float> %287) #4
  %289 = insertelement <3 x float> poison, float %288, i64 0
  %290 = shufflevector <3 x float> %289, <3 x float> poison, <3 x i32> zeroinitializer
  %291 = fadd fast <3 x float> %290, %285
  %292 = extractelement <3 x float> %291, i64 0
  %293 = extractelement <3 x float> %291, i64 1
  %294 = fadd fast float %292, %293
  %295 = extractelement <3 x float> %291, i64 2
  %296 = fmul fast float %294, %295
  %297 = tail call fast float @air.fast_fract.f32(float %296) #4
  %298 = fadd fast <2 x float> %249, splat (float 1.000000e+00)
  %299 = shufflevector <2 x float> %298, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %300 = fmul fast <3 x float> %299, splat (float 1.031000e-01)
  %301 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %300, i32 0) #7
  %302 = fadd fast <3 x float> %301, splat (float 3.333000e+01)
  %303 = shufflevector <3 x float> %302, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %304 = tail call fast float @air.dot.v3f32(<3 x float> %301, <3 x float> %303) #4
  %305 = insertelement <3 x float> poison, float %304, i64 0
  %306 = shufflevector <3 x float> %305, <3 x float> poison, <3 x i32> zeroinitializer
  %307 = fadd fast <3 x float> %306, %301
  %308 = extractelement <3 x float> %307, i64 0
  %309 = extractelement <3 x float> %307, i64 1
  %310 = fadd fast float %308, %309
  %311 = extractelement <3 x float> %307, i64 2
  %312 = fmul fast float %310, %311
  %313 = tail call fast float @air.fast_fract.f32(float %312) #4
  %314 = fmul fast <2 x float> %250, %250
  %315 = fmul fast <2 x float> %250, splat (float 2.000000e+00)
  %316 = fsub fast <2 x float> splat (float 3.000000e+00), %315
  %317 = fmul fast <2 x float> %314, %316
  %318 = extractelement <2 x float> %317, i64 0
  %319 = tail call fast float @air.mix.f32(float %265, float %281, float %318) #4
  %320 = tail call fast float @air.mix.f32(float %297, float %313, float %318) #4
  %321 = extractelement <2 x float> %317, i64 1
  %322 = tail call fast float @air.mix.f32(float %319, float %320, float %321) #4
  %323 = fmul fast float %322, 2.500000e-01
  %324 = fmul fast float %29, 2.000000e-01
  %325 = fadd fast float %324, %80
  %326 = fsub fast float %17, %325
  %327 = fsub fast float 4.200000e-01, %324
  %328 = fdiv fast float %326, %327
  %329 = tail call fast float @air.fast_clamp.f32(float %328, float 0.000000e+00, float 1.000000e+00) #4
  %330 = fmul fast float %329, 2.000000e+00
  %331 = fsub fast float 3.000000e+00, %330
  %332 = fadd fast float %17, -4.200000e-01
  %333 = fsub fast float %332, %80
  %334 = fmul fast float %333, 4.000000e+00
  %335 = tail call fast float @air.fast_clamp.f32(float %334, float 0.000000e+00, float 1.000000e+00) #4
  %336 = fmul fast float %335, %335
  %337 = fmul fast float %335, 2.000000e+00
  %338 = fsub fast float 3.000000e+00, %337
  %339 = fmul fast float %336, %338
  %340 = fsub fast float 1.000000e+00, %339
  %341 = fadd fast float %246, -4.800000e-01
  %342 = fadd fast float %341, %323
  %343 = fmul fast float %342, f0x40555556
  %344 = tail call fast float @air.fast_clamp.f32(float %343, float 0.000000e+00, float 1.000000e+00) #4
  %345 = fmul fast float %344, 2.000000e+00
  %346 = fsub fast float 3.000000e+00, %345
  %347 = fmul fast float %344, %329
  %348 = fmul fast float %331, %41
  %349 = fmul fast float %347, %347
  %350 = fmul fast float %349, %348
  %351 = fmul fast float %350, %346
  %352 = fmul fast float %351, %340
  %353 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %153, <3 x float> <float f0x3F666666, float f0x3F733333, float 1.000000e+00>, <3 x float> splat (float 2.500000e-01)) #4
  %354 = fmul fast float %352, 3.500000e-01
  %355 = insertelement <3 x float> poison, float %354, i64 0
  %356 = shufflevector <3 x float> %355, <3 x float> poison, <3 x i32> zeroinitializer
  %357 = fmul fast <3 x float> %356, %353
  %358 = fadd fast <3 x float> %357, %160
  %359 = fmul fast float %352, 2.500000e-01
  br label %360

360:                                              ; preds = %162, %3
  %361 = phi float [ %359, %162 ], [ 0.000000e+00, %3 ]
  %362 = phi <3 x float> [ %358, %162 ], [ %160, %3 ]
  %363 = fmul fast float %104, 5.500000e-01
  %364 = fadd fast float %363, %94
  %365 = fadd fast float %364, %361
  %366 = tail call fast float @air.fast_clamp.f32(float %365, float 0.000000e+00, float 1.000000e+00) #4
  %367 = fcmp fast ugt float %366, 5.000000e-05
  br i1 %367, label %368, label %380

368:                                              ; preds = %360
  %369 = extractelement <3 x float> %362, i64 0
  %370 = fptrunc float %369 to half
  %371 = insertelement <4 x half> undef, half %370, i64 0
  %372 = extractelement <3 x float> %362, i64 1
  %373 = fptrunc float %372 to half
  %374 = insertelement <4 x half> %371, half %373, i64 1
  %375 = extractelement <3 x float> %362, i64 2
  %376 = fptrunc float %375 to half
  %377 = insertelement <4 x half> %374, half %376, i64 2
  %378 = fptrunc float %366 to half
  %379 = insertelement <4 x half> %377, half %378, i64 3
  br label %380

380:                                              ; preds = %368, %360
  %381 = phi <4 x half> [ %379, %368 ], [ zeroinitializer, %360 ]
  ret <4 x half> %381
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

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

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #5 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #5 align 2 {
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
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.dfdy.f32(float) local_unnamed_addr #6

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.dfdx.f32(float) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { convergent mustprogress nounwind willreturn }
attributes #7 = { nounwind }
attributes #8 = { convergent nounwind willreturn }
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
!15 = !{ptr @or_oscillo_ring_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"ORUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"radius", i32 20, i32 4, i32 0, !"float", !"thickness", i32 24, i32 4, i32 0, !"float", !"wiggleAmount", i32 28, i32 4, i32 0, !"float", !"wiggleSpeed", i32 32, i32 4, i32 0, !"float", !"glowAmount", i32 36, i32 4, i32 0, !"float", !"glowFalloff", i32 40, i32 4, i32 0, !"float", !"smokeAmount", i32 44, i32 4, i32 0, !"float", !"smokeScale", i32 48, i32 4, i32 0, !"float", !"baseHue", i32 52, i32 4, i32 0, !"float", !"hueSpeed", i32 56, i32 4, i32 0, !"float", !"wigglePhase", i32 60, i32 4, i32 0, !"float", !"huePhase"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(or_oscillo_ring_frag)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS10ORUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 16}
!33 = !{!30, !31, i64 20}
!34 = !{!30, !31, i64 24}
!35 = !{!30, !31, i64 32}
!36 = !{!30, !31, i64 36}
!37 = !{!30, !31, i64 40}
!38 = !{!30, !31, i64 44}
!39 = !{!30, !31, i64 48}
!40 = !{!30, !31, i64 56}
!41 = !{!30, !31, i64 60}
