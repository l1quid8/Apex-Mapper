; ModuleID = 'air/141.bc'
source_filename = "sgtunnel_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PsychedelicVelvetStarUniforms = type { float, <2 x float>, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @sgtunnel_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = extractelement <2 x float> %6, i64 0
  %8 = extractelement <2 x float> %6, i64 1
  %9 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %10 = fadd fast <2 x float> %9, splat (float -1.000000e+00)
  %11 = extractelement <2 x float> %10, i64 0
  %12 = fmul fast float %7, %11
  %13 = fdiv fast float %12, %8
  %14 = extractelement <2 x float> %10, i64 1
  %15 = fmul fast float %14, 5.000000e+00
  %16 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %17 = load float, ptr addrspace(2) %16, align 8, !tbaa !29, !alias.scope !26
  %18 = fmul fast float %17, f0x3F51EB85
  %19 = fsub fast float %15, %18
  %20 = tail call fast float @air.fast_sin.f32(float %19) #4
  %21 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %22 = load float, ptr addrspace(2) %21, align 8, !tbaa !32, !alias.scope !26
  %23 = fmul fast float %20, 2.000000e-02
  %24 = fmul fast float %23, %22
  %25 = fadd fast float %24, %13
  %26 = tail call fast float @air.fast_fabs.f32(float %25) #4
  %27 = tail call fast float @air.fast_fabs.f32(float %14) #4
  %28 = tail call fast float @air.fast_fmax.f32(float %26, float %27) #4
  %29 = tail call fast float @air.fast_fmax.f32(float %28, float 4.000000e-03) #4
  %30 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %31 = load float, ptr addrspace(2) %30, align 4, !tbaa !33, !alias.scope !26
  %32 = tail call fast float @air.mix.f32(float 2.250000e+00, float 5.150000e+00, float %31) #4
  %33 = tail call fast float @air.fast_log2.f32(float %29) #4
  %34 = fmul fast float %17, 1.040000e+00
  %35 = fmul fast float %33, %32
  %36 = fsub fast float %34, %35
  %37 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %38 = load float, ptr addrspace(2) %37, align 8, !tbaa !34, !alias.scope !26
  %39 = tail call fast float @air.mix.f32(float 5.000000e-02, float 2.050000e-01, float %38) #4
  %40 = tail call fast float @air.fast_fract.f32(float %36) #4
  %41 = fadd fast float %40, -5.000000e-01
  %42 = tail call fast float @air.fast_fabs.f32(float %41) #4
  %43 = tail call fast float @air.fwidth.f32(float %36) #6
  %44 = fmul fast float %43, f0x3F333333
  %45 = tail call fast float @air.fast_fmax.f32(float %44, float 1.500000e-03) #4
  %46 = fsub fast float %42, %39
  %47 = fdiv fast float %46, %45
  %48 = tail call fast float @air.fast_clamp.f32(float %47, float 0.000000e+00, float 1.000000e+00) #4
  %49 = fmul fast float %48, %48
  %50 = fmul fast float %48, 2.000000e+00
  %51 = fsub fast float 3.000000e+00, %50
  %52 = fmul fast float %49, %51
  %53 = fsub fast float 1.000000e+00, %52
  %54 = fcmp fast ogt float %26, %27
  %55 = select i1 %54, float %14, float %25
  %56 = tail call fast float @air.mix.f32(float 7.000000e+00, float 1.800000e+01, float %31) #4
  %57 = fmul fast float %55, 5.000000e-01
  %58 = fdiv fast float %57, %29
  %59 = fadd fast float %58, 5.000000e-01
  %60 = fmul fast float %56, %59
  %61 = tail call fast float @air.fast_floor.f32(float %60) #4
  %62 = tail call fast float @air.fast_floor.f32(float %36) #4
  %63 = fmul fast float %61, 1.700000e+01
  %64 = fmul fast float %62, 3.000000e+00
  %65 = fadd fast float %64, %63
  %66 = fmul fast float %65, 1.271000e+02
  %67 = tail call fast float @air.fast_sin.f32(float %66) #4
  %68 = fmul fast float %67, f0x472AEE8C
  %69 = tail call fast float @air.fast_fract.f32(float %68) #4
  %70 = tail call fast float @air.mix.f32(float 4.000000e-02, float 7.200000e-01, float %22) #4
  %71 = fcmp fast oge float %69, %70
  %72 = tail call fast float @air.convert.f.f32.u.i1(i1 %71) #4
  %73 = fmul fast float %72, %53
  %74 = tail call fast float @air.mix.f32(float 3.000000e+00, float 9.000000e+00, float %31) #4
  %75 = fmul fast float %74, %59
  %76 = tail call fast float @air.mix.f32(float 2.000000e-02, float 6.500000e-02, float %38) #4
  %77 = tail call fast float @air.fast_fract.f32(float %75) #4
  %78 = fadd fast float %77, -5.000000e-01
  %79 = tail call fast float @air.fast_fabs.f32(float %78) #4
  %80 = tail call fast float @air.fwidth.f32(float %75) #6
  %81 = fmul fast float %80, f0x3F333333
  %82 = tail call fast float @air.fast_fmax.f32(float %81, float 1.500000e-03) #4
  %83 = fsub fast float %79, %76
  %84 = fdiv fast float %83, %82
  %85 = tail call fast float @air.fast_clamp.f32(float %84, float 0.000000e+00, float 1.000000e+00) #4
  %86 = fmul fast float %85, %85
  %87 = fmul fast float %85, 2.000000e+00
  %88 = fsub fast float 3.000000e+00, %87
  %89 = fmul fast float %86, %88
  %90 = fsub fast float 1.000000e+00, %89
  %91 = fsub fast float %26, %27
  %92 = tail call fast float @air.fast_fabs.f32(float %91) #4
  %93 = fdiv fast float %92, %29
  %94 = tail call fast float @air.fwidth.f32(float %93) #6
  %95 = fadd fast float %93, -1.200000e-02
  %96 = fadd fast float %94, f0x3D3020C4
  %97 = fdiv fast float %95, %96
  %98 = tail call fast float @air.fast_clamp.f32(float %97, float 0.000000e+00, float 1.000000e+00) #4
  %99 = fmul fast float %98, %98
  %100 = fmul fast float %98, 2.000000e+00
  %101 = fsub fast float 3.000000e+00, %100
  %102 = fmul fast float %99, %101
  %103 = fsub fast float 1.000000e+00, %102
  %104 = fmul fast float %62, 1.670000e+00
  %105 = fmul fast float %61, 4.100000e-01
  %106 = fadd fast float %104, %105
  %107 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %108 = load float, ptr addrspace(2) %107, align 4, !tbaa !35, !alias.scope !26
  %109 = tail call fast float @air.mix.f32(float 8.000000e-01, float 3.200000e+00, float %108) #4
  %110 = fmul fast float %109, %17
  %111 = fadd fast float %106, %110
  %112 = tail call fast float @air.fast_sin.f32(float %111) #4
  %113 = fmul fast float %112, 3.800000e-01
  %114 = fadd fast float %113, 6.200000e-01
  %115 = tail call fast float @air.mix.f32(float 1.000000e+00, float %114, float %108) #4
  %116 = fmul fast float %61, 2.900000e+01
  %117 = fmul fast float %62, 1.100000e+01
  %118 = fadd fast float %117, %116
  %119 = fadd fast float %118, 4.700000e+00
  %120 = fmul fast float %119, 1.271000e+02
  %121 = tail call fast float @air.fast_sin.f32(float %120) #4
  %122 = fmul fast float %121, f0x472AEE8C
  %123 = tail call fast float @air.fast_fract.f32(float %122) #4
  %124 = fmul fast float %123, f0x40C90FDB
  %125 = fadd fast float %118, 1.930000e+01
  %126 = fmul fast float %125, 1.271000e+02
  %127 = tail call fast float @air.fast_sin.f32(float %126) #4
  %128 = fmul fast float %127, f0x472AEE8C
  %129 = tail call fast float @air.fast_fract.f32(float %128) #4
  %130 = tail call fast float @air.mix.f32(float 5.500000e-01, float 1.050000e+00, float %129) #4
  %131 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %132 = load float, ptr addrspace(2) %131, align 4, !tbaa !36, !alias.scope !26
  %133 = fmul fast float %132, %130
  %134 = fadd fast float %133, %124
  %135 = tail call fast float @air.fast_sin.f32(float %134) #4
  %136 = fmul fast float %135, f0x3F36DB6E
  %137 = fadd fast float %136, f0x3E924924
  %138 = tail call fast float @air.fast_clamp.f32(float %137, float 0.000000e+00, float 1.000000e+00) #4
  %139 = fmul fast float %138, 2.000000e+00
  %140 = fsub fast float 3.000000e+00, %139
  %141 = fmul fast float %138, %138
  %142 = fmul fast float %141, f0x3F6147AE
  %143 = fmul fast float %142, %140
  %144 = fadd fast float %143, 4.200000e-01
  %145 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %146 = load float, ptr addrspace(2) %145, align 8, !tbaa !37, !alias.scope !26
  %147 = tail call fast float @air.mix.f32(float 1.000000e+00, float %144, float %146) #4
  %148 = fneg fast float %42
  %149 = tail call fast float @air.mix.f32(float 6.000000e-02, float 1.100000e-01, float %108) #4
  %150 = fdiv fast float %148, %149
  %151 = tail call fast float @air.fast_exp.f32(float %150) #4
  %152 = fadd fast float %151, -8.000000e-02
  %153 = tail call fast float @air.fast_fmax.f32(float %152, float 0.000000e+00) #4
  %154 = fmul fast float %72, 3.200000e-01
  %155 = fmul fast float %154, %108
  %156 = fmul fast float %155, %153
  %157 = getelementptr inbounds %struct.PsychedelicVelvetStarUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %158 = load float, ptr addrspace(2) %157, align 8, !tbaa !38, !alias.scope !26
  %159 = insertelement <3 x float> poison, float %158, i64 0
  %160 = shufflevector <3 x float> %159, <3 x float> poison, <3 x i32> zeroinitializer
  %161 = fadd fast <3 x float> %160, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %162 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %161, i32 0) #7
  %163 = fmul fast <3 x float> %162, splat (float 6.000000e+00)
  %164 = fadd fast <3 x float> %163, splat (float -3.000000e+00)
  %165 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %164) #4
  %166 = fadd fast <3 x float> %165, splat (float -1.000000e+00)
  %167 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %166, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %168 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %167, <3 x float> splat (float 9.200000e-01)) #4
  %169 = fadd fast float %158, f0x3CA3D710
  %170 = insertelement <3 x float> poison, float %169, i64 0
  %171 = shufflevector <3 x float> %170, <3 x float> poison, <3 x i32> zeroinitializer
  %172 = fadd fast <3 x float> %171, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %173 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %172, i32 0) #7
  %174 = fmul fast <3 x float> %173, splat (float 6.000000e+00)
  %175 = fadd fast <3 x float> %174, splat (float -3.000000e+00)
  %176 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %175) #4
  %177 = fadd fast <3 x float> %176, splat (float -1.000000e+00)
  %178 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %177, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %179 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %178, <3 x float> splat (float f0x3F6147AE)) #4
  %180 = fadd fast float %158, -2.150000e-01
  %181 = insertelement <3 x float> poison, float %180, i64 0
  %182 = shufflevector <3 x float> %181, <3 x float> poison, <3 x i32> zeroinitializer
  %183 = fadd fast <3 x float> %182, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %184 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %183, i32 0) #7
  %185 = fmul fast <3 x float> %184, splat (float 6.000000e+00)
  %186 = fadd fast <3 x float> %185, splat (float -3.000000e+00)
  %187 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %186) #4
  %188 = fadd fast <3 x float> %187, splat (float -1.000000e+00)
  %189 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %188, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %190 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %189, <3 x float> splat (float f0x3F666666)) #4
  %191 = extractelement <2 x float> %1, i64 1
  %192 = fmul fast float %191, 4.200000e-01
  %193 = fmul fast float %192, %8
  %194 = tail call fast float @air.fast_sin.f32(float %193) #4
  %195 = fmul fast float %194, 8.000000e-02
  %196 = fadd fast float %195, 9.200000e-01
  %197 = fadd fast float %28, -5.500000e-02
  %198 = fmul fast float %197, f0x41762763
  %199 = tail call fast float @air.fast_clamp.f32(float %198, float 0.000000e+00, float 1.000000e+00) #4
  %200 = fmul fast float %199, %199
  %201 = fmul fast float %199, 2.000000e+00
  %202 = fsub fast float 3.000000e+00, %201
  %203 = fmul fast float %200, %202
  %204 = fadd fast float %156, %73
  %205 = tail call fast float @air.fast_clamp.f32(float %204, float 0.000000e+00, float 1.000000e+00) #4
  %206 = fmul fast float %203, %90
  %207 = fmul fast float %206, 2.200000e-01
  %208 = fmul fast float %73, 3.400000e-01
  %209 = fadd fast float %208, 1.000000e-01
  %210 = fmul fast float %103, %209
  %211 = fmul fast float %210, %203
  %212 = fmul fast float %108, 4.200000e-01
  %213 = fadd fast float %212, 5.800000e-01
  %214 = fmul fast float %206, %73
  %215 = fmul fast float %214, %213
  %216 = fmul fast float %205, %147
  %217 = fmul fast float %216, %203
  %218 = insertelement <3 x float> poison, float %207, i64 0
  %219 = fmul fast <3 x float> %218, <float 3.000000e-01, float poison, float poison>
  %220 = shufflevector <3 x float> %219, <3 x float> poison, <3 x i32> zeroinitializer
  %221 = fmul fast <3 x float> %220, %179
  %222 = insertelement <3 x float> poison, float %217, i64 0
  %223 = insertelement <3 x float> poison, float %115, i64 0
  %224 = fmul fast <3 x float> %222, %223
  %225 = insertelement <3 x float> poison, float %211, i64 0
  %226 = insertelement <3 x float> poison, float %215, i64 0
  %227 = shufflevector <3 x float> %226, <3 x float> poison, <3 x i32> zeroinitializer
  %228 = fmul fast <3 x float> %190, %227
  %229 = fmul fast float %146, 6.500000e-01
  %230 = tail call fast float @air.mix.f32(float 1.000000e+00, float %147, float %229) #4
  %231 = insertelement <3 x float> poison, float %230, i64 0
  %232 = shufflevector <3 x float> %231, <3 x float> poison, <3 x i32> zeroinitializer
  %233 = fmul fast <3 x float> %228, %232
  %234 = fadd fast <3 x float> %224, %225
  %235 = shufflevector <3 x float> %234, <3 x float> poison, <3 x i32> zeroinitializer
  %236 = fmul fast <3 x float> %235, %168
  %237 = fadd fast <3 x float> %233, %221
  %238 = fadd fast <3 x float> %237, %236
  %239 = insertelement <3 x float> poison, float %196, i64 0
  %240 = tail call fast float @air.dot.v2f32(<2 x float> %10, <2 x float> %10) #4
  %241 = tail call fast float @air.fast_sqrt.f32(float %240) #4
  %242 = fadd fast float %241, f0xBF51EB85
  %243 = fmul fast float %242, f0x3FC1F07C
  %244 = tail call fast float @air.fast_clamp.f32(float %243, float 0.000000e+00, float 1.000000e+00) #4
  %245 = fmul fast float %244, %244
  %246 = fmul fast float %244, 2.000000e+00
  %247 = fsub fast float 3.000000e+00, %246
  %248 = fmul fast float %245, %247
  %249 = fsub fast float 1.000000e+00, %248
  %250 = tail call fast float @air.mix.f32(float 7.200000e-01, float 1.000000e+00, float %249) #4
  %251 = fadd fast float %215, %207
  %252 = fadd fast float %251, %211
  %253 = fadd fast float %252, %217
  %254 = tail call fast float @air.fast_clamp.f32(float %253, float 0.000000e+00, float 1.000000e+00) #4
  %255 = fmul fast float %254, %250
  %256 = insertelement <3 x float> poison, float %250, i64 0
  %257 = fmul fast <3 x float> %256, %239
  %258 = shufflevector <3 x float> %257, <3 x float> poison, <3 x i32> zeroinitializer
  %259 = fmul fast <3 x float> %258, %238
  %260 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %259, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %261 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %260) #4
  %262 = shufflevector <3 x half> %261, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %263 = fptrunc float %255 to half
  %264 = insertelement <4 x half> %262, half %263, i64 3
  ret <4 x half> %264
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
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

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
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_log2.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @sgtunnel_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SGTunnelUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"color", i32 20, i32 4, i32 0, !"float", !"density", i32 24, i32 4, i32 0, !"float", !"segmentLength", i32 28, i32 4, i32 0, !"float", !"pulse", i32 32, i32 4, i32 0, !"float", !"breakup", i32 36, i32 4, i32 0, !"float", !"pulseTime", i32 40, i32 4, i32 0, !"float", !"spark"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(sgtunnel_fragment)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS16SGTunnelUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 32}
!33 = !{!30, !31, i64 20}
!34 = !{!30, !31, i64 24}
!35 = !{!30, !31, i64 28}
!36 = !{!30, !31, i64 36}
!37 = !{!30, !31, i64 40}
!38 = !{!30, !31, i64 16}
