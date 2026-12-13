; ModuleID = 'air/044.bc'
source_filename = "pl_mosaic_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_mosaic_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #8
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = fcmp fast olt float %11, 4.000000e-03
  br i1 %12, label %242, label %13

13:                                               ; preds = %9
  %14 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %15 = load <4 x float>, ptr addrspace(2) %14, align 16, !alias.scope !31, !noalias !34
  %16 = extractelement <4 x float> %15, i64 0
  %17 = extractelement <4 x float> %15, i64 1
  %18 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %19 = load <4 x float>, ptr addrspace(2) %18, align 16, !alias.scope !31, !noalias !34
  %20 = extractelement <4 x float> %19, i64 1
  %21 = tail call fast float @air.fast_fmax.f32(float %20, float 4.000000e-03) #4
  %22 = extractelement <4 x float> %19, i64 2
  %23 = extractelement <4 x float> %19, i64 3
  %24 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %25 = load <4 x float>, ptr addrspace(2) %24, align 16, !alias.scope !31, !noalias !34
  %26 = extractelement <4 x float> %25, i64 0
  %27 = extractelement <4 x float> %25, i64 1
  %28 = extractelement <4 x float> %25, i64 2
  %29 = fcmp fast ult float %17, 1.000000e+00
  br i1 %29, label %34, label %30

30:                                               ; preds = %13
  %31 = extractelement <2 x float> %1, i64 1
  %32 = fdiv fast float %31, %17
  %33 = insertelement <2 x float> %1, float %32, i64 1
  br label %38

34:                                               ; preds = %13
  %35 = extractelement <2 x float> %1, i64 0
  %36 = fmul fast float %17, %35
  %37 = insertelement <2 x float> %1, float %36, i64 0
  br label %38

38:                                               ; preds = %34, %30
  %39 = phi fast <2 x float> [ %33, %30 ], [ %37, %34 ]
  %40 = insertelement <2 x float> poison, float %21, i64 0
  %41 = shufflevector <2 x float> %40, <2 x float> poison, <2 x i32> zeroinitializer
  %42 = fdiv fast <2 x float> %39, %41
  %43 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %42) #4
  %44 = fmul fast float %16, 5.000000e-02
  %45 = fmul fast float %44, %23
  %46 = insertelement <2 x float> poison, float %45, i64 0
  %47 = shufflevector <2 x float> %46, <2 x float> poison, <2 x i32> zeroinitializer
  %48 = fmul fast <2 x float> %47, <float 1.000000e+00, float 1.300000e+00>
  br label %49

49:                                               ; preds = %184, %38
  %50 = phi float [ 8.000000e+00, %38 ], [ %239, %184 ]
  %51 = phi float [ 8.000000e+00, %38 ], [ %238, %184 ]
  %52 = phi <2 x float> [ zeroinitializer, %38 ], [ %237, %184 ]
  %53 = phi <2 x float> [ zeroinitializer, %38 ], [ %236, %184 ]
  %54 = phi i32 [ -1, %38 ], [ %185, %184 ]
  %55 = tail call fast float @air.convert.f.f32.s.i32(i32 %54) #4
  br label %187

56:                                               ; preds = %184
  %57 = fadd fast <2 x float> %236, splat (float 3.100000e+00)
  %58 = fmul fast <2 x float> %57, <float 1.233400e+02, float 4.562100e+02>
  %59 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %58, i32 0) #9
  %60 = fadd fast <2 x float> %59, splat (float 4.532000e+01)
  %61 = tail call fast float @air.dot.v2f32(<2 x float> %59, <2 x float> %60) #4
  %62 = insertelement <2 x float> poison, float %61, i64 0
  %63 = shufflevector <2 x float> %62, <2 x float> poison, <2 x i32> zeroinitializer
  %64 = fadd fast <2 x float> %63, %59
  %65 = extractelement <2 x float> %64, i64 0
  %66 = extractelement <2 x float> %64, i64 1
  %67 = fmul fast float %65, %66
  %68 = tail call fast float @air.fast_fract.f32(float %67) #4
  %69 = fmul fast <2 x float> %237, %41
  br i1 %29, label %74, label %70

70:                                               ; preds = %56
  %71 = extractelement <2 x float> %69, i64 1
  %72 = fmul fast float %71, %17
  %73 = insertelement <2 x float> %69, float %72, i64 1
  br label %78

74:                                               ; preds = %56
  %75 = extractelement <2 x float> %69, i64 0
  %76 = fdiv fast float %75, %17
  %77 = insertelement <2 x float> %69, float %76, i64 0
  br label %78

78:                                               ; preds = %74, %70
  %79 = phi fast <2 x float> [ %73, %70 ], [ %77, %74 ]
  %80 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %79, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %81 = extractvalue { <4 x float>, i8 } %80, 0
  %82 = extractelement <4 x float> %81, i64 3
  %83 = fcmp fast ogt float %82, f0x3C23D70A
  br i1 %83, label %84, label %89

84:                                               ; preds = %78
  %85 = shufflevector <4 x float> %81, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %86 = shufflevector <4 x float> %81, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %87 = fdiv fast <3 x float> %85, %86
  %88 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %87, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  br label %89

89:                                               ; preds = %84, %78
  %90 = phi fast <3 x float> [ %88, %84 ], [ zeroinitializer, %78 ]
  %91 = fadd fast float %68, -5.000000e-01
  %92 = fmul fast float %27, 3.000000e+00
  %93 = fmul fast float %92, %91
  %94 = tail call fast float @air.dot.v3f32(<3 x float> %90, <3 x float> <float 2.990000e-01, float 5.870000e-01, float 1.140000e-01>) #4
  %95 = tail call fast float @air.dot.v3f32(<3 x float> %90, <3 x float> <float 5.960000e-01, float -2.740000e-01, float -3.220000e-01>) #4
  %96 = tail call fast float @air.dot.v3f32(<3 x float> %90, <3 x float> <float 2.110000e-01, float -5.230000e-01, float 3.120000e-01>) #4
  %97 = tail call fast float @air.fast_cos.f32(float %93) #4
  %98 = tail call fast float @air.fast_sin.f32(float %93) #4
  %99 = fmul fast float %97, %95
  %100 = fmul fast float %98, %96
  %101 = fsub fast float %99, %100
  %102 = fmul fast float %98, %95
  %103 = fmul fast float %97, %96
  %104 = fadd fast float %102, %103
  %105 = fmul fast float %101, f0x3F74BC6A
  %106 = fadd fast float %105, %94
  %107 = fmul fast float %104, f0x3F1EF9DB
  %108 = fadd fast float %106, %107
  %109 = insertelement <3 x float> undef, float %108, i64 0
  %110 = fmul fast float %101, -2.720000e-01
  %111 = fmul fast float %104, -6.470000e-01
  %112 = fadd fast float %111, %94
  %113 = fadd fast float %112, %110
  %114 = insertelement <3 x float> %109, float %113, i64 1
  %115 = fmul fast float %101, -1.106000e+00
  %116 = fadd fast float %115, %94
  %117 = fmul fast float %104, 1.703000e+00
  %118 = fadd fast float %116, %117
  %119 = insertelement <3 x float> %114, float %118, i64 2
  %120 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %119, <3 x float> zeroinitializer) #4
  %121 = tail call fast float @air.dot.v3f32(<3 x float> %120, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %122 = insertelement <3 x float> poison, float %121, i64 0
  %123 = shufflevector <3 x float> %122, <3 x float> poison, <3 x i32> zeroinitializer
  %124 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %123, <3 x float> %120, <3 x float> splat (float 1.350000e+00)) #4
  %125 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %124, <3 x float> zeroinitializer) #4
  %126 = tail call fast float @air.dot.v2f32(<2 x float> %69, <2 x float> <float f0x3F333333, float 4.000000e-01>) #4
  %127 = fmul fast float %126, 1.500000e+00
  %128 = fmul fast float %16, 1.200000e-01
  %129 = fsub fast float %127, %128
  %130 = tail call fast float @air.fast_fract.f32(float %129) #4
  %131 = fadd fast float %130, -5.000000e-01
  %132 = tail call fast float @air.fast_fabs.f32(float %131) #4
  %133 = fmul fast float %132, 2.000000e+00
  %134 = fsub fast float 1.000000e+00, %133
  %135 = tail call fast float @air.fast_pow.f32(float %134, float 1.200000e+01) #4
  %136 = fmul fast float %68, 4.000000e+01
  %137 = fmul fast float %16, f0x3F333333
  %138 = fadd fast float %136, %137
  %139 = tail call fast float @air.fast_sin.f32(float %138) #4
  %140 = fmul fast float %139, 1.500000e-01
  %141 = fadd fast float %140, 8.500000e-01
  %142 = fsub fast float %238, %239
  %143 = fmul fast float %22, 1.200000e-01
  %144 = tail call fast float @air.fwidth.f32(float %142) #11
  %145 = fmul fast float %144, 1.500000e+00
  %146 = fsub fast float %142, %143
  %147 = fdiv fast float %146, %145
  %148 = tail call fast float @air.fast_clamp.f32(float %147, float 0.000000e+00, float 1.000000e+00) #4
  %149 = fmul fast float %148, %148
  %150 = fmul fast float %148, 2.000000e+00
  %151 = fsub fast float 3.000000e+00, %150
  %152 = fmul fast float %149, %151
  %153 = fsub fast float 1.000000e+00, %152
  %154 = insertelement <3 x float> poison, float %141, i64 0
  %155 = shufflevector <3 x float> %154, <3 x float> poison, <3 x i32> zeroinitializer
  %156 = fmul fast <3 x float> %155, %125
  %157 = fmul fast float %26, 6.000000e-01
  %158 = fmul fast float %157, %135
  %159 = insertelement <3 x float> poison, float %158, i64 0
  %160 = shufflevector <3 x float> %159, <3 x float> poison, <3 x i32> zeroinitializer
  %161 = fadd fast <3 x float> %156, %160
  %162 = insertelement <3 x float> poison, float %152, i64 0
  %163 = shufflevector <3 x float> %162, <3 x float> poison, <3 x i32> zeroinitializer
  %164 = fmul fast <3 x float> %163, %161
  %165 = fmul fast float %153, %28
  %166 = insertelement <3 x float> poison, float %165, i64 0
  %167 = shufflevector <3 x float> %166, <3 x float> poison, <3 x i32> zeroinitializer
  %168 = fmul fast <3 x float> %167, <float 1.000000e+00, float 8.000000e-01, float 4.500000e-01>
  %169 = fadd fast <3 x float> %168, %164
  %170 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %169, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %171 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %172 = insertelement <3 x float> poison, float %171, i64 0
  %173 = shufflevector <3 x float> %172, <3 x float> poison, <3 x i32> zeroinitializer
  %174 = shufflevector <4 x float> %15, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %175 = fmul fast <3 x float> %170, %174
  %176 = fmul fast <3 x float> %175, %173
  %177 = shufflevector <3 x float> %176, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %178 = extractelement <3 x float> %176, i64 0
  %179 = extractelement <3 x float> %176, i64 1
  %180 = extractelement <3 x float> %176, i64 2
  %181 = tail call fast float @air.fast_fmax.f32(float %179, float %180) #4
  %182 = tail call fast float @air.fast_fmax.f32(float %178, float %181) #4
  %183 = insertelement <4 x float> %177, float %182, i64 3
  br label %242

184:                                              ; preds = %235
  %185 = add nsw i32 %54, 1
  %186 = icmp eq i32 %185, 2
  br i1 %186, label %56, label %49, !llvm.loop !36

187:                                              ; preds = %235, %49
  %188 = phi float [ %50, %49 ], [ %239, %235 ]
  %189 = phi float [ %51, %49 ], [ %238, %235 ]
  %190 = phi <2 x float> [ %52, %49 ], [ %237, %235 ]
  %191 = phi <2 x float> [ %53, %49 ], [ %236, %235 ]
  %192 = phi i32 [ -1, %49 ], [ %240, %235 ]
  %193 = tail call fast float @air.convert.f.f32.s.i32(i32 %192) #4
  %194 = insertelement <2 x float> undef, float %193, i64 0
  %195 = insertelement <2 x float> %194, float %55, i64 1
  %196 = fadd fast <2 x float> %195, %43
  %197 = fmul fast <2 x float> %196, <float 1.233400e+02, float 4.562100e+02>
  %198 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %197, i32 0) #9
  %199 = fadd fast <2 x float> %198, splat (float 4.532000e+01)
  %200 = tail call fast float @air.dot.v2f32(<2 x float> %198, <2 x float> %199) #4
  %201 = insertelement <2 x float> poison, float %200, i64 0
  %202 = shufflevector <2 x float> %201, <2 x float> poison, <2 x i32> zeroinitializer
  %203 = fadd fast <2 x float> %202, %198
  %204 = extractelement <2 x float> %203, i64 0
  %205 = extractelement <2 x float> %203, i64 1
  %206 = fmul fast float %204, %205
  %207 = tail call fast float @air.fast_fract.f32(float %206) #4
  %208 = insertelement <2 x float> undef, float %207, i64 0
  %209 = fadd fast <2 x float> %196, splat (float 3.170000e+01)
  %210 = fmul fast <2 x float> %209, <float 1.233400e+02, float 4.562100e+02>
  %211 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %210, i32 0) #9
  %212 = fadd fast <2 x float> %211, splat (float 4.532000e+01)
  %213 = tail call fast float @air.dot.v2f32(<2 x float> %211, <2 x float> %212) #4
  %214 = insertelement <2 x float> poison, float %213, i64 0
  %215 = shufflevector <2 x float> %214, <2 x float> poison, <2 x i32> zeroinitializer
  %216 = fadd fast <2 x float> %215, %211
  %217 = extractelement <2 x float> %216, i64 0
  %218 = extractelement <2 x float> %216, i64 1
  %219 = fmul fast float %217, %218
  %220 = tail call fast float @air.fast_fract.f32(float %219) #4
  %221 = insertelement <2 x float> %208, float %220, i64 1
  %222 = fadd fast <2 x float> %196, splat (float 5.000000e-01)
  %223 = fadd fast <2 x float> %221, %48
  %224 = fmul fast <2 x float> %223, splat (float 6.283200e+00)
  %225 = tail call fast <2 x float> @air.fast_sin.v2f32(<2 x float> %224) #4
  %226 = fmul fast <2 x float> %225, splat (float 4.000000e-01)
  %227 = fadd fast <2 x float> %222, %226
  %228 = fsub fast <2 x float> %42, %227
  %229 = tail call fast float @air.dot.v2f32(<2 x float> %228, <2 x float> %228) #4
  %230 = tail call fast float @air.fast_sqrt.f32(float %229) #4
  %231 = fcmp fast olt float %230, %188
  br i1 %231, label %235, label %232

232:                                              ; preds = %187
  %233 = fcmp fast olt float %230, %189
  br i1 %233, label %234, label %235

234:                                              ; preds = %232
  br label %235

235:                                              ; preds = %234, %232, %187
  %236 = phi <2 x float> [ %191, %234 ], [ %191, %232 ], [ %196, %187 ]
  %237 = phi <2 x float> [ %190, %234 ], [ %190, %232 ], [ %227, %187 ]
  %238 = phi float [ %230, %234 ], [ %189, %232 ], [ %188, %187 ]
  %239 = phi float [ %188, %234 ], [ %188, %232 ], [ %230, %187 ]
  %240 = add nsw i32 %192, 1
  %241 = icmp eq i32 %240, 2
  br i1 %241, label %184, label %187, !llvm.loop !38

242:                                              ; preds = %89, %9
  %243 = phi <4 x float> [ %183, %89 ], [ zeroinitializer, %9 ]
  ret <4 x float> %243
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_sin.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #2 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #2 align 2 {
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
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #7 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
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
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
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
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #8 = { convergent nobuiltin "no-builtins" }
attributes #9 = { nounwind }
attributes #10 = { convergent nounwind willreturn memory(argmem: read) }
attributes #11 = { convergent nounwind willreturn }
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
!15 = !{ptr @pl_mosaic_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_mosaic_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
!38 = distinct !{!38, !37}
