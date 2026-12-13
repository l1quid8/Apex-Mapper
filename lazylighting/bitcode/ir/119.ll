; ModuleID = 'air/119.bc'
source_filename = "ls_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.CSeqUniforms = type { float, <2 x float>, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @ls_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(40) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %8 = fadd fast <2 x float> %7, splat (float -1.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %8, float %13, i64 0
  %15 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = fadd fast float %16, 5.000000e-01
  %18 = tail call fast float @air.fast_floor.f32(float %17) #4
  %19 = tail call fast float @air.fast_clamp.f32(float %18, float 4.000000e+00, float 1.800000e+01) #4
  %20 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %21 = load float, ptr addrspace(2) %20, align 8, !tbaa !32, !alias.scope !26
  %22 = tail call fast float @air.fast_clamp.f32(float %21, float 0.000000e+00, float 1.000000e+00) #4
  %23 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %24 = load float, ptr addrspace(2) %23, align 4, !tbaa !33, !alias.scope !26
  %25 = tail call fast float @air.fast_clamp.f32(float %24, float 0.000000e+00, float 1.000000e+00) #4
  %26 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %27 = load float, ptr addrspace(2) %26, align 4, !tbaa !34, !alias.scope !26
  %28 = tail call fast float @air.fast_clamp.f32(float %27, float 0.000000e+00, float 1.000000e+00) #4
  %29 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %30 = load float, ptr addrspace(2) %29, align 8, !tbaa !35, !alias.scope !26
  %31 = fmul fast float %30, 3.700000e-01
  %32 = tail call fast float @air.fast_sin.f32(float %31) #4
  %33 = insertelement <2 x float> undef, float %32, i64 0
  %34 = fmul fast float %30, 2.900000e-01
  %35 = fadd fast float %34, 8.000000e-01
  %36 = tail call fast float @air.fast_cos.f32(float %35) #4
  %37 = insertelement <2 x float> %33, float %36, i64 1
  %38 = fmul fast float %22, 4.200000e-01
  %39 = insertelement <2 x float> poison, float %38, i64 0
  %40 = shufflevector <2 x float> %39, <2 x float> poison, <2 x i32> zeroinitializer
  %41 = fmul fast <2 x float> %37, %40
  %42 = fsub fast <2 x float> %14, %41
  %43 = tail call fast float @air.dot.v2f32(<2 x float> %42, <2 x float> %42) #4
  %44 = tail call fast float @air.fast_sqrt.f32(float %43) #4
  %45 = tail call fast float @air.mix.f32(float 5.000000e+00, float 1.100000e+01, float %22) #4
  %46 = fmul fast float %45, %44
  %47 = fmul fast float %30, 2.150000e+00
  %48 = fsub fast float %46, %47
  %49 = tail call fast float @air.fast_sin.f32(float %48) #4
  %50 = extractelement <2 x float> %8, i64 1
  %51 = fmul fast float %50, 3.200000e+00
  %52 = fmul fast float %30, 7.200000e-01
  %53 = fadd fast float %52, %51
  %54 = tail call fast float @air.fast_sin.f32(float %53) #4
  %55 = insertelement <2 x float> undef, float %54, i64 0
  %56 = fmul fast float %13, 2.800000e+00
  %57 = fmul fast float %30, 6.100000e-01
  %58 = fsub fast float %56, %57
  %59 = tail call fast float @air.fast_cos.f32(float %58) #4
  %60 = insertelement <2 x float> %55, float %59, i64 1
  %61 = fmul fast float %22, 5.500000e-02
  %62 = insertelement <2 x float> poison, float %61, i64 0
  %63 = shufflevector <2 x float> %62, <2 x float> poison, <2 x i32> zeroinitializer
  %64 = fmul fast <2 x float> %60, %63
  %65 = fadd fast <2 x float> %64, %14
  %66 = fmul fast float %19, 5.000000e-01
  %67 = insertelement <2 x float> poison, float %66, i64 0
  %68 = shufflevector <2 x float> %67, <2 x float> poison, <2 x i32> zeroinitializer
  %69 = fmul fast <2 x float> %65, %68
  %70 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %69) #4
  %71 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %69, i32 0) #6
  %72 = fadd fast <2 x float> %71, splat (float -5.000000e-01)
  %73 = fadd fast <2 x float> %70, splat (float 5.000000e-01)
  %74 = fdiv fast <2 x float> %73, %68
  %75 = shufflevector <2 x float> %70, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %76 = fmul fast <3 x float> %75, splat (float 1.031000e-01)
  %77 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %76, i32 0) #6
  %78 = fadd fast <3 x float> %77, splat (float 3.333000e+01)
  %79 = shufflevector <3 x float> %78, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %80 = tail call fast float @air.dot.v3f32(<3 x float> %77, <3 x float> %79) #4
  %81 = insertelement <3 x float> poison, float %80, i64 0
  %82 = shufflevector <3 x float> %81, <3 x float> poison, <3 x i32> zeroinitializer
  %83 = fadd fast <3 x float> %82, %77
  %84 = extractelement <3 x float> %83, i64 0
  %85 = extractelement <3 x float> %83, i64 1
  %86 = fadd fast float %84, %85
  %87 = extractelement <3 x float> %83, i64 2
  %88 = fmul fast float %86, %87
  %89 = tail call fast float @air.fast_fract.f32(float %88) #4
  %90 = fsub fast <2 x float> %74, %41
  %91 = tail call fast float @air.dot.v2f32(<2 x float> %90, <2 x float> %90) #4
  %92 = tail call fast float @air.fast_sqrt.f32(float %91) #4
  %93 = tail call fast float @air.mix.f32(float 7.000000e+00, float 1.400000e+01, float %22) #4
  %94 = fmul fast float %93, %92
  %95 = fmul fast float %30, 2.450000e+00
  %96 = fsub fast float %94, %95
  %97 = fmul fast float %89, 1.800000e+00
  %98 = fadd fast float %96, %97
  %99 = tail call fast float @air.fast_sin.f32(float %98) #4
  %100 = fmul fast float %99, 5.000000e-01
  %101 = fadd fast float %100, 5.000000e-01
  %102 = fmul fast float %101, 2.000000e+00
  %103 = fadd fast float %102, -1.000000e+00
  %104 = tail call fast float @air.mix.f32(float 8.000000e-02, float 1.120000e+00, float %25) #4
  %105 = fmul fast float %103, %104
  %106 = fadd fast float %89, -5.000000e-01
  %107 = fmul fast float %25, 3.800000e-01
  %108 = fmul fast float %107, %106
  %109 = fadd fast float %105, %108
  %110 = tail call fast float @air.fast_sin.f32(float %109) #4
  %111 = tail call fast float @air.fast_cos.f32(float %109) #4
  %112 = extractelement <2 x float> %72, i64 0
  %113 = fmul fast float %111, %112
  %114 = extractelement <2 x float> %72, i64 1
  %115 = fmul fast float %110, %114
  %116 = fsub fast float %113, %115
  %117 = fmul fast float %110, %112
  %118 = fmul fast float %111, %114
  %119 = fadd fast float %118, %117
  %120 = fmul fast float %98, 5.000000e-01
  %121 = tail call fast float @air.fast_cos.f32(float %120) #4
  %122 = tail call fast float @air.fast_fabs.f32(float %121) #4
  %123 = fmul fast float %122, 6.600000e-01
  %124 = fadd fast float %123, 3.400000e-01
  %125 = tail call fast float @air.mix.f32(float 1.000000e+00, float %124, float %25) #4
  %126 = tail call fast float @air.fast_fmax.f32(float 2.400000e-01, float %125) #4
  %127 = fdiv fast float %119, %126
  %128 = insertelement <2 x float> poison, float %127, i64 1
  %129 = fmul fast float %25, 4.600000e-01
  %130 = fmul fast float %129, %103
  %131 = fmul fast float %130, %127
  %132 = fadd fast float %131, %116
  %133 = insertelement <2 x float> %128, float %132, i64 0
  %134 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %135 = load float, ptr addrspace(2) %134, align 4, !tbaa !36, !alias.scope !26
  %136 = tail call fast float @air.fast_clamp.f32(float %135, float 0.000000e+00, float 1.000000e+00) #4
  %137 = tail call fast float @air.mix.f32(float 1.200000e-01, float 4.700000e-01, float %136) #4
  %138 = tail call fast float @air.fast_fabs.f32(float %132) #4
  %139 = tail call fast float @air.fast_fabs.f32(float %127) #4
  %140 = tail call fast float @air.fast_fmax.f32(float %138, float %139) #4
  %141 = fsub fast float %140, %137
  %142 = fmul fast float %19, 1.100000e+00
  %143 = fdiv fast float %142, %10
  %144 = tail call fast float @air.fast_fmax.f32(float 2.000000e-03, float %143) #4
  %145 = fadd fast float %141, %144
  %146 = fmul fast float %144, 2.000000e+00
  %147 = fdiv fast float %145, %146
  %148 = tail call fast float @air.fast_clamp.f32(float %147, float 0.000000e+00, float 1.000000e+00) #4
  %149 = fmul fast float %148, %148
  %150 = fmul fast float %148, 2.000000e+00
  %151 = fsub fast float 3.000000e+00, %150
  %152 = fmul fast float %149, %151
  %153 = fsub fast float 1.000000e+00, %152
  %154 = fmul fast float %101, 6.500000e-01
  %155 = fadd fast float %154, 3.500000e-01
  %156 = fmul fast float %155, %25
  %157 = insertelement <2 x float> poison, float %156, i64 0
  %158 = shufflevector <2 x float> %157, <2 x float> poison, <2 x i32> zeroinitializer
  %159 = fmul fast <2 x float> %158, <float -7.500000e-02, float f0x3DC28F5C>
  %160 = fadd fast <2 x float> %133, %159
  %161 = extractelement <2 x float> %160, i64 0
  %162 = tail call fast float @air.fast_fabs.f32(float %161) #4
  %163 = extractelement <2 x float> %160, i64 1
  %164 = tail call fast float @air.fast_fabs.f32(float %163) #4
  %165 = tail call fast float @air.fast_fmax.f32(float %162, float %164) #4
  %166 = fsub fast float %144, %137
  %167 = fadd fast float %166, %165
  %168 = fdiv fast float %167, %146
  %169 = tail call fast float @air.fast_clamp.f32(float %168, float 0.000000e+00, float 1.000000e+00) #4
  %170 = fmul fast float %169, %169
  %171 = fmul fast float %169, 2.000000e+00
  %172 = fsub fast float 3.000000e+00, %171
  %173 = fmul fast float %170, %172
  %174 = fsub fast float %152, %173
  %175 = tail call fast float @air.fast_fmax.f32(float %174, float 0.000000e+00) #4
  %176 = fmul fast float %49, 5.000000e-01
  %177 = fadd fast float %176, 5.000000e-01
  %178 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %179 = load float, ptr addrspace(2) %178, align 8, !tbaa !37, !alias.scope !26
  %180 = fmul fast float %177, 4.000000e-02
  %181 = fadd fast float %180, 5.300000e-01
  %182 = fadd fast float %181, %179
  %183 = insertelement <3 x float> poison, float %182, i64 0
  %184 = fmul fast float %22, 4.500000e-02
  %185 = fmul fast float %184, %177
  %186 = fadd fast float %185, 2.500000e-02
  %187 = shufflevector <3 x float> %183, <3 x float> poison, <3 x i32> zeroinitializer
  %188 = fadd fast <3 x float> %187, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %189 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %188, i32 0) #6
  %190 = fmul fast <3 x float> %189, splat (float 6.000000e+00)
  %191 = fadd fast <3 x float> %190, splat (float -3.000000e+00)
  %192 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %191) #4
  %193 = insertelement <3 x float> undef, float %186, i64 0
  %194 = shufflevector <3 x float> %193, <3 x float> poison, <3 x i32> zeroinitializer
  %195 = fadd fast <3 x float> %192, splat (float -1.000000e+00)
  %196 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %195, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %197 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %196, <3 x float> splat (float 6.800000e-01)) #4
  %198 = fmul fast <3 x float> %197, %194
  %199 = extractelement <2 x float> %70, i64 0
  %200 = fmul fast float %199, 3.700000e-02
  %201 = extractelement <2 x float> %70, i64 1
  %202 = fmul fast float %201, 6.100000e-02
  %203 = fmul fast float %101, 2.000000e-01
  %204 = fmul fast float %203, %22
  %205 = fmul fast float %30, 1.800000e-02
  %206 = fadd fast float %205, %204
  %207 = fadd fast float %206, %200
  %208 = fadd fast float %207, %202
  %209 = fadd fast float %208, %179
  %210 = insertelement <3 x float> undef, float %209, i64 0
  %211 = tail call fast float @air.mix.f32(float 7.200000e-01, float f0x3F75C28F, float %25) #4
  %212 = fmul fast float %101, 4.400000e-01
  %213 = fadd fast float %212, 5.600000e-01
  %214 = shufflevector <3 x float> %210, <3 x float> poison, <3 x i32> zeroinitializer
  %215 = fadd fast <3 x float> %214, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %216 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %215, i32 0) #6
  %217 = fmul fast <3 x float> %216, splat (float 6.000000e+00)
  %218 = fadd fast <3 x float> %217, splat (float -3.000000e+00)
  %219 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %218) #4
  %220 = insertelement <3 x float> undef, float %213, i64 0
  %221 = shufflevector <3 x float> %220, <3 x float> poison, <3 x i32> zeroinitializer
  %222 = fadd fast <3 x float> %219, splat (float -1.000000e+00)
  %223 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %222, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %224 = insertelement <3 x float> undef, float %211, i64 0
  %225 = shufflevector <3 x float> %224, <3 x float> poison, <3 x i32> zeroinitializer
  %226 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %223, <3 x float> %225) #4
  %227 = fmul fast <3 x float> %226, %221
  %228 = fadd fast float %209, 1.200000e-01
  %229 = insertelement <3 x float> poison, float %228, i64 0
  %230 = fadd fast float %203, 2.400000e-01
  %231 = shufflevector <3 x float> %229, <3 x float> poison, <3 x i32> zeroinitializer
  %232 = fadd fast <3 x float> %231, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %233 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %232, i32 0) #6
  %234 = fmul fast <3 x float> %233, splat (float 6.000000e+00)
  %235 = fadd fast <3 x float> %234, splat (float -3.000000e+00)
  %236 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %235) #4
  %237 = insertelement <3 x float> undef, float %230, i64 0
  %238 = shufflevector <3 x float> %237, <3 x float> poison, <3 x i32> zeroinitializer
  %239 = fadd fast <3 x float> %236, splat (float -1.000000e+00)
  %240 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %239, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %241 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %240, <3 x float> splat (float 9.200000e-01)) #4
  %242 = fmul fast <3 x float> %241, %238
  %243 = tail call fast float @air.fast_fabs.f32(float %141) #4
  %244 = fmul fast float %243, -3.400000e+01
  %245 = tail call fast float @air.fast_exp.f32(float %244) #4
  %246 = fmul fast float %103, -8.000000e-02
  %247 = fadd fast float %127, %246
  %248 = fadd fast float %247, %132
  %249 = tail call fast float @air.fast_fabs.f32(float %248) #4
  %250 = fmul fast float %249, 3.200000e+00
  %251 = fsub fast float 1.000000e+00, %250
  %252 = tail call fast float @air.fast_clamp.f32(float %251, float 0.000000e+00, float 1.000000e+00) #4
  %253 = tail call fast float @air.fast_pow.f32(float %252, float 1.000000e+01) #4
  %254 = tail call fast float @air.mix.f32(float 1.200000e-01, float 7.500000e-01, float %25) #4
  %255 = fmul fast float %153, %101
  %256 = fmul fast float %255, %253
  %257 = fmul fast float %256, %254
  %258 = insertelement <3 x float> poison, float %175, i64 0
  %259 = shufflevector <3 x float> %258, <3 x float> poison, <3 x i32> zeroinitializer
  %260 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %198, <3 x float> %242, <3 x float> %259) #4
  %261 = insertelement <3 x float> poison, float %153, i64 0
  %262 = shufflevector <3 x float> %261, <3 x float> poison, <3 x i32> zeroinitializer
  %263 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %260, <3 x float> %227, <3 x float> %262) #4
  %264 = insertelement <3 x float> poison, float %245, i64 0
  %265 = shufflevector <3 x float> %264, <3 x float> poison, <3 x i32> zeroinitializer
  %266 = fmul fast <3 x float> %265, %227
  %267 = tail call fast float @air.mix.f32(float 5.000000e-02, float 4.800000e-01, float %28) #4
  %268 = insertelement <3 x float> poison, float %267, i64 0
  %269 = shufflevector <3 x float> %268, <3 x float> poison, <3 x i32> zeroinitializer
  %270 = fmul fast <3 x float> %266, %269
  %271 = insertelement <3 x float> poison, float %257, i64 0
  %272 = shufflevector <3 x float> %271, <3 x float> poison, <3 x i32> zeroinitializer
  %273 = fmul fast <3 x float> %272, <float 1.000000e+00, float f0x3F70A3D7, float 1.000000e+00>
  %274 = fadd fast <3 x float> %273, %263
  %275 = fadd fast <3 x float> %274, %270
  %276 = fmul fast <3 x float> %275, splat (float -1.180000e+00)
  %277 = tail call fast <3 x float> @air.fast_exp.v3f32(<3 x float> %276) #4
  %278 = fsub fast <3 x float> splat (float 1.000000e+00), %277
  %279 = shufflevector <3 x float> %278, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %280 = insertelement <4 x float> %279, float 1.000000e+00, i64 3
  ret <4 x float> %280
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_exp.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #7
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #7
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #7
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind }
attributes #7 = { nounwind memory(none) }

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
!15 = !{ptr @ls_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 40, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 40, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"LevelsSquaresUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"density", i32 20, i32 4, i32 0, !"float", !"tileSize", i32 24, i32 4, i32 0, !"float", !"wave", i32 28, i32 4, i32 0, !"float", !"fold", i32 32, i32 4, i32 0, !"float", !"color", i32 36, i32 4, i32 0, !"float", !"glow"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(ls_fragment)"}
!29 = !{!30, !31, i64 16}
!30 = !{!"_ZTS21LevelsSquaresUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 24}
!33 = !{!30, !31, i64 28}
!34 = !{!30, !31, i64 36}
!35 = !{!30, !31, i64 0}
!36 = !{!30, !31, i64 20}
!37 = !{!30, !31, i64 32}
