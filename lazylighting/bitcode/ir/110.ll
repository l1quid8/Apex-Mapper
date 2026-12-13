; ModuleID = 'air/110.bc'
source_filename = "astunnel_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.CSeqUniforms = type { float, <2 x float>, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @astunnel_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(40) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = extractelement <2 x float> %6, i64 0
  %8 = extractelement <2 x float> %6, i64 1
  %9 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %10 = fadd fast <2 x float> %9, splat (float -1.000000e+00)
  %11 = extractelement <2 x float> %10, i64 0
  %12 = fmul fast float %7, %11
  %13 = fdiv fast float %12, %8
  %14 = insertelement <2 x float> %10, float %13, i64 0
  %15 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = fmul fast float %16, 3.100000e-01
  %18 = tail call fast float @air.fast_sin.f32(float %17) #4
  %19 = insertelement <2 x float> undef, float %18, i64 0
  %20 = fmul fast float %16, 2.300000e-01
  %21 = tail call fast float @air.fast_cos.f32(float %20) #4
  %22 = insertelement <2 x float> %19, float %21, i64 1
  %23 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %24 = load float, ptr addrspace(2) %23, align 4, !tbaa !32, !alias.scope !26
  %25 = insertelement <2 x float> poison, float %24, i64 0
  %26 = shufflevector <2 x float> %25, <2 x float> poison, <2 x i32> zeroinitializer
  %27 = fmul fast <2 x float> %22, splat (float 1.200000e-01)
  %28 = fmul fast <2 x float> %27, %26
  %29 = fsub fast <2 x float> %14, %28
  %30 = extractelement <2 x float> %29, i64 1
  %31 = fmul fast float %30, 2.800000e+00
  %32 = fmul fast float %16, 5.500000e-01
  %33 = fadd fast float %31, %32
  %34 = tail call fast float @air.fast_sin.f32(float %33) #4
  %35 = insertelement <2 x float> undef, float %34, i64 0
  %36 = extractelement <2 x float> %29, i64 0
  %37 = fmul fast float %36, 2.300000e+00
  %38 = fmul fast float %16, 4.600000e-01
  %39 = fsub fast float %37, %38
  %40 = tail call fast float @air.fast_cos.f32(float %39) #4
  %41 = insertelement <2 x float> %35, float %40, i64 1
  %42 = fmul fast <2 x float> %26, splat (float 5.200000e-02)
  %43 = fmul fast <2 x float> %42, %41
  %44 = fadd fast <2 x float> %29, %43
  %45 = extractelement <2 x float> %44, i64 0
  %46 = tail call fast float @air.fast_fabs.f32(float %45) #4
  %47 = extractelement <2 x float> %44, i64 1
  %48 = tail call fast float @air.fast_fabs.f32(float %47) #4
  %49 = tail call fast float @air.fast_fmax.f32(float %46, float %48) #4
  %50 = tail call fast float @air.fast_fmax.f32(float %49, float 4.000000e-03) #4
  %51 = tail call fast float @air.fast_log2.f32(float %50) #4
  %52 = fmul fast float %16, 1.900000e-01
  %53 = fmul fast float %51, 5.800000e-01
  %54 = fsub fast float %52, %53
  %55 = tail call fast float @air.fast_sin.f32(float %54) #4
  %56 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %57 = load float, ptr addrspace(2) %56, align 8, !tbaa !33, !alias.scope !26
  %58 = fmul fast float %55, 3.400000e-01
  %59 = fmul fast float %58, %57
  %60 = tail call fast float @air.fast_sin.f32(float %59) #4
  %61 = tail call fast float @air.fast_cos.f32(float %59) #4
  %62 = fmul fast float %61, %45
  %63 = fmul fast float %60, %47
  %64 = fsub fast float %62, %63
  %65 = fmul fast float %60, %45
  %66 = fmul fast float %61, %47
  %67 = fadd fast float %66, %65
  %68 = tail call fast float @air.fast_fabs.f32(float %64) #4
  %69 = tail call fast float @air.fast_fabs.f32(float %67) #4
  %70 = tail call fast float @air.fast_fmax.f32(float %68, float %69) #4
  %71 = tail call fast float @air.fast_fmax.f32(float %70, float 4.000000e-03) #4
  %72 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %73 = load float, ptr addrspace(2) %72, align 4, !tbaa !34, !alias.scope !26
  %74 = tail call fast float @air.mix.f32(float 2.100000e+00, float 4.800000e+00, float %73) #4
  %75 = tail call fast float @air.fast_log2.f32(float %71) #4
  %76 = fmul fast float %16, f0x3F666666
  %77 = fmul fast float %75, %74
  %78 = fsub fast float %76, %77
  %79 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %80 = load float, ptr addrspace(2) %79, align 8, !tbaa !35, !alias.scope !26
  %81 = tail call fast float @air.mix.f32(float 5.000000e-02, float 2.050000e-01, float %80) #4
  %82 = tail call fast float @air.fast_fract.f32(float %78) #4
  %83 = fadd fast float %82, -5.000000e-01
  %84 = tail call fast float @air.fast_fabs.f32(float %83) #4
  %85 = tail call fast float @air.fwidth.f32(float %78) #6
  %86 = fmul fast float %85, f0x3F333333
  %87 = tail call fast float @air.fast_fmax.f32(float %86, float 1.500000e-03) #4
  %88 = fsub fast float %84, %81
  %89 = fdiv fast float %88, %87
  %90 = tail call fast float @air.fast_clamp.f32(float %89, float 0.000000e+00, float 1.000000e+00) #4
  %91 = fmul fast float %90, %90
  %92 = fmul fast float %90, 2.000000e+00
  %93 = fsub fast float 3.000000e+00, %92
  %94 = fmul fast float %91, %93
  %95 = fsub fast float 1.000000e+00, %94
  %96 = fcmp fast ogt float %68, %69
  %97 = select i1 %96, float %67, float %64
  %98 = fdiv fast float %97, %71
  %99 = fneg fast float %84
  %100 = tail call fast float @air.mix.f32(float 7.000000e-02, float 1.300000e-01, float %80) #4
  %101 = fdiv fast float %99, %100
  %102 = tail call fast float @air.fast_exp.f32(float %101) #4
  %103 = fadd fast float %102, -8.000000e-02
  %104 = tail call fast float @air.fast_fmax.f32(float %103, float 0.000000e+00) #4
  %105 = fmul fast float %104, 3.800000e-01
  %106 = fmul fast float %98, 5.000000e-01
  %107 = fadd fast float %106, 5.000000e-01
  %108 = tail call fast float @air.mix.f32(float 2.000000e+00, float 6.000000e+00, float %73) #4
  %109 = fmul fast float %108, %107
  %110 = tail call fast float @air.mix.f32(float 2.000000e-02, float 7.000000e-02, float %80) #4
  %111 = tail call fast float @air.fast_fract.f32(float %109) #4
  %112 = fadd fast float %111, -5.000000e-01
  %113 = tail call fast float @air.fast_fabs.f32(float %112) #4
  %114 = tail call fast float @air.fwidth.f32(float %109) #6
  %115 = fmul fast float %114, f0x3F333333
  %116 = tail call fast float @air.fast_fmax.f32(float %115, float 1.500000e-03) #4
  %117 = fsub fast float %113, %110
  %118 = fdiv fast float %117, %116
  %119 = tail call fast float @air.fast_clamp.f32(float %118, float 0.000000e+00, float 1.000000e+00) #4
  %120 = fmul fast float %119, %119
  %121 = fmul fast float %119, 2.000000e+00
  %122 = fsub fast float 3.000000e+00, %121
  %123 = fmul fast float %120, %122
  %124 = fsub fast float 1.000000e+00, %123
  %125 = fsub fast float %68, %69
  %126 = tail call fast float @air.fast_fabs.f32(float %125) #4
  %127 = fdiv fast float %126, %71
  %128 = tail call fast float @air.fwidth.f32(float %127) #6
  %129 = fadd fast float %127, -1.500000e-02
  %130 = fadd fast float %128, f0x3D3851EB
  %131 = fdiv fast float %129, %130
  %132 = tail call fast float @air.fast_clamp.f32(float %131, float 0.000000e+00, float 1.000000e+00) #4
  %133 = fmul fast float %132, %132
  %134 = fmul fast float %132, 2.000000e+00
  %135 = fsub fast float 3.000000e+00, %134
  %136 = fmul fast float %133, %135
  %137 = fsub fast float 1.000000e+00, %136
  %138 = tail call fast float @air.fast_floor.f32(float %78) #4
  %139 = fmul fast float %138, 1.710000e+00
  %140 = fmul fast float %16, 1.450000e+00
  %141 = fadd fast float %139, %140
  %142 = tail call fast float @air.fast_sin.f32(float %141) #4
  %143 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %144 = load float, ptr addrspace(2) %143, align 8, !tbaa !36, !alias.scope !26
  %145 = fmul fast float %78, 2.700000e-02
  %146 = fmul fast float %98, 8.000000e-02
  %147 = fadd fast float %145, %146
  %148 = fadd fast float %147, %144
  %149 = fadd fast float %148, 3.000000e-02
  %150 = insertelement <3 x float> poison, float %149, i64 0
  %151 = shufflevector <3 x float> %150, <3 x float> poison, <3 x i32> zeroinitializer
  %152 = fadd fast <3 x float> %151, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %153 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %152, i32 0) #7
  %154 = fmul fast <3 x float> %153, splat (float 6.000000e+00)
  %155 = fadd fast <3 x float> %154, splat (float -3.000000e+00)
  %156 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %155) #4
  %157 = fadd fast <3 x float> %156, splat (float -1.000000e+00)
  %158 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %157, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %159 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %158, <3 x float> splat (float f0x3F51EB85)) #4
  %160 = fadd fast float %148, 4.800000e-01
  %161 = insertelement <3 x float> poison, float %160, i64 0
  %162 = shufflevector <3 x float> %161, <3 x float> poison, <3 x i32> zeroinitializer
  %163 = fadd fast <3 x float> %162, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %164 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %163, i32 0) #7
  %165 = fmul fast <3 x float> %164, splat (float 6.000000e+00)
  %166 = fadd fast <3 x float> %165, splat (float -3.000000e+00)
  %167 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %166) #4
  %168 = fadd fast <3 x float> %167, splat (float -1.000000e+00)
  %169 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %168, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %170 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %169, <3 x float> splat (float 7.800000e-01)) #4
  %171 = fadd fast float %148, 1.600000e-01
  %172 = insertelement <3 x float> poison, float %171, i64 0
  %173 = shufflevector <3 x float> %172, <3 x float> poison, <3 x i32> zeroinitializer
  %174 = fadd fast <3 x float> %173, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %175 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %174, i32 0) #7
  %176 = fmul fast <3 x float> %175, splat (float 6.000000e+00)
  %177 = fadd fast <3 x float> %176, splat (float -3.000000e+00)
  %178 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %177) #4
  %179 = fadd fast <3 x float> %178, splat (float -1.000000e+00)
  %180 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %179, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %181 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %180, <3 x float> splat (float 7.200000e-01)) #4
  %182 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %183 = load float, ptr addrspace(2) %182, align 4, !tbaa !37, !alias.scope !26
  %184 = tail call fast float @air.fast_clamp.f32(float %183, float 0.000000e+00, float 1.000000e+00) #4
  %185 = tail call fast float @air.mix.f32(float 3.000000e-01, float 2.500000e-02, float %184) #4
  %186 = tail call fast float @air.fast_pow.f32(float %184, float 1.150000e+00) #4
  %187 = tail call fast float @air.mix.f32(float 1.600000e-01, float 7.200000e-01, float %186) #4
  %188 = fadd fast float %70, -1.800000e-02
  %189 = fadd fast float %187, -1.800000e-02
  %190 = fdiv fast float %188, %189
  %191 = tail call fast float @air.fast_clamp.f32(float %190, float 0.000000e+00, float 1.000000e+00) #4
  %192 = fmul fast float %191, %191
  %193 = fmul fast float %191, 2.000000e+00
  %194 = fsub fast float 3.000000e+00, %193
  %195 = fmul fast float %192, %194
  %196 = tail call fast float @air.mix.f32(float %185, float 1.000000e+00, float %195) #4
  %197 = fadd fast float %70, -6.000000e-03
  %198 = fmul fast float %197, f0x427A0001
  %199 = tail call fast float @air.fast_clamp.f32(float %198, float 0.000000e+00, float 1.000000e+00) #4
  %200 = fmul fast float %199, 2.000000e+00
  %201 = fsub fast float 3.000000e+00, %200
  %202 = fmul fast float %199, %199
  %203 = fmul fast float %202, %196
  %204 = fmul fast float %203, %201
  %205 = fadd fast float %95, %105
  %206 = tail call fast float @air.fast_clamp.f32(float %205, float 0.000000e+00, float 1.000000e+00) #4
  %207 = fmul fast float %204, %206
  %208 = fmul fast float %95, 4.800000e-01
  %209 = fadd fast float %208, 1.000000e-01
  %210 = fmul fast float %124, %209
  %211 = fmul fast float %210, %204
  %212 = fmul fast float %95, 2.800000e-01
  %213 = fadd fast float %212, 6.000000e-02
  %214 = fmul fast float %137, %213
  %215 = fmul fast float %214, %204
  %216 = tail call fast float @air.fast_clamp.f32(float %107, float 0.000000e+00, float 1.000000e+00) #4
  %217 = insertelement <3 x float> poison, float %216, i64 0
  %218 = shufflevector <3 x float> %217, <3 x float> poison, <3 x i32> zeroinitializer
  %219 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %159, <3 x float> %170, <3 x float> %218) #4
  %220 = insertelement <3 x float> poison, float %207, i64 0
  %221 = shufflevector <3 x float> %220, <3 x float> poison, <3 x i32> zeroinitializer
  %222 = fmul fast float %142, 9.600000e-02
  %223 = fadd fast float %222, 1.024000e+00
  %224 = insertelement <3 x float> poison, float %223, i64 0
  %225 = shufflevector <3 x float> %224, <3 x float> poison, <3 x i32> zeroinitializer
  %226 = fmul fast <3 x float> %219, %225
  %227 = fmul fast <3 x float> %226, %221
  %228 = insertelement <3 x float> poison, float %211, i64 0
  %229 = shufflevector <3 x float> %228, <3 x float> poison, <3 x i32> zeroinitializer
  %230 = fmul fast <3 x float> %229, %181
  %231 = insertelement <3 x float> poison, float %215, i64 0
  %232 = shufflevector <3 x float> %231, <3 x float> poison, <3 x i32> zeroinitializer
  %233 = fmul fast <3 x float> %232, %170
  %234 = fadd fast <3 x float> %233, %230
  %235 = fadd fast <3 x float> %234, %227
  %236 = tail call fast float @air.dot.v2f32(<2 x float> %10, <2 x float> %10) #4
  %237 = tail call fast float @air.fast_sqrt.f32(float %236) #4
  %238 = fadd fast float %237, f0xBF51EB85
  %239 = fmul fast float %238, f0x3FC1F07C
  %240 = tail call fast float @air.fast_clamp.f32(float %239, float 0.000000e+00, float 1.000000e+00) #4
  %241 = fmul fast float %240, %240
  %242 = fmul fast float %240, 2.000000e+00
  %243 = fsub fast float 3.000000e+00, %242
  %244 = fmul fast float %241, %243
  %245 = fsub fast float 1.000000e+00, %244
  %246 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.000000e+00, float %245) #4
  %247 = fadd fast float %207, %211
  %248 = fadd fast float %247, %215
  %249 = tail call fast float @air.fast_clamp.f32(float %248, float 0.000000e+00, float 1.000000e+00) #4
  %250 = fmul fast float %249, %246
  %251 = insertelement <3 x float> poison, float %246, i64 0
  %252 = shufflevector <3 x float> %251, <3 x float> poison, <3 x i32> zeroinitializer
  %253 = fmul fast <3 x float> %235, %252
  %254 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %253, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %255 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %254) #4
  %256 = shufflevector <3 x half> %255, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %257 = fptrunc float %250 to half
  %258 = insertelement <4 x half> %256, half %257, i64 3
  ret <4 x half> %258
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #8
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #8
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #8
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_log2.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { convergent nounwind willreturn }
attributes #7 = { nounwind }
attributes #8 = { nounwind memory(none) }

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
!15 = !{ptr @astunnel_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 40, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 40, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"ASTunnelUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"palette", i32 20, i32 4, i32 0, !"float", !"layers", i32 24, i32 4, i32 0, !"float", !"ribbonWidth", i32 28, i32 4, i32 0, !"float", !"bend", i32 32, i32 4, i32 0, !"float", !"twist", i32 36, i32 4, i32 0, !"float", !"fade"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(astunnel_fragment)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS16ASTunnelUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 28}
!33 = !{!30, !31, i64 32}
!34 = !{!30, !31, i64 20}
!35 = !{!30, !31, i64 24}
!36 = !{!30, !31, i64 16}
!37 = !{!30, !31, i64 36}
