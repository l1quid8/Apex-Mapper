; ModuleID = 'air/158.bc'
source_filename = "plasma_glow_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SimplexUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent nounwind
define <4 x half> @plasma_glow_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(80) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %5 = load float, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !28
  %6 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %7 = load float, ptr addrspace(2) %6, align 4, !tbaa !31, !alias.scope !28
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.001000e+00) #4
  %9 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %10 = load float, ptr addrspace(2) %9, align 8, !tbaa !32, !alias.scope !28
  %11 = tail call fast float @air.fast_clamp.f32(float %10, float 1.000000e+00, float 6.000000e+01) #4
  %12 = tail call i32 @air.convert.s.i32.f.f32(float %11) #4
  %13 = fmul fast float %5, 3.500000e-01
  %14 = tail call fast float @air.fast_sin.f32(float %13) #4
  %15 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %16 = load float, ptr addrspace(2) %15, align 4, !tbaa !33, !alias.scope !28
  %17 = fmul fast float %16, %14
  %18 = fadd fast float %17, 2.000000e+00
  %19 = tail call fast float @air.fast_cos.f32(float %13) #4
  %20 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %21 = load float, ptr addrspace(2) %20, align 8, !tbaa !34, !alias.scope !28
  %22 = fmul fast float %21, %19
  %23 = fadd fast float %22, 1.000000e+00
  %24 = tail call fast float @air.dot.v3f32(<3 x float> <float 0.000000e+00, float 1.000000e+00, float 0.000000e+00>, <3 x float> <float 0.000000e+00, float 1.000000e+00, float 0.000000e+00>) #4
  %25 = tail call fast float @air.fast_rsqrt.f32(float %24) #4
  %26 = insertelement <3 x float> poison, float %25, i64 0
  %27 = shufflevector <3 x float> %26, <3 x float> poison, <3 x i32> zeroinitializer
  %28 = fmul fast <3 x float> %27, <float 0.000000e+00, float 1.000000e+00, float 0.000000e+00>
  %29 = tail call fast float @air.fast_cos.f32(float %23) #4
  %30 = tail call fast float @air.fast_sin.f32(float %23) #4
  %31 = fsub fast float 1.000000e+00, %29
  %32 = extractelement <3 x float> %28, i64 0
  %33 = fmul fast float %32, %31
  %34 = fmul fast float %33, %32
  %35 = fadd fast float %34, %29
  %36 = insertelement <3 x float> undef, float %35, i64 0
  %37 = extractelement <3 x float> %28, i64 1
  %38 = fmul fast float %33, %37
  %39 = extractelement <3 x float> %28, i64 2
  %40 = fmul fast float %39, %30
  %41 = fadd fast float %38, %40
  %42 = insertelement <3 x float> %36, float %41, i64 1
  %43 = fmul fast float %33, %39
  %44 = fmul fast float %37, %30
  %45 = fsub fast float %43, %44
  %46 = insertelement <3 x float> %42, float %45, i64 2
  %47 = fsub fast float %38, %40
  %48 = insertelement <3 x float> undef, float %47, i64 0
  %49 = fmul fast float %37, %31
  %50 = fmul fast float %49, %37
  %51 = fadd fast float %50, %29
  %52 = insertelement <3 x float> %48, float %51, i64 1
  %53 = fmul fast float %49, %39
  %54 = fmul fast float %32, %30
  %55 = fadd fast float %53, %54
  %56 = insertelement <3 x float> %52, float %55, i64 2
  %57 = fadd fast float %43, %44
  %58 = insertelement <3 x float> undef, float %57, i64 0
  %59 = fsub fast float %53, %54
  %60 = insertelement <3 x float> %58, float %59, i64 1
  %61 = fmul fast float %39, %39
  %62 = fmul fast float %61, %31
  %63 = fadd fast float %62, %29
  %64 = insertelement <3 x float> %60, float %63, i64 2
  %65 = tail call fast float @air.dot.v3f32(<3 x float> <float 1.000000e+00, float 0.000000e+00, float 0.000000e+00>, <3 x float> <float 1.000000e+00, float 0.000000e+00, float 0.000000e+00>) #4
  %66 = tail call fast float @air.fast_rsqrt.f32(float %65) #4
  %67 = insertelement <3 x float> poison, float %66, i64 0
  %68 = shufflevector <3 x float> %67, <3 x float> poison, <3 x i32> zeroinitializer
  %69 = fmul fast <3 x float> %68, <float 1.000000e+00, float 0.000000e+00, float 0.000000e+00>
  %70 = tail call fast float @air.fast_cos.f32(float %18) #4
  %71 = tail call fast float @air.fast_sin.f32(float %18) #4
  %72 = fsub fast float 1.000000e+00, %70
  %73 = extractelement <3 x float> %69, i64 0
  %74 = fmul fast float %73, %72
  %75 = fmul fast float %74, %73
  %76 = fadd fast float %75, %70
  %77 = insertelement <3 x float> undef, float %76, i64 0
  %78 = extractelement <3 x float> %69, i64 1
  %79 = fmul fast float %74, %78
  %80 = extractelement <3 x float> %69, i64 2
  %81 = fmul fast float %80, %71
  %82 = fadd fast float %79, %81
  %83 = fmul fast float %74, %80
  %84 = fmul fast float %78, %71
  %85 = fsub fast float %83, %84
  %86 = fsub fast float %79, %81
  %87 = insertelement <3 x float> undef, float %86, i64 0
  %88 = fmul fast float %78, %72
  %89 = fmul fast float %88, %78
  %90 = fadd fast float %89, %70
  %91 = fmul fast float %88, %80
  %92 = fmul fast float %73, %71
  %93 = fadd fast float %91, %92
  %94 = fadd fast float %83, %84
  %95 = insertelement <3 x float> undef, float %94, i64 0
  %96 = fsub fast float %91, %92
  %97 = fmul fast float %80, %80
  %98 = fmul fast float %97, %72
  %99 = fadd fast float %98, %70
  %100 = shufflevector <3 x float> %77, <3 x float> poison, <3 x i32> zeroinitializer
  %101 = fmul fast <3 x float> %100, %46
  %102 = insertelement <3 x float> undef, float %82, i64 0
  %103 = shufflevector <3 x float> %102, <3 x float> poison, <3 x i32> zeroinitializer
  %104 = fmul fast <3 x float> %103, %56
  %105 = fadd fast <3 x float> %101, %104
  %106 = insertelement <3 x float> undef, float %85, i64 0
  %107 = shufflevector <3 x float> %106, <3 x float> poison, <3 x i32> zeroinitializer
  %108 = fmul fast <3 x float> %107, %64
  %109 = fadd fast <3 x float> %105, %108
  %110 = shufflevector <3 x float> %87, <3 x float> poison, <3 x i32> zeroinitializer
  %111 = fmul fast <3 x float> %110, %46
  %112 = insertelement <3 x float> undef, float %90, i64 0
  %113 = shufflevector <3 x float> %112, <3 x float> poison, <3 x i32> zeroinitializer
  %114 = fmul fast <3 x float> %113, %56
  %115 = fadd fast <3 x float> %111, %114
  %116 = insertelement <3 x float> undef, float %93, i64 0
  %117 = shufflevector <3 x float> %116, <3 x float> poison, <3 x i32> zeroinitializer
  %118 = fmul fast <3 x float> %117, %64
  %119 = fadd fast <3 x float> %115, %118
  %120 = shufflevector <3 x float> %95, <3 x float> poison, <3 x i32> zeroinitializer
  %121 = fmul fast <3 x float> %120, %46
  %122 = insertelement <3 x float> undef, float %96, i64 0
  %123 = shufflevector <3 x float> %122, <3 x float> poison, <3 x i32> zeroinitializer
  %124 = fmul fast <3 x float> %123, %56
  %125 = fadd fast <3 x float> %121, %124
  %126 = insertelement <3 x float> undef, float %99, i64 0
  %127 = shufflevector <3 x float> %126, <3 x float> poison, <3 x i32> zeroinitializer
  %128 = fmul fast <3 x float> %127, %64
  %129 = fadd fast <3 x float> %125, %128
  %130 = icmp sgt i32 %12, 0
  br i1 %130, label %131, label %171

131:                                              ; preds = %3
  %132 = extractelement <2 x float> %1, i64 0
  %133 = fmul fast float %132, 1.234000e+02
  %134 = extractelement <2 x float> %1, i64 1
  %135 = fmul fast float %134, 4.567000e+02
  %136 = fadd fast float %133, %135
  %137 = tail call fast float @air.fast_sin.f32(float %136) #4
  %138 = fmul fast float %137, f0x472AEE8C
  %139 = tail call fast float @air.fast_fract.f32(float %138) #4
  %140 = fadd fast float %139, -5.000000e-01
  %141 = fmul fast float %140, 1.500000e-01
  %142 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %143 = load float, ptr addrspace(2) %142, align 4, !tbaa !35, !alias.scope !28
  %144 = tail call fast float @air.fast_fmax.f32(float %143, float 1.000000e-03) #4
  %145 = fmul fast float %132, f0x40C90FDB
  %146 = tail call fast float @air.fast_cos.f32(float %145) #4
  %147 = fmul fast float %134, f0x40490FDB
  %148 = tail call fast float @air.fast_sin.f32(float %147) #4
  %149 = fmul fast float %148, %146
  %150 = insertelement <3 x float> undef, float %149, i64 0
  %151 = tail call fast float @air.fast_sin.f32(float %145) #4
  %152 = fmul fast float %151, %148
  %153 = insertelement <3 x float> %150, float %152, i64 1
  %154 = tail call fast float @air.fast_cos.f32(float %147) #4
  %155 = insertelement <3 x float> %153, float %154, i64 2
  %156 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %157 = load float, ptr addrspace(2) %156, align 4, !tbaa !36, !alias.scope !28
  %158 = tail call fast float @air.fast_fmax.f32(float %157, float 1.000000e-03) #4
  %159 = insertelement <3 x float> poison, float %158, i64 0
  %160 = shufflevector <3 x float> %159, <3 x float> poison, <3 x i32> zeroinitializer
  %161 = fmul fast <3 x float> %160, %155
  %162 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 16
  %163 = load float, ptr addrspace(2) %162, align 8, !tbaa !37, !alias.scope !28
  %164 = insertelement <3 x float> poison, float %163, i64 0
  %165 = shufflevector <3 x float> %164, <3 x float> poison, <3 x i32> zeroinitializer
  %166 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %167 = load float, ptr addrspace(2) %166, align 4, !tbaa !38, !alias.scope !28
  %168 = insertelement <3 x float> poison, float %167, i64 0
  %169 = shufflevector <3 x float> %168, <3 x float> poison, <3 x i32> zeroinitializer
  %170 = fadd fast float %141, 1.000000e+00
  br label %229

171:                                              ; preds = %229, %3
  %172 = phi <3 x float> [ zeroinitializer, %3 ], [ %266, %229 ]
  %173 = extractelement <3 x float> %172, i64 0
  %174 = extractelement <3 x float> %172, i64 1
  %175 = fadd fast float %173, %174
  %176 = tail call fast float @air.dot.v3f32(<3 x float> %172, <3 x float> %172) #4
  %177 = tail call fast float @air.fast_sqrt.f32(float %176) #4
  %178 = tail call fast float @air.fast_fmax.f32(float %177, float f0x3727C5AC) #4
  %179 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 15
  %180 = load float, ptr addrspace(2) %179, align 4, !tbaa !39, !alias.scope !28
  %181 = fadd fast float %175, %180
  %182 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 14
  %183 = load float, ptr addrspace(2) %182, align 8, !tbaa !40, !alias.scope !28
  %184 = fdiv fast float %183, %178
  %185 = fadd fast float %181, %184
  %186 = fmul fast float %185, 1.200000e-01
  %187 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %188 = load float, ptr addrspace(2) %187, align 8, !tbaa !41, !alias.scope !28
  %189 = fadd fast float %186, %188
  %190 = tail call fast float @air.fast_fract.f32(float %189) #4
  %191 = fmul fast float %185, 6.000000e-01
  %192 = fadd fast float %191, 6.000000e-01
  %193 = tail call fast float @air.fast_clamp.f32(float %192, float 0.000000e+00, float 1.000000e+00) #4
  %194 = insertelement <3 x float> poison, float %190, i64 0
  %195 = shufflevector <3 x float> %194, <3 x float> poison, <3 x i32> zeroinitializer
  %196 = fadd fast <3 x float> %195, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %197 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %196, i32 0) #5
  %198 = fmul fast <3 x float> %197, splat (float 6.000000e+00)
  %199 = fadd fast <3 x float> %198, splat (float -3.000000e+00)
  %200 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %199) #4
  %201 = insertelement <3 x float> undef, float %193, i64 0
  %202 = shufflevector <3 x float> %201, <3 x float> poison, <3 x i32> zeroinitializer
  %203 = fadd fast <3 x float> %200, splat (float -1.000000e+00)
  %204 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %203, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %205 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %204, <3 x float> splat (float f0x3F733333)) #4
  %206 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %207 = load float, ptr addrspace(2) %206, align 4, !tbaa !42, !alias.scope !28
  %208 = fmul fast float %207, %185
  %209 = fadd fast float %208, 1.000000e+00
  %210 = insertelement <3 x float> poison, float %209, i64 0
  %211 = shufflevector <3 x float> %210, <3 x float> poison, <3 x i32> zeroinitializer
  %212 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %213 = load float, ptr addrspace(2) %212, align 8, !tbaa !43, !alias.scope !28
  %214 = insertelement <3 x float> poison, float %213, i64 0
  %215 = shufflevector <3 x float> %214, <3 x float> poison, <3 x i32> zeroinitializer
  %216 = fmul fast <3 x float> %202, <float 3.000000e+00, float 2.000000e+00, float 4.000000e+00>
  %217 = fmul fast <3 x float> %216, %205
  %218 = fmul fast <3 x float> %217, %215
  %219 = fmul fast <3 x float> %218, %211
  %220 = tail call fast float @air.dot.v3f32(<3 x float> %219, <3 x float> <float 2.990000e-01, float 5.870000e-01, float 1.140000e-01>) #4
  %221 = fadd fast float %220, -2.500000e-01
  %222 = tail call fast float @air.fast_clamp.f32(float %221, float 0.000000e+00, float 1.000000e+00) #4
  %223 = fmul fast float %222, %222
  %224 = fmul fast float %222, 2.000000e+00
  %225 = fsub fast float 3.000000e+00, %224
  %226 = fmul fast float %223, %225
  %227 = tail call fast float @air.fast_clamp.f32(float %226, float 0.000000e+00, float 1.000000e+00) #4
  %228 = fcmp fast olt float %227, 5.000000e-05
  br i1 %228, label %275, label %270

229:                                              ; preds = %229, %131
  %230 = phi <3 x float> [ %161, %131 ], [ %243, %229 ]
  %231 = phi <3 x float> [ zeroinitializer, %131 ], [ %263, %229 ]
  %232 = phi <3 x float> [ zeroinitializer, %131 ], [ %266, %229 ]
  %233 = phi float [ %144, %131 ], [ %267, %229 ]
  %234 = phi i32 [ 0, %131 ], [ %268, %229 ]
  %235 = tail call fast float @air.convert.f.f32.s.i32(i32 %234) #4
  %236 = shufflevector <3 x float> %230, <3 x float> poison, <3 x i32> zeroinitializer
  %237 = fmul fast <3 x float> %236, %109
  %238 = shufflevector <3 x float> %230, <3 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %239 = fmul fast <3 x float> %238, %119
  %240 = fadd fast <3 x float> %237, %239
  %241 = shufflevector <3 x float> %230, <3 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %242 = fmul fast <3 x float> %241, %129
  %243 = fadd fast <3 x float> %240, %242
  %244 = shufflevector <3 x float> %231, <3 x float> poison, <3 x i32> zeroinitializer
  %245 = fmul fast <3 x float> %244, %109
  %246 = shufflevector <3 x float> %231, <3 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %247 = fmul fast <3 x float> %246, %119
  %248 = fadd fast <3 x float> %245, %247
  %249 = shufflevector <3 x float> %231, <3 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %250 = fmul fast <3 x float> %249, %129
  %251 = fadd fast <3 x float> %248, %250
  %252 = insertelement <3 x float> poison, float %233, i64 0
  %253 = shufflevector <3 x float> %252, <3 x float> poison, <3 x i32> zeroinitializer
  %254 = fmul fast <3 x float> %253, %243
  %255 = fadd fast float %170, %235
  %256 = insertelement <3 x float> poison, float %255, i64 0
  %257 = shufflevector <3 x float> %256, <3 x float> poison, <3 x i32> zeroinitializer
  %258 = fadd fast <3 x float> %251, %165
  %259 = fadd fast <3 x float> %258, %254
  %260 = fadd fast <3 x float> %259, %257
  %261 = tail call fast <3 x float> @air.fast_sin.v3f32(<3 x float> %260) #4
  %262 = fmul fast <3 x float> %261, %169
  %263 = fadd fast <3 x float> %262, %251
  %264 = tail call fast <3 x float> @air.fast_cos.v3f32(<3 x float> %260) #4
  %265 = fdiv fast <3 x float> %264, %253
  %266 = fadd fast <3 x float> %265, %232
  %267 = fmul fast float %233, %8
  %268 = add nuw nsw i32 %234, 1
  %269 = icmp eq i32 %268, %12
  br i1 %269, label %171, label %229, !llvm.loop !44

270:                                              ; preds = %171
  %271 = fptrunc float %227 to half
  %272 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %219) #4
  %273 = shufflevector <3 x half> %272, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %274 = insertelement <4 x half> %273, half %271, i64 3
  br label %275

275:                                              ; preds = %270, %171
  %276 = phi <4 x half> [ %274, %270 ], [ zeroinitializer, %171 ]
  ret <4 x half> %276
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_cos.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sin.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

attributes #0 = { convergent nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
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
!15 = !{ptr @plasma_glow_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 80, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 80, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"PlasmaUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"timeSpeed", i32 20, i32 4, i32 0, !"float", !"rotXSpeed", i32 24, i32 4, i32 0, !"float", !"rotYSpeed", i32 28, i32 4, i32 0, !"float", !"zoom", i32 32, i32 4, i32 0, !"float", !"iterations", i32 36, i32 4, i32 0, !"float", !"scale", i32 40, i32 4, i32 0, !"float", !"frequency", i32 44, i32 4, i32 0, !"float", !"complexity", i32 48, i32 4, i32 0, !"float", !"hueShift", i32 52, i32 4, i32 0, !"float", !"colorBoost", i32 56, i32 4, i32 0, !"float", !"brightness", i32 60, i32 4, i32 0, !"float", !"scaleGrowth", i32 64, i32 4, i32 0, !"float", !"spark", i32 68, i32 4, i32 0, !"float", !"coreBias", i32 72, i32 4, i32 0, !"float", !"freqPhase"}
!23 = !{!24, !25, i64 0}
!24 = !{!"_ZTS14PlasmaUniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36, !25, i64 40, !25, i64 44, !25, i64 48, !25, i64 52, !25, i64 56, !25, i64 60, !25, i64 64, !25, i64 68, !25, i64 72}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(plasma_glow_frag)"}
!31 = !{!24, !25, i64 60}
!32 = !{!24, !25, i64 32}
!33 = !{!24, !25, i64 20}
!34 = !{!24, !25, i64 24}
!35 = !{!24, !25, i64 36}
!36 = !{!24, !25, i64 28}
!37 = !{!24, !25, i64 72}
!38 = !{!24, !25, i64 44}
!39 = !{!24, !25, i64 68}
!40 = !{!24, !25, i64 64}
!41 = !{!24, !25, i64 48}
!42 = !{!24, !25, i64 52}
!43 = !{!24, !25, i64 56}
!44 = distinct !{!44, !45}
!45 = !{!"llvm.loop.mustprogress"}
