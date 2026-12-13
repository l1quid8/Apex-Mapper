; ModuleID = 'air/051.bc'
source_filename = "pl_rain_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_rain_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = alloca <2 x float>, align 8
  %11 = alloca float, align 4
  %12 = alloca float, align 4
  %13 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #9
  %14 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %13, 0
  %15 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %13, 1
  %16 = fcmp fast olt float %14, 4.000000e-03
  br i1 %16, label %282, label %17

17:                                               ; preds = %9
  %18 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %19 = load <4 x float>, ptr addrspace(2) %18, align 16, !alias.scope !31, !noalias !34
  %20 = extractelement <4 x float> %19, i64 0
  %21 = extractelement <4 x float> %19, i64 1
  %22 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %23 = load <4 x float>, ptr addrspace(2) %22, align 16, !alias.scope !31, !noalias !34
  %24 = extractelement <4 x float> %23, i64 1
  %25 = extractelement <4 x float> %23, i64 2
  %26 = extractelement <4 x float> %23, i64 3
  %27 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %28 = load <4 x float>, ptr addrspace(2) %27, align 16, !alias.scope !31, !noalias !34
  %29 = extractelement <4 x float> %28, i64 0
  %30 = extractelement <4 x float> %28, i64 2
  %31 = fcmp fast ult float %21, 1.000000e+00
  br i1 %31, label %36, label %32

32:                                               ; preds = %17
  %33 = extractelement <2 x float> %1, i64 1
  %34 = fdiv fast float %33, %21
  %35 = insertelement <2 x float> %1, float %34, i64 1
  br label %40

36:                                               ; preds = %17
  %37 = extractelement <2 x float> %1, i64 0
  %38 = fmul fast float %21, %37
  %39 = insertelement <2 x float> %1, float %38, i64 0
  br label %40

40:                                               ; preds = %36, %32
  %41 = phi fast <2 x float> [ %35, %32 ], [ %39, %36 ]
  br i1 %31, label %45, label %42

42:                                               ; preds = %40
  %43 = fdiv fast float 1.000000e+00, %21
  %44 = insertelement <2 x float> <float 1.000000e+00, float poison>, float %43, i64 1
  br label %47

45:                                               ; preds = %40
  %46 = insertelement <2 x float> <float poison, float 1.000000e+00>, float %21, i64 0
  br label %47

47:                                               ; preds = %45, %42
  %48 = phi fast <2 x float> [ %44, %42 ], [ %46, %45 ]
  %49 = bitcast ptr %10 to ptr
  call void @llvm.lifetime.start.p0(ptr %10)
  store <2 x float> zeroinitializer, ptr %10, align 8, !tbaa !36
  %50 = bitcast ptr %11 to ptr
  call void @llvm.lifetime.start.p0(ptr %11)
  store float 0.000000e+00, ptr %11, align 4, !tbaa !39
  %51 = bitcast ptr %12 to ptr
  call void @llvm.lifetime.start.p0(ptr %12)
  store float 0.000000e+00, ptr %12, align 4, !tbaa !39
  %52 = fmul fast float %25, 3.000000e-02
  %53 = insertelement <2 x float> poison, float %52, i64 0
  %54 = shufflevector <2 x float> %53, <2 x float> poison, <2 x i32> zeroinitializer
  %55 = fdiv fast <2 x float> %41, %54
  %56 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %55) #6
  %57 = fmul fast float %20, 5.000000e-02
  br label %58

58:                                               ; preds = %70, %47
  %59 = phi i32 [ -1, %47 ], [ %71, %70 ]
  %60 = tail call fast float @air.convert.f.f32.s.i32(i32 %59) #6
  br label %73

61:                                               ; preds = %70
  %62 = fmul fast float %25, 6.000000e-02
  %63 = extractelement <2 x float> %41, i64 0
  %64 = fdiv fast float %63, %62
  %65 = tail call fast float @air.fast_floor.f32(float %64) #6
  %66 = extractelement <2 x float> %48, i64 1
  %67 = fadd fast float %66, 2.000000e-01
  %68 = extractelement <2 x float> %41, i64 1
  %69 = fmul fast float %26, %20
  br label %203

70:                                               ; preds = %144
  %71 = add nsw i32 %59, 1
  %72 = icmp eq i32 %71, 2
  br i1 %72, label %61, label %58, !llvm.loop !41

73:                                               ; preds = %144, %58
  %74 = phi i32 [ -1, %58 ], [ %145, %144 ]
  %75 = tail call fast float @air.convert.f.f32.s.i32(i32 %74) #6
  %76 = insertelement <2 x float> undef, float %75, i64 0
  %77 = insertelement <2 x float> %76, float %60, i64 1
  %78 = fadd fast <2 x float> %77, %56
  %79 = fmul fast <2 x float> %78, <float 1.233400e+02, float 4.562100e+02>
  %80 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %79, i32 0) #10
  %81 = fadd fast <2 x float> %78, splat (float 5.300000e+00)
  %82 = fmul fast <2 x float> %81, <float 1.233400e+02, float 4.562100e+02>
  %83 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %82, i32 0) #10
  %84 = fadd fast <2 x float> %78, splat (float 9.100000e+00)
  %85 = fmul fast <2 x float> %84, <float 1.233400e+02, float 4.562100e+02>
  %86 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %85, i32 0) #10
  %87 = fadd fast <2 x float> %86, splat (float 4.532000e+01)
  %88 = tail call fast float @air.dot.v2f32(<2 x float> %86, <2 x float> %87) #6
  %89 = insertelement <2 x float> poison, float %88, i64 0
  %90 = shufflevector <2 x float> %89, <2 x float> poison, <2 x i32> zeroinitializer
  %91 = fadd fast <2 x float> %90, %86
  %92 = extractelement <2 x float> %91, i64 0
  %93 = extractelement <2 x float> %91, i64 1
  %94 = fmul fast float %92, %93
  %95 = tail call fast float @air.fast_fract.f32(float %94) #6
  %96 = fcmp fast ogt float %95, %24
  br i1 %96, label %144, label %97

97:                                               ; preds = %73
  %98 = fadd fast <2 x float> %83, splat (float 4.532000e+01)
  %99 = tail call fast float @air.dot.v2f32(<2 x float> %83, <2 x float> %98) #6
  %100 = insertelement <2 x float> poison, float %99, i64 0
  %101 = shufflevector <2 x float> %100, <2 x float> poison, <2 x i32> zeroinitializer
  %102 = fadd fast <2 x float> %101, %83
  %103 = extractelement <2 x float> %102, i64 0
  %104 = extractelement <2 x float> %102, i64 1
  %105 = fmul fast float %103, %104
  %106 = tail call fast float @air.fast_fract.f32(float %105) #6
  %107 = fadd fast <2 x float> %80, splat (float 4.532000e+01)
  %108 = tail call fast float @air.dot.v2f32(<2 x float> %80, <2 x float> %107) #6
  %109 = insertelement <2 x float> poison, float %108, i64 0
  %110 = shufflevector <2 x float> %109, <2 x float> poison, <2 x i32> zeroinitializer
  %111 = fadd fast <2 x float> %110, %80
  %112 = extractelement <2 x float> %111, i64 0
  %113 = extractelement <2 x float> %111, i64 1
  %114 = fmul fast float %112, %113
  %115 = tail call fast float @air.fast_fract.f32(float %114) #6
  %116 = fmul fast float %115, 3.000000e+00
  %117 = fadd fast float %116, %57
  %118 = tail call fast float @air.fast_fract.f32(float %117) #6
  %119 = fmul fast float %106, 3.000000e-01
  %120 = fadd fast float %119, 1.200000e-01
  %121 = fmul fast float %118, 1.000000e+01
  %122 = tail call fast float @air.fast_clamp.f32(float %121, float 0.000000e+00, float 1.000000e+00) #6
  %123 = fmul fast float %122, 2.000000e+00
  %124 = fsub fast float 3.000000e+00, %123
  %125 = fadd fast float %118, f0xBF333333
  %126 = fmul fast float %125, f0x40555555
  %127 = tail call fast float @air.fast_clamp.f32(float %126, float 0.000000e+00, float 1.000000e+00) #6
  %128 = fmul fast float %127, %127
  %129 = fmul fast float %127, 2.000000e+00
  %130 = fsub fast float 3.000000e+00, %129
  %131 = fmul fast float %128, %130
  %132 = fsub fast float 1.000000e+00, %131
  %133 = fmul fast float %120, %52
  %134 = fmul fast float %122, %122
  %135 = fmul fast float %134, %133
  %136 = fmul fast float %135, %124
  %137 = fmul fast float %136, %132
  %138 = fadd fast <2 x float> %78, splat (float 1.000000e-01)
  %139 = insertelement <2 x float> undef, float %115, i64 0
  %140 = insertelement <2 x float> %139, float %106, i64 1
  %141 = fmul fast <2 x float> %140, splat (float 8.000000e-01)
  %142 = fadd fast <2 x float> %138, %141
  %143 = fmul fast <2 x float> %142, %54
  call fastcc void @_ZL7pl_dropDv2_fS_ffRS_RfS1_(<2 x float> noundef %41, <2 x float> noundef %143, float noundef %137, float noundef %29, ptr noundef nonnull align 8 dereferenceable(8) %10, ptr noundef nonnull align 4 dereferenceable(4) %11, ptr noundef nonnull align 4 dereferenceable(4) %12) #11
  br label %144

144:                                              ; preds = %97, %73
  %145 = add nsw i32 %74, 1
  %146 = icmp eq i32 %145, 2
  br i1 %146, label %70, label %73, !llvm.loop !43

147:                                              ; preds = %279
  %148 = load <2 x float>, ptr %10, align 8, !tbaa !36
  br i1 %31, label %153, label %149

149:                                              ; preds = %147
  %150 = extractelement <2 x float> %148, i64 1
  %151 = fmul fast float %150, %21
  %152 = insertelement <2 x float> %148, float %151, i64 1
  br label %157

153:                                              ; preds = %147
  %154 = extractelement <2 x float> %148, i64 0
  %155 = fdiv fast float %154, %21
  %156 = insertelement <2 x float> %148, float %155, i64 0
  br label %157

157:                                              ; preds = %153, %149
  %158 = phi fast <2 x float> [ %152, %149 ], [ %156, %153 ]
  %159 = fadd fast <2 x float> %158, %1
  %160 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %159, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %161 = extractvalue { <4 x float>, i8 } %160, 0
  %162 = extractelement <4 x float> %161, i64 3
  %163 = fcmp fast ogt float %162, f0x3C23D70A
  br i1 %163, label %164, label %170

164:                                              ; preds = %157
  %165 = shufflevector <4 x float> %161, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %166 = shufflevector <4 x float> %161, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %167 = fdiv fast <3 x float> %165, %166
  %168 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %167, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %169 = fmul fast <3 x float> %168, splat (float 1.150000e+00)
  br label %170

170:                                              ; preds = %164, %157
  %171 = phi <3 x float> [ %169, %164 ], [ zeroinitializer, %157 ]
  %172 = shufflevector <4 x float> %28, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %173 = load float, ptr %11, align 4, !tbaa !39
  %174 = fsub fast float 1.000000e+00, %173
  %175 = insertelement <3 x float> poison, float %174, i64 0
  %176 = shufflevector <3 x float> %175, <3 x float> poison, <3 x i32> zeroinitializer
  %177 = fmul fast <3 x float> %15, splat (float 5.000000e-01)
  %178 = fmul fast <3 x float> %177, %172
  %179 = fmul fast <3 x float> %178, %176
  %180 = insertelement <3 x float> poison, float %173, i64 0
  %181 = shufflevector <3 x float> %180, <3 x float> poison, <3 x i32> zeroinitializer
  %182 = fmul fast <3 x float> %171, %181
  %183 = fadd fast <3 x float> %179, %182
  %184 = load float, ptr %12, align 4, !tbaa !39
  %185 = fmul fast float %184, %30
  %186 = insertelement <3 x float> poison, float %185, i64 0
  %187 = shufflevector <3 x float> %186, <3 x float> poison, <3 x i32> zeroinitializer
  %188 = fadd fast <3 x float> %183, %187
  %189 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %188, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %190 = tail call fast float @air.fast_clamp.f32(float %14, float 0.000000e+00, float 1.000000e+00) #6
  %191 = insertelement <3 x float> poison, float %190, i64 0
  %192 = shufflevector <3 x float> %191, <3 x float> poison, <3 x i32> zeroinitializer
  %193 = shufflevector <4 x float> %19, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %194 = fmul fast <3 x float> %189, %193
  %195 = fmul fast <3 x float> %194, %192
  %196 = shufflevector <3 x float> %195, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %197 = extractelement <3 x float> %195, i64 0
  %198 = extractelement <3 x float> %195, i64 1
  %199 = extractelement <3 x float> %195, i64 2
  %200 = tail call fast float @air.fast_fmax.f32(float %198, float %199) #6
  %201 = tail call fast float @air.fast_fmax.f32(float %197, float %200) #6
  %202 = insertelement <4 x float> %196, float %201, i64 3
  call void @llvm.lifetime.end.p0(ptr %12)
  call void @llvm.lifetime.end.p0(ptr %11)
  call void @llvm.lifetime.end.p0(ptr %10)
  br label %282

203:                                              ; preds = %279, %61
  %204 = phi i32 [ -1, %61 ], [ %280, %279 ]
  %205 = tail call fast float @air.convert.f.f32.s.i32(i32 %204) #6
  %206 = fadd fast float %205, %65
  %207 = fmul fast float %206, f0x43C50147
  %208 = fadd fast float %207, 8.897000e+01
  %209 = tail call fast float @air.fast_sin.f32(float %208) #6
  %210 = fmul fast float %209, f0x472AEE8C
  %211 = tail call fast float @air.fast_fract.f32(float %210) #6
  %212 = fcmp fast ogt float %211, %24
  br i1 %212, label %279, label %213

213:                                              ; preds = %203
  %214 = fmul fast float %206, 2.160700e+02
  %215 = tail call fast float @air.fast_sin.f32(float %214) #6
  %216 = fmul fast float %215, f0x472AEE8C
  %217 = tail call fast float @air.fast_fract.f32(float %216) #6
  %218 = fmul fast float %217, 1.000000e-01
  %219 = fadd fast float %218, 5.000000e-02
  %220 = fmul fast float %69, %219
  %221 = fmul fast float %217, 7.000000e+00
  %222 = fadd fast float %220, %221
  %223 = tail call fast float @air.fast_fract.f32(float %222) #6
  %224 = fmul fast float %223, %67
  %225 = fadd fast float %224, -1.000000e-01
  %226 = fadd fast float %206, 5.000000e-01
  %227 = fmul fast float %225, 2.000000e+01
  %228 = fmul fast float %217, 6.000000e+00
  %229 = fadd fast float %227, %228
  %230 = tail call fast float @air.fast_sin.f32(float %229) #6
  %231 = fmul fast float %230, 9.000000e-02
  %232 = fadd fast float %226, %231
  %233 = fmul fast float %232, %62
  %234 = fadd fast float %206, 2.000000e+00
  %235 = fmul fast float %234, 1.271000e+02
  %236 = tail call fast float @air.fast_sin.f32(float %235) #6
  %237 = fmul fast float %236, f0x472AEE8C
  %238 = tail call fast float @air.fast_fract.f32(float %237) #6
  %239 = fmul fast float %238, 1.200000e-01
  %240 = fadd fast float %239, 1.800000e-01
  %241 = fmul fast float %240, %62
  %242 = insertelement <2 x float> undef, float %233, i64 0
  %243 = insertelement <2 x float> %242, float %225, i64 1
  call fastcc void @_ZL7pl_dropDv2_fS_ffRS_RfS1_(<2 x float> noundef %41, <2 x float> noundef %243, float noundef %241, float noundef %29, ptr noundef nonnull align 8 dereferenceable(8) %10, ptr noundef nonnull align 4 dereferenceable(4) %11, ptr noundef nonnull align 4 dereferenceable(4) %12) #11
  %244 = fmul fast float %241, 1.400000e+00
  %245 = fsub fast float %225, %68
  %246 = fdiv fast float %245, %244
  %247 = tail call fast float @air.fast_floor.f32(float %246) #6
  %248 = fcmp fast oge float %247, 0.000000e+00
  %249 = fcmp fast olt float %247, 6.000000e+00
  %250 = select i1 %248, i1 %249, i1 false
  br i1 %250, label %251, label %279

251:                                              ; preds = %213
  %252 = fmul fast float %241, 3.200000e-01
  %253 = fmul fast float %247, f0x3E2AAAAB
  %254 = fsub fast float 1.000000e+00, %253
  %255 = fmul fast float %252, %254
  %256 = fmul fast float %206, 5.000000e+00
  %257 = fadd fast float %247, %256
  %258 = fmul fast float %257, 1.271000e+02
  %259 = tail call fast float @air.fast_sin.f32(float %258) #6
  %260 = fmul fast float %259, f0x472AEE8C
  %261 = tail call fast float @air.fast_fract.f32(float %260) #6
  %262 = fcmp fast oge float %261, 3.500000e-01
  %263 = tail call fast float @air.convert.f.f32.u.i1(i1 %262) #6
  %264 = fmul fast float %255, %263
  %265 = fadd fast float %247, %206
  %266 = fmul fast float %265, 1.271000e+02
  %267 = tail call fast float @air.fast_sin.f32(float %266) #6
  %268 = fmul fast float %267, f0x472AEE8C
  %269 = tail call fast float @air.fast_fract.f32(float %268) #6
  %270 = fadd fast float %269, -5.000000e-01
  %271 = fmul fast float %241, 4.000000e-01
  %272 = fmul fast float %271, %270
  %273 = fadd fast float %272, %233
  %274 = insertelement <2 x float> undef, float %273, i64 0
  %275 = fadd fast float %247, 5.000000e-01
  %276 = fmul fast float %244, %275
  %277 = fsub fast float %225, %276
  %278 = insertelement <2 x float> %274, float %277, i64 1
  call fastcc void @_ZL7pl_dropDv2_fS_ffRS_RfS1_(<2 x float> noundef %41, <2 x float> noundef %278, float noundef %264, float noundef %29, ptr noundef nonnull align 8 dereferenceable(8) %10, ptr noundef nonnull align 4 dereferenceable(4) %11, ptr noundef nonnull align 4 dereferenceable(4) %12) #11
  br label %279

279:                                              ; preds = %251, %213, %203
  %280 = add nsw i32 %204, 1
  %281 = icmp eq i32 %280, 2
  br i1 %281, label %147, label %203, !llvm.loop !44

282:                                              ; preds = %170, %9
  %283 = phi <4 x float> [ %202, %170 ], [ zeroinitializer, %9 ]
  ret <4 x float> %283
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(argmem: readwrite)
define internal fastcc void @_ZL7pl_dropDv2_fS_ffRS_RfS1_(<2 x float> noundef %0, <2 x float> noundef %1, float noundef %2, float noundef %3, ptr noundef nonnull align 8 captures(none) dereferenceable(8) %4, ptr noundef nonnull align 4 captures(none) dereferenceable(4) %5, ptr noundef nonnull align 4 captures(none) dereferenceable(4) %6) unnamed_addr #1 {
  %8 = fcmp fast ugt float %2, 0.000000e+00
  br i1 %8, label %9, label %50

9:                                                ; preds = %7
  %10 = fsub fast <2 x float> %0, %1
  %11 = tail call fast float @air.dot.v2f32(<2 x float> %10, <2 x float> %10) #6
  %12 = tail call fast float @air.fast_sqrt.f32(float %11) #6
  %13 = fmul fast float %2, 8.000000e-01
  %14 = fsub fast float %12, %13
  %15 = fmul fast float %2, f0x3E4CCCCC
  %16 = fdiv fast float %14, %15
  %17 = tail call fast float @air.fast_clamp.f32(float %16, float 0.000000e+00, float 1.000000e+00) #6
  %18 = fmul fast float %17, %17
  %19 = fmul fast float %17, 2.000000e+00
  %20 = fsub fast float 3.000000e+00, %19
  %21 = fmul fast float %18, %20
  %22 = fsub fast float 1.000000e+00, %21
  %23 = fcmp fast ugt float %22, 0.000000e+00
  br i1 %23, label %24, label %50

24:                                               ; preds = %9
  %25 = load <2 x float>, ptr %4, align 8, !tbaa !36
  %26 = fneg fast <2 x float> %10
  %27 = fmul fast float %3, 2.500000e+00
  %28 = fadd fast float %27, 1.000000e+00
  %29 = insertelement <2 x float> poison, float %28, i64 0
  %30 = shufflevector <2 x float> %29, <2 x float> poison, <2 x i32> zeroinitializer
  %31 = fmul fast <2 x float> %30, %26
  %32 = insertelement <2 x float> poison, float %22, i64 0
  %33 = shufflevector <2 x float> %32, <2 x float> poison, <2 x i32> zeroinitializer
  %34 = tail call fast <2 x float> @air.mix.v2f32(<2 x float> %25, <2 x float> %31, <2 x float> %33) #6
  store <2 x float> %34, ptr %4, align 8, !tbaa !36
  %35 = load float, ptr %5, align 4, !tbaa !39
  %36 = tail call fast float @air.fast_fmax.f32(float %35, float %22) #6
  store float %36, ptr %5, align 4, !tbaa !39
  %37 = load float, ptr %6, align 4, !tbaa !39
  %38 = fmul fast float %2, 3.500000e-01
  %39 = insertelement <2 x float> poison, float %38, i64 0
  %40 = shufflevector <2 x float> %39, <2 x float> poison, <2 x i32> zeroinitializer
  %41 = fadd fast <2 x float> %40, %10
  %42 = tail call fast float @air.dot.v2f32(<2 x float> %41, <2 x float> %41) #6
  %43 = tail call fast float @air.fast_sqrt.f32(float %42) #6
  %44 = fneg fast float %43
  %45 = fmul fast float %2, 1.800000e-01
  %46 = fdiv fast float %44, %45
  %47 = tail call fast float @air.fast_exp.f32(float %46) #6
  %48 = fmul fast float %47, %22
  %49 = tail call fast float @air.fast_fmax.f32(float %37, float %48) #6
  store float %49, ptr %6, align 4, !tbaa !39
  br label %50

50:                                               ; preds = %24, %9, %7
  ret void
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.mix.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #2

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #3

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #4 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #4 align 2 {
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

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #5 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #13
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #6

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #5 {
  %2 = tail call float @air.floor.f32(float %0) #13
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #6

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #5 {
  %2 = tail call float @air.fast_fract.f32(float %0) #13
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #2

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #7 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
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
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #12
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

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #8

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #8

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(argmem: readwrite) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #3 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #4 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind willreturn memory(none) }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #8 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #9 = { convergent nobuiltin "no-builtins" }
attributes #10 = { nounwind }
attributes #11 = { nobuiltin "no-builtins" }
attributes #12 = { convergent nounwind willreturn memory(argmem: read) }
attributes #13 = { nounwind memory(none) }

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
!15 = !{ptr @pl_rain_fragment, !16, !18}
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
!26 = !{i32 7, !"air.texture", !"air.location_index", i32 5, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"cornerMap", !"air.arg_unused"}
!27 = !{i32 8, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !28, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pl_Uniforms", !"air.arg_name", !"u"}
!28 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB", i32 48, i32 16, i32 0, !"float4", !"field"}
!29 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!30 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!31 = !{!32}
!32 = distinct !{!32, !33, !"air-alias-scope-arg(8)"}
!33 = distinct !{!33, !"air-alias-scopes(pl_rain_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = !{!37, !37, i64 0}
!37 = !{!"omnipotent char", !38, i64 0}
!38 = !{!"Simple C++ TBAA"}
!39 = !{!40, !40, i64 0}
!40 = !{!"float", !37, i64 0}
!41 = distinct !{!41, !42}
!42 = !{!"llvm.loop.mustprogress"}
!43 = distinct !{!43, !42}
!44 = distinct !{!44, !42}
