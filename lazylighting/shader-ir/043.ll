; ModuleID = 'air/043.bc'
source_filename = "pl_fireflies_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_fireflies_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #9
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %13 = fcmp fast olt float %11, 4.000000e-03
  br i1 %13, label %257, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %16 = load <4 x float>, ptr addrspace(2) %15, align 16, !alias.scope !31, !noalias !34
  %17 = extractelement <4 x float> %16, i64 0
  %18 = extractelement <4 x float> %16, i64 1
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !31, !noalias !34
  %21 = extractelement <4 x float> %20, i64 1
  %22 = tail call fast float @air.fast_fmax.f32(float %21, float 1.000000e+00) #4
  %23 = extractelement <4 x float> %20, i64 2
  %24 = extractelement <4 x float> %20, i64 3
  %25 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %26 = load <4 x float>, ptr addrspace(2) %25, align 16, !alias.scope !31, !noalias !34
  %27 = extractelement <4 x float> %26, i64 1
  %28 = extractelement <4 x float> %26, i64 2
  %29 = fdiv fast float 1.000000e+00, %22
  %30 = fcmp fast ult float %18, 1.000000e+00
  br i1 %30, label %35, label %31

31:                                               ; preds = %14
  %32 = extractelement <2 x float> %1, i64 1
  %33 = fdiv fast float %32, %18
  %34 = insertelement <2 x float> %1, float %33, i64 1
  br label %39

35:                                               ; preds = %14
  %36 = extractelement <2 x float> %1, i64 0
  %37 = fmul fast float %18, %36
  %38 = insertelement <2 x float> %1, float %37, i64 0
  br label %39

39:                                               ; preds = %35, %31
  %40 = phi fast <2 x float> [ %34, %31 ], [ %38, %35 ]
  %41 = insertelement <2 x float> poison, float %29, i64 0
  %42 = shufflevector <2 x float> %41, <2 x float> poison, <2 x i32> zeroinitializer
  %43 = fdiv fast <2 x float> %40, %42
  %44 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %43) #4
  %45 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 3
  %46 = load <4 x float>, ptr addrspace(2) %45, align 16, !alias.scope !31, !noalias !34
  %47 = shufflevector <4 x float> %46, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %48 = fmul fast <2 x float> %47, splat (float 1.500000e+00)
  %49 = fmul fast float %17, 2.500000e-01
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fmul fast float %17, 2.100000e-01
  %53 = insertelement <2 x float> poison, float %52, i64 0
  %54 = shufflevector <2 x float> %53, <2 x float> poison, <2 x i32> zeroinitializer
  %55 = shufflevector <4 x float> %26, <4 x float> undef, <2 x i32> zeroinitializer
  %56 = insertelement <2 x float> %48, float 0.000000e+00, i64 1
  %57 = insertelement <2 x float> %48, float 0.000000e+00, i64 0
  %58 = fmul fast float %29, 4.500000e-01
  %59 = fmul fast float %23, 2.200000e-01
  %60 = fmul fast float %59, %29
  %61 = fmul fast float %27, 2.500000e+00
  %62 = fadd fast float %61, 1.500000e+00
  %63 = fmul fast float %62, %17
  %64 = fmul fast float %60, %60
  %65 = fmul fast <2 x float> %55, splat (float f0x3F666666)
  br label %66

66:                                               ; preds = %87, %39
  %67 = phi <3 x float> [ zeroinitializer, %39 ], [ %254, %87 ]
  %68 = phi i32 [ -1, %39 ], [ %88, %87 ]
  %69 = tail call fast float @air.convert.f.f32.s.i32(i32 %68) #4
  br label %90

70:                                               ; preds = %87
  %71 = fmul fast <3 x float> %12, splat (float 6.000000e-02)
  %72 = fadd fast <3 x float> %254, %71
  %73 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %72, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %74 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %75 = insertelement <3 x float> poison, float %74, i64 0
  %76 = shufflevector <3 x float> %75, <3 x float> poison, <3 x i32> zeroinitializer
  %77 = shufflevector <4 x float> %16, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %78 = fmul fast <3 x float> %73, %77
  %79 = fmul fast <3 x float> %78, %76
  %80 = shufflevector <3 x float> %79, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %81 = extractelement <3 x float> %79, i64 0
  %82 = extractelement <3 x float> %79, i64 1
  %83 = extractelement <3 x float> %79, i64 2
  %84 = tail call fast float @air.fast_fmax.f32(float %82, float %83) #4
  %85 = tail call fast float @air.fast_fmax.f32(float %81, float %84) #4
  %86 = insertelement <4 x float> %80, float %85, i64 3
  br label %257

87:                                               ; preds = %165
  %88 = add nsw i32 %68, 1
  %89 = icmp eq i32 %88, 2
  br i1 %89, label %70, label %66, !llvm.loop !36

90:                                               ; preds = %165, %66
  %91 = phi <3 x float> [ %67, %66 ], [ %254, %165 ]
  %92 = phi i32 [ -1, %66 ], [ %255, %165 ]
  %93 = tail call fast float @air.convert.f.f32.s.i32(i32 %92) #4
  %94 = insertelement <2 x float> undef, float %93, i64 0
  %95 = insertelement <2 x float> %94, float %69, i64 1
  %96 = fadd fast <2 x float> %95, %44
  %97 = fmul fast <2 x float> %96, <float 1.233400e+02, float 4.562100e+02>
  %98 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %97, i32 0) #10
  %99 = fadd fast <2 x float> %98, splat (float 4.532000e+01)
  %100 = tail call fast float @air.dot.v2f32(<2 x float> %98, <2 x float> %99) #4
  %101 = insertelement <2 x float> poison, float %100, i64 0
  %102 = shufflevector <2 x float> %101, <2 x float> poison, <2 x i32> zeroinitializer
  %103 = fadd fast <2 x float> %102, %98
  %104 = extractelement <2 x float> %103, i64 0
  %105 = extractelement <2 x float> %103, i64 1
  %106 = fmul fast float %104, %105
  %107 = tail call fast float @air.fast_fract.f32(float %106) #4
  %108 = fadd fast <2 x float> %96, splat (float 1.910000e+01)
  %109 = fmul fast <2 x float> %108, <float 1.233400e+02, float 4.562100e+02>
  %110 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %109, i32 0) #10
  %111 = fadd fast <2 x float> %110, splat (float 4.532000e+01)
  %112 = tail call fast float @air.dot.v2f32(<2 x float> %110, <2 x float> %111) #4
  %113 = insertelement <2 x float> poison, float %112, i64 0
  %114 = shufflevector <2 x float> %113, <2 x float> poison, <2 x i32> zeroinitializer
  %115 = fadd fast <2 x float> %114, %110
  %116 = extractelement <2 x float> %115, i64 0
  %117 = extractelement <2 x float> %115, i64 1
  %118 = fmul fast float %116, %117
  %119 = tail call fast float @air.fast_fract.f32(float %118) #4
  %120 = fadd fast <2 x float> %96, splat (float 4.170000e+01)
  %121 = fmul fast <2 x float> %120, <float 1.233400e+02, float 4.562100e+02>
  %122 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %121, i32 0) #10
  %123 = fadd fast <2 x float> %122, splat (float 4.532000e+01)
  %124 = tail call fast float @air.dot.v2f32(<2 x float> %122, <2 x float> %123) #4
  %125 = insertelement <2 x float> poison, float %124, i64 0
  %126 = shufflevector <2 x float> %125, <2 x float> poison, <2 x i32> zeroinitializer
  %127 = fadd fast <2 x float> %126, %122
  %128 = extractelement <2 x float> %127, i64 0
  %129 = extractelement <2 x float> %127, i64 1
  %130 = fmul fast float %128, %129
  %131 = tail call fast float @air.fast_fract.f32(float %130) #4
  %132 = fadd fast <2 x float> %96, splat (float 1.500000e-01)
  %133 = insertelement <2 x float> undef, float %107, i64 0
  %134 = insertelement <2 x float> %133, float %119, i64 1
  %135 = fmul fast <2 x float> %134, splat (float f0x3F333333)
  %136 = fadd fast <2 x float> %132, %135
  %137 = fmul fast <2 x float> %96, splat (float 1.700000e+00)
  %138 = fadd fast <2 x float> %137, %51
  %139 = fmul fast float %131, 9.000000e+00
  %140 = insertelement <2 x float> poison, float %139, i64 0
  %141 = shufflevector <2 x float> %140, <2 x float> poison, <2 x i32> zeroinitializer
  %142 = fadd fast <2 x float> %138, %141
  %143 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %142) #9
  %144 = insertelement <2 x float> undef, float %143, i64 0
  %145 = fmul fast <2 x float> %96, splat (float 2.300000e+00)
  %146 = fsub fast <2 x float> %145, %54
  %147 = fmul fast float %107, 7.000000e+00
  %148 = insertelement <2 x float> poison, float %147, i64 0
  %149 = shufflevector <2 x float> %148, <2 x float> poison, <2 x i32> zeroinitializer
  %150 = fadd fast <2 x float> %146, %149
  %151 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %150) #9
  %152 = insertelement <2 x float> %144, float %151, i64 1
  %153 = fadd fast <2 x float> %152, splat (float -5.000000e-01)
  %154 = fmul fast <2 x float> %65, %153
  %155 = fadd fast <2 x float> %136, %154
  %156 = fmul fast <2 x float> %155, %42
  br i1 %30, label %161, label %157

157:                                              ; preds = %90
  %158 = extractelement <2 x float> %156, i64 1
  %159 = fmul fast float %158, %18
  %160 = insertelement <2 x float> %156, float %159, i64 1
  br label %165

161:                                              ; preds = %90
  %162 = extractelement <2 x float> %156, i64 0
  %163 = fdiv fast float %162, %18
  %164 = insertelement <2 x float> %156, float %163, i64 0
  br label %165

165:                                              ; preds = %161, %157
  %166 = phi fast <2 x float> [ %160, %157 ], [ %164, %161 ]
  %167 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %166, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %168 = extractvalue { <4 x float>, i8 } %167, 0
  %169 = extractelement <4 x float> %168, i64 0
  %170 = fmul fast float %169, 5.000000e-01
  %171 = fadd fast <2 x float> %166, %56
  %172 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %171, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %173 = extractvalue { <4 x float>, i8 } %172, 0
  %174 = extractelement <4 x float> %173, i64 0
  %175 = fsub fast <2 x float> %166, %56
  %176 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %175, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %177 = extractvalue { <4 x float>, i8 } %176, 0
  %178 = extractelement <4 x float> %177, i64 0
  %179 = fsub fast float %174, %178
  %180 = insertelement <2 x float> undef, float %179, i64 0
  %181 = fadd fast <2 x float> %166, %57
  %182 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %181, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %183 = extractvalue { <4 x float>, i8 } %182, 0
  %184 = extractelement <4 x float> %183, i64 0
  %185 = fsub fast <2 x float> %166, %57
  %186 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %185, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %187 = extractvalue { <4 x float>, i8 } %186, 0
  %188 = extractelement <4 x float> %187, i64 0
  %189 = fsub fast float %184, %188
  %190 = insertelement <2 x float> %180, float %189, i64 1
  %191 = tail call fast float @air.fast_fmin.f32(float %170, float %58) #4
  %192 = fmul fast float %191, %24
  %193 = tail call fast float @air.dot.v2f32(<2 x float> %190, <2 x float> %190) #4
  %194 = tail call fast float @air.fast_sqrt.f32(float %193) #4
  %195 = tail call fast float @air.fast_fmax.f32(float %194, float f0x358637BD) #4
  %196 = insertelement <2 x float> poison, float %195, i64 0
  %197 = shufflevector <2 x float> %196, <2 x float> poison, <2 x i32> zeroinitializer
  %198 = insertelement <2 x float> poison, float %192, i64 0
  %199 = shufflevector <2 x float> %198, <2 x float> poison, <2 x i32> zeroinitializer
  %200 = fmul fast <2 x float> %190, %199
  %201 = fdiv fast <2 x float> %200, %197
  %202 = fsub fast float %170, %192
  %203 = fmul fast float %202, f0x42055556
  %204 = tail call fast float @air.fast_clamp.f32(float %203, float 0.000000e+00, float 1.000000e+00) #4
  %205 = fmul fast float %204, %204
  %206 = fmul fast float %204, 2.000000e+00
  %207 = fsub fast float 3.000000e+00, %206
  %208 = fmul fast float %205, %207
  %209 = fsub fast float 1.000000e+00, %208
  %210 = fsub fast <2 x float> %201, %156
  %211 = fadd fast <2 x float> %210, %40
  %212 = tail call fast float @air.dot.v2f32(<2 x float> %211, <2 x float> %211) #4
  %213 = fadd fast float %131, 6.000000e-01
  %214 = fmul fast float %63, %213
  %215 = fmul fast float %107, 4.000000e+01
  %216 = fadd fast float %214, %215
  %217 = tail call fast float @air.fast_sin.f32(float %216) #4
  %218 = fmul fast float %217, 5.000000e-01
  %219 = fadd fast float %218, 5.000000e-01
  %220 = tail call fast float @air.fast_pow.f32(float %219, float 3.000000e+00) #4
  %221 = fadd fast float %119, -5.000000e-01
  %222 = fmul fast float %221, 1.200000e-01
  %223 = fadd fast float %222, %28
  %224 = insertelement <3 x float> poison, float %223, i64 0
  %225 = shufflevector <3 x float> %224, <3 x float> poison, <3 x i32> zeroinitializer
  %226 = fadd fast <3 x float> %225, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %227 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %226, i32 0) #10
  %228 = fmul fast <3 x float> %227, splat (float 6.000000e+00)
  %229 = fadd fast <3 x float> %228, splat (float -3.000000e+00)
  %230 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %229) #4
  %231 = fadd fast <3 x float> %230, splat (float -1.000000e+00)
  %232 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %231, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %233 = fneg fast float %212
  %234 = fdiv fast float %233, %64
  %235 = tail call fast float @air.fast_exp.f32(float %234) #4
  %236 = insertelement <3 x float> poison, float %235, i64 0
  %237 = shufflevector <3 x float> %236, <3 x float> poison, <3 x i32> zeroinitializer
  %238 = fmul fast float %209, 8.000000e-01
  %239 = fadd fast float %238, f0x3F333333
  %240 = insertelement <3 x float> poison, float %239, i64 0
  %241 = shufflevector <3 x float> %240, <3 x float> poison, <3 x i32> zeroinitializer
  %242 = fmul fast <3 x float> %241, %232
  %243 = fmul fast <3 x float> %242, %237
  %244 = fmul fast float %212, f0xC1855556
  %245 = fdiv fast float %244, %64
  %246 = tail call fast float @air.fast_exp.f32(float %245) #4
  %247 = fmul fast float %246, 8.000000e-01
  %248 = insertelement <3 x float> poison, float %247, i64 0
  %249 = shufflevector <3 x float> %248, <3 x float> poison, <3 x i32> zeroinitializer
  %250 = fadd fast <3 x float> %243, %249
  %251 = insertelement <3 x float> poison, float %220, i64 0
  %252 = shufflevector <3 x float> %251, <3 x float> poison, <3 x i32> zeroinitializer
  %253 = fmul fast <3 x float> %250, %252
  %254 = fadd fast <3 x float> %253, %91
  %255 = add nsw i32 %92, 1
  %256 = icmp eq i32 %255, 2
  br i1 %256, label %87, label %90, !llvm.loop !38

257:                                              ; preds = %70, %9
  %258 = phi <4 x float> [ %86, %70 ], [ zeroinitializer, %9 ]
  ret <4 x float> %258
}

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #12
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #12
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #12
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #5

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %0) unnamed_addr #6 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #4
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #10
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = fmul fast <2 x float> %2, <float 1.233400e+02, float 4.562100e+02>
  %9 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %8, i32 0) #10
  %10 = fadd fast <2 x float> %9, splat (float 4.532000e+01)
  %11 = tail call fast float @air.dot.v2f32(<2 x float> %9, <2 x float> %10) #4
  %12 = insertelement <2 x float> poison, float %11, i64 0
  %13 = shufflevector <2 x float> %12, <2 x float> poison, <2 x i32> zeroinitializer
  %14 = fadd fast <2 x float> %13, %9
  %15 = extractelement <2 x float> %14, i64 0
  %16 = extractelement <2 x float> %14, i64 1
  %17 = fmul fast float %15, %16
  %18 = tail call fast float @air.fast_fract.f32(float %17) #4
  %19 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %20 = fmul fast <2 x float> %19, <float 1.233400e+02, float 4.562100e+02>
  %21 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %20, i32 0) #10
  %22 = fadd fast <2 x float> %21, splat (float 4.532000e+01)
  %23 = tail call fast float @air.dot.v2f32(<2 x float> %21, <2 x float> %22) #4
  %24 = insertelement <2 x float> poison, float %23, i64 0
  %25 = shufflevector <2 x float> %24, <2 x float> poison, <2 x i32> zeroinitializer
  %26 = fadd fast <2 x float> %25, %21
  %27 = extractelement <2 x float> %26, i64 0
  %28 = extractelement <2 x float> %26, i64 1
  %29 = fmul fast float %27, %28
  %30 = tail call fast float @air.fast_fract.f32(float %29) #4
  %31 = extractelement <2 x float> %7, i64 0
  %32 = tail call fast float @air.mix.f32(float %18, float %30, float %31) #4
  %33 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %34 = fmul fast <2 x float> %33, <float 1.233400e+02, float 4.562100e+02>
  %35 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %34, i32 0) #10
  %36 = fadd fast <2 x float> %35, splat (float 4.532000e+01)
  %37 = tail call fast float @air.dot.v2f32(<2 x float> %35, <2 x float> %36) #4
  %38 = insertelement <2 x float> poison, float %37, i64 0
  %39 = shufflevector <2 x float> %38, <2 x float> poison, <2 x i32> zeroinitializer
  %40 = fadd fast <2 x float> %39, %35
  %41 = extractelement <2 x float> %40, i64 0
  %42 = extractelement <2 x float> %40, i64 1
  %43 = fmul fast float %41, %42
  %44 = tail call fast float @air.fast_fract.f32(float %43) #4
  %45 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %46 = fmul fast <2 x float> %45, <float 1.233400e+02, float 4.562100e+02>
  %47 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %46, i32 0) #10
  %48 = fadd fast <2 x float> %47, splat (float 4.532000e+01)
  %49 = tail call fast float @air.dot.v2f32(<2 x float> %47, <2 x float> %48) #4
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fadd fast <2 x float> %51, %47
  %53 = extractelement <2 x float> %52, i64 0
  %54 = extractelement <2 x float> %52, i64 1
  %55 = fmul fast float %53, %54
  %56 = tail call fast float @air.fast_fract.f32(float %55) #4
  %57 = tail call fast float @air.mix.f32(float %44, float %56, float %31) #4
  %58 = extractelement <2 x float> %7, i64 1
  %59 = tail call fast float @air.mix.f32(float %32, float %57, float %58) #4
  ret float %59
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #7 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #7 align 2 {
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
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #8 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = extractelement <4 x float> %9, i64 3
  %11 = fcmp fast ogt float %10, f0x3C23D70A
  br i1 %11, label %12, label %17

12:                                               ; preds = %6
  %13 = shufflevector <4 x float> %9, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %14 = shufflevector <4 x float> %9, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %15 = fdiv fast <3 x float> %13, %14
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  br label %17

17:                                               ; preds = %12, %6
  %18 = phi fast <3 x float> [ %16, %12 ], [ zeroinitializer, %6 ]
  %19 = extractvalue { <4 x float>, i8 } %7, 0
  %20 = extractelement <4 x float> %19, i64 3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #11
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

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #6 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #7 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #8 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #9 = { convergent nobuiltin "no-builtins" }
attributes #10 = { nounwind }
attributes #11 = { convergent nounwind willreturn memory(argmem: read) }
attributes #12 = { nounwind memory(none) }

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
!15 = !{ptr @pl_fireflies_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_fireflies_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
!38 = distinct !{!38, !37}
