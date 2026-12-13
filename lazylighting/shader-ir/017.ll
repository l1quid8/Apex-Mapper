; ModuleID = 'air/017.bc'
source_filename = "amoebaSmooth_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.AmoebaSmooth_Uniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @amoebaSmooth_frag(<4 x float> %0, <2 x float> %1, <2 x float> %2, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = alloca float, align 4
  %6 = alloca float, align 4
  %7 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %8 = load <2 x float>, ptr addrspace(2) %7, align 8, !tbaa !24, !alias.scope !27
  %9 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %8, <2 x float> splat (float 1.000000e+00)) #5
  %10 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 0
  %11 = load float, ptr addrspace(2) %10, align 8, !tbaa !30, !alias.scope !27
  %12 = extractelement <2 x float> %9, i64 0
  %13 = extractelement <2 x float> %9, i64 1
  %14 = extractelement <2 x float> %2, i64 0
  %15 = fmul fast float %12, %14
  %16 = fdiv fast float %15, %13
  %17 = insertelement <2 x float> %2, float %16, i64 0
  %18 = fdiv fast float 2.000000e+00, %13
  %19 = bitcast ptr %5 to ptr
  call void @llvm.lifetime.start.p0(ptr %5)
  store float 0.000000e+00, ptr %5, align 4, !tbaa !33
  %20 = fmul fast <2 x float> %17, splat (float f0x3F36DB6E)
  %21 = call fast fastcc float @_ZL2dfDv2_ffRU11MTLconstantK21AmoebaSmooth_UniformsRf(<2 x float> noundef %20, float noundef %11, ptr addrspace(2) noundef align 8 dereferenceable(64) %3, ptr noundef nonnull align 4 dereferenceable(4) %5) #7
  %22 = load float, ptr %5, align 4, !tbaa !33
  %23 = fmul fast float %22, 1.400000e+00
  %24 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 13
  %25 = load float, ptr addrspace(2) %24, align 4, !tbaa !34, !alias.scope !27
  %26 = tail call fast float @air.fast_clamp.f32(float %25, float 0.000000e+00, float 1.000000e+00) #5
  %27 = fmul fast float %18, 6.000000e+00
  %28 = tail call fast float @air.mix.f32(float %18, float %27, float %26) #5
  %29 = fsub fast float %28, %23
  %30 = fmul fast float %28, 2.000000e+00
  %31 = fdiv fast float %29, %30
  %32 = tail call fast float @air.fast_clamp.f32(float %31, float 0.000000e+00, float 1.000000e+00) #5
  %33 = fmul fast float %32, %32
  %34 = fmul fast float %32, 2.000000e+00
  %35 = fsub fast float 3.000000e+00, %34
  %36 = fmul fast float %33, %35
  %37 = tail call fast float @air.fast_clamp.f32(float %36, float 0.000000e+00, float 1.000000e+00) #5
  %38 = fcmp fast olt float %37, 5.000000e-05
  br i1 %38, label %236, label %39

39:                                               ; preds = %4
  %40 = fmul fast float %21, 1.400000e+00
  %41 = fsub fast float %18, %40
  %42 = fmul fast float %18, 2.000000e+00
  %43 = fdiv fast float %41, %42
  %44 = tail call fast float @air.fast_clamp.f32(float %43, float 0.000000e+00, float 1.000000e+00) #5
  %45 = fmul fast float %44, %44
  %46 = fmul fast float %44, 2.000000e+00
  %47 = fsub fast float 3.000000e+00, %46
  %48 = fmul fast float %45, %47
  %49 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %50 = load float, ptr addrspace(2) %49, align 8, !tbaa !35, !alias.scope !27
  %51 = tail call fast float @air.fast_fract.f32(float %50) #5
  %52 = insertelement <3 x float> undef, float %51, i64 0
  %53 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 3
  %54 = load float, ptr addrspace(2) %53, align 4, !tbaa !36, !alias.scope !27
  %55 = tail call fast float @air.fast_clamp.f32(float %54, float 0.000000e+00, float 2.000000e+00) #5
  %56 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 4
  %57 = load float, ptr addrspace(2) %56, align 8, !tbaa !37, !alias.scope !27
  %58 = tail call fast float @air.fast_clamp.f32(float %57, float 0.000000e+00, float 2.000000e+00) #5
  %59 = shufflevector <3 x float> %52, <3 x float> poison, <3 x i32> zeroinitializer
  %60 = fadd fast <3 x float> %59, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %61 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %60, i32 0) #8
  %62 = fmul fast <3 x float> %61, splat (float 6.000000e+00)
  %63 = fadd fast <3 x float> %62, splat (float -3.000000e+00)
  %64 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %63) #5
  %65 = insertelement <3 x float> undef, float %58, i64 0
  %66 = shufflevector <3 x float> %65, <3 x float> poison, <3 x i32> zeroinitializer
  %67 = fadd fast <3 x float> %64, splat (float -1.000000e+00)
  %68 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %67, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %69 = insertelement <3 x float> undef, float %55, i64 0
  %70 = shufflevector <3 x float> %69, <3 x float> poison, <3 x i32> zeroinitializer
  %71 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %68, <3 x float> %70) #5
  %72 = fmul fast <3 x float> %71, %66
  %73 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 12
  %74 = load float, ptr addrspace(2) %73, align 8, !tbaa !38, !alias.scope !27
  %75 = tail call fast float @air.fast_clamp.f32(float %74, float 0.000000e+00, float 1.000000e+00) #5
  %76 = insertelement <3 x float> poison, float %75, i64 0
  %77 = shufflevector <3 x float> %76, <3 x float> poison, <3 x i32> zeroinitializer
  %78 = insertelement <3 x float> poison, float %48, i64 0
  %79 = shufflevector <3 x float> %78, <3 x float> poison, <3 x i32> zeroinitializer
  %80 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %77, <3 x float> %72, <3 x float> %79) #5
  %81 = fmul fast float %18, 8.000000e+00
  %82 = tail call fast float @air.fast_fmax.f32(float %81, float f0x38D1B717) #5
  %83 = bitcast ptr %6 to ptr
  call void @llvm.lifetime.start.p0(ptr %6)
  %84 = insertelement <2 x float> <float poison, float 0.000000e+00>, float %82, i64 0
  %85 = fadd fast <2 x float> %84, %17
  %86 = fmul fast <2 x float> %85, splat (float f0x3F36DB6E)
  %87 = call fast fastcc float @_ZL2dfDv2_ffRU11MTLconstantK21AmoebaSmooth_UniformsRf(<2 x float> noundef %86, float noundef %11, ptr addrspace(2) noundef align 8 dereferenceable(64) %3, ptr noundef nonnull align 4 dereferenceable(4) %6) #7
  %88 = load float, ptr %6, align 4, !tbaa !33
  %89 = fsub fast <2 x float> %17, %84
  %90 = fmul fast <2 x float> %89, splat (float f0x3F36DB6E)
  %91 = call fast fastcc float @_ZL2dfDv2_ffRU11MTLconstantK21AmoebaSmooth_UniformsRf(<2 x float> noundef %90, float noundef %11, ptr addrspace(2) noundef align 8 dereferenceable(64) %3, ptr noundef nonnull align 4 dereferenceable(4) %6) #7
  %92 = load float, ptr %6, align 4, !tbaa !33
  %93 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %82, i64 1
  %94 = fadd fast <2 x float> %93, %17
  %95 = fmul fast <2 x float> %94, splat (float f0x3F36DB6E)
  %96 = call fast fastcc float @_ZL2dfDv2_ffRU11MTLconstantK21AmoebaSmooth_UniformsRf(<2 x float> noundef %95, float noundef %11, ptr addrspace(2) noundef align 8 dereferenceable(64) %3, ptr noundef nonnull align 4 dereferenceable(4) %6) #7
  %97 = load float, ptr %6, align 4, !tbaa !33
  %98 = fsub fast <2 x float> %17, %93
  %99 = fmul fast <2 x float> %98, splat (float f0x3F36DB6E)
  %100 = call fast fastcc float @_ZL2dfDv2_ffRU11MTLconstantK21AmoebaSmooth_UniformsRf(<2 x float> noundef %99, float noundef %11, ptr addrspace(2) noundef align 8 dereferenceable(64) %3, ptr noundef nonnull align 4 dereferenceable(4) %6) #7
  %101 = load float, ptr %6, align 4, !tbaa !33
  %102 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %3, i64 0, i32 9
  %103 = load float, ptr addrspace(2) %102, align 4, !tbaa !39, !alias.scope !27
  %104 = tail call fast float @air.fast_fmax.f32(float %103, float f0x38D1B717) #5
  %105 = fneg fast float %23
  %106 = fdiv fast float %105, %104
  %107 = tail call fast float @air.fast_clamp.f32(float %106, float 0.000000e+00, float 1.000000e+00) #5
  %108 = fmul fast float %107, %107
  %109 = fmul fast float %107, 2.000000e+00
  %110 = fsub fast float 3.000000e+00, %109
  %111 = fmul fast float %108, %110
  %112 = fmul fast float %111, 2.000000e+00
  %113 = fsub fast float 3.000000e+00, %112
  %114 = fmul fast float %111, %111
  %115 = fmul fast float %114, 1.350000e+00
  %116 = fmul fast float %115, %113
  %117 = fmul fast float %88, -1.400000e+00
  %118 = fdiv fast float %117, %104
  %119 = tail call fast float @air.fast_clamp.f32(float %118, float 0.000000e+00, float 1.000000e+00) #5
  %120 = fmul fast float %119, %119
  %121 = fmul fast float %119, 2.000000e+00
  %122 = fsub fast float 3.000000e+00, %121
  %123 = fmul fast float %120, %122
  %124 = fmul fast float %123, 2.000000e+00
  %125 = fsub fast float 3.000000e+00, %124
  %126 = fmul fast float %123, %123
  %127 = fmul fast float %126, 1.350000e+00
  %128 = fmul fast float %127, %125
  %129 = fmul fast float %92, -1.400000e+00
  %130 = fdiv fast float %129, %104
  %131 = tail call fast float @air.fast_clamp.f32(float %130, float 0.000000e+00, float 1.000000e+00) #5
  %132 = fmul fast float %131, %131
  %133 = fmul fast float %131, 2.000000e+00
  %134 = fsub fast float 3.000000e+00, %133
  %135 = fmul fast float %132, %134
  %136 = fmul fast float %135, 2.000000e+00
  %137 = fsub fast float 3.000000e+00, %136
  %138 = fmul fast float %135, %135
  %139 = fmul fast float %138, 1.350000e+00
  %140 = fmul fast float %139, %137
  %141 = fmul fast float %97, -1.400000e+00
  %142 = fdiv fast float %141, %104
  %143 = tail call fast float @air.fast_clamp.f32(float %142, float 0.000000e+00, float 1.000000e+00) #5
  %144 = fmul fast float %143, %143
  %145 = fmul fast float %143, 2.000000e+00
  %146 = fsub fast float 3.000000e+00, %145
  %147 = fmul fast float %144, %146
  %148 = fmul fast float %147, 2.000000e+00
  %149 = fsub fast float 3.000000e+00, %148
  %150 = fmul fast float %147, %147
  %151 = fmul fast float %150, 1.350000e+00
  %152 = fmul fast float %151, %149
  %153 = fmul fast float %101, -1.400000e+00
  %154 = fdiv fast float %153, %104
  %155 = tail call fast float @air.fast_clamp.f32(float %154, float 0.000000e+00, float 1.000000e+00) #5
  %156 = fmul fast float %155, %155
  %157 = fmul fast float %155, 2.000000e+00
  %158 = fsub fast float 3.000000e+00, %157
  %159 = fmul fast float %156, %158
  %160 = fmul fast float %159, 2.000000e+00
  %161 = fsub fast float 3.000000e+00, %160
  %162 = fmul fast float %159, %159
  %163 = fmul fast float %162, 1.350000e+00
  %164 = fmul fast float %163, %161
  %165 = fmul fast float %82, 2.000000e+00
  %166 = fsub fast float %140, %128
  %167 = fmul fast float %166, 1.000000e+01
  %168 = fdiv fast float %167, %165
  %169 = fsub fast float %164, %152
  %170 = fmul fast float %169, 1.000000e+01
  %171 = fdiv fast float %170, %165
  %172 = insertelement <3 x float> <float poison, float poison, float 1.000000e+00>, float %168, i64 0
  %173 = insertelement <3 x float> %172, float %171, i64 1
  %174 = tail call fast float @air.dot.v3f32(<3 x float> %173, <3 x float> %173) #5
  %175 = tail call fast float @air.fast_rsqrt.f32(float %174) #5
  %176 = insertelement <3 x float> poison, float %175, i64 0
  %177 = shufflevector <3 x float> %176, <3 x float> poison, <3 x i32> zeroinitializer
  %178 = fmul fast <3 x float> %173, %177
  %179 = tail call fast float @air.dot.v3f32(<3 x float> <float -3.500000e-01, float 5.500000e-01, float 7.500000e-01>, <3 x float> <float -3.500000e-01, float 5.500000e-01, float 7.500000e-01>) #5
  %180 = tail call fast float @air.fast_rsqrt.f32(float %179) #5
  %181 = insertelement <3 x float> poison, float %180, i64 0
  %182 = shufflevector <3 x float> %181, <3 x float> poison, <3 x i32> zeroinitializer
  %183 = fmul fast <3 x float> %182, <float -3.500000e-01, float 5.500000e-01, float 7.500000e-01>
  %184 = tail call fast float @air.dot.v3f32(<3 x float> %178, <3 x float> %183) #5
  %185 = tail call fast float @air.fast_fmax.f32(float %184, float 0.000000e+00) #5
  %186 = fadd fast <3 x float> %183, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %187 = tail call fast float @air.dot.v3f32(<3 x float> %186, <3 x float> %186) #5
  %188 = tail call fast float @air.fast_rsqrt.f32(float %187) #5
  %189 = insertelement <3 x float> poison, float %188, i64 0
  %190 = shufflevector <3 x float> %189, <3 x float> poison, <3 x i32> zeroinitializer
  %191 = fmul fast <3 x float> %190, %186
  %192 = tail call fast float @air.dot.v3f32(<3 x float> %178, <3 x float> %191) #5
  %193 = tail call fast float @air.fast_fmax.f32(float %192, float 0.000000e+00) #5
  %194 = tail call fast float @air.fast_pow.f32(float %193, float 2.600000e+01) #5
  %195 = tail call fast float @air.dot.v3f32(<3 x float> %178, <3 x float> <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>) #5
  %196 = tail call fast float @air.fast_fmax.f32(float %195, float 0.000000e+00) #5
  %197 = fsub fast float 1.000000e+00, %196
  %198 = tail call fast float @air.fast_pow.f32(float %197, float 2.000000e+00) #5
  %199 = tail call fast float @air.fast_clamp.f32(float %116, float 0.000000e+00, float 1.000000e+00) #5
  %200 = fmul fast float %199, 8.500000e-01
  %201 = fadd fast float %200, 8.500000e-01
  %202 = fmul fast float %185, 2.000000e+00
  %203 = fadd fast float %202, 1.000000e-01
  %204 = insertelement <3 x float> poison, float %203, i64 0
  %205 = insertelement <3 x float> poison, float %201, i64 0
  %206 = fmul fast <3 x float> %205, %204
  %207 = fmul fast float %194, 2.000000e+00
  %208 = fmul fast float %207, %201
  %209 = insertelement <3 x float> poison, float %208, i64 0
  %210 = shufflevector <3 x float> %209, <3 x float> poison, <3 x i32> zeroinitializer
  %211 = insertelement <3 x float> poison, float %198, i64 0
  %212 = fmul fast <3 x float> %211, <float 7.500000e-01, float poison, float poison>
  %213 = fadd fast <3 x float> %206, %212
  %214 = shufflevector <3 x float> %213, <3 x float> poison, <3 x i32> zeroinitializer
  %215 = fmul fast <3 x float> %214, %72
  %216 = fadd fast <3 x float> %215, %210
  %217 = insertelement <3 x float> poison, float %37, i64 0
  %218 = shufflevector <3 x float> %217, <3 x float> poison, <3 x i32> zeroinitializer
  %219 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %80, <3 x float> %216, <3 x float> %218) #5
  %220 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %219, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %221 = tail call fast <3 x float> @air.fast_pow.v3f32(<3 x float> %220, <3 x float> splat (float f0x3EE8BA2E)) #5
  %222 = fmul fast <3 x float> %221, splat (float 2.000000e+00)
  %223 = fsub fast <3 x float> splat (float 3.000000e+00), %222
  %224 = fmul fast <3 x float> %221, splat (float 4.000000e-01)
  %225 = fmul fast <3 x float> %224, %223
  %226 = fadd fast <3 x float> %225, splat (float 6.000000e-01)
  %227 = fmul fast <3 x float> %226, %221
  %228 = tail call fast float @air.dot.v3f32(<3 x float> %227, <3 x float> splat (float 3.300000e-01)) #5
  %229 = insertelement <3 x float> poison, float %228, i64 0
  %230 = shufflevector <3 x float> %229, <3 x float> poison, <3 x i32> zeroinitializer
  %231 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %227, <3 x float> %230, <3 x float> splat (float -4.000000e-01)) #5
  %232 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %231) #5
  %233 = shufflevector <3 x half> %232, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %234 = fptrunc float %37 to half
  %235 = insertelement <4 x half> %233, half %234, i64 3
  call void @llvm.lifetime.end.p0(ptr %6)
  br label %236

236:                                              ; preds = %39, %4
  %237 = phi <4 x half> [ %235, %39 ], [ zeroinitializer, %4 ]
  call void @llvm.lifetime.end.p0(ptr %5)
  ret <4 x half> %237
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_pow.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: inlinehint mustprogress nofree nosync nounwind memory(argmem: write)
define internal fastcc float @_ZL2dfDv2_ffRU11MTLconstantK21AmoebaSmooth_UniformsRf(<2 x float> noundef %0, float noundef %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) %2, ptr noundef nonnull writeonly align 4 captures(none) dereferenceable(4) %3) unnamed_addr #2 {
  %5 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %6 = load float, ptr addrspace(2) %5, align 4, !tbaa !40
  %7 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 11
  %8 = load float, ptr addrspace(2) %7, align 4, !tbaa !41
  %9 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %10 = load float, ptr addrspace(2) %9, align 8, !tbaa !42
  %11 = tail call fast float @air.fast_clamp.f32(float %10, float 1.000000e+00, float 2.400000e+01) #5
  %12 = tail call i32 @air.convert.s.i32.f.f32(float %11) #5
  %13 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 9
  %14 = load float, ptr addrspace(2) %13, align 4, !tbaa !39
  %15 = tail call fast float @air.fast_fmax.f32(float %14, float f0x38D1B717) #5
  %16 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %17 = load float, ptr addrspace(2) %16, align 8, !tbaa !43
  %18 = tail call fast float @air.fast_fmax.f32(float %17, float f0x38D1B717) #5
  %19 = icmp sgt i32 %12, 0
  br i1 %19, label %20, label %26

20:                                               ; preds = %4
  %21 = getelementptr inbounds %struct.AmoebaSmooth_Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %22 = load float, ptr addrspace(2) %21, align 8, !tbaa !44
  %23 = fadd fast float %22, %1
  %24 = tail call fast float @air.fast_sqrt.f32(float 5.000000e-01) #5
  %25 = fmul fast float %23, %24
  br label %52

26:                                               ; preds = %52, %4
  %27 = phi float [ 1.000000e+06, %4 ], [ %76, %52 ]
  %28 = tail call fast float @air.fast_fmax.f32(float %6, float f0x38D1B717) #5
  %29 = insertelement <2 x float> poison, float %28, i64 0
  %30 = shufflevector <2 x float> %29, <2 x float> poison, <2 x i32> zeroinitializer
  %31 = fmul fast <2 x float> %30, splat (float 5.000000e-01)
  %32 = fadd fast <2 x float> %31, %0
  %33 = fdiv fast <2 x float> %32, %30
  %34 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %33) #5
  %35 = fmul fast <2 x float> %30, %34
  %36 = fsub fast <2 x float> %0, %35
  %37 = tail call fast float @air.dot.v2f32(<2 x float> %36, <2 x float> %36) #5
  %38 = tail call fast float @air.fast_sqrt.f32(float %37) #5
  %39 = tail call fast float @air.fast_fmax.f32(float %8, float 0.000000e+00) #5
  %40 = fsub fast float %38, %39
  store float %27, ptr %3, align 4, !tbaa !33
  %41 = tail call fast float @air.fast_fmin.f32(float 1.000000e+06, float %40) #5
  %42 = fsub fast float %27, %41
  %43 = fmul fast float %42, 5.000000e-01
  %44 = fdiv fast float %43, %18
  %45 = fadd fast float %44, 5.000000e-01
  %46 = tail call fast float @air.fast_clamp.f32(float %45, float 0.000000e+00, float 1.000000e+00) #5
  %47 = tail call fast float @air.mix.f32(float %27, float %41, float %46) #5
  %48 = fmul fast float %46, %18
  %49 = fsub fast float 1.000000e+00, %46
  %50 = fmul fast float %48, %49
  %51 = fsub fast float %47, %50
  ret float %51

52:                                               ; preds = %52, %20
  %53 = phi float [ 1.000000e+06, %20 ], [ %76, %52 ]
  %54 = phi i32 [ 0, %20 ], [ %77, %52 ]
  %55 = tail call fast float @air.convert.f.f32.s.i32(i32 %54) #5
  %56 = fadd fast float %55, %1
  %57 = tail call fast float @air.fast_sin.f32(float %56) #5
  %58 = insertelement <2 x float> undef, float %57, i64 0
  %59 = fmul fast float %55, %55
  %60 = fadd fast float %59, %25
  %61 = tail call fast float @air.fast_sin.f32(float %60) #5
  %62 = insertelement <2 x float> %58, float %61, i64 1
  %63 = fsub fast <2 x float> %0, %62
  %64 = tail call fast float @air.dot.v2f32(<2 x float> %63, <2 x float> %63) #5
  %65 = tail call fast float @air.fast_sqrt.f32(float %64) #5
  %66 = fsub fast float %65, %15
  %67 = fsub fast float %66, %53
  %68 = fmul fast float %67, 5.000000e-01
  %69 = fdiv fast float %68, %18
  %70 = fadd fast float %69, 5.000000e-01
  %71 = tail call fast float @air.fast_clamp.f32(float %70, float 0.000000e+00, float 1.000000e+00) #5
  %72 = tail call fast float @air.mix.f32(float %66, float %53, float %71) #5
  %73 = fmul fast float %71, %18
  %74 = fsub fast float 1.000000e+00, %71
  %75 = fmul fast float %73, %74
  %76 = fsub fast float %72, %75
  %77 = add nuw nsw i32 %54, 1
  %78 = icmp eq i32 %77, %12
  br i1 %78, label %26, label %52, !llvm.loop !45
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #3 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #3 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #4 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #9
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #9
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #9
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #6

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { inlinehint mustprogress nofree nosync nounwind memory(argmem: write) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #7 = { nobuiltin "no-builtins" }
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
!15 = !{ptr @amoebaSmooth_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv", !"air.arg_unused"}
!21 = !{i32 2, !"air.fragment_input", !"generated(3ndcDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"ndc"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"AmoebaSmooth_Uniforms", !"air.arg_name", !"u"}
!23 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"hue", i32 20, i32 4, i32 0, !"float", !"saturation", i32 24, i32 4, i32 0, !"float", !"value", i32 28, i32 4, i32 0, !"float", !"speed", i32 32, i32 4, i32 0, !"float", !"wobble", i32 36, i32 4, i32 0, !"float", !"density", i32 40, i32 4, i32 0, !"float", !"blobCount", i32 44, i32 4, i32 0, !"float", !"blobRadius", i32 48, i32 4, i32 0, !"float", !"smoothK", i32 52, i32 4, i32 0, !"float", !"dotRadius", i32 56, i32 4, i32 0, !"float", !"bgLevel", i32 60, i32 4, i32 0, !"float", !"alphaSoftness"}
!24 = !{!25, !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C++ TBAA"}
!27 = !{!28}
!28 = distinct !{!28, !29, !"air-alias-scope-arg(3)"}
!29 = distinct !{!29, !"air-alias-scopes(amoebaSmooth_frag)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"_ZTS21AmoebaSmooth_Uniforms", !32, i64 0, !25, i64 8, !32, i64 16, !32, i64 20, !32, i64 24, !32, i64 28, !32, i64 32, !32, i64 36, !32, i64 40, !32, i64 44, !32, i64 48, !32, i64 52, !32, i64 56, !32, i64 60}
!32 = !{!"float", !25, i64 0}
!33 = !{!32, !32, i64 0}
!34 = !{!31, !32, i64 60}
!35 = !{!31, !32, i64 16}
!36 = !{!31, !32, i64 20}
!37 = !{!31, !32, i64 24}
!38 = !{!31, !32, i64 56}
!39 = !{!31, !32, i64 44}
!40 = !{!31, !32, i64 36}
!41 = !{!31, !32, i64 52}
!42 = !{!31, !32, i64 40}
!43 = !{!31, !32, i64 48}
!44 = !{!31, !32, i64 32}
!45 = distinct !{!45, !46}
!46 = !{!"llvm.loop.mustprogress"}
