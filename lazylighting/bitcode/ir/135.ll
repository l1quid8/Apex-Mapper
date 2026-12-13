; ModuleID = 'air/135.bc'
source_filename = "sbl_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SoftBlobUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @sbl_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(88) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %5 = fadd fast <2 x float> %4, splat (float -1.000000e+00)
  %6 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %7 = load <2 x float>, ptr addrspace(2) %6, align 8, !alias.scope !23
  %8 = extractelement <2 x float> %7, i64 0
  %9 = extractelement <2 x float> %7, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %9) #4
  %11 = extractelement <2 x float> %5, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %5, float %13, i64 0
  %15 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %16 = load float, ptr addrspace(2) %15, align 4, !tbaa !26, !alias.scope !23
  %17 = tail call fast float @air.fast_fmax.f32(float f0x38D1B717, float %16) #4
  %18 = insertelement <2 x float> poison, float %17, i64 0
  %19 = shufflevector <2 x float> %18, <2 x float> poison, <2 x i32> zeroinitializer
  %20 = fdiv fast <2 x float> %14, %19
  %21 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %22 = load float, ptr addrspace(2) %21, align 8, !tbaa !31, !alias.scope !23
  %23 = fmul fast float %22, f0x3C9B810C
  %24 = tail call fast float @air.fast_cos.f32(float %23) #4
  %25 = fmul fast float %24, 5.000000e-01
  %26 = fadd fast float %25, 5.000000e-01
  %27 = tail call fast float @air.mix.f32(float 0.000000e+00, float 1.000000e+00, float %26) #4
  %28 = fmul fast float %22, 4.947390e-02
  %29 = tail call fast float @air.fast_cos.f32(float %28) #4
  %30 = tail call fast float @air.fast_sin.f32(float %28) #4
  %31 = insertelement <2 x float> undef, float %29, i64 0
  %32 = fneg fast float %30
  %33 = insertelement <2 x float> %31, float %32, i64 1
  %34 = insertelement <2 x float> undef, float %30, i64 0
  %35 = insertelement <2 x float> %34, float %29, i64 1
  %36 = shufflevector <2 x float> %20, <2 x float> poison, <2 x i32> zeroinitializer
  %37 = fmul fast <2 x float> %33, %36
  %38 = insertelement <2 x float> poison, float %27, i64 0
  %39 = shufflevector <2 x float> %38, <2 x float> poison, <2 x i32> zeroinitializer
  %40 = fmul fast <2 x float> %35, %39
  %41 = fadd fast <2 x float> %40, %37
  %42 = shufflevector <2 x float> %41, <2 x float> poison, <3 x i32> <i32 0, i32 poison, i32 poison>
  %43 = fmul fast float %22, f0x3CDED267
  %44 = tail call fast float @air.fast_cos.f32(float %43) #4
  %45 = tail call fast float @air.fast_sin.f32(float %43) #4
  %46 = insertelement <2 x float> undef, float %44, i64 0
  %47 = fneg fast float %45
  %48 = insertelement <2 x float> %46, float %47, i64 1
  %49 = insertelement <2 x float> undef, float %45, i64 0
  %50 = insertelement <2 x float> %49, float %44, i64 1
  %51 = shufflevector <2 x float> %20, <2 x float> undef, <2 x i32> <i32 1, i32 1>
  %52 = fmul fast <2 x float> %48, %51
  %53 = shufflevector <2 x float> %41, <2 x float> undef, <2 x i32> <i32 1, i32 1>
  %54 = fmul fast <2 x float> %53, %50
  %55 = fadd fast <2 x float> %54, %52
  %56 = shufflevector <2 x float> %55, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %57 = shufflevector <3 x float> %42, <3 x float> %56, <3 x i32> <i32 0, i32 3, i32 4>
  %58 = fmul fast <3 x float> %57, splat (float 2.500000e-01)
  %59 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %60 = load float, ptr addrspace(2) %59, align 4, !tbaa !32, !alias.scope !23
  %61 = tail call fast float @air.fast_clamp.f32(float %60, float 1.200000e+00, float 2.600000e+00) #4
  %62 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %63 = load float, ptr addrspace(2) %62, align 8, !tbaa !33, !alias.scope !23
  %64 = tail call fast float @air.fast_clamp.f32(float %63, float 0.000000e+00, float 1.200000e-01) #4
  %65 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %66 = load float, ptr addrspace(2) %65, align 4, !tbaa !34, !alias.scope !23
  %67 = tail call fast float @air.fast_clamp.f32(float %66, float 0.000000e+00, float 2.000000e+00) #4
  %68 = tail call fast float @air.dot.v3f32(<3 x float> <float 1.000000e+00, float 0.000000e+00, float -1.000000e+00>, <3 x float> <float 1.000000e+00, float 0.000000e+00, float -1.000000e+00>) #4
  %69 = tail call fast float @air.fast_rsqrt.f32(float %68) #4
  %70 = insertelement <3 x float> poison, float %69, i64 0
  %71 = shufflevector <3 x float> %70, <3 x float> poison, <3 x i32> zeroinitializer
  %72 = fmul fast <3 x float> %71, <float 1.000000e+00, float 0.000000e+00, float -1.000000e+00>
  %73 = tail call fast float @air.dot.v3f32(<3 x float> <float 1.000000e+00, float -1.000000e+00, float 0.000000e+00>, <3 x float> <float 1.000000e+00, float -1.000000e+00, float 0.000000e+00>) #4
  %74 = tail call fast float @air.fast_rsqrt.f32(float %73) #4
  %75 = insertelement <3 x float> poison, float %74, i64 0
  %76 = shufflevector <3 x float> %75, <3 x float> poison, <3 x i32> zeroinitializer
  %77 = fmul fast <3 x float> %76, <float 1.000000e+00, float -1.000000e+00, float 0.000000e+00>
  %78 = fmul fast float %22, f0x3D14C339
  %79 = fadd fast float %78, 1.247000e+02
  %80 = tail call fast float @air.fast_cos.f32(float %79) #4
  %81 = tail call fast float @air.fast_sin.f32(float %79) #4
  %82 = insertelement <2 x float> undef, float %80, i64 0
  %83 = fneg fast float %81
  %84 = insertelement <2 x float> %82, float %83, i64 1
  %85 = insertelement <2 x float> undef, float %81, i64 0
  %86 = insertelement <2 x float> %85, float %80, i64 1
  %87 = tail call fast float @air.fast_sqrt.f32(float 5.000000e-01) #4
  %88 = fmul fast float %87, %79
  %89 = tail call fast float @air.fast_cos.f32(float %88) #4
  %90 = tail call fast float @air.fast_sin.f32(float %88) #4
  %91 = insertelement <2 x float> undef, float %89, i64 0
  %92 = fneg fast float %90
  %93 = insertelement <2 x float> %91, float %92, i64 1
  %94 = insertelement <2 x float> undef, float %90, i64 0
  %95 = insertelement <2 x float> %94, float %89, i64 1
  %96 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %97 = load float, ptr addrspace(2) %96, align 8, !tbaa !35, !alias.scope !23
  %98 = tail call fast float @air.fast_clamp.f32(float %97, float 5.000000e-02, float 2.000000e+00) #4
  %99 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %100 = load float, ptr addrspace(2) %99, align 4, !tbaa !36, !alias.scope !23
  %101 = tail call fast float @air.fast_clamp.f32(float %100, float f0x3C23D70A, float 1.000000e+00) #4
  %102 = insertelement <3 x float> poison, float %61, i64 0
  %103 = shufflevector <3 x float> %102, <3 x float> poison, <3 x i32> zeroinitializer
  %104 = tail call fast float @air.fast_fmax.f32(float %64, float f0x3727C5AC) #4
  %105 = insertelement <3 x float> poison, float %104, i64 0
  %106 = shufflevector <3 x float> %105, <3 x float> poison, <3 x i32> zeroinitializer
  %107 = fdiv fast float %67, %61
  %108 = insertelement <3 x float> <float poison, float 0.000000e+00, float 0.000000e+00>, float %107, i64 0
  %109 = fmul fast <3 x float> %71, <float 2.000000e+00, float 0.000000e+00, float -2.000000e+00>
  %110 = fmul fast <3 x float> %76, <float -2.000000e+00, float 2.000000e+00, float -0.000000e+00>
  br label %111

111:                                              ; preds = %111, %3
  %112 = phi <3 x float> [ %58, %3 ], [ %186, %111 ]
  %113 = phi i32 [ 0, %3 ], [ %187, %111 ]
  %114 = phi float [ 1.000000e+06, %3 ], [ %119, %111 ]
  %115 = phi float [ 1.000000e+06, %3 ], [ %132, %111 ]
  %116 = fadd fast <3 x float> %112, <float -5.500000e-01, float -5.000000e-01, float -4.500000e-01>
  %117 = tail call fast float @air.dot.v3f32(<3 x float> %116, <3 x float> %116) #4
  %118 = tail call fast float @air.fast_sqrt.f32(float %117) #4
  %119 = tail call fast float @air.fast_fmin.f32(float %114, float %118) #4
  %120 = shufflevector <3 x float> %112, <3 x float> poison, <3 x i32> <i32 2, i32 poison, i32 1>
  %121 = shufflevector <3 x float> %120, <3 x float> poison, <2 x i32> <i32 0, i32 2>
  %122 = tail call fast float @air.dot.v2f32(<2 x float> %121, <2 x float> %121) #4
  %123 = tail call fast float @air.fast_sqrt.f32(float %122) #4
  %124 = fsub fast float %123, %98
  %125 = insertelement <2 x float> undef, float %124, i64 0
  %126 = extractelement <3 x float> %112, i64 0
  %127 = insertelement <2 x float> %125, float %126, i64 1
  %128 = tail call fast float @air.dot.v2f32(<2 x float> %127, <2 x float> %127) #4
  %129 = tail call fast float @air.fast_sqrt.f32(float %128) #4
  %130 = fsub fast float %129, %101
  %131 = tail call fast float @air.fast_fabs.f32(float %130) #4
  %132 = tail call fast float @air.fast_fmin.f32(float %115, float %131) #4
  %133 = fmul fast <3 x float> %112, %103
  %134 = shufflevector <3 x float> %133, <3 x float> undef, <2 x i32> zeroinitializer
  %135 = fmul fast <2 x float> %134, %84
  %136 = shufflevector <3 x float> %133, <3 x float> undef, <2 x i32> <i32 1, i32 1>
  %137 = fmul fast <2 x float> %136, %86
  %138 = fadd fast <2 x float> %135, %137
  %139 = shufflevector <2 x float> %138, <2 x float> poison, <3 x i32> <i32 0, i32 poison, i32 poison>
  %140 = shufflevector <2 x float> %138, <2 x float> undef, <2 x i32> <i32 1, i32 1>
  %141 = fmul fast <2 x float> %140, %93
  %142 = shufflevector <3 x float> %133, <3 x float> undef, <2 x i32> <i32 2, i32 2>
  %143 = fmul fast <2 x float> %142, %95
  %144 = fadd fast <2 x float> %141, %143
  %145 = shufflevector <2 x float> %144, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %146 = shufflevector <3 x float> %139, <3 x float> %145, <3 x i32> <i32 0, i32 3, i32 4>
  %147 = fneg fast <3 x float> %146
  %148 = fsub fast <3 x float> %147, %146
  %149 = fmul fast <3 x float> %148, splat (float 5.000000e-01)
  %150 = fdiv fast <3 x float> %149, %106
  %151 = fadd fast <3 x float> %150, splat (float 5.000000e-01)
  %152 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %151, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %153 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %147, <3 x float> %146, <3 x float> %152) #4
  %154 = fmul fast <3 x float> %152, %106
  %155 = fsub fast <3 x float> splat (float 1.000000e+00), %152
  %156 = fmul fast <3 x float> %154, %155
  %157 = fsub fast <3 x float> %156, %153
  %158 = tail call fast float @air.dot.v3f32(<3 x float> %157, <3 x float> %72) #4
  %159 = fmul fast float %158, 5.000000e-01
  %160 = fdiv fast float %159, %104
  %161 = fadd fast float %160, 5.000000e-01
  %162 = tail call fast float @air.fast_clamp.f32(float %161, float 0.000000e+00, float 1.000000e+00) #4
  %163 = tail call fast float @air.mix.f32(float %158, float 0.000000e+00, float %162) #4
  %164 = fmul fast float %162, %104
  %165 = fsub fast float 1.000000e+00, %162
  %166 = fmul fast float %164, %165
  %167 = fsub fast float %163, %166
  %168 = insertelement <3 x float> poison, float %167, i64 0
  %169 = shufflevector <3 x float> %168, <3 x float> poison, <3 x i32> zeroinitializer
  %170 = fmul fast <3 x float> %109, %169
  %171 = fsub fast <3 x float> %157, %170
  %172 = tail call fast float @air.dot.v3f32(<3 x float> %171, <3 x float> %77) #4
  %173 = fmul fast float %172, 5.000000e-01
  %174 = fdiv fast float %173, %104
  %175 = fadd fast float %174, 5.000000e-01
  %176 = tail call fast float @air.fast_clamp.f32(float %175, float 0.000000e+00, float 1.000000e+00) #4
  %177 = tail call fast float @air.mix.f32(float %172, float 0.000000e+00, float %176) #4
  %178 = fmul fast float %176, %104
  %179 = fsub fast float 1.000000e+00, %176
  %180 = fmul fast float %178, %179
  %181 = fsub fast float %177, %180
  %182 = insertelement <3 x float> poison, float %181, i64 0
  %183 = shufflevector <3 x float> %182, <3 x float> poison, <3 x i32> zeroinitializer
  %184 = fmul fast <3 x float> %110, %183
  %185 = fsub fast <3 x float> %171, %108
  %186 = fadd fast <3 x float> %185, %184
  %187 = add nuw nsw i32 %113, 1
  %188 = icmp eq i32 %187, 7
  br i1 %188, label %189, label %111, !llvm.loop !37

189:                                              ; preds = %111
  %190 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 18
  %191 = load float, ptr addrspace(2) %190, align 8, !tbaa !39, !alias.scope !23
  %192 = tail call fast float @air.fast_clamp.f32(float %191, float 1.000000e-01, float 1.000000e+01) #4
  %193 = fmul fast float %192, %132
  %194 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 19
  %195 = load float, ptr addrspace(2) %194, align 4, !tbaa !40, !alias.scope !23
  %196 = tail call fast float @air.fast_clamp.f32(float %195, float -2.000000e+00, float 2.000000e+00) #4
  %197 = fadd fast float %196, %193
  %198 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 17
  %199 = load float, ptr addrspace(2) %198, align 4, !tbaa !41, !alias.scope !23
  %200 = tail call fast float @air.fast_clamp.f32(float %199, float 0.000000e+00, float 1.000000e+00) #4
  %201 = tail call fast float @air.mix.f32(float %119, float %197, float %200) #4
  %202 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %203 = load float, ptr addrspace(2) %202, align 8, !tbaa !42, !alias.scope !23
  %204 = tail call fast float @air.fast_fmax.f32(float 1.000000e-03, float %203) #4
  %205 = fmul fast float %201, f0xBFBCFF8B
  %206 = fmul fast float %205, %204
  %207 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %208 = load float, ptr addrspace(2) %207, align 8, !tbaa !43, !alias.scope !23
  %209 = fadd fast float %208, f0x3F666666
  %210 = fadd fast float %209, %206
  %211 = tail call fast float @air.fast_fract.f32(float %210) #4
  %212 = fmul fast float %201, 1.000000e+01
  %213 = tail call fast float @air.fast_cos.f32(float %212) #4
  %214 = fmul fast float %213, 4.100000e-01
  %215 = fadd fast float %214, 4.100000e-01
  %216 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %217 = load float, ptr addrspace(2) %216, align 4, !tbaa !44, !alias.scope !23
  %218 = fmul fast float %215, %217
  %219 = tail call fast float @air.fast_clamp.f32(float %218, float 0.000000e+00, float 1.000000e+00) #4
  %220 = fmul fast float %201, 8.000000e+00
  %221 = tail call fast float @air.fast_cos.f32(float %220) #4
  %222 = fmul fast float %221, 4.825000e-01
  %223 = fsub fast float 5.175000e-01, %222
  %224 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 14
  %225 = load float, ptr addrspace(2) %224, align 8, !tbaa !45, !alias.scope !23
  %226 = fmul fast float %223, %225
  %227 = insertelement <3 x float> undef, float %211, i64 0
  %228 = shufflevector <3 x float> %227, <3 x float> poison, <3 x i32> zeroinitializer
  %229 = fadd fast <3 x float> %228, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %230 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %229, i32 0) #5
  %231 = fmul fast <3 x float> %230, splat (float 6.000000e+00)
  %232 = fadd fast <3 x float> %231, splat (float -3.000000e+00)
  %233 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %232) #4
  %234 = insertelement <3 x float> undef, float %226, i64 0
  %235 = shufflevector <3 x float> %234, <3 x float> poison, <3 x i32> zeroinitializer
  %236 = fadd fast <3 x float> %233, splat (float -1.000000e+00)
  %237 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %236, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %238 = insertelement <3 x float> undef, float %219, i64 0
  %239 = shufflevector <3 x float> %238, <3 x float> poison, <3 x i32> zeroinitializer
  %240 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %237, <3 x float> %239) #4
  %241 = fmul fast <3 x float> %240, %235
  %242 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 15
  %243 = load float, ptr addrspace(2) %242, align 4, !tbaa !46, !alias.scope !23
  %244 = tail call fast float @air.fast_fmax.f32(float f0x38D1B717, float %243) #4
  %245 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %241, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %246 = insertelement <3 x float> poison, float %244, i64 0
  %247 = fdiv fast <3 x float> <float 1.000000e+00, float poison, float poison>, %246
  %248 = shufflevector <3 x float> %247, <3 x float> poison, <3 x i32> zeroinitializer
  %249 = tail call fast <3 x float> @air.fast_pow.v3f32(<3 x float> %245, <3 x float> %248) #4
  %250 = fmul fast <3 x float> %249, splat (float 2.000000e+00)
  %251 = fsub fast <3 x float> splat (float 3.000000e+00), %250
  %252 = fmul fast <3 x float> %249, splat (float 3.600000e-01)
  %253 = fmul fast <3 x float> %252, %251
  %254 = fadd fast <3 x float> %253, splat (float 6.400000e-01)
  %255 = fmul fast <3 x float> %254, %249
  %256 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 16
  %257 = load float, ptr addrspace(2) %256, align 8, !tbaa !47, !alias.scope !23
  %258 = tail call fast float @air.fast_clamp.f32(float %257, float 0.000000e+00, float 1.000000e+00) #4
  %259 = insertelement <3 x float> poison, float %258, i64 0
  %260 = shufflevector <3 x float> %259, <3 x float> poison, <3 x i32> zeroinitializer
  %261 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %249, <3 x float> %255, <3 x float> %260) #4
  %262 = tail call fast float @air.dot.v3f32(<3 x float> %261, <3 x float> splat (float 3.300000e-01)) #4
  %263 = insertelement <3 x float> poison, float %262, i64 0
  %264 = shufflevector <3 x float> %263, <3 x float> poison, <3 x i32> zeroinitializer
  %265 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %261, <3 x float> %264, <3 x float> splat (float -3.200000e-01)) #4
  %266 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %267 = load float, ptr addrspace(2) %266, align 4, !tbaa !48, !alias.scope !23
  %268 = tail call fast float @air.fast_clamp.f32(float %267, float 0.000000e+00, float 1.000000e+00) #4
  %269 = tail call fast float @air.dot.v3f32(<3 x float> %265, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %270 = insertelement <3 x float> poison, float %269, i64 0
  %271 = shufflevector <3 x float> %270, <3 x float> poison, <3 x i32> zeroinitializer
  %272 = fmul fast float %268, 5.500000e-01
  %273 = insertelement <3 x float> poison, float %272, i64 0
  %274 = shufflevector <3 x float> %273, <3 x float> poison, <3 x i32> zeroinitializer
  %275 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %265, <3 x float> %271, <3 x float> %274) #4
  %276 = fmul fast float %268, 6.500000e-01
  %277 = fsub fast float 1.000000e+00, %276
  %278 = insertelement <3 x float> poison, float %277, i64 0
  %279 = shufflevector <3 x float> %278, <3 x float> poison, <3 x i32> zeroinitializer
  %280 = fmul fast <3 x float> %279, %275
  %281 = getelementptr inbounds %struct.SoftBlobUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %282 = load float, ptr addrspace(2) %281, align 8, !tbaa !49, !alias.scope !23
  %283 = tail call fast float @air.fast_clamp.f32(float %282, float 0.000000e+00, float 3.000000e+00) #4
  %284 = fadd fast <3 x float> %280, splat (float -5.000000e-01)
  %285 = insertelement <3 x float> poison, float %283, i64 0
  %286 = shufflevector <3 x float> %285, <3 x float> poison, <3 x i32> zeroinitializer
  %287 = fmul fast <3 x float> %286, %284
  %288 = fadd fast <3 x float> %287, splat (float 5.000000e-01)
  %289 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %288, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %290 = shufflevector <3 x float> %289, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %291 = insertelement <4 x float> %290, float 1.000000e+00, i64 3
  ret <4 x float> %291
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_pow.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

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
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @sbl_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 88, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 88, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SoftBlobUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"speed", i32 20, i32 4, i32 0, !"float", !"zoom", i32 24, i32 4, i32 0, !"float", !"contrast", i32 28, i32 4, i32 0, !"float", !"darkness", i32 32, i32 4, i32 0, !"float", !"hueShift", i32 36, i32 4, i32 0, !"float", !"fractalScale", i32 40, i32 4, i32 0, !"float", !"foldSmoothness", i32 44, i32 4, i32 0, !"float", !"foldOffset", i32 48, i32 4, i32 0, !"float", !"torusRadius", i32 52, i32 4, i32 0, !"float", !"torusTube", i32 56, i32 4, i32 0, !"float", !"paletteFreq", i32 60, i32 4, i32 0, !"float", !"paletteSat", i32 64, i32 4, i32 0, !"float", !"paletteVal", i32 68, i32 4, i32 0, !"float", !"gamma", i32 72, i32 4, i32 0, !"float", !"curve", i32 76, i32 4, i32 0, !"float", !"paletteSourceMix", i32 80, i32 4, i32 0, !"float", !"shapeCdGain", i32 84, i32 4, i32 0, !"float", !"shapeCdBias"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(sbl_fragment)"}
!26 = !{!27, !28, i64 20}
!27 = !{!"_ZTS16SoftBlobUniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40, !28, i64 44, !28, i64 48, !28, i64 52, !28, i64 56, !28, i64 60, !28, i64 64, !28, i64 68, !28, i64 72, !28, i64 76, !28, i64 80, !28, i64 84}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 0}
!32 = !{!27, !28, i64 36}
!33 = !{!27, !28, i64 40}
!34 = !{!27, !28, i64 44}
!35 = !{!27, !28, i64 48}
!36 = !{!27, !28, i64 52}
!37 = distinct !{!37, !38}
!38 = !{!"llvm.loop.mustprogress"}
!39 = !{!27, !28, i64 80}
!40 = !{!27, !28, i64 84}
!41 = !{!27, !28, i64 76}
!42 = !{!27, !28, i64 56}
!43 = !{!27, !28, i64 32}
!44 = !{!27, !28, i64 60}
!45 = !{!27, !28, i64 64}
!46 = !{!27, !28, i64 68}
!47 = !{!27, !28, i64 72}
!48 = !{!27, !28, i64 28}
!49 = !{!27, !28, i64 24}
