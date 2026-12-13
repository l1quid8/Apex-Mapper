; ModuleID = 'air/049.bc'
source_filename = "pl_flames_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_flames_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) readonly captures(none) %2, ptr addrspace(1) readnone captures(none) %3, ptr addrspace(1) %4, ptr addrspace(1) readnone captures(none) %5, ptr addrspace(1) readnone captures(none) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %11 = extractvalue { <4 x float>, i8 } %10, 0
  %12 = extractelement <4 x float> %11, i64 3
  %13 = fcmp fast olt float %12, 4.000000e-03
  br i1 %13, label %220, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %16 = load <4 x float>, ptr addrspace(2) %15, align 16, !alias.scope !30, !noalias !33
  %17 = extractelement <4 x float> %16, i64 0
  %18 = extractelement <4 x float> %16, i64 1
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !30, !noalias !33
  %21 = extractelement <4 x float> %20, i64 1
  %22 = tail call fast float @air.fast_fmax.f32(float %21, float f0x3C23D70A) #5
  %23 = extractelement <4 x float> %20, i64 2
  %24 = extractelement <4 x float> %20, i64 3
  %25 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %26 = load <4 x float>, ptr addrspace(2) %25, align 16, !alias.scope !30, !noalias !33
  %27 = extractelement <4 x float> %26, i64 0
  %28 = extractelement <4 x float> %26, i64 1
  %29 = extractelement <4 x float> %26, i64 2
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
  %41 = shufflevector <4 x float> %0, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %42 = fmul fast <2 x float> %41, <float 4.563580e+01, float f0x4328CC36>
  %43 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %42, i32 0) #8
  %44 = fadd fast <2 x float> %43, splat (float 4.532000e+01)
  %45 = tail call fast float @air.dot.v2f32(<2 x float> %43, <2 x float> %44) #5
  %46 = insertelement <2 x float> poison, float %45, i64 0
  %47 = shufflevector <2 x float> %46, <2 x float> poison, <2 x i32> zeroinitializer
  %48 = fadd fast <2 x float> %47, %43
  %49 = extractelement <2 x float> %48, i64 0
  %50 = extractelement <2 x float> %48, i64 1
  %51 = fmul fast float %49, %50
  %52 = tail call fast float @air.fast_fract.f32(float %51) #5
  %53 = fmul fast float %17, 2.200000e+00
  %54 = fmul fast float %17, 3.700000e+00
  %55 = fmul fast float %17, f0x3F333333
  %56 = fadd fast float %27, f0xBF733333
  %57 = fmul fast float %17, 4.000000e+00
  %58 = fmul fast float %24, 2.000000e+00
  %59 = fmul fast float %23, 2.000000e-02
  br label %144

60:                                               ; preds = %144
  %61 = fmul fast float %217, %28
  %62 = tail call fast float @air.fast_clamp.f32(float %61, float 0.000000e+00, float 1.500000e+00) #5
  %63 = fmul fast float %62, f0x4036DB6E
  %64 = tail call fast float @air.fast_clamp.f32(float %63, float 0.000000e+00, float 1.000000e+00) #5
  %65 = fmul fast float %64, %64
  %66 = fmul fast float %64, 2.000000e+00
  %67 = fsub fast float 3.000000e+00, %66
  %68 = fmul fast float %65, %67
  %69 = insertelement <3 x float> poison, float %68, i64 0
  %70 = shufflevector <3 x float> %69, <3 x float> poison, <3 x i32> zeroinitializer
  %71 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> zeroinitializer, <3 x float> <float 7.500000e-01, float 8.000000e-02, float 2.000000e-02>, <3 x float> %70) #5
  %72 = fadd fast float %62, -3.000000e-01
  %73 = fmul fast float %72, f0x40200001
  %74 = tail call fast float @air.fast_clamp.f32(float %73, float 0.000000e+00, float 1.000000e+00) #5
  %75 = fmul fast float %74, %74
  %76 = fmul fast float %74, 2.000000e+00
  %77 = fsub fast float 3.000000e+00, %76
  %78 = fmul fast float %75, %77
  %79 = insertelement <3 x float> poison, float %78, i64 0
  %80 = shufflevector <3 x float> %79, <3 x float> poison, <3 x i32> zeroinitializer
  %81 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %71, <3 x float> <float 1.000000e+00, float 4.500000e-01, float 5.000000e-02>, <3 x float> %80) #5
  %82 = fadd fast float %62, -6.500000e-01
  %83 = fmul fast float %82, f0x4036DB6D
  %84 = tail call fast float @air.fast_clamp.f32(float %83, float 0.000000e+00, float 1.000000e+00) #5
  %85 = fmul fast float %84, %84
  %86 = fmul fast float %84, 2.000000e+00
  %87 = fsub fast float 3.000000e+00, %86
  %88 = fmul fast float %85, %87
  %89 = insertelement <3 x float> poison, float %88, i64 0
  %90 = shufflevector <3 x float> %89, <3 x float> poison, <3 x i32> zeroinitializer
  %91 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %81, <3 x float> <float 1.000000e+00, float 8.500000e-01, float 3.500000e-01>, <3 x float> %90) #5
  %92 = fadd fast float %62, -1.000000e+00
  %93 = fmul fast float %92, f0x40200001
  %94 = tail call fast float @air.fast_clamp.f32(float %93, float 0.000000e+00, float 1.000000e+00) #5
  %95 = fmul fast float %94, %94
  %96 = fmul fast float %94, 2.000000e+00
  %97 = fsub fast float 3.000000e+00, %96
  %98 = fmul fast float %95, %97
  %99 = insertelement <3 x float> poison, float %98, i64 0
  %100 = shufflevector <3 x float> %99, <3 x float> poison, <3 x i32> zeroinitializer
  %101 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %91, <3 x float> <float 1.000000e+00, float 1.000000e+00, float 9.200000e-01>, <3 x float> %100) #5
  %102 = fmul fast float %29, 6.283200e+00
  %103 = tail call fast float @air.dot.v3f32(<3 x float> %101, <3 x float> <float 2.990000e-01, float 5.870000e-01, float 1.140000e-01>) #5
  %104 = tail call fast float @air.dot.v3f32(<3 x float> %101, <3 x float> <float 5.960000e-01, float -2.740000e-01, float -3.220000e-01>) #5
  %105 = tail call fast float @air.dot.v3f32(<3 x float> %101, <3 x float> <float 2.110000e-01, float -5.230000e-01, float 3.120000e-01>) #5
  %106 = tail call fast float @air.fast_cos.f32(float %102) #5
  %107 = tail call fast float @air.fast_sin.f32(float %102) #5
  %108 = fmul fast float %106, %104
  %109 = fmul fast float %107, %105
  %110 = fsub fast float %108, %109
  %111 = fmul fast float %107, %104
  %112 = fmul fast float %106, %105
  %113 = fadd fast float %111, %112
  %114 = fmul fast float %110, f0x3F74BC6A
  %115 = fadd fast float %114, %103
  %116 = fmul fast float %113, f0x3F1EF9DB
  %117 = fadd fast float %115, %116
  %118 = insertelement <3 x float> undef, float %117, i64 0
  %119 = fmul fast float %110, -2.720000e-01
  %120 = fmul fast float %113, -6.470000e-01
  %121 = fadd fast float %120, %103
  %122 = fadd fast float %121, %119
  %123 = insertelement <3 x float> %118, float %122, i64 1
  %124 = fmul fast float %110, -1.106000e+00
  %125 = fadd fast float %124, %103
  %126 = fmul fast float %113, 1.703000e+00
  %127 = fadd fast float %125, %126
  %128 = insertelement <3 x float> %123, float %127, i64 2
  %129 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %128, <3 x float> zeroinitializer) #5
  %130 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %129, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %131 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #5
  %132 = insertelement <3 x float> poison, float %131, i64 0
  %133 = shufflevector <3 x float> %132, <3 x float> poison, <3 x i32> zeroinitializer
  %134 = shufflevector <4 x float> %16, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %135 = fmul fast <3 x float> %130, %134
  %136 = fmul fast <3 x float> %135, %133
  %137 = shufflevector <3 x float> %136, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %138 = extractelement <3 x float> %136, i64 0
  %139 = extractelement <3 x float> %136, i64 1
  %140 = extractelement <3 x float> %136, i64 2
  %141 = tail call fast float @air.fast_fmax.f32(float %139, float %140) #5
  %142 = tail call fast float @air.fast_fmax.f32(float %138, float %141) #5
  %143 = insertelement <4 x float> %137, float %142, i64 3
  br label %220

144:                                              ; preds = %144, %39
  %145 = phi float [ 0.000000e+00, %39 ], [ %217, %144 ]
  %146 = phi i32 [ 0, %39 ], [ %218, %144 ]
  %147 = tail call fast float @air.convert.f.f32.s.i32(i32 %146) #5
  %148 = fadd fast float %147, %52
  %149 = fmul fast float %148, f0x3D924925
  %150 = fmul fast float %149, %22
  %151 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %150, i64 1
  %152 = fadd fast <2 x float> %151, %40
  %153 = extractelement <2 x float> %152, i64 0
  %154 = fmul fast float %153, 1.800000e+01
  %155 = insertelement <2 x float> undef, float %154, i64 0
  %156 = extractelement <2 x float> %152, i64 1
  %157 = fmul fast float %156, 1.000000e+01
  %158 = fadd fast float %157, %53
  %159 = insertelement <2 x float> %155, float %158, i64 1
  %160 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %159) #9
  %161 = fadd fast float %160, -5.000000e-01
  %162 = fmul fast float %153, 4.100000e+01
  %163 = fadd fast float %162, 7.000000e+00
  %164 = insertelement <2 x float> undef, float %163, i64 0
  %165 = fmul fast float %156, 2.300000e+01
  %166 = fadd fast float %165, %54
  %167 = insertelement <2 x float> %164, float %166, i64 1
  %168 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %167) #9
  %169 = fadd fast float %168, -5.000000e-01
  %170 = fmul fast float %161, 3.000000e-02
  %171 = fmul fast float %169, 1.200000e-02
  %172 = fadd fast float %171, %170
  %173 = fmul fast float %58, %172
  %174 = fmul fast float %156, 6.000000e+00
  %175 = fadd fast float %174, %55
  %176 = tail call fast float @air.fast_sin.f32(float %175) #5
  %177 = fmul fast float %59, %176
  %178 = fadd fast float %173, %177
  %179 = fmul fast float %178, %149
  %180 = fadd fast float %179, %153
  %181 = insertelement <2 x float> %152, float %180, i64 0
  %182 = fmul fast float %156, %18
  %183 = insertelement <2 x float> %181, float %182, i64 1
  %184 = fdiv fast float %180, %18
  %185 = insertelement <2 x float> %181, float %184, i64 0
  %186 = select fast i1 %30, <2 x float> %185, <2 x float> %183
  %187 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %186, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %188 = extractvalue { <4 x float>, i8 } %187, 0
  %189 = extractelement <4 x float> %188, i64 0
  %190 = fmul fast float %189, f0x42F9FFFF
  %191 = tail call fast float @air.fast_clamp.f32(float %190, float 0.000000e+00, float 1.000000e+00) #5
  %192 = fmul fast float %191, %191
  %193 = fmul fast float %191, 2.000000e+00
  %194 = fsub fast float 3.000000e+00, %193
  %195 = fmul fast float %192, %194
  %196 = fsub fast float 1.000000e+00, %195
  %197 = extractelement <4 x float> %188, i64 3
  %198 = fadd fast float %56, %197
  %199 = fmul fast float %198, f0x41200004
  %200 = tail call fast float @air.fast_clamp.f32(float %199, float 0.000000e+00, float 1.000000e+00) #5
  %201 = fmul fast float %200, 2.000000e+00
  %202 = fsub fast float 3.000000e+00, %201
  %203 = fmul fast float %180, 3.000000e+01
  %204 = insertelement <2 x float> undef, float %203, i64 0
  %205 = insertelement <2 x float> %204, float %57, i64 1
  %206 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %205) #9
  %207 = fmul fast float %206, 4.500000e-01
  %208 = fadd fast float %207, 5.500000e-01
  %209 = fsub fast float 1.000000e+00, %149
  %210 = tail call fast float @air.fast_pow.f32(float %209, float 1.600000e+00) #5
  %211 = fmul fast float %200, %200
  %212 = fmul fast float %211, 3.500000e-01
  %213 = fmul fast float %212, %202
  %214 = fmul fast float %213, %210
  %215 = fmul fast float %214, %196
  %216 = fmul fast float %215, %208
  %217 = fadd fast float %216, %145
  %218 = add nuw nsw i32 %146, 1
  %219 = icmp eq i32 %218, 14
  br i1 %219, label %60, label %144, !llvm.loop !35

220:                                              ; preds = %60, %9
  %221 = phi <4 x float> [ %143, %60 ], [ zeroinitializer, %9 ]
  ret <4 x float> %221
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %0) unnamed_addr #2 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #5
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #8
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = fmul fast <2 x float> %2, <float 1.233400e+02, float 4.562100e+02>
  %9 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %8, i32 0) #8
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
  %21 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %20, i32 0) #8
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
  %35 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %34, i32 0) #8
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
  %47 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %46, i32 0) #8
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
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #10
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #10
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #10
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent nounwind willreturn memory(argmem: read) }
attributes #8 = { nounwind }
attributes #9 = { convergent nobuiltin "no-builtins" }
attributes #10 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!29}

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
!15 = !{ptr @pl_flames_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22, !23, !24, !25, !26, !27}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"depthMap"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"photo", !"air.arg_unused"}
!23 = !{i32 4, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"fieldMap"}
!24 = !{i32 5, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"infoMap", !"air.arg_unused"}
!25 = !{i32 6, !"air.texture", !"air.location_index", i32 4, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"flowMap", !"air.arg_unused"}
!26 = !{i32 7, !"air.texture", !"air.location_index", i32 5, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"cornerMap", !"air.arg_unused"}
!27 = !{i32 8, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !28, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pl_Uniforms", !"air.arg_name", !"u"}
!28 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB", i32 48, i32 16, i32 0, !"float4", !"field"}
!29 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!30 = !{!31}
!31 = distinct !{!31, !32, !"air-alias-scope-arg(8)"}
!32 = distinct !{!32, !"air-alias-scopes(pl_flames_fragment)"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"air-alias-scope-textures"}
!35 = distinct !{!35, !36}
!36 = !{!"llvm.loop.mustprogress"}
