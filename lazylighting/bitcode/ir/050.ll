; ModuleID = 'air/050.bc'
source_filename = "pl_constellation_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_constellation_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = alloca [9 x <2 x float>], align 8
  %11 = alloca [9 x float], align 4
  %12 = alloca [9 x float], align 4
  %13 = alloca [12 x <2 x i32>], align 8
  %14 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #10
  %15 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %14, 0
  %16 = fcmp fast olt float %15, 4.000000e-03
  br i1 %16, label %284, label %17

17:                                               ; preds = %9
  %18 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %19 = load <4 x float>, ptr addrspace(2) %18, align 16, !alias.scope !31, !noalias !34
  %20 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %21 = load <4 x float>, ptr addrspace(2) %20, align 16, !alias.scope !31, !noalias !34
  %22 = extractelement <4 x float> %21, i64 1
  %23 = extractelement <4 x float> %21, i64 2
  %24 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %25 = load <4 x float>, ptr addrspace(2) %24, align 16, !alias.scope !31, !noalias !34
  %26 = extractelement <4 x float> %25, i64 1
  %27 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %7, i32 0) #11, !alias.scope !34, !noalias !31
  %28 = tail call fast float @air.convert.f.f32.u.i32(i32 %27) #6
  %29 = insertelement <2 x float> undef, float %28, i64 0
  %30 = tail call i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none) %7, i32 0) #11, !alias.scope !34, !noalias !31
  %31 = tail call fast float @air.convert.f.f32.u.i32(i32 %30) #6
  %32 = insertelement <2 x float> %29, float %31, i64 1
  %33 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 3
  %34 = load <4 x float>, ptr addrspace(2) %33, align 16, !alias.scope !31, !noalias !34
  %35 = shufflevector <4 x float> %34, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %36 = shufflevector <4 x float> %34, <4 x float> undef, <2 x i32> <i32 3, i32 3>
  %37 = fmul fast <2 x float> %35, %36
  %38 = fdiv fast <2 x float> %1, %37
  %39 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %38) #6
  %40 = bitcast ptr %10 to ptr
  call void @llvm.lifetime.start.p0(ptr %10)
  %41 = bitcast ptr %11 to ptr
  call void @llvm.lifetime.start.p0(ptr %11)
  %42 = bitcast ptr %12 to ptr
  call void @llvm.lifetime.start.p0(ptr %12)
  %43 = fadd fast <2 x float> %32, splat (float -1.000000e+00)
  %44 = fadd fast float %22, -9.800000e-01
  br label %45

45:                                               ; preds = %78, %17
  %46 = phi i32 [ -1, %17 ], [ %79, %78 ]
  %47 = mul nsw i32 %46, 3
  %48 = add nsw i32 %47, 3
  %49 = tail call fast float @air.convert.f.f32.s.i32(i32 %46) #6
  br label %81

50:                                               ; preds = %78
  %51 = extractelement <4 x float> %19, i64 0
  %52 = extractelement <4 x float> %21, i64 3
  %53 = extractelement <4 x float> %25, i64 0
  %54 = extractelement <4 x float> %25, i64 2
  %55 = shufflevector <4 x float> %25, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %56 = fadd fast <3 x float> %55, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %57 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %56, i32 0) #12
  %58 = fmul fast <3 x float> %57, splat (float 6.000000e+00)
  %59 = fadd fast <3 x float> %58, splat (float -3.000000e+00)
  %60 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %59) #6
  %61 = fadd fast <3 x float> %60, splat (float -1.000000e+00)
  %62 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %61, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %63 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %62, <3 x float> splat (float 3.500000e-01)) #6
  %64 = fadd fast float %54, 5.000000e-02
  %65 = insertelement <3 x float> poison, float %64, i64 0
  %66 = shufflevector <3 x float> %65, <3 x float> poison, <3 x i32> zeroinitializer
  %67 = fadd fast <3 x float> %66, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %68 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %67, i32 0) #12
  %69 = fmul fast <3 x float> %68, splat (float 6.000000e+00)
  %70 = fadd fast <3 x float> %69, splat (float -3.000000e+00)
  %71 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %70) #6
  %72 = fadd fast <3 x float> %71, splat (float -1.000000e+00)
  %73 = extractelement <2 x float> %38, i64 0
  %74 = tail call fast float @air.fwidth.f32(float %73) #13
  %75 = fmul fast float %52, 6.000000e+00
  %76 = fadd fast float %75, 2.000000e+00
  %77 = fmul fast float %76, %51
  br label %140

78:                                               ; preds = %113
  %79 = add nsw i32 %46, 1
  %80 = icmp eq i32 %79, 2
  br i1 %80, label %50, label %45, !llvm.loop !36

81:                                               ; preds = %113, %45
  %82 = phi i32 [ -1, %45 ], [ %83, %113 ]
  %83 = add nsw i32 %82, 1
  %84 = add nuw nsw i32 %48, %83
  %85 = tail call fast float @air.convert.f.f32.s.i32(i32 %82) #6
  %86 = insertelement <2 x float> undef, float %85, i64 0
  %87 = insertelement <2 x float> %86, float %49, i64 1
  %88 = fadd fast <2 x float> %87, %39
  %89 = fcmp fast oge <2 x float> %88, zeroinitializer
  %90 = tail call i1 @air.all.v2i1(<2 x i1> %89) #6
  br i1 %90, label %91, label %94

91:                                               ; preds = %81
  %92 = fcmp fast olt <2 x float> %88, %32
  %93 = tail call i1 @air.all.v2i1(<2 x i1> %92) #6
  br label %94

94:                                               ; preds = %91, %81
  %95 = phi i1 [ false, %81 ], [ %93, %91 ]
  %96 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %88, <2 x float> zeroinitializer, <2 x float> %43) #6
  %97 = tail call <2 x i32> @air.convert.u.v2i32.f.v2f32(<2 x float> %96) #6
  %98 = tail call { <4 x float>, i8 } @air.read_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, <2 x i32> %97, i32 0, i32 0) #11, !alias.scope !34, !noalias !31
  %99 = extractvalue { <4 x float>, i8 } %98, 0
  %100 = shufflevector <4 x float> %99, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %101 = fadd fast <2 x float> %100, %88
  %102 = sext i32 %84 to i64
  %103 = getelementptr inbounds [9 x <2 x float>], ptr %10, i64 0, i64 %102
  store <2 x float> %101, ptr %103, align 8, !tbaa !38
  br i1 %95, label %104, label %113

104:                                              ; preds = %94
  %105 = extractelement <4 x float> %99, i64 2
  %106 = fadd fast float %44, %105
  %107 = fmul fast float %106, f0x41C8000D
  %108 = tail call fast float @air.fast_clamp.f32(float %107, float 0.000000e+00, float 1.000000e+00) #6
  %109 = fmul fast float %108, %108
  %110 = fmul fast float %108, 2.000000e+00
  %111 = fsub fast float 3.000000e+00, %110
  %112 = fmul fast float %109, %111
  br label %113

113:                                              ; preds = %104, %94
  %114 = phi fast float [ %112, %104 ], [ 0.000000e+00, %94 ]
  %115 = getelementptr inbounds [9 x float], ptr %11, i64 0, i64 %102
  store float %114, ptr %115, align 4, !tbaa !41
  %116 = extractelement <4 x float> %99, i64 3
  %117 = getelementptr inbounds [9 x float], ptr %12, i64 0, i64 %102
  store float %116, ptr %117, align 4, !tbaa !41
  %118 = icmp eq i32 %83, 2
  br i1 %118, label %78, label %81, !llvm.loop !43

119:                                              ; preds = %140
  %120 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %72, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %121 = tail call fast float @air.fast_fmax.f32(float %74, float f0x38D1B717) #6
  %122 = bitcast ptr %13 to ptr
  call void @llvm.lifetime.start.p0(ptr %13)
  %123 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 0
  store <2 x i32> <i32 4, i32 0>, ptr %123, align 8
  %124 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 1
  store <2 x i32> <i32 4, i32 1>, ptr %124, align 8
  %125 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 2
  store <2 x i32> <i32 4, i32 2>, ptr %125, align 8
  %126 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 3
  store <2 x i32> <i32 4, i32 3>, ptr %126, align 8
  %127 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 4
  store <2 x i32> <i32 4, i32 5>, ptr %127, align 8
  %128 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 5
  store <2 x i32> <i32 4, i32 6>, ptr %128, align 8
  %129 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 6
  store <2 x i32> <i32 4, i32 7>, ptr %129, align 8
  %130 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 7
  store <2 x i32> <i32 4, i32 8>, ptr %130, align 8
  %131 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 8
  store <2 x i32> <i32 1, i32 3>, ptr %131, align 8
  %132 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 9
  store <2 x i32> <i32 1, i32 5>, ptr %132, align 8
  %133 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 10
  store <2 x i32> <i32 7, i32 3>, ptr %133, align 8
  %134 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 11
  store <2 x i32> <i32 7, i32 5>, ptr %134, align 8
  %135 = fmul fast float %23, 8.000000e-01
  %136 = fadd fast float %135, 3.000000e-01
  %137 = fmul fast float %121, 5.000000e-01
  %138 = fmul fast float %51, -3.500000e-01
  %139 = fmul fast float %26, 1.200000e+00
  br label %197

140:                                              ; preds = %140, %50
  %141 = phi <3 x float> [ zeroinitializer, %50 ], [ %179, %140 ]
  %142 = phi i32 [ 0, %50 ], [ %180, %140 ]
  %143 = zext i32 %142 to i64
  %144 = getelementptr inbounds [9 x <2 x float>], ptr %10, i64 0, i64 %143
  %145 = load <2 x float>, ptr %144, align 8, !tbaa !38
  %146 = fsub fast <2 x float> %38, %145
  %147 = tail call fast float @air.dot.v2f32(<2 x float> %146, <2 x float> %146) #6
  %148 = tail call fast float @air.fast_sqrt.f32(float %147) #6
  %149 = getelementptr inbounds [9 x float], ptr %12, i64 0, i64 %143
  %150 = load float, ptr %149, align 4, !tbaa !41
  %151 = fadd fast float %150, 5.000000e-01
  %152 = fmul fast float %77, %151
  %153 = fmul fast float %150, 5.000000e+01
  %154 = fadd fast float %152, %153
  %155 = tail call fast float @air.fast_sin.f32(float %154) #6
  %156 = fmul fast float %155, 4.000000e-01
  %157 = fadd fast float %156, 6.000000e-01
  %158 = getelementptr inbounds [9 x float], ptr %11, i64 0, i64 %143
  %159 = load float, ptr %158, align 4, !tbaa !41
  %160 = insertelement <3 x float> poison, float %159, i64 0
  %161 = shufflevector <3 x float> %160, <3 x float> poison, <3 x i32> zeroinitializer
  %162 = fmul fast <3 x float> %161, %63
  %163 = insertelement <3 x float> poison, float %157, i64 0
  %164 = shufflevector <3 x float> %163, <3 x float> poison, <3 x i32> zeroinitializer
  %165 = fmul fast <3 x float> %162, %164
  %166 = fmul fast float %148, %148
  %167 = fmul fast float %166, f0xC2A6AAAB
  %168 = fdiv fast float %167, %53
  %169 = tail call fast float @air.fast_exp.f32(float %168) #6
  %170 = fmul fast float %169, 1.400000e+00
  %171 = fmul fast float %148, f0xC0D55555
  %172 = fdiv fast float %171, %53
  %173 = tail call fast float @air.fast_exp.f32(float %172) #6
  %174 = fmul fast float %173, 2.500000e-01
  %175 = fadd fast float %174, %170
  %176 = insertelement <3 x float> poison, float %175, i64 0
  %177 = shufflevector <3 x float> %176, <3 x float> poison, <3 x i32> zeroinitializer
  %178 = fmul fast <3 x float> %165, %177
  %179 = fadd fast <3 x float> %178, %141
  %180 = add nuw nsw i32 %142, 1
  %181 = icmp eq i32 %180, 9
  br i1 %181, label %119, label %140, !llvm.loop !44

182:                                              ; preds = %280
  %183 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %281, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %184 = tail call fast float @air.fast_clamp.f32(float %15, float 0.000000e+00, float 1.000000e+00) #6
  %185 = insertelement <3 x float> poison, float %184, i64 0
  %186 = shufflevector <3 x float> %185, <3 x float> poison, <3 x i32> zeroinitializer
  %187 = shufflevector <4 x float> %19, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %188 = fmul fast <3 x float> %183, %187
  %189 = fmul fast <3 x float> %188, %186
  %190 = shufflevector <3 x float> %189, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %191 = extractelement <3 x float> %189, i64 0
  %192 = extractelement <3 x float> %189, i64 1
  %193 = extractelement <3 x float> %189, i64 2
  %194 = tail call fast float @air.fast_fmax.f32(float %192, float %193) #6
  %195 = tail call fast float @air.fast_fmax.f32(float %191, float %194) #6
  %196 = insertelement <4 x float> %190, float %195, i64 3
  call void @llvm.lifetime.end.p0(ptr %13)
  call void @llvm.lifetime.end.p0(ptr %12)
  call void @llvm.lifetime.end.p0(ptr %11)
  call void @llvm.lifetime.end.p0(ptr %10)
  br label %284

197:                                              ; preds = %280, %119
  %198 = phi <3 x float> [ %179, %119 ], [ %281, %280 ]
  %199 = phi i32 [ 0, %119 ], [ %282, %280 ]
  %200 = zext i32 %199 to i64
  %201 = getelementptr inbounds [12 x <2 x i32>], ptr %13, i64 0, i64 %200
  %202 = load <2 x i32>, ptr %201, align 8
  %203 = extractelement <2 x i32> %202, i64 0
  %204 = extractelement <2 x i32> %202, i64 1
  %205 = sext i32 %203 to i64
  %206 = getelementptr inbounds [9 x float], ptr %11, i64 0, i64 %205
  %207 = load float, ptr %206, align 4, !tbaa !41
  %208 = sext i32 %204 to i64
  %209 = getelementptr inbounds [9 x float], ptr %11, i64 0, i64 %208
  %210 = load float, ptr %209, align 4, !tbaa !41
  %211 = fmul fast float %210, %207
  %212 = fcmp fast ugt float %211, 0.000000e+00
  br i1 %212, label %213, label %280

213:                                              ; preds = %197
  %214 = getelementptr inbounds [9 x <2 x float>], ptr %10, i64 0, i64 %205
  %215 = load <2 x float>, ptr %214, align 8, !tbaa !38
  %216 = getelementptr inbounds [9 x <2 x float>], ptr %10, i64 0, i64 %208
  %217 = load <2 x float>, ptr %216, align 8, !tbaa !38
  %218 = fsub fast <2 x float> %215, %217
  %219 = tail call fast float @air.dot.v2f32(<2 x float> %218, <2 x float> %218) #6
  %220 = tail call fast float @air.fast_sqrt.f32(float %219) #6
  %221 = fsub fast float %220, %136
  %222 = fdiv fast float %221, %136
  %223 = tail call fast float @air.fast_clamp.f32(float %222, float 0.000000e+00, float 1.000000e+00) #6
  %224 = fmul fast float %223, %223
  %225 = fmul fast float %223, 2.000000e+00
  %226 = fsub fast float 3.000000e+00, %225
  %227 = fmul fast float %224, %226
  %228 = fsub fast float 1.000000e+00, %227
  %229 = fsub fast <2 x float> %38, %215
  %230 = fsub fast <2 x float> %217, %215
  %231 = tail call fast float @air.dot.v2f32(<2 x float> %229, <2 x float> %230) #6
  %232 = tail call fast float @air.dot.v2f32(<2 x float> %230, <2 x float> %230) #6
  %233 = tail call fast float @air.fast_fmax.f32(float %232, float f0x322BCC77) #6
  %234 = fdiv fast float %231, %233
  %235 = tail call fast float @air.fast_clamp.f32(float %234, float 0.000000e+00, float 1.000000e+00) #6
  %236 = insertelement <2 x float> poison, float %235, i64 0
  %237 = shufflevector <2 x float> %236, <2 x float> poison, <2 x i32> zeroinitializer
  %238 = fmul fast <2 x float> %237, %230
  %239 = fsub fast <2 x float> %229, %238
  %240 = tail call fast float @air.dot.v2f32(<2 x float> %239, <2 x float> %239) #6
  %241 = tail call fast float @air.fast_sqrt.f32(float %240) #6
  %242 = tail call fast float @air.fast_fmax.f32(float %137, float 1.200000e-02) #6
  %243 = fsub fast float %241, %242
  %244 = fmul fast float %243, f0x3F555555
  %245 = fdiv fast float %244, %121
  %246 = tail call fast float @air.fast_clamp.f32(float %245, float 0.000000e+00, float 1.000000e+00) #6
  %247 = fmul fast float %246, %246
  %248 = fmul fast float %246, 2.000000e+00
  %249 = fsub fast float 3.000000e+00, %248
  %250 = fmul fast float %247, %249
  %251 = fsub fast float 1.000000e+00, %250
  %252 = fmul fast float %220, %220
  %253 = tail call fast float @air.fast_fmax.f32(float %252, float f0x358637BD) #6
  %254 = fdiv fast float %231, %253
  %255 = tail call fast float @air.fast_clamp.f32(float %254, float 0.000000e+00, float 1.000000e+00) #6
  %256 = fadd fast float %255, %138
  %257 = getelementptr inbounds [9 x float], ptr %12, i64 0, i64 %205
  %258 = load float, ptr %257, align 4, !tbaa !41
  %259 = fadd fast float %256, %258
  %260 = tail call fast float @air.fast_fract.f32(float %259) #6
  %261 = fadd fast float %260, -5.000000e-01
  %262 = tail call fast float @air.fast_pow.f32(float %261, float 2.000000e+00) #6
  %263 = fmul fast float %262, -6.000000e+01
  %264 = tail call fast float @air.fast_exp.f32(float %263) #6
  %265 = insertelement <3 x float> poison, float %251, i64 0
  %266 = shufflevector <3 x float> %265, <3 x float> poison, <3 x i32> zeroinitializer
  %267 = insertelement <3 x float> poison, float %228, i64 0
  %268 = shufflevector <3 x float> %267, <3 x float> poison, <3 x i32> zeroinitializer
  %269 = insertelement <3 x float> poison, float %211, i64 0
  %270 = shufflevector <3 x float> %269, <3 x float> poison, <3 x i32> zeroinitializer
  %271 = fmul fast float %139, %264
  %272 = fadd fast float %271, 4.500000e-01
  %273 = insertelement <3 x float> poison, float %272, i64 0
  %274 = shufflevector <3 x float> %273, <3 x float> poison, <3 x i32> zeroinitializer
  %275 = fmul fast <3 x float> %270, %120
  %276 = fmul fast <3 x float> %275, %268
  %277 = fmul fast <3 x float> %276, %266
  %278 = fmul fast <3 x float> %277, %274
  %279 = fadd fast <3 x float> %278, %198
  br label %280

280:                                              ; preds = %213, %197
  %281 = phi <3 x float> [ %279, %213 ], [ %198, %197 ]
  %282 = add nuw nsw i32 %199, 1
  %283 = icmp eq i32 %282, 12
  br i1 %283, label %182, label %197, !llvm.loop !45

284:                                              ; preds = %182, %9
  %285 = phi <4 x float> [ %196, %182 ], [ zeroinitializer, %9 ]
  ret <4 x float> %285
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.read_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), <2 x i32>, i32, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x i32> @air.convert.u.v2i32.f.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_clamp.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i1 @air.all.v2i1(<2 x i1>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #4 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #4 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #5 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #14
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #6

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #5 {
  %2 = tail call float @air.floor.f32(float %0) #14
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #6

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #5 {
  %2 = tail call float @air.fast_fract.f32(float %0) #14
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #2

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #7 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #15
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #15
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = extractelement <4 x float> %9, i64 3
  %11 = fcmp fast ogt float %10, f0x3C23D70A
  br i1 %11, label %12, label %17

12:                                               ; preds = %6
  %13 = shufflevector <4 x float> %9, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %14 = shufflevector <4 x float> %9, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %15 = fdiv fast <3 x float> %13, %14
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  br label %17

17:                                               ; preds = %12, %6
  %18 = phi fast <3 x float> [ %16, %12 ], [ zeroinitializer, %6 ]
  %19 = extractvalue { <4 x float>, i8 } %7, 0
  %20 = extractelement <4 x float> %19, i64 3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #15
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #15
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #15
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #15
  %38 = extractvalue { <4 x float>, i8 } %37, 0
  %39 = extractelement <4 x float> %38, i64 2
  %40 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } undef, float %20, 0
  %41 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %40, <3 x float> %18, 1
  %42 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %41, float %24, 2
  %43 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %42, float %26, 3
  %44 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %43, float %27, 4
  %45 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %44, float %28, 5
  %46 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %45, float %33, 6
  %47 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %46, float %34, 7
  %48 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %47, float %35, 8
  %49 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %48, float %36, 9
  %50 = insertvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %49, float %39, 10
  ret { float, <3 x float>, float, float, float, float, float, float, float, float, float } %50
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #9

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #9

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { convergent mustprogress nounwind willreturn }
attributes #4 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind willreturn memory(none) }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #8 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #9 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #10 = { convergent nobuiltin "no-builtins" }
attributes #11 = { nounwind willreturn memory(argmem: read) }
attributes #12 = { nounwind }
attributes #13 = { convergent nounwind willreturn }
attributes #14 = { nounwind memory(none) }
attributes #15 = { convergent nounwind willreturn memory(argmem: read) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!29, !30}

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
!15 = !{ptr @pl_constellation_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22, !23, !24, !25, !26, !27}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"depthMap"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"photo"}
!23 = !{i32 4, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"fieldMap"}
!24 = !{i32 5, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"infoMap"}
!25 = !{i32 6, !"air.texture", !"air.location_index", i32 4, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"flowMap"}
!26 = !{i32 7, !"air.texture", !"air.location_index", i32 5, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"cornerMap"}
!27 = !{i32 8, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !28, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pl_Uniforms", !"air.arg_name", !"u"}
!28 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB", i32 48, i32 16, i32 0, !"float4", !"field"}
!29 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!30 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!31 = !{!32}
!32 = distinct !{!32, !33, !"air-alias-scope-arg(8)"}
!33 = distinct !{!33, !"air-alias-scopes(pl_constellation_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
!38 = !{!39, !39, i64 0}
!39 = !{!"omnipotent char", !40, i64 0}
!40 = !{!"Simple C++ TBAA"}
!41 = !{!42, !42, i64 0}
!42 = !{!"float", !39, i64 0}
!43 = distinct !{!43, !37}
!44 = distinct !{!44, !37}
!45 = distinct !{!45, !37}
