; ModuleID = 'air/047.bc'
source_filename = "pl_hatch_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_hatch_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #9
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = fcmp fast olt float %11, 4.000000e-03
  br i1 %12, label %148, label %13

13:                                               ; preds = %9
  %14 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 10
  %15 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 8
  %16 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 5
  %17 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 2
  %18 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !31, !noalias !34
  %21 = extractelement <4 x float> %20, i64 0
  %22 = extractelement <4 x float> %20, i64 1
  %23 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %24 = load <4 x float>, ptr addrspace(2) %23, align 16, !alias.scope !31, !noalias !34
  %25 = extractelement <4 x float> %24, i64 1
  %26 = tail call fast float @air.fast_fmax.f32(float %25, float 2.000000e-03) #6
  %27 = extractelement <4 x float> %24, i64 2
  %28 = extractelement <4 x float> %24, i64 3
  %29 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %30 = load <4 x float>, ptr addrspace(2) %29, align 16, !alias.scope !31, !noalias !34
  %31 = extractelement <4 x float> %30, i64 0
  %32 = extractelement <4 x float> %30, i64 2
  %33 = fmul fast float %31, 8.000000e+00
  %34 = fadd fast float %33, 2.000000e+00
  %35 = fmul fast float %34, %21
  %36 = tail call fast float @air.fast_floor.f32(float %35) #6
  %37 = fmul fast float %36, 1.652300e+02
  %38 = tail call fast float @air.fast_sin.f32(float %37) #6
  %39 = fmul fast float %38, f0x472AEE8C
  %40 = tail call fast float @air.fast_fract.f32(float %39) #6
  %41 = insertelement <2 x float> undef, float %40, i64 0
  %42 = fmul fast float %36, 3.431700e+02
  %43 = fadd fast float %42, 1.271000e+02
  %44 = tail call fast float @air.fast_sin.f32(float %43) #6
  %45 = fmul fast float %44, f0x472AEE8C
  %46 = tail call fast float @air.fast_fract.f32(float %45) #6
  %47 = insertelement <2 x float> %41, float %46, i64 1
  %48 = fadd fast <2 x float> %47, splat (float -5.000000e-01)
  %49 = insertelement <2 x float> poison, float %26, i64 0
  %50 = shufflevector <2 x float> %49, <2 x float> poison, <2 x i32> zeroinitializer
  %51 = shufflevector <4 x float> %30, <4 x float> undef, <2 x i32> zeroinitializer
  %52 = fmul fast <2 x float> %51, %50
  %53 = fmul fast <2 x float> %52, %48
  %54 = fcmp fast ult float %22, 1.000000e+00
  br i1 %54, label %59, label %55

55:                                               ; preds = %13
  %56 = extractelement <2 x float> %1, i64 1
  %57 = fdiv fast float %56, %22
  %58 = insertelement <2 x float> %1, float %57, i64 1
  br label %63

59:                                               ; preds = %13
  %60 = extractelement <2 x float> %1, i64 0
  %61 = fmul fast float %22, %60
  %62 = insertelement <2 x float> %1, float %61, i64 0
  br label %63

63:                                               ; preds = %59, %55
  %64 = phi fast <2 x float> [ %58, %55 ], [ %62, %59 ]
  %65 = fadd fast <2 x float> %64, %53
  %66 = tail call fast float @air.fast_clamp.f32(float %15, float 0.000000e+00, float 1.000000e+00) #6
  %67 = tail call fast float @air.fast_fmax.f32(float %32, float 1.000000e-01) #6
  %68 = fdiv fast float 1.000000e+00, %67
  %69 = tail call fast float @air.fast_pow.f32(float %66, float %68) #6
  %70 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %71 = extractvalue { <4 x float>, i8 } %70, 0
  %72 = shufflevector <4 x float> %71, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %73 = fmul fast <2 x float> %72, splat (float 2.000000e+00)
  %74 = fadd fast <2 x float> %73, splat (float -1.000000e+00)
  %75 = extractelement <2 x float> %74, i64 1
  %76 = extractelement <2 x float> %74, i64 0
  %77 = tail call fast float @air.fast_atan2.f32(float %75, float %76) #6
  %78 = fmul fast float %77, 5.000000e-01
  %79 = tail call fast float @air.fast_cos.f32(float %78) #6
  %80 = tail call fast float @air.fast_sin.f32(float %78) #6
  %81 = tail call fast float @air.fast_atan2.f32(float %80, float %79) #6
  %82 = fadd fast float %81, 3.141590e+00
  %83 = tail call fast float @air.fast_fmod.f32(float %82, float 3.141590e+00) #6
  %84 = fmul fast float %83, f0x4022F98C
  %85 = tail call fast float @air.fast_floor.f32(float %84) #6
  %86 = fsub fast float %84, %85
  %87 = fmul fast float %85, 3.927000e-01
  %88 = tail call fast fastcc float @_ZL8pl_hatchDv2_fffffff(<2 x float> noundef %65, float noundef %87, float noundef %26, float noundef %27, float noundef %69, float noundef %31, float noundef %36) #9
  %89 = fadd fast float %85, 1.000000e+00
  %90 = tail call fast float @air.fast_fmod.f32(float %89, float 8.000000e+00) #6
  %91 = fmul fast float %90, 3.927000e-01
  %92 = tail call fast fastcc float @_ZL8pl_hatchDv2_fffffff(<2 x float> noundef %65, float noundef %91, float noundef %26, float noundef %27, float noundef %69, float noundef %31, float noundef %36) #9
  %93 = tail call fast float @air.mix.f32(float %88, float %92, float %86) #6
  %94 = tail call fast fastcc float @_ZL8pl_hatchDv2_fffffff(<2 x float> noundef %65, float noundef f0x3F490FF9, float noundef %26, float noundef %27, float noundef %69, float noundef %31, float noundef %36) #9
  %95 = fadd fast float %14, 3.000000e-01
  %96 = fmul fast float %28, %95
  %97 = tail call fast float @air.fast_clamp.f32(float %96, float 0.000000e+00, float 1.000000e+00) #6
  %98 = tail call fast float @air.mix.f32(float %94, float %93, float %97) #6
  %99 = tail call fast float @air.fwidth.f32(float %17) #11
  %100 = tail call fast float @air.fast_fmax.f32(float %99, float 4.000000e-04) #6
  %101 = fmul fast float %100, 1.500000e+00
  %102 = fadd fast float %17, -1.200000e-03
  %103 = fdiv fast float %102, %101
  %104 = tail call fast float @air.fast_clamp.f32(float %103, float 0.000000e+00, float 1.000000e+00) #6
  %105 = fmul fast float %104, %104
  %106 = fmul fast float %104, 2.000000e+00
  %107 = fsub fast float 3.000000e+00, %106
  %108 = fmul fast float %105, %107
  %109 = fsub fast float 1.000000e+00, %108
  %110 = fadd fast float %16, -1.500000e-01
  %111 = fmul fast float %110, f0x40D55555
  %112 = tail call fast float @air.fast_clamp.f32(float %111, float 0.000000e+00, float 1.000000e+00) #6
  %113 = fmul fast float %112, %112
  %114 = fmul fast float %112, 2.000000e+00
  %115 = fsub fast float 3.000000e+00, %114
  %116 = fmul fast float %113, %115
  %117 = fmul fast float %116, %109
  %118 = tail call fast float @air.dot.v3f32(<3 x float> %18, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #6
  %119 = insertelement <3 x float> poison, float %118, i64 0
  %120 = shufflevector <3 x float> %119, <3 x float> poison, <3 x i32> zeroinitializer
  %121 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %120, <3 x float> %18, <3 x float> splat (float 1.300000e+00)) #6
  %122 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %121, <3 x float> zeroinitializer) #6
  %123 = fmul fast <3 x float> %122, splat (float 1.200000e+00)
  %124 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %123, <3 x float> splat (float 1.000000e-01)) #6
  %125 = shufflevector <4 x float> %30, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %126 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float f0x3F733333, float 9.300000e-01, float f0x3F6147AE>, <3 x float> %124, <3 x float> %125) #6
  %127 = fmul fast float %69, 4.500000e-01
  %128 = fadd fast float %127, 5.500000e-01
  %129 = fmul fast float %98, %128
  %130 = tail call fast float @air.fast_fmax.f32(float %129, float %117) #6
  %131 = insertelement <3 x float> poison, float %130, i64 0
  %132 = shufflevector <3 x float> %131, <3 x float> poison, <3 x i32> zeroinitializer
  %133 = fmul fast <3 x float> %132, %126
  %134 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %133, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
  %135 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #6
  %136 = insertelement <3 x float> poison, float %135, i64 0
  %137 = shufflevector <3 x float> %136, <3 x float> poison, <3 x i32> zeroinitializer
  %138 = shufflevector <4 x float> %20, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %139 = fmul fast <3 x float> %134, %138
  %140 = fmul fast <3 x float> %139, %137
  %141 = shufflevector <3 x float> %140, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %142 = extractelement <3 x float> %140, i64 0
  %143 = extractelement <3 x float> %140, i64 1
  %144 = extractelement <3 x float> %140, i64 2
  %145 = tail call fast float @air.fast_fmax.f32(float %143, float %144) #6
  %146 = tail call fast float @air.fast_fmax.f32(float %142, float %145) #6
  %147 = insertelement <4 x float> %141, float %146, i64 3
  br label %148

148:                                              ; preds = %63, %9
  %149 = phi <4 x float> [ %147, %63 ], [ zeroinitializer, %9 ]
  ret <4 x float> %149
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pl_hatchDv2_fffffff(<2 x float> noundef %0, float noundef %1, float noundef %2, float noundef %3, float noundef %4, float noundef %5, float noundef %6) unnamed_addr #3 {
  %8 = fmul fast <2 x float> %0, splat (float 4.000000e+01)
  %9 = fmul fast float %6, 5.000000e-01
  %10 = insertelement <2 x float> poison, float %9, i64 0
  %11 = shufflevector <2 x float> %10, <2 x float> poison, <2 x i32> zeroinitializer
  %12 = fadd fast <2 x float> %11, %8
  %13 = fmul fast float %5, 3.500000e-01
  %14 = fadd fast float %4, -1.500000e-01
  br label %15

15:                                               ; preds = %20, %7
  %16 = phi float [ 0.000000e+00, %7 ], [ %76, %20 ]
  %17 = phi i32 [ 0, %7 ], [ %77, %20 ]
  %18 = tail call fast float @air.convert.f.f32.s.i32(i32 %17) #6
  %19 = fcmp fast ult float %18, %3
  br i1 %19, label %20, label %79

20:                                               ; preds = %15
  %21 = icmp eq i32 %17, 1
  %22 = icmp eq i32 %17, 2
  %23 = select fast i1 %22, float f0x3F490FF9, float 0.000000e+00
  %24 = select fast i1 %21, float 1.570800e+00, float %23
  %25 = fadd fast float %24, %1
  %26 = tail call fast float @air.fast_sin.f32(float %25) #6
  %27 = fneg fast float %26
  %28 = insertelement <2 x float> undef, float %27, i64 0
  %29 = tail call fast float @air.fast_cos.f32(float %25) #6
  %30 = insertelement <2 x float> %28, float %29, i64 1
  %31 = tail call fast float @air.dot.v2f32(<2 x float> %0, <2 x float> %30) #6
  %32 = fdiv fast float %31, %2
  %33 = fmul fast float %18, 1.300000e+01
  %34 = insertelement <2 x float> poison, float %33, i64 0
  %35 = shufflevector <2 x float> %34, <2 x float> poison, <2 x i32> zeroinitializer
  %36 = fadd fast <2 x float> %12, %35
  %37 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %36) #9
  %38 = fadd fast float %37, -5.000000e-01
  %39 = fmul fast float %13, %38
  %40 = fadd fast float %39, %32
  %41 = tail call fast float @air.fwidth.f32(float %40) #11
  %42 = fmul fast float %41, 1.500000e+00
  %43 = tail call fast float @air.fast_fract.f32(float %40) #6
  %44 = fadd fast float %43, -5.000000e-01
  %45 = tail call fast float @air.fast_fabs.f32(float %44) #6
  %46 = fadd fast float %45, -8.000000e-02
  %47 = fdiv fast float %46, %42
  %48 = tail call fast float @air.fast_clamp.f32(float %47, float 0.000000e+00, float 1.000000e+00) #6
  %49 = fmul fast float %48, %48
  %50 = fmul fast float %48, 2.000000e+00
  %51 = fsub fast float 3.000000e+00, %50
  %52 = fmul fast float %49, %51
  %53 = fsub fast float 1.000000e+00, %52
  %54 = fmul fast float %40, 1.500000e-01
  %55 = insertelement <2 x float> undef, float %54, i64 0
  %56 = insertelement <2 x float> undef, float %29, i64 0
  %57 = insertelement <2 x float> %56, float %26, i64 1
  %58 = tail call fast float @air.dot.v2f32(<2 x float> %0, <2 x float> %57) #6
  %59 = fmul fast float %58, 3.000000e+01
  %60 = fmul fast float %18, 7.000000e+00
  %61 = fadd fast float %59, %60
  %62 = insertelement <2 x float> %55, float %61, i64 1
  %63 = tail call fast fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %62) #9
  %64 = fcmp fast oge float %63, 8.000000e-02
  %65 = tail call fast float @air.convert.f.f32.u.i1(i1 %64) #6
  %66 = fmul fast float %18, -2.500000e-01
  %67 = fadd fast float %14, %66
  %68 = fmul fast float %67, f0x41055556
  %69 = tail call fast float @air.fast_clamp.f32(float %68, float 0.000000e+00, float 1.000000e+00) #6
  %70 = fmul fast float %69, 2.000000e+00
  %71 = fsub fast float 3.000000e+00, %70
  %72 = fmul fast float %69, %69
  %73 = fmul fast float %72, %65
  %74 = fmul fast float %73, %53
  %75 = fmul fast float %74, %71
  %76 = tail call fast float @air.fast_fmax.f32(float %16, float %75) #6
  %77 = add nuw nsw i32 %17, 1
  %78 = icmp eq i32 %77, 3
  br i1 %78, label %79, label %15, !llvm.loop !36

79:                                               ; preds = %20, %15
  %80 = phi float [ %16, %15 ], [ %76, %20 ]
  ret float %80
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind
define internal fastcc float @_ZL8pl_noiseDv2_f(<2 x float> noundef %0) unnamed_addr #3 {
  %2 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %0) #6
  %3 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 0) #12
  %4 = fmul fast <2 x float> %3, %3
  %5 = fmul fast <2 x float> %3, splat (float 2.000000e+00)
  %6 = fsub fast <2 x float> splat (float 3.000000e+00), %5
  %7 = fmul fast <2 x float> %4, %6
  %8 = fmul fast <2 x float> %2, <float 1.233400e+02, float 4.562100e+02>
  %9 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %8, i32 0) #12
  %10 = fadd fast <2 x float> %9, splat (float 4.532000e+01)
  %11 = tail call fast float @air.dot.v2f32(<2 x float> %9, <2 x float> %10) #6
  %12 = insertelement <2 x float> poison, float %11, i64 0
  %13 = shufflevector <2 x float> %12, <2 x float> poison, <2 x i32> zeroinitializer
  %14 = fadd fast <2 x float> %13, %9
  %15 = extractelement <2 x float> %14, i64 0
  %16 = extractelement <2 x float> %14, i64 1
  %17 = fmul fast float %15, %16
  %18 = tail call fast float @air.fast_fract.f32(float %17) #6
  %19 = fadd fast <2 x float> %2, <float 1.000000e+00, float 0.000000e+00>
  %20 = fmul fast <2 x float> %19, <float 1.233400e+02, float 4.562100e+02>
  %21 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %20, i32 0) #12
  %22 = fadd fast <2 x float> %21, splat (float 4.532000e+01)
  %23 = tail call fast float @air.dot.v2f32(<2 x float> %21, <2 x float> %22) #6
  %24 = insertelement <2 x float> poison, float %23, i64 0
  %25 = shufflevector <2 x float> %24, <2 x float> poison, <2 x i32> zeroinitializer
  %26 = fadd fast <2 x float> %25, %21
  %27 = extractelement <2 x float> %26, i64 0
  %28 = extractelement <2 x float> %26, i64 1
  %29 = fmul fast float %27, %28
  %30 = tail call fast float @air.fast_fract.f32(float %29) #6
  %31 = extractelement <2 x float> %7, i64 0
  %32 = tail call fast float @air.mix.f32(float %18, float %30, float %31) #6
  %33 = fadd fast <2 x float> %2, <float 0.000000e+00, float 1.000000e+00>
  %34 = fmul fast <2 x float> %33, <float 1.233400e+02, float 4.562100e+02>
  %35 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %34, i32 0) #12
  %36 = fadd fast <2 x float> %35, splat (float 4.532000e+01)
  %37 = tail call fast float @air.dot.v2f32(<2 x float> %35, <2 x float> %36) #6
  %38 = insertelement <2 x float> poison, float %37, i64 0
  %39 = shufflevector <2 x float> %38, <2 x float> poison, <2 x i32> zeroinitializer
  %40 = fadd fast <2 x float> %39, %35
  %41 = extractelement <2 x float> %40, i64 0
  %42 = extractelement <2 x float> %40, i64 1
  %43 = fmul fast float %41, %42
  %44 = tail call fast float @air.fast_fract.f32(float %43) #6
  %45 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %46 = fmul fast <2 x float> %45, <float 1.233400e+02, float 4.562100e+02>
  %47 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %46, i32 0) #12
  %48 = fadd fast <2 x float> %47, splat (float 4.532000e+01)
  %49 = tail call fast float @air.dot.v2f32(<2 x float> %47, <2 x float> %48) #6
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fadd fast <2 x float> %51, %47
  %53 = extractelement <2 x float> %52, i64 0
  %54 = extractelement <2 x float> %52, i64 1
  %55 = fmul fast float %53, %54
  %56 = tail call fast float @air.fast_fract.f32(float %55) #6
  %57 = tail call fast float @air.mix.f32(float %44, float %56, float %31) #6
  %58 = extractelement <2 x float> %7, i64 1
  %59 = tail call fast float @air.mix.f32(float %32, float %57, float %58) #6
  ret float %59
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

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
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmod.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #7

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #8 {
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
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #6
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
attributes #2 = { convergent mustprogress nounwind willreturn }
attributes #3 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #4 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind willreturn memory(none) }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #8 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #9 = { convergent nobuiltin "no-builtins" }
attributes #10 = { convergent nounwind willreturn memory(argmem: read) }
attributes #11 = { convergent nounwind willreturn }
attributes #12 = { nounwind }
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
!15 = !{ptr @pl_hatch_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_hatch_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
