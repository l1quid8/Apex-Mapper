; ModuleID = 'air/148.bc'
source_filename = "psyOil_display_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsyOilDisplayUniforms = type { <2 x float>, <2 x float>, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @psyOil_display_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2, ptr addrspace(1) %3) local_unnamed_addr #0 {
  %5 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %6 = load <2 x float>, ptr addrspace(2) %5, align 8, !tbaa !25, !alias.scope !28, !noalias !31
  %7 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %6, <2 x float> splat (float 1.000000e+00)) #4
  %8 = fdiv fast <2 x float> splat (float 1.000000e+00), %7
  %9 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %10 = extractvalue { <4 x float>, i8 } %9, 0
  %11 = insertelement <2 x float> %8, float 0.000000e+00, i64 1
  %12 = fsub fast <2 x float> %1, %11
  %13 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %12, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %14 = extractvalue { <4 x float>, i8 } %13, 0
  %15 = extractelement <4 x float> %14, i64 0
  %16 = fadd fast <2 x float> %11, %1
  %17 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %16, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %18 = extractvalue { <4 x float>, i8 } %17, 0
  %19 = extractelement <4 x float> %18, i64 0
  %20 = insertelement <2 x float> %8, float 0.000000e+00, i64 0
  %21 = fsub fast <2 x float> %1, %20
  %22 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %21, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %23 = extractvalue { <4 x float>, i8 } %22, 0
  %24 = extractelement <4 x float> %23, i64 0
  %25 = fadd fast <2 x float> %20, %1
  %26 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %25, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %27 = extractvalue { <4 x float>, i8 } %26, 0
  %28 = extractelement <4 x float> %27, i64 0
  %29 = fsub fast float %19, %15
  %30 = insertelement <2 x float> undef, float %29, i64 0
  %31 = fsub fast float %28, %24
  %32 = insertelement <2 x float> %30, float %31, i64 1
  %33 = tail call fast float @air.dot.v2f32(<2 x float> %32, <2 x float> %32) #4
  %34 = tail call fast float @air.fast_sqrt.f32(float %33) #4
  %35 = extractelement <4 x float> %10, i64 0
  %36 = tail call fast float @air.fast_saturate.f32(float %35) #4
  %37 = fadd fast float %36, -1.600000e-01
  %38 = fmul fast float %37, f0x40762763
  %39 = tail call fast float @air.fast_clamp.f32(float %38, float 0.000000e+00, float 1.000000e+00) #4
  %40 = fmul fast float %39, %39
  %41 = fmul fast float %39, 2.000000e+00
  %42 = fsub fast float 3.000000e+00, %41
  %43 = fmul fast float %40, %42
  %44 = fadd fast float %36, -6.200000e-01
  %45 = fmul fast float %44, f0x4041F07D
  %46 = tail call fast float @air.fast_clamp.f32(float %45, float 0.000000e+00, float 1.000000e+00) #4
  %47 = fmul fast float %46, %46
  %48 = fmul fast float %46, 2.000000e+00
  %49 = fsub fast float 3.000000e+00, %48
  %50 = fmul fast float %47, %49
  %51 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %52 = load float, ptr addrspace(2) %51, align 8, !tbaa !33, !alias.scope !28, !noalias !31
  %53 = fmul fast float %52, 3.400000e+01
  %54 = fadd fast float %53, 1.800000e+01
  %55 = fmul fast float %54, %34
  %56 = fadd fast float %55, -1.200000e-01
  %57 = fmul fast float %56, f0x40555556
  %58 = tail call fast float @air.fast_clamp.f32(float %57, float 0.000000e+00, float 1.000000e+00) #4
  %59 = fmul fast float %58, %58
  %60 = fmul fast float %58, 2.000000e+00
  %61 = fsub fast float 3.000000e+00, %60
  %62 = fmul fast float %59, %61
  %63 = extractelement <4 x float> %10, i64 3
  %64 = fmul fast float %63, 2.800000e-01
  %65 = tail call fast float @air.fast_fmax.f32(float %62, float %64) #4
  %66 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %67 = load float, ptr addrspace(2) %66, align 4, !tbaa !36, !alias.scope !28, !noalias !31
  %68 = fmul fast float %67, %65
  %69 = fmul fast <2 x float> %1, splat (float 3.200000e+01)
  %70 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %71 = load float, ptr addrspace(2) %70, align 4, !tbaa !37, !alias.scope !28, !noalias !31
  %72 = fmul fast float %71, 2.700000e+01
  %73 = insertelement <2 x float> poison, float %72, i64 0
  %74 = shufflevector <2 x float> %73, <2 x float> poison, <2 x i32> zeroinitializer
  %75 = fadd fast <2 x float> %74, %69
  %76 = tail call fast fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %75) #9
  %77 = fmul fast <2 x float> %1, splat (float 7.400000e+01)
  %78 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %79 = load float, ptr addrspace(2) %78, align 8, !tbaa !38, !alias.scope !28, !noalias !31
  %80 = fmul fast float %79, 1.200000e-02
  %81 = insertelement <2 x float> undef, float %80, i64 0
  %82 = fmul fast float %79, f0xBC23D70A
  %83 = insertelement <2 x float> %81, float %82, i64 1
  %84 = fadd fast <2 x float> %83, %77
  %85 = tail call fast fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %84) #9
  %86 = tail call fast float @air.mix.f32(float %76, float %85, float 2.800000e-01) #4
  %87 = extractelement <4 x float> %10, i64 1
  %88 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %89 = load float, ptr addrspace(2) %88, align 8, !tbaa !39, !alias.scope !28, !noalias !31
  %90 = extractelement <2 x float> %1, i64 0
  %91 = extractelement <2 x float> %1, i64 1
  %92 = fsub fast float %90, %91
  %93 = fmul fast float %92, 5.000000e+00
  %94 = fmul fast float %79, 2.500000e-02
  %95 = fadd fast float %94, %93
  %96 = tail call fast float @air.fast_sin.f32(float %95) #4
  %97 = fmul fast float %96, 2.800000e-02
  %98 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %99 = load float, ptr addrspace(2) %98, align 8, !tbaa !40, !alias.scope !28, !noalias !31
  %100 = fmul fast float %97, %99
  %101 = extractelement <4 x float> %10, i64 2
  %102 = fmul fast float %101, 4.000000e-02
  %103 = fadd fast float %102, %87
  %104 = fadd fast float %103, %89
  %105 = fadd fast float %104, %100
  %106 = tail call fast float @air.fast_fract.f32(float %105) #4
  %107 = insertelement <3 x float> poison, float %106, i64 0
  %108 = shufflevector <3 x float> %107, <3 x float> poison, <3 x i32> zeroinitializer
  %109 = fadd fast <3 x float> %108, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %110 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %109, i32 0) #10
  %111 = fmul fast <3 x float> %110, splat (float 6.000000e+00)
  %112 = fadd fast <3 x float> %111, splat (float -3.000000e+00)
  %113 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %112) #4
  %114 = fadd fast <3 x float> %113, splat (float -1.000000e+00)
  %115 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %114, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %116 = fmul fast <3 x float> %115, %115
  %117 = fmul fast <3 x float> %115, splat (float 2.000000e+00)
  %118 = fsub fast <3 x float> splat (float 3.000000e+00), %117
  %119 = fmul fast <3 x float> %116, %118
  %120 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %119, <3 x float> splat (float f0x3F70A3D7)) #4
  %121 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %120) #4
  %122 = fmul fast float %99, 1.200000e-01
  %123 = fadd fast float %122, 1.000000e-01
  %124 = fadd fast float %123, %105
  %125 = tail call fast float @air.fast_fract.f32(float %124) #4
  %126 = insertelement <3 x float> poison, float %125, i64 0
  %127 = shufflevector <3 x float> %126, <3 x float> poison, <3 x i32> zeroinitializer
  %128 = fadd fast <3 x float> %127, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %129 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %128, i32 0) #10
  %130 = fmul fast <3 x float> %129, splat (float 6.000000e+00)
  %131 = fadd fast <3 x float> %130, splat (float -3.000000e+00)
  %132 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %131) #4
  %133 = fadd fast <3 x float> %132, splat (float -1.000000e+00)
  %134 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %133, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %135 = fmul fast <3 x float> %134, %134
  %136 = fmul fast <3 x float> %134, splat (float 2.000000e+00)
  %137 = fsub fast <3 x float> splat (float 3.000000e+00), %136
  %138 = fmul fast <3 x float> %135, %137
  %139 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %138, <3 x float> splat (float f0x3F70A3D7)) #4
  %140 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %139) #4
  %141 = fmul fast float %99, 1.000000e-01
  %142 = fadd fast float %141, 2.000000e-01
  %143 = fadd fast float %142, %105
  %144 = tail call fast float @air.fast_fract.f32(float %143) #4
  %145 = insertelement <3 x float> poison, float %144, i64 0
  %146 = shufflevector <3 x float> %145, <3 x float> poison, <3 x i32> zeroinitializer
  %147 = fadd fast <3 x float> %146, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %148 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %147, i32 0) #10
  %149 = fmul fast <3 x float> %148, splat (float 6.000000e+00)
  %150 = fadd fast <3 x float> %149, splat (float -3.000000e+00)
  %151 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %150) #4
  %152 = fadd fast <3 x float> %151, splat (float -1.000000e+00)
  %153 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %152, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %154 = fmul fast <3 x float> %153, %153
  %155 = fmul fast <3 x float> %153, splat (float 2.000000e+00)
  %156 = fsub fast <3 x float> splat (float 3.000000e+00), %155
  %157 = fmul fast <3 x float> %154, %156
  %158 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %157, <3 x float> splat (float f0x3F70A3D7)) #4
  %159 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %158) #4
  %160 = fadd fast float %36, -3.500000e-01
  %161 = fmul fast float %160, f0x3FD55555
  %162 = tail call fast float @air.fast_clamp.f32(float %161, float 0.000000e+00, float 1.000000e+00) #4
  %163 = fmul fast float %162, %162
  %164 = fmul fast float %162, 2.000000e+00
  %165 = fsub fast float 3.000000e+00, %164
  %166 = fmul fast float %163, %165
  %167 = insertelement <3 x float> poison, float %166, i64 0
  %168 = shufflevector <3 x float> %167, <3 x float> poison, <3 x i32> zeroinitializer
  %169 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %121, <3 x float> %140, <3 x float> %168) #4
  %170 = fmul fast float %101, 2.800000e-01
  %171 = insertelement <3 x float> poison, float %170, i64 0
  %172 = shufflevector <3 x float> %171, <3 x float> poison, <3 x i32> zeroinitializer
  %173 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %169, <3 x float> %159, <3 x float> %172) #4
  %174 = fmul fast float %86, 2.000000e-01
  %175 = fadd fast float %174, 7.200000e-01
  %176 = insertelement <3 x float> poison, float %175, i64 0
  %177 = shufflevector <3 x float> %176, <3 x float> poison, <3 x i32> zeroinitializer
  %178 = fmul fast <3 x float> %173, %177
  %179 = fmul fast float %101, 1.400000e-01
  %180 = fadd fast float %179, 1.200000e-01
  %181 = fmul fast float %68, %180
  %182 = insertelement <3 x float> poison, float %181, i64 0
  %183 = shufflevector <3 x float> %182, <3 x float> poison, <3 x i32> zeroinitializer
  %184 = fadd fast float %105, 4.700000e-01
  %185 = tail call fast float @air.fast_fract.f32(float %184) #4
  %186 = insertelement <3 x float> poison, float %185, i64 0
  %187 = shufflevector <3 x float> %186, <3 x float> poison, <3 x i32> zeroinitializer
  %188 = fadd fast <3 x float> %187, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %189 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %188, i32 0) #10
  %190 = fmul fast <3 x float> %189, splat (float 6.000000e+00)
  %191 = fadd fast <3 x float> %190, splat (float -3.000000e+00)
  %192 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %191) #4
  %193 = fadd fast <3 x float> %192, splat (float -1.000000e+00)
  %194 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %193, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %195 = fmul fast <3 x float> %194, %194
  %196 = fmul fast <3 x float> %194, splat (float 2.000000e+00)
  %197 = fsub fast <3 x float> splat (float 3.000000e+00), %196
  %198 = fmul fast <3 x float> %195, %197
  %199 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %198, <3 x float> splat (float f0x3F70A3D7)) #4
  %200 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %199) #4
  %201 = fmul fast <3 x float> %200, %183
  %202 = fmul fast float %50, 3.500000e-02
  %203 = insertelement <3 x float> poison, float %202, i64 0
  %204 = shufflevector <3 x float> %203, <3 x float> poison, <3 x i32> zeroinitializer
  %205 = fmul fast <3 x float> %140, %204
  %206 = fsub fast float 1.000000e+00, %50
  %207 = fmul fast float %43, 4.500000e-02
  %208 = fmul fast float %207, %206
  %209 = insertelement <3 x float> poison, float %208, i64 0
  %210 = shufflevector <3 x float> %209, <3 x float> poison, <3 x i32> zeroinitializer
  %211 = fmul fast <3 x float> %210, <float -4.500000e-01, float -1.400000e-01, float -6.500000e-01>
  %212 = fmul fast float %68, 2.000000e-02
  %213 = insertelement <3 x float> poison, float %212, i64 0
  %214 = shufflevector <3 x float> %213, <3 x float> poison, <3 x i32> zeroinitializer
  %215 = fadd fast float %105, 1.500000e-01
  %216 = tail call fast float @air.fast_fract.f32(float %215) #4
  %217 = insertelement <3 x float> poison, float %216, i64 0
  %218 = shufflevector <3 x float> %217, <3 x float> poison, <3 x i32> zeroinitializer
  %219 = fadd fast <3 x float> %218, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %220 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %219, i32 0) #10
  %221 = fmul fast <3 x float> %220, splat (float 6.000000e+00)
  %222 = fadd fast <3 x float> %221, splat (float -3.000000e+00)
  %223 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %222) #4
  %224 = fadd fast <3 x float> %223, splat (float -1.000000e+00)
  %225 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %224, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %226 = fmul fast <3 x float> %225, %225
  %227 = fmul fast <3 x float> %225, splat (float 2.000000e+00)
  %228 = fsub fast <3 x float> splat (float 3.000000e+00), %227
  %229 = fmul fast <3 x float> %226, %228
  %230 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %229, <3 x float> splat (float f0x3F70A3D7)) #4
  %231 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %230) #4
  %232 = fmul fast <3 x float> %231, %214
  %233 = fadd fast <3 x float> %205, %211
  %234 = fadd fast <3 x float> %233, %178
  %235 = fadd fast <3 x float> %234, %201
  %236 = fadd fast <3 x float> %235, %232
  %237 = getelementptr inbounds %struct.PsyOilDisplayUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %238 = load float, ptr addrspace(2) %237, align 4, !tbaa !41, !alias.scope !28, !noalias !31
  %239 = insertelement <3 x float> poison, float %238, i64 0
  %240 = shufflevector <3 x float> %239, <3 x float> poison, <3 x i32> zeroinitializer
  %241 = fmul fast <3 x float> %240, %236
  %242 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %241) #4
  %243 = tail call fast <3 x float> @air.fast_pow.v3f32(<3 x float> %242, <3 x float> splat (float 9.200000e-01)) #4
  %244 = fmul fast float %68, 2.800000e-01
  %245 = tail call fast float @air.fast_fmax.f32(float %43, float %244) #4
  %246 = tail call fast float @air.fast_saturate.f32(float %245) #4
  %247 = shufflevector <3 x float> %243, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %248 = insertelement <4 x float> %247, float %246, i64 3
  ret <4 x float> %248
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_saturate.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_pow.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_saturate.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #11
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #11
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #11
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL16psyOilValueNoiseDv2_f(<2 x float> noundef %0) unnamed_addr #5 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #4
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #10
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = shufflevector <2 x float> %2, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %9 = fmul fast <3 x float> %8, splat (float 1.031000e-01)
  %10 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %9, i32 0) #10
  %11 = fadd fast <3 x float> %10, splat (float 3.333000e+01)
  %12 = shufflevector <3 x float> %11, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %13 = tail call fast float @air.dot.v3f32(<3 x float> %10, <3 x float> %12) #4
  %14 = insertelement <3 x float> poison, float %13, i64 0
  %15 = shufflevector <3 x float> %14, <3 x float> poison, <3 x i32> zeroinitializer
  %16 = fadd fast <3 x float> %15, %10
  %17 = extractelement <3 x float> %16, i64 0
  %18 = extractelement <3 x float> %16, i64 1
  %19 = fadd fast float %17, %18
  %20 = extractelement <3 x float> %16, i64 2
  %21 = fmul fast float %19, %20
  %22 = tail call fast float @air.fast_fract.f32(float %21) #4
  %23 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %24 = shufflevector <2 x float> %23, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %25 = fmul fast <3 x float> %24, splat (float 1.031000e-01)
  %26 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %25, i32 0) #10
  %27 = fadd fast <3 x float> %26, splat (float 3.333000e+01)
  %28 = shufflevector <3 x float> %27, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %29 = tail call fast float @air.dot.v3f32(<3 x float> %26, <3 x float> %28) #4
  %30 = insertelement <3 x float> poison, float %29, i64 0
  %31 = shufflevector <3 x float> %30, <3 x float> poison, <3 x i32> zeroinitializer
  %32 = fadd fast <3 x float> %31, %26
  %33 = extractelement <3 x float> %32, i64 0
  %34 = extractelement <3 x float> %32, i64 1
  %35 = fadd fast float %33, %34
  %36 = extractelement <3 x float> %32, i64 2
  %37 = fmul fast float %35, %36
  %38 = tail call fast float @air.fast_fract.f32(float %37) #4
  %39 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %40 = shufflevector <2 x float> %39, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %41 = fmul fast <3 x float> %40, splat (float 1.031000e-01)
  %42 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %41, i32 0) #10
  %43 = fadd fast <3 x float> %42, splat (float 3.333000e+01)
  %44 = shufflevector <3 x float> %43, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %45 = tail call fast float @air.dot.v3f32(<3 x float> %42, <3 x float> %44) #4
  %46 = insertelement <3 x float> poison, float %45, i64 0
  %47 = shufflevector <3 x float> %46, <3 x float> poison, <3 x i32> zeroinitializer
  %48 = fadd fast <3 x float> %47, %42
  %49 = extractelement <3 x float> %48, i64 0
  %50 = extractelement <3 x float> %48, i64 1
  %51 = fadd fast float %49, %50
  %52 = extractelement <3 x float> %48, i64 2
  %53 = fmul fast float %51, %52
  %54 = tail call fast float @air.fast_fract.f32(float %53) #4
  %55 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %56 = shufflevector <2 x float> %55, <2 x float> undef, <3 x i32> <i32 0, i32 1, i32 0>
  %57 = fmul fast <3 x float> %56, splat (float 1.031000e-01)
  %58 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %57, i32 0) #10
  %59 = fadd fast <3 x float> %58, splat (float 3.333000e+01)
  %60 = shufflevector <3 x float> %59, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %61 = tail call fast float @air.dot.v3f32(<3 x float> %58, <3 x float> %60) #4
  %62 = insertelement <3 x float> poison, float %61, i64 0
  %63 = shufflevector <3 x float> %62, <3 x float> poison, <3 x i32> zeroinitializer
  %64 = fadd fast <3 x float> %63, %58
  %65 = extractelement <3 x float> %64, i64 0
  %66 = extractelement <3 x float> %64, i64 1
  %67 = fadd fast float %65, %66
  %68 = extractelement <3 x float> %64, i64 2
  %69 = fmul fast float %67, %68
  %70 = tail call fast float @air.fast_fract.f32(float %69) #4
  %71 = extractelement <2 x float> %7, i64 0
  %72 = tail call fast float @air.mix.f32(float %22, float %38, float %71) #4
  %73 = tail call fast float @air.mix.f32(float %54, float %70, float %71) #4
  %74 = extractelement <2 x float> %7, i64 1
  %75 = tail call fast float @air.mix.f32(float %72, float %73, float %74) #4
  ret float %75
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #7

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #8 = { convergent nounwind willreturn memory(argmem: read) }
attributes #9 = { convergent nobuiltin "no-builtins" }
attributes #10 = { nounwind }
attributes #11 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!24}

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
!15 = !{ptr @psyOil_display_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PsyOilDisplayUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 8, i32 0, !"float2", !"outputSize", i32 8, i32 8, i32 0, !"float2", !"plateSize", i32 16, i32 4, i32 0, !"float", !"time", i32 20, i32 4, i32 0, !"float", !"rimGlow", i32 24, i32 4, i32 0, !"float", !"bubbleContrast", i32 28, i32 4, i32 0, !"float", !"brightness", i32 32, i32 4, i32 0, !"float", !"colorDrift", i32 36, i32 4, i32 0, !"float", !"seed", i32 40, i32 4, i32 0, !"float", !"hueOffset"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"plate"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26, !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(psyOil_display_fragment)"}
!31 = !{!32}
!32 = distinct !{!32, !30, !"air-alias-scope-textures"}
!33 = !{!34, !35, i64 24}
!34 = !{!"_ZTS21PsyOilDisplayUniforms", !26, i64 0, !26, i64 8, !35, i64 16, !35, i64 20, !35, i64 24, !35, i64 28, !35, i64 32, !35, i64 36, !35, i64 40}
!35 = !{!"float", !26, i64 0}
!36 = !{!34, !35, i64 20}
!37 = !{!34, !35, i64 36}
!38 = !{!34, !35, i64 16}
!39 = !{!34, !35, i64 40}
!40 = !{!34, !35, i64 32}
!41 = !{!34, !35, i64 28}
