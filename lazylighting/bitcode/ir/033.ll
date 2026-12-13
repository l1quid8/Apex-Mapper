; ModuleID = 'air/033.bc'
source_filename = "pl_brushflow_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_brushflow_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #8
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %13 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 10
  %14 = fcmp fast olt float %11, 4.000000e-03
  br i1 %14, label %191, label %15

15:                                               ; preds = %9
  %16 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %17 = load <4 x float>, ptr addrspace(2) %16, align 16, !alias.scope !31, !noalias !34
  %18 = extractelement <4 x float> %17, i64 0
  %19 = extractelement <4 x float> %17, i64 1
  %20 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %21 = load <4 x float>, ptr addrspace(2) %20, align 16, !alias.scope !31, !noalias !34
  %22 = extractelement <4 x float> %21, i64 1
  %23 = extractelement <4 x float> %21, i64 3
  %24 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %25 = load <4 x float>, ptr addrspace(2) %24, align 16, !alias.scope !31, !noalias !34
  %26 = extractelement <4 x float> %25, i64 1
  %27 = fmul fast float %22, 1.000000e-01
  %28 = fcmp fast ult float %19, 1.000000e+00
  %29 = fmul fast float %18, 3.000000e-02
  %30 = insertelement <2 x float> poison, float %29, i64 0
  %31 = insertelement <2 x float> poison, float %27, i64 0
  %32 = shufflevector <2 x float> %31, <2 x float> poison, <2 x i32> zeroinitializer
  %33 = fmul fast float %18, 5.000000e-01
  %34 = shufflevector <4 x float> %21, <4 x float> undef, <2 x i32> <i32 2, i32 2>
  %35 = fadd fast <2 x float> %30, <float 1.700000e+00, float poison>
  %36 = shufflevector <2 x float> %35, <2 x float> poison, <2 x i32> zeroinitializer
  %37 = fmul fast float %23, 6.283200e+00
  br label %38

38:                                               ; preds = %95, %15
  %39 = phi float [ 0.000000e+00, %15 ], [ %188, %95 ]
  %40 = phi float [ 0.000000e+00, %15 ], [ %189, %95 ]
  %41 = phi i32 [ -1, %15 ], [ %96, %95 ]
  br label %98

42:                                               ; preds = %95
  %43 = extractelement <4 x float> %25, i64 2
  %44 = tail call fast float @air.fast_fmax.f32(float %189, float 1.000000e-03) #5
  %45 = fdiv fast float %188, %44
  %46 = fadd fast float %45, -5.000000e-01
  %47 = fmul fast float %26, 3.000000e+00
  %48 = fmul fast float %47, %46
  %49 = fadd fast float %48, 5.000000e-01
  %50 = tail call fast float @air.fast_clamp.f32(float %49, float 0.000000e+00, float 1.000000e+00) #5
  %51 = fadd fast float %43, 1.000000e+00
  %52 = tail call fast float @air.dot.v3f32(<3 x float> %12, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #5
  %53 = insertelement <3 x float> poison, float %52, i64 0
  %54 = shufflevector <3 x float> %53, <3 x float> poison, <3 x i32> zeroinitializer
  %55 = insertelement <3 x float> poison, float %51, i64 0
  %56 = shufflevector <3 x float> %55, <3 x float> poison, <3 x i32> zeroinitializer
  %57 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %54, <3 x float> %12, <3 x float> %56) #5
  %58 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %57, <3 x float> zeroinitializer) #5
  %59 = fmul fast float %43, 3.000000e-01
  %60 = fadd fast float %59, 8.000000e-01
  %61 = insertelement <3 x float> poison, float %60, i64 0
  %62 = shufflevector <3 x float> %61, <3 x float> poison, <3 x i32> zeroinitializer
  %63 = fmul fast <3 x float> %58, %62
  %64 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %63, <3 x float> splat (float 5.000000e-02)) #5
  %65 = shufflevector <4 x float> %25, <4 x float> undef, <3 x i32> zeroinitializer
  %66 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 9.200000e-01, float f0x3F733333, float 1.000000e+00>, <3 x float> %64, <3 x float> %65) #5
  %67 = fadd fast float %50, -2.000000e-01
  %68 = fmul fast float %67, f0x3FB6DB6E
  %69 = tail call fast float @air.fast_clamp.f32(float %68, float 0.000000e+00, float 1.000000e+00) #5
  %70 = fmul fast float %69, 2.000000e+00
  %71 = fsub fast float 3.000000e+00, %70
  %72 = fmul fast float %13, 2.375000e-01
  %73 = fadd fast float %72, 7.125000e-01
  %74 = fmul fast float %69, %69
  %75 = fmul fast float %74, %73
  %76 = fmul fast float %75, %71
  %77 = fadd fast float %76, 1.200000e-01
  %78 = insertelement <3 x float> poison, float %77, i64 0
  %79 = shufflevector <3 x float> %78, <3 x float> poison, <3 x i32> zeroinitializer
  %80 = fmul fast <3 x float> %79, %66
  %81 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %80, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %82 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #5
  %83 = insertelement <3 x float> poison, float %82, i64 0
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> zeroinitializer
  %85 = shufflevector <4 x float> %17, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %86 = fmul fast <3 x float> %81, %85
  %87 = fmul fast <3 x float> %86, %84
  %88 = shufflevector <3 x float> %87, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %89 = extractelement <3 x float> %87, i64 0
  %90 = extractelement <3 x float> %87, i64 1
  %91 = extractelement <3 x float> %87, i64 2
  %92 = tail call fast float @air.fast_fmax.f32(float %90, float %91) #5
  %93 = tail call fast float @air.fast_fmax.f32(float %89, float %92) #5
  %94 = insertelement <4 x float> %88, float %93, i64 3
  br label %191

95:                                               ; preds = %183
  %96 = add nsw i32 %41, 2
  %97 = icmp slt i32 %41, 0
  br i1 %97, label %38, label %42, !llvm.loop !36

98:                                               ; preds = %183, %38
  %99 = phi float [ %39, %38 ], [ %188, %183 ]
  %100 = phi float [ %40, %38 ], [ %189, %183 ]
  %101 = phi <2 x float> [ %1, %38 ], [ %164, %183 ]
  %102 = phi <2 x float> [ zeroinitializer, %38 ], [ %152, %183 ]
  %103 = phi i32 [ 0, %38 ], [ %166, %183 ]
  %104 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %101, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %105 = extractvalue { <4 x float>, i8 } %104, 0
  %106 = shufflevector <4 x float> %105, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %107 = fmul fast <2 x float> %106, splat (float 2.000000e+00)
  %108 = fadd fast <2 x float> %107, splat (float -1.000000e+00)
  %109 = extractelement <2 x float> %108, i64 1
  %110 = extractelement <2 x float> %108, i64 0
  %111 = tail call fast float @air.fast_atan2.f32(float %109, float %110) #5
  %112 = fmul fast float %111, 5.000000e-01
  %113 = tail call fast float @air.fast_cos.f32(float %112) #5
  %114 = tail call fast float @air.fast_sin.f32(float %112) #5
  br i1 %28, label %119, label %115

115:                                              ; preds = %98
  %116 = extractelement <2 x float> %101, i64 1
  %117 = fdiv fast float %116, %19
  %118 = insertelement <2 x float> %101, float %117, i64 1
  br label %123

119:                                              ; preds = %98
  %120 = extractelement <2 x float> %101, i64 0
  %121 = fmul fast float %120, %19
  %122 = insertelement <2 x float> %101, float %121, i64 0
  br label %123

123:                                              ; preds = %119, %115
  %124 = phi fast <2 x float> [ %118, %115 ], [ %122, %119 ]
  %125 = fmul fast <2 x float> %124, splat (float 3.000000e+00)
  %126 = fadd fast <2 x float> %36, %125
  %127 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %126) #8
  %128 = fadd fast float %127, -5.000000e-01
  %129 = fmul fast float %37, %128
  %130 = tail call fast float @air.fast_cos.f32(float %129) #5
  %131 = fmul fast float %130, %113
  %132 = tail call fast float @air.fast_sin.f32(float %129) #5
  %133 = fmul fast float %132, %114
  %134 = fsub fast float %131, %133
  %135 = insertelement <2 x float> undef, float %134, i64 0
  %136 = fmul fast float %132, %113
  %137 = fmul fast float %130, %114
  %138 = fadd fast float %136, %137
  %139 = insertelement <2 x float> %135, float %138, i64 1
  %140 = icmp eq i32 %103, 0
  br i1 %140, label %141, label %146

141:                                              ; preds = %123
  %142 = tail call fast float @air.convert.f.f32.s.i32(i32 %41) #5
  %143 = insertelement <2 x float> poison, float %142, i64 0
  %144 = shufflevector <2 x float> %143, <2 x float> poison, <2 x i32> zeroinitializer
  %145 = fmul fast <2 x float> %144, %139
  br label %151

146:                                              ; preds = %123
  %147 = tail call fast float @air.dot.v2f32(<2 x float> %139, <2 x float> %102) #5
  %148 = fcmp fast olt float %147, 0.000000e+00
  br i1 %148, label %149, label %151

149:                                              ; preds = %146
  %150 = fneg fast <2 x float> %139
  br label %151

151:                                              ; preds = %149, %146, %141
  %152 = phi <2 x float> [ %145, %141 ], [ %150, %149 ], [ %139, %146 ]
  %153 = fmul fast <2 x float> %152, %32
  br i1 %28, label %158, label %154

154:                                              ; preds = %151
  %155 = extractelement <2 x float> %153, i64 1
  %156 = fmul fast float %155, %19
  %157 = insertelement <2 x float> %153, float %156, i64 1
  br label %162

158:                                              ; preds = %151
  %159 = extractelement <2 x float> %153, i64 0
  %160 = fdiv fast float %159, %19
  %161 = insertelement <2 x float> %153, float %160, i64 0
  br label %162

162:                                              ; preds = %158, %154
  %163 = phi fast <2 x float> [ %157, %154 ], [ %161, %158 ]
  %164 = fadd fast <2 x float> %163, %101
  %165 = tail call fast float @air.convert.f.f32.s.i32(i32 %41) #5
  %166 = add nuw nsw i32 %103, 1
  %167 = tail call fast float @air.convert.f.f32.s.i32(i32 %166) #5
  %168 = fmul fast float %165, 1.000000e-01
  %169 = fmul fast float %168, %167
  %170 = fsub fast float %169, %33
  %171 = fmul fast float %170, 6.283200e+00
  %172 = tail call fast float @air.fast_cos.f32(float %171) #5
  %173 = fmul fast float %172, 5.000000e-01
  %174 = fadd fast float %173, 5.000000e-01
  br i1 %28, label %179, label %175

175:                                              ; preds = %162
  %176 = extractelement <2 x float> %164, i64 1
  %177 = fdiv fast float %176, %19
  %178 = insertelement <2 x float> %164, float %177, i64 1
  br label %183

179:                                              ; preds = %162
  %180 = extractelement <2 x float> %164, i64 0
  %181 = fmul fast float %180, %19
  %182 = insertelement <2 x float> %164, float %181, i64 0
  br label %183

183:                                              ; preds = %179, %175
  %184 = phi fast <2 x float> [ %178, %175 ], [ %182, %179 ]
  %185 = fmul fast <2 x float> %184, %34
  %186 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %185) #8
  %187 = fmul fast float %186, %174
  %188 = fadd fast float %187, %99
  %189 = fadd fast float %174, %100
  %190 = icmp eq i32 %166, 10
  br i1 %190, label %95, label %98, !llvm.loop !38

191:                                              ; preds = %42, %9
  %192 = phi <4 x float> [ %94, %42 ], [ zeroinitializer, %9 ]
  ret <4 x float> %192
}

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %0) unnamed_addr #1 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #5
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #10
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = fmul fast <2 x float> %2, <float 1.233400e+02, float 4.562100e+02>
  %9 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %8, i32 0) #10
  %10 = fadd fast <2 x float> %9, splat (float 4.532000e+01)
  %11 = tail call fast float @air.dot.v2f32(<2 x float> %9, <2 x float> %10) #5
  %12 = insertelement <2 x float> poison, float %11, i64 0
  %13 = shufflevector <2 x float> %12, <2 x float> poison, <2 x i32> zeroinitializer
  %14 = fadd fast <2 x float> %13, %9
  %15 = extractelement <2 x float> %14, i64 0
  %16 = extractelement <2 x float> %14, i64 1
  %17 = fmul fast float %15, %16
  %18 = tail call fast float @air.fast_fract.f32(float %17) #5
  %19 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %20 = fmul fast <2 x float> %19, <float 1.233400e+02, float 4.562100e+02>
  %21 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %20, i32 0) #10
  %22 = fadd fast <2 x float> %21, splat (float 4.532000e+01)
  %23 = tail call fast float @air.dot.v2f32(<2 x float> %21, <2 x float> %22) #5
  %24 = insertelement <2 x float> poison, float %23, i64 0
  %25 = shufflevector <2 x float> %24, <2 x float> poison, <2 x i32> zeroinitializer
  %26 = fadd fast <2 x float> %25, %21
  %27 = extractelement <2 x float> %26, i64 0
  %28 = extractelement <2 x float> %26, i64 1
  %29 = fmul fast float %27, %28
  %30 = tail call fast float @air.fast_fract.f32(float %29) #5
  %31 = extractelement <2 x float> %7, i64 0
  %32 = tail call fast float @air.mix.f32(float %18, float %30, float %31) #5
  %33 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %34 = fmul fast <2 x float> %33, <float 1.233400e+02, float 4.562100e+02>
  %35 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %34, i32 0) #10
  %36 = fadd fast <2 x float> %35, splat (float 4.532000e+01)
  %37 = tail call fast float @air.dot.v2f32(<2 x float> %35, <2 x float> %36) #5
  %38 = insertelement <2 x float> poison, float %37, i64 0
  %39 = shufflevector <2 x float> %38, <2 x float> poison, <2 x i32> zeroinitializer
  %40 = fadd fast <2 x float> %39, %35
  %41 = extractelement <2 x float> %40, i64 0
  %42 = extractelement <2 x float> %40, i64 1
  %43 = fmul fast float %41, %42
  %44 = tail call fast float @air.fast_fract.f32(float %43) #5
  %45 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %46 = fmul fast <2 x float> %45, <float 1.233400e+02, float 4.562100e+02>
  %47 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %46, i32 0) #10
  %48 = fadd fast <2 x float> %47, splat (float 4.532000e+01)
  %49 = tail call fast float @air.dot.v2f32(<2 x float> %47, <2 x float> %48) #5
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fadd fast <2 x float> %51, %47
  %53 = extractelement <2 x float> %52, i64 0
  %54 = extractelement <2 x float> %52, i64 1
  %55 = fmul fast float %53, %54
  %56 = tail call fast float @air.fast_fract.f32(float %55) #5
  %57 = tail call fast float @air.mix.f32(float %44, float %56, float %31) #5
  %58 = extractelement <2 x float> %7, i64 1
  %59 = tail call fast float @air.mix.f32(float %32, float %57, float %58) #5
  ret float %59
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #2

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #3 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #3 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #4 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #11
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #11
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #11
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #2

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #2

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #7 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = extractelement <4 x float> %9, i64 3
  %11 = fcmp fast ogt float %10, f0x3C23D70A
  br i1 %11, label %12, label %17

12:                                               ; preds = %6
  %13 = shufflevector <4 x float> %9, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %14 = shufflevector <4 x float> %9, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %15 = fdiv fast <3 x float> %13, %14
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  br label %17

17:                                               ; preds = %12, %6
  %18 = phi fast <3 x float> [ %16, %12 ], [ zeroinitializer, %6 ]
  %19 = extractvalue { <4 x float>, i8 } %7, 0
  %20 = extractelement <4 x float> %19, i64 3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #9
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
attributes #1 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #8 = { convergent nobuiltin "no-builtins" }
attributes #9 = { convergent nounwind willreturn memory(argmem: read) }
attributes #10 = { nounwind }
attributes #11 = { nounwind memory(none) }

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
!15 = !{ptr @pl_brushflow_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_brushflow_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
!38 = distinct !{!38, !37}
