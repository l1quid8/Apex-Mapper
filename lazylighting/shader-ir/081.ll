; ModuleID = 'air/081.bc'
source_filename = "ce_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.ColorExplosionUniforms = type { float, float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x float> @ce_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #3
  %7 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %8 = fadd fast <2 x float> %7, splat (float -1.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !29, !alias.scope !26
  %16 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %17 = load float, ptr addrspace(2) %16, align 4, !tbaa !32, !alias.scope !26
  %18 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %19 = load float, ptr addrspace(2) %18, align 8, !tbaa !33, !alias.scope !26
  %20 = fmul fast float %19, f0x40C90FDB
  %21 = fmul fast float %15, 2.500000e-02
  %22 = fadd fast float %20, %21
  %23 = tail call fast float @air.fast_sin.f32(float %22) #3
  %24 = tail call fast float @air.fast_cos.f32(float %22) #3
  %25 = fmul fast float %24, %13
  %26 = extractelement <2 x float> %8, i64 1
  %27 = fmul fast float %23, %26
  %28 = fsub fast float %25, %27
  %29 = insertelement <2 x float> undef, float %28, i64 0
  %30 = fmul fast float %23, %13
  %31 = fmul fast float %24, %26
  %32 = fadd fast float %31, %30
  %33 = insertelement <2 x float> %29, float %32, i64 1
  %34 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %35 = load float, ptr addrspace(2) %34, align 4, !tbaa !34, !alias.scope !26
  %36 = tail call fast float @air.fast_fmax.f32(float 5.000000e-02, float %35) #3
  %37 = insertelement <2 x float> poison, float %36, i64 0
  %38 = shufflevector <2 x float> %37, <2 x float> poison, <2 x i32> zeroinitializer
  %39 = fdiv fast <2 x float> %33, %38
  %40 = tail call fast float @air.dot.v2f32(<2 x float> %39, <2 x float> %39) #3
  %41 = tail call fast float @air.fast_sqrt.f32(float %40) #3
  %42 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %43 = load float, ptr addrspace(2) %42, align 4, !tbaa !35, !alias.scope !26
  %44 = tail call fast float @air.fast_clamp.f32(float %43, float 1.000000e+00, float 8.000000e+00) #3
  %45 = tail call i32 @air.convert.s.i32.f.f32(float %44) #3
  %46 = icmp sgt i32 %45, 0
  br i1 %46, label %47, label %148

47:                                               ; preds = %3
  %48 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %49 = load float, ptr addrspace(2) %48, align 8, !tbaa !36, !alias.scope !26
  %50 = tail call fast float @air.fast_fmax.f32(float 2.000000e+00, float %49) #3
  %51 = extractelement <2 x float> %39, i64 1
  %52 = extractelement <2 x float> %39, i64 0
  %53 = tail call fast float @air.fast_atan2.f32(float %51, float %52) #3
  %54 = fcmp fast olt float %53, 0.000000e+00
  %55 = fadd fast float %53, f0x40C90FDB
  %56 = select fast i1 %54, float %55, float %53
  %57 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %58 = load float, ptr addrspace(2) %57, align 4, !tbaa !37, !alias.scope !26
  %59 = tail call fast float @air.fast_fmax.f32(float 2.000000e+00, float %58) #3
  %60 = tail call fast float @air.fast_fmax.f32(float 2.000000e+00, float %59) #3
  %61 = fdiv fast float f0x40C90FDB, %60
  %62 = fmul fast float %61, 5.000000e-01
  %63 = fdiv fast float %56, %61
  %64 = tail call fast float @air.fast_floor.f32(float %63) #3
  %65 = fmul fast float %64, %61
  %66 = fadd fast float %62, %65
  %67 = fsub fast float %56, %66
  %68 = tail call fast float @air.fast_fabs.f32(float %67) #3
  %69 = fsub fast float %68, %62
  %70 = fdiv fast float f0x40490FDB, %60
  %71 = fadd fast float %69, %70
  %72 = fneg fast float %71
  %73 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %74 = load float, ptr addrspace(2) %73, align 8, !tbaa !38, !alias.scope !26
  %75 = tail call fast float @air.fast_clamp.f32(float %74, float 0.000000e+00, float 3.500000e-01) #3
  %76 = fdiv fast float %71, %75
  %77 = fadd fast float %76, 5.000000e-01
  %78 = tail call fast float @air.fast_clamp.f32(float %77, float 0.000000e+00, float 1.000000e+00) #3
  %79 = tail call fast float @air.mix.f32(float %71, float %72, float %78) #3
  %80 = fadd fast float %79, %70
  %81 = fsub fast float 1.000000e+00, %78
  %82 = fneg fast float %78
  %83 = fmul fast float %75, %82
  %84 = fmul fast float %83, %81
  %85 = fadd fast float %80, %84
  %86 = tail call fast float @air.fast_clamp.f32(float %85, float 0.000000e+00, float %70) #3
  %87 = tail call fast float @air.fast_cos.f32(float %86) #3
  %88 = insertelement <2 x float> undef, float %87, i64 0
  %89 = tail call fast float @air.fast_sin.f32(float %86) #3
  %90 = insertelement <2 x float> %88, float %89, i64 1
  %91 = insertelement <2 x float> undef, float %41, i64 0
  %92 = shufflevector <2 x float> %91, <2 x float> poison, <2 x i32> zeroinitializer
  %93 = fmul fast <2 x float> %90, %92
  %94 = fmul fast float %15, 2.100000e-01
  %95 = tail call fast float @air.fast_sin.f32(float %94) #3
  %96 = fmul fast float %95, 1.200000e-01
  %97 = fadd fast float %96, 1.000000e+00
  %98 = insertelement <2 x float> poison, float %97, i64 0
  %99 = shufflevector <2 x float> %98, <2 x float> poison, <2 x i32> zeroinitializer
  %100 = fmul fast <2 x float> %93, %99
  %101 = fmul fast float %15, 1.250000e-02
  %102 = insertelement <2 x float> poison, float %101, i64 0
  %103 = shufflevector <2 x float> %102, <2 x float> poison, <2 x i32> zeroinitializer
  %104 = tail call fast float @air.dot.v2f32(<2 x float> %100, <2 x float> %100) #3
  %105 = tail call fast float @air.fast_sqrt.f32(float %104) #3
  %106 = fneg fast float %105
  %107 = tail call fast float @air.fast_exp.f32(float %106) #3
  %108 = fmul fast float %17, 2.000000e-01
  %109 = add nsw i32 %45, -1
  %110 = tail call i32 @llvm.umin.i32(i32 %109, i32 7) #4
  %111 = fadd fast float %105, %108
  %112 = fmul fast float %107, %50
  br label %113

113:                                              ; preds = %113, %47
  %114 = phi <3 x float> [ zeroinitializer, %47 ], [ %145, %113 ]
  %115 = phi <2 x float> [ %100, %47 ], [ %121, %113 ]
  %116 = phi i32 [ 0, %47 ], [ %146, %113 ]
  %117 = fmul fast <2 x float> %115, splat (float 2.000000e+00)
  %118 = fadd fast <2 x float> %117, %103
  %119 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %118) #3
  %120 = fsub fast <2 x float> %118, %119
  %121 = fadd fast <2 x float> %120, splat (float -5.000000e-01)
  %122 = tail call fast float @air.dot.v2f32(<2 x float> %121, <2 x float> %121) #3
  %123 = tail call fast float @air.fast_sqrt.f32(float %122) #3
  %124 = tail call fast float @air.convert.f.f32.s.i32(i32 %116) #3
  %125 = fmul fast float %124, 4.000000e-01
  %126 = fadd fast float %111, %125
  %127 = fmul fast float %126, f0x40C90FDB
  %128 = insertelement <3 x float> poison, float %127, i64 0
  %129 = shufflevector <3 x float> %128, <3 x float> poison, <3 x i32> zeroinitializer
  %130 = fadd fast <3 x float> %129, <float 0.000000e+00, float 1.000000e+00, float 2.000000e+00>
  %131 = tail call fast <3 x float> @air.fast_cos.v3f32(<3 x float> %130) #3
  %132 = fadd fast <3 x float> %131, splat (float 1.000000e+00)
  %133 = fmul fast <3 x float> %132, splat (float 5.000000e-01)
  %134 = fmul fast float %112, %123
  %135 = fadd fast float %134, %15
  %136 = tail call fast float @air.fast_sin.f32(float %135) #3
  %137 = fmul fast float %136, 1.250000e-01
  %138 = tail call fast float @air.fast_fabs.f32(float %137) #3
  %139 = tail call fast float @air.fast_fmax.f32(float %138, float 5.000000e-03) #3
  %140 = fdiv fast float 1.250000e-02, %139
  %141 = fmul fast float %140, %140
  %142 = insertelement <3 x float> poison, float %141, i64 0
  %143 = shufflevector <3 x float> %142, <3 x float> poison, <3 x i32> zeroinitializer
  %144 = fmul fast <3 x float> %133, %143
  %145 = fadd fast <3 x float> %144, %114
  %146 = add nuw nsw i32 %116, 1
  %147 = icmp eq i32 %116, %110
  br i1 %147, label %148, label %113, !llvm.loop !39

148:                                              ; preds = %113, %3
  %149 = phi <3 x float> [ zeroinitializer, %3 ], [ %145, %113 ]
  %150 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %149, <3 x float> zeroinitializer, <3 x float> splat (float 4.000000e+00)) #3
  %151 = fmul fast float %17, f0x3F490FDB
  %152 = insertelement <3 x float> poison, float %151, i64 0
  %153 = shufflevector <3 x float> %152, <3 x float> poison, <3 x i32> zeroinitializer
  %154 = fadd fast <3 x float> %153, <float 0.000000e+00, float 1.000000e+00, float 2.000000e+00>
  %155 = tail call fast <3 x float> @air.fast_cos.v3f32(<3 x float> %154) #3
  %156 = fadd fast <3 x float> %155, splat (float 1.000000e+00)
  %157 = fmul fast <3 x float> %156, splat (float 5.000000e-01)
  %158 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %159 = load float, ptr addrspace(2) %158, align 4, !tbaa !41, !alias.scope !26
  %160 = fmul fast float %159, 8.000000e-02
  %161 = insertelement <3 x float> poison, float %160, i64 0
  %162 = shufflevector <3 x float> %161, <3 x float> poison, <3 x i32> zeroinitializer
  %163 = fmul fast <3 x float> %157, %157
  %164 = fmul fast <3 x float> %163, %162
  %165 = fmul fast float %41, %41
  %166 = fadd fast float %165, 2.000000e-02
  %167 = tail call fast float @air.fast_fmax.f32(float %166, float 2.000000e-02) #3
  %168 = insertelement <3 x float> poison, float %167, i64 0
  %169 = shufflevector <3 x float> %168, <3 x float> poison, <3 x i32> zeroinitializer
  %170 = fdiv fast <3 x float> %164, %169
  %171 = fadd fast <3 x float> %170, %150
  %172 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %173 = load float, ptr addrspace(2) %172, align 4, !tbaa !42, !alias.scope !26
  %174 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %173) #3
  %175 = insertelement <3 x float> poison, float %174, i64 0
  %176 = shufflevector <3 x float> %175, <3 x float> poison, <3 x i32> zeroinitializer
  %177 = fmul fast <3 x float> %171, %176
  %178 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %177, <3 x float> zeroinitializer) #3
  %179 = fmul fast <3 x float> %178, splat (float 6.000000e-01)
  %180 = fmul fast <3 x float> %178, splat (float 1.506000e+00)
  %181 = fadd fast <3 x float> %180, splat (float 3.000000e-02)
  %182 = fmul fast <3 x float> %181, %179
  %183 = fmul fast <3 x float> %178, splat (float f0x3FBA9FBF)
  %184 = fadd fast <3 x float> %183, splat (float 5.900000e-01)
  %185 = fmul fast <3 x float> %184, %179
  %186 = fadd fast <3 x float> %185, splat (float 1.400000e-01)
  %187 = fdiv fast <3 x float> %182, %186
  %188 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %187, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #3
  %189 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %188, <3 x float> zeroinitializer) #3
  %190 = tail call fast <3 x float> @air.fast_sqrt.v3f32(<3 x float> %189) #3
  %191 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 14
  %192 = load float, ptr addrspace(2) %191, align 4, !tbaa !43, !alias.scope !26
  %193 = tail call fast float @air.fast_clamp.f32(float %192, float 0.000000e+00, float 1.000000e+00) #3
  %194 = tail call fast float @air.dot.v3f32(<3 x float> %190, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #3
  %195 = insertelement <3 x float> poison, float %194, i64 0
  %196 = shufflevector <3 x float> %195, <3 x float> poison, <3 x i32> zeroinitializer
  %197 = fmul fast float %193, 5.500000e-01
  %198 = insertelement <3 x float> poison, float %197, i64 0
  %199 = shufflevector <3 x float> %198, <3 x float> poison, <3 x i32> zeroinitializer
  %200 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %190, <3 x float> %196, <3 x float> %199) #3
  %201 = fmul fast float %193, 6.500000e-01
  %202 = fsub fast float 1.000000e+00, %201
  %203 = insertelement <3 x float> poison, float %202, i64 0
  %204 = shufflevector <3 x float> %203, <3 x float> poison, <3 x i32> zeroinitializer
  %205 = fmul fast <3 x float> %204, %200
  %206 = getelementptr inbounds %struct.ColorExplosionUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %207 = load float, ptr addrspace(2) %206, align 8, !tbaa !44, !alias.scope !26
  %208 = tail call fast float @air.fast_clamp.f32(float %207, float 0.000000e+00, float 3.000000e+00) #3
  %209 = fadd fast <3 x float> %205, splat (float -5.000000e-01)
  %210 = insertelement <3 x float> poison, float %208, i64 0
  %211 = shufflevector <3 x float> %210, <3 x float> poison, <3 x i32> zeroinitializer
  %212 = fmul fast <3 x float> %211, %209
  %213 = fadd fast <3 x float> %212, splat (float 5.000000e-01)
  %214 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %213, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #3
  %215 = extractelement <3 x float> %214, i64 0
  %216 = extractelement <3 x float> %214, i64 1
  %217 = tail call fast float @air.fast_fmax.f32(float %215, float %216) #3
  %218 = extractelement <3 x float> %214, i64 2
  %219 = tail call fast float @air.fast_fmax.f32(float %217, float %218) #3
  %220 = fadd fast float %219, -8.000000e-02
  %221 = fmul fast float %220, f0x402CF915
  %222 = tail call fast float @air.fast_clamp.f32(float %221, float 0.000000e+00, float 1.000000e+00) #3
  %223 = fmul fast float %222, %222
  %224 = fmul fast float %222, 2.000000e+00
  %225 = fsub fast float 3.000000e+00, %224
  %226 = fmul fast float %223, %225
  %227 = tail call fast float @air.fast_pow.f32(float %226, float 1.600000e+00) #3
  %228 = fcmp fast olt float %227, 2.000000e-03
  %229 = shufflevector <3 x float> %214, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %230 = insertelement <4 x float> %229, float %227, i64 3
  %231 = select i1 %228, <4 x float> zeroinitializer, <4 x float> %230
  ret <4 x float> %231
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sqrt.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_cos.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { nounwind willreturn memory(none) }
attributes #4 = { nounwind }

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
!15 = !{ptr @ce_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"ColorExplosionUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"timeFlow", i32 4, i32 4, i32 0, !"float", !"timePalette", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"speed", i32 20, i32 4, i32 0, !"float", !"zoom", i32 24, i32 4, i32 0, !"float", !"rotation", i32 28, i32 4, i32 0, !"float", !"reps", i32 32, i32 4, i32 0, !"float", !"kaleidoSmooth", i32 36, i32 4, i32 0, !"float", !"layers", i32 40, i32 4, i32 0, !"float", !"frequency", i32 44, i32 4, i32 0, !"float", !"intensity", i32 48, i32 4, i32 0, !"float", !"paletteSpeed", i32 52, i32 4, i32 0, !"float", !"glow", i32 56, i32 4, i32 0, !"float", !"contrast", i32 60, i32 4, i32 0, !"float", !"darkness"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(ce_fragment)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS22ColorExplosionUniforms", !31, i64 0, !31, i64 4, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 4}
!33 = !{!30, !31, i64 24}
!34 = !{!30, !31, i64 20}
!35 = !{!30, !31, i64 36}
!36 = !{!30, !31, i64 40}
!37 = !{!30, !31, i64 28}
!38 = !{!30, !31, i64 32}
!39 = distinct !{!39, !40}
!40 = !{!"llvm.loop.mustprogress"}
!41 = !{!30, !31, i64 52}
!42 = !{!30, !31, i64 44}
!43 = !{!30, !31, i64 60}
!44 = !{!30, !31, i64 56}
