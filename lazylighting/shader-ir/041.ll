; ModuleID = 'air/041.bc'
source_filename = "pl_raking_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <4 x float> @pl_raking_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #3
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %13 = fcmp fast olt float %11, 4.000000e-03
  br i1 %13, label %183, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %16 = load <4 x float>, ptr addrspace(2) %15, align 16, !alias.scope !31, !noalias !34
  %17 = extractelement <4 x float> %16, i64 0
  %18 = extractelement <4 x float> %16, i64 1
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !31, !noalias !34
  %21 = extractelement <4 x float> %20, i64 1
  %22 = extractelement <4 x float> %20, i64 2
  %23 = extractelement <4 x float> %20, i64 3
  %24 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %25 = load <4 x float>, ptr addrspace(2) %24, align 16, !alias.scope !31, !noalias !34
  %26 = extractelement <4 x float> %25, i64 2
  %27 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 3
  %28 = load <4 x float>, ptr addrspace(2) %27, align 16, !alias.scope !31, !noalias !34
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = extractelement <4 x float> %30, i64 3
  %32 = extractelement <4 x float> %30, i64 2
  %33 = tail call fast float @air.mix.f32(float %31, float %32, float %26) #5
  %34 = extractelement <4 x float> %28, i64 0
  %35 = insertelement <2 x float> <float poison, float 0.000000e+00>, float %34, i64 0
  %36 = fsub fast <2 x float> %1, %35
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %36, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %38 = extractvalue { <4 x float>, i8 } %37, 0
  %39 = extractelement <4 x float> %38, i64 3
  %40 = extractelement <4 x float> %38, i64 2
  %41 = tail call fast float @air.mix.f32(float %39, float %40, float %26) #5
  %42 = fadd fast <2 x float> %35, %1
  %43 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %42, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %44 = extractvalue { <4 x float>, i8 } %43, 0
  %45 = extractelement <4 x float> %44, i64 3
  %46 = extractelement <4 x float> %44, i64 2
  %47 = tail call fast float @air.mix.f32(float %45, float %46, float %26) #5
  %48 = extractelement <4 x float> %28, i64 1
  %49 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %48, i64 1
  %50 = fsub fast <2 x float> %1, %49
  %51 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %50, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %52 = extractvalue { <4 x float>, i8 } %51, 0
  %53 = extractelement <4 x float> %52, i64 3
  %54 = extractelement <4 x float> %52, i64 2
  %55 = tail call fast float @air.mix.f32(float %53, float %54, float %26) #5
  %56 = fadd fast <2 x float> %49, %1
  %57 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %56, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %58 = extractvalue { <4 x float>, i8 } %57, 0
  %59 = extractelement <4 x float> %58, i64 3
  %60 = extractelement <4 x float> %58, i64 2
  %61 = tail call fast float @air.mix.f32(float %59, float %60, float %26) #5
  %62 = fsub fast float %41, %47
  %63 = fmul fast float %22, 6.000000e+00
  %64 = fmul fast float %63, %62
  %65 = fsub fast float %55, %61
  %66 = fmul fast float %63, %65
  %67 = insertelement <3 x float> <float poison, float poison, float 1.000000e+00>, float %64, i64 0
  %68 = insertelement <3 x float> %67, float %66, i64 1
  %69 = tail call fast float @air.dot.v3f32(<3 x float> %68, <3 x float> %68) #5
  %70 = tail call fast float @air.fast_rsqrt.f32(float %69) #5
  %71 = insertelement <3 x float> poison, float %70, i64 0
  %72 = shufflevector <3 x float> %71, <3 x float> poison, <3 x i32> zeroinitializer
  %73 = fmul fast <3 x float> %72, %68
  %74 = fmul fast float %17, 3.500000e-01
  %75 = tail call fast float @air.fast_cos.f32(float %74) #5
  %76 = insertelement <3 x float> undef, float %75, i64 0
  %77 = tail call fast float @air.fast_sin.f32(float %74) #5
  %78 = insertelement <3 x float> %76, float %77, i64 1
  %79 = fmul fast float %21, 2.000000e+00
  %80 = insertelement <3 x float> %78, float %79, i64 2
  %81 = tail call fast float @air.dot.v3f32(<3 x float> %80, <3 x float> %80) #5
  %82 = tail call fast float @air.fast_rsqrt.f32(float %81) #5
  %83 = insertelement <3 x float> poison, float %82, i64 0
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> zeroinitializer
  %85 = fmul fast <3 x float> %84, %80
  %86 = tail call fast float @air.dot.v3f32(<3 x float> %73, <3 x float> %85) #5
  %87 = extractelement <3 x float> %85, i64 2
  %88 = fsub fast float %86, %87
  %89 = fmul fast float %88, 2.500000e+00
  %90 = fadd fast float %89, 5.000000e-01
  %91 = shufflevector <3 x float> %85, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %92 = tail call fast float @air.dot.v2f32(<2 x float> %91, <2 x float> %91) #5
  %93 = tail call fast float @air.fast_sqrt.f32(float %92) #5
  %94 = tail call fast float @air.fast_fmax.f32(float %93, float f0x38D1B717) #5
  %95 = insertelement <2 x float> poison, float %94, i64 0
  %96 = fmul fast float %23, 1.200000e-02
  %97 = fadd fast float %96, 3.000000e-03
  %98 = fmul fast float %22, 2.000000e-02
  %99 = fdiv fast <2 x float> <float 1.000000e+00, float poison>, %95
  %100 = shufflevector <2 x float> %99, <2 x float> poison, <2 x i32> zeroinitializer
  %101 = fcmp fast ult float %18, 1.000000e+00
  %102 = fmul fast float %22, 5.000000e-03
  %103 = fadd fast float %102, f0x38D1B717
  %104 = fmul fast <2 x float> %100, %91
  br label %149

105:                                              ; preds = %165
  %106 = extractelement <4 x float> %25, i64 0
  %107 = tail call fast float @air.fast_clamp.f32(float %90, float 0.000000e+00, float 1.000000e+00) #5
  %108 = fmul fast float %23, 8.500000e-01
  %109 = fmul fast float %108, %180
  %110 = fsub fast float 1.000000e+00, %109
  %111 = shufflevector <4 x float> %25, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %112 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> <float 7.500000e-01, float 8.500000e-01, float 1.000000e+00>, <3 x float> <float 1.000000e+00, float 7.800000e-01, float 5.000000e-01>, <3 x float> %111) #5
  %113 = fadd fast <3 x float> %85, <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>
  %114 = tail call fast float @air.dot.v3f32(<3 x float> %113, <3 x float> %113) #5
  %115 = tail call fast float @air.fast_rsqrt.f32(float %114) #5
  %116 = insertelement <3 x float> poison, float %115, i64 0
  %117 = shufflevector <3 x float> %116, <3 x float> poison, <3 x i32> zeroinitializer
  %118 = fmul fast <3 x float> %117, %113
  %119 = tail call fast float @air.dot.v3f32(<3 x float> %73, <3 x float> %118) #5
  %120 = tail call fast float @air.fast_clamp.f32(float %119, float 0.000000e+00, float 1.000000e+00) #5
  %121 = tail call fast float @air.fast_pow.f32(float %120, float 6.000000e+01) #5
  %122 = fmul fast float %110, %106
  %123 = fmul fast float %122, %121
  %124 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %12, <3 x float> splat (float 4.000000e-02)) #5
  %125 = insertelement <3 x float> poison, float %107, i64 0
  %126 = insertelement <3 x float> poison, float %110, i64 0
  %127 = fmul fast <3 x float> %125, <float 1.400000e+00, float poison, float poison>
  %128 = fmul fast <3 x float> %127, %126
  %129 = shufflevector <3 x float> %128, <3 x float> poison, <3 x i32> zeroinitializer
  %130 = fmul fast <3 x float> %129, %124
  %131 = insertelement <3 x float> poison, float %123, i64 0
  %132 = shufflevector <3 x float> %131, <3 x float> poison, <3 x i32> zeroinitializer
  %133 = fadd fast <3 x float> %130, %132
  %134 = fmul fast <3 x float> %133, %112
  %135 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %134, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %136 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #5
  %137 = insertelement <3 x float> poison, float %136, i64 0
  %138 = shufflevector <3 x float> %137, <3 x float> poison, <3 x i32> zeroinitializer
  %139 = shufflevector <4 x float> %16, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %140 = fmul fast <3 x float> %135, %139
  %141 = fmul fast <3 x float> %140, %138
  %142 = shufflevector <3 x float> %141, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %143 = extractelement <3 x float> %141, i64 0
  %144 = extractelement <3 x float> %141, i64 1
  %145 = extractelement <3 x float> %141, i64 2
  %146 = tail call fast float @air.fast_fmax.f32(float %144, float %145) #5
  %147 = tail call fast float @air.fast_fmax.f32(float %143, float %146) #5
  %148 = insertelement <4 x float> %142, float %147, i64 3
  br label %183

149:                                              ; preds = %165, %14
  %150 = phi float [ 0.000000e+00, %14 ], [ %180, %165 ]
  %151 = phi i32 [ 1, %14 ], [ %181, %165 ]
  %152 = tail call fast float @air.convert.f.f32.s.i32(i32 %151) #5
  %153 = fmul fast float %152, %97
  %154 = insertelement <2 x float> poison, float %153, i64 0
  %155 = shufflevector <2 x float> %154, <2 x float> poison, <2 x i32> zeroinitializer
  %156 = fmul fast <2 x float> %104, %155
  br i1 %101, label %161, label %157

157:                                              ; preds = %149
  %158 = extractelement <2 x float> %156, i64 1
  %159 = fmul fast float %158, %18
  %160 = insertelement <2 x float> %156, float %159, i64 1
  br label %165

161:                                              ; preds = %149
  %162 = extractelement <2 x float> %156, i64 0
  %163 = fdiv fast float %162, %18
  %164 = insertelement <2 x float> %156, float %163, i64 0
  br label %165

165:                                              ; preds = %161, %157
  %166 = phi fast <2 x float> [ %160, %157 ], [ %164, %161 ]
  %167 = fadd fast <2 x float> %166, %1
  %168 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %167, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %169 = extractvalue { <4 x float>, i8 } %168, 0
  %170 = extractelement <4 x float> %169, i64 3
  %171 = extractelement <4 x float> %169, i64 2
  %172 = tail call fast float @air.mix.f32(float %170, float %171, float %26) #5
  %173 = fsub fast float %172, %33
  %174 = fmul fast float %98, %173
  %175 = fmul fast float %153, %87
  %176 = fdiv fast float %175, %94
  %177 = fsub fast float %174, %176
  %178 = fdiv fast float %177, %103
  %179 = tail call fast float @air.fast_clamp.f32(float %178, float 0.000000e+00, float 1.000000e+00) #5
  %180 = tail call fast float @air.fast_fmax.f32(float %150, float %179) #5
  %181 = add nuw nsw i32 %151, 1
  %182 = icmp eq i32 %181, 9
  br i1 %182, label %105, label %149, !llvm.loop !36

183:                                              ; preds = %105, %9
  %184 = phi <4 x float> [ %148, %105 ], [ zeroinitializer, %9 ]
  ret <4 x float> %184
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #0 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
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
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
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

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { convergent nobuiltin "no-builtins" }
attributes #4 = { convergent nounwind willreturn memory(argmem: read) }
attributes #5 = { nounwind willreturn memory(none) }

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
!15 = !{ptr @pl_raking_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_raking_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
