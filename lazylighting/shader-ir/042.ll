; ModuleID = 'air/042.bc'
source_filename = "pl_melt_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <4 x float> @pl_melt_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #3
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 1
  %13 = fcmp fast olt float %11, 4.000000e-03
  br i1 %13, label %180, label %14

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
  %24 = fmul fast float %23, 6.283200e+00
  %25 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %26 = load <4 x float>, ptr addrspace(2) %25, align 16, !alias.scope !31, !noalias !34
  %27 = extractelement <4 x float> %26, i64 0
  %28 = extractelement <4 x float> %26, i64 1
  %29 = extractelement <4 x float> %26, i64 2
  %30 = tail call fast float @air.fast_cos.f32(float %24) #4
  %31 = insertelement <2 x float> undef, float %30, i64 0
  %32 = tail call fast float @air.fast_sin.f32(float %24) #4
  %33 = insertelement <2 x float> %31, float %32, i64 1
  %34 = fneg fast float %32
  %35 = insertelement <2 x float> undef, float %34, i64 0
  %36 = insertelement <2 x float> %35, float %30, i64 1
  %37 = fcmp fast ult float %18, 1.000000e+00
  br i1 %37, label %42, label %38

38:                                               ; preds = %14
  %39 = extractelement <2 x float> %1, i64 1
  %40 = fdiv fast float %39, %18
  %41 = insertelement <2 x float> %1, float %40, i64 1
  br label %46

42:                                               ; preds = %14
  %43 = extractelement <2 x float> %1, i64 0
  %44 = fmul fast float %18, %43
  %45 = insertelement <2 x float> %1, float %44, i64 0
  br label %46

46:                                               ; preds = %42, %38
  %47 = phi fast <2 x float> [ %41, %38 ], [ %45, %42 ]
  %48 = tail call fast float @air.dot.v2f32(<2 x float> %47, <2 x float> %36) #4
  %49 = fmul fast float %48, 2.600000e+02
  %50 = tail call fast float @air.fast_floor.f32(float %49) #4
  %51 = fmul fast float %17, 1.200000e-01
  %52 = fmul fast float %50, 4.702700e+01
  %53 = fadd fast float %52, 1.652300e+02
  %54 = tail call fast float @air.fast_sin.f32(float %53) #4
  %55 = fmul fast float %54, f0x472AEE8C
  %56 = tail call fast float @air.fast_fract.f32(float %55) #4
  %57 = fmul fast float %56, %29
  %58 = fadd fast float %57, %51
  %59 = tail call fast float @air.fast_fract.f32(float %58) #4
  %60 = fmul fast float %59, f0x3FAAAAAB
  %61 = tail call fast float @air.fast_clamp.f32(float %60, float 0.000000e+00, float 1.000000e+00) #4
  %62 = fmul fast float %61, 2.000000e+00
  %63 = fsub fast float 3.000000e+00, %62
  %64 = fadd fast float %50, f0x40F66666
  %65 = fmul fast float %64, 1.271000e+02
  %66 = tail call fast float @air.fast_sin.f32(float %65) #4
  %67 = fmul fast float %66, f0x472AEE8C
  %68 = tail call fast float @air.fast_fract.f32(float %67) #4
  %69 = fmul fast float %68, 5.500000e-01
  %70 = fadd fast float %69, 4.500000e-01
  %71 = fmul fast float %61, %61
  %72 = fmul fast float %71, %21
  %73 = fmul fast float %72, %63
  %74 = fmul fast float %73, %70
  %75 = fadd fast float %59, -8.500000e-01
  %76 = fmul fast float %75, f0x40D55558
  %77 = tail call fast float @air.fast_clamp.f32(float %76, float 0.000000e+00, float 1.000000e+00) #4
  %78 = fmul fast float %77, %77
  %79 = fmul fast float %77, 2.000000e+00
  %80 = fsub fast float 3.000000e+00, %79
  %81 = fmul fast float %78, %80
  %82 = fsub fast float 1.000000e+00, %81
  %83 = insertelement <2 x float> poison, float %74, i64 0
  %84 = shufflevector <2 x float> %83, <2 x float> poison, <2 x i32> zeroinitializer
  %85 = fmul fast <2 x float> %84, %33
  %86 = fmul fast float %27, 8.500000e-01
  %87 = fsub fast float 1.000000e+00, %86
  %88 = fsub fast float 1.000000e+00, %22
  br label %89

89:                                               ; preds = %144, %46
  %90 = phi <3 x float> [ zeroinitializer, %46 ], [ %146, %144 ]
  %91 = phi float [ 0.000000e+00, %46 ], [ %145, %144 ]
  %92 = phi i32 [ 0, %46 ], [ %118, %144 ]
  %93 = phi i1 [ false, %46 ], [ %114, %144 ]
  %94 = phi i32 [ 0, %46 ], [ %147, %144 ]
  %95 = tail call fast float @air.convert.f.f32.s.i32(i32 %94) #4
  %96 = fmul fast float %95, f0x3D638E39
  %97 = insertelement <2 x float> poison, float %96, i64 0
  %98 = shufflevector <2 x float> %97, <2 x float> poison, <2 x i32> zeroinitializer
  %99 = fmul fast <2 x float> %85, %98
  br i1 %37, label %104, label %100

100:                                              ; preds = %89
  %101 = extractelement <2 x float> %99, i64 1
  %102 = fmul fast float %101, %18
  %103 = insertelement <2 x float> %99, float %102, i64 1
  br label %108

104:                                              ; preds = %89
  %105 = extractelement <2 x float> %99, i64 0
  %106 = fdiv fast float %105, %18
  %107 = insertelement <2 x float> %99, float %106, i64 0
  br label %108

108:                                              ; preds = %104, %100
  %109 = phi fast <2 x float> [ %103, %100 ], [ %107, %104 ]
  %110 = fsub fast <2 x float> %1, %109
  %111 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %110, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
  %112 = extractvalue { <4 x float>, i8 } %111, 0
  %113 = extractelement <4 x float> %112, i64 3
  %114 = fcmp fast ogt float %113, %87
  %115 = xor i1 %93, true
  %116 = and i1 %114, %115
  %117 = zext i1 %116 to i32
  %118 = add nuw nsw i32 %92, %117
  %119 = icmp ugt i32 %118, 1
  br i1 %119, label %144, label %120

120:                                              ; preds = %108
  %121 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %110, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
  %122 = extractvalue { <4 x float>, i8 } %121, 0
  %123 = extractelement <4 x float> %122, i64 3
  %124 = fcmp fast ogt float %123, f0x3C23D70A
  br i1 %124, label %125, label %130

125:                                              ; preds = %120
  %126 = shufflevector <4 x float> %122, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %127 = shufflevector <4 x float> %122, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %128 = fdiv fast <3 x float> %126, %127
  %129 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %128, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  br label %130

130:                                              ; preds = %125, %120
  %131 = phi fast <3 x float> [ %129, %125 ], [ zeroinitializer, %120 ]
  %132 = tail call fast float @air.dot.v3f32(<3 x float> %131, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %133 = fsub fast float %132, %22
  %134 = tail call fast float @air.fast_fmax.f32(float %88, float 5.000000e-02) #4
  %135 = fdiv fast float %133, %134
  %136 = tail call fast float @air.fast_clamp.f32(float %135, float 0.000000e+00, float 1.000000e+00) #4
  %137 = tail call fast float @air.fast_sqrt.f32(float %136) #4
  %138 = fmul fast float %95, f0x3D088889
  %139 = fsub fast float 1.000000e+00, %138
  %140 = fmul fast float %137, %139
  %141 = fcmp fast ogt float %140, %91
  %142 = select i1 %141, float %140, float %91
  %143 = select i1 %141, <3 x float> %131, <3 x float> %90
  br label %144

144:                                              ; preds = %130, %108
  %145 = phi float [ %142, %130 ], [ %91, %108 ]
  %146 = phi <3 x float> [ %143, %130 ], [ %90, %108 ]
  %147 = add nuw nsw i32 %94, 1
  %148 = icmp eq i32 %147, 19
  %149 = select i1 %119, i1 true, i1 %148
  br i1 %149, label %150, label %89, !llvm.loop !36

150:                                              ; preds = %144
  %151 = fmul fast float %145, %82
  %152 = fmul fast <3 x float> %12, splat (float 3.000000e-01)
  %153 = tail call fast float @air.dot.v3f32(<3 x float> %146, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #4
  %154 = insertelement <3 x float> poison, float %153, i64 0
  %155 = shufflevector <3 x float> %154, <3 x float> poison, <3 x i32> zeroinitializer
  %156 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %155, <3 x float> %146, <3 x float> splat (float 1.300000e+00)) #4
  %157 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %156, <3 x float> zeroinitializer) #4
  %158 = insertelement <3 x float> poison, float %151, i64 0
  %159 = fmul fast float %28, 6.000000e-01
  %160 = fadd fast float %159, 6.000000e-01
  %161 = insertelement <3 x float> poison, float %160, i64 0
  %162 = fmul fast <3 x float> %158, %161
  %163 = shufflevector <3 x float> %162, <3 x float> poison, <3 x i32> zeroinitializer
  %164 = fmul fast <3 x float> %163, %157
  %165 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %152, <3 x float> %164) #4
  %166 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %165, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %167 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %168 = insertelement <3 x float> poison, float %167, i64 0
  %169 = shufflevector <3 x float> %168, <3 x float> poison, <3 x i32> zeroinitializer
  %170 = shufflevector <4 x float> %16, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %171 = fmul fast <3 x float> %166, %170
  %172 = fmul fast <3 x float> %171, %169
  %173 = shufflevector <3 x float> %172, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %174 = extractelement <3 x float> %172, i64 0
  %175 = extractelement <3 x float> %172, i64 1
  %176 = extractelement <3 x float> %172, i64 2
  %177 = tail call fast float @air.fast_fmax.f32(float %175, float %176) #4
  %178 = tail call fast float @air.fast_fmax.f32(float %174, float %177) #4
  %179 = insertelement <4 x float> %173, float %178, i64 3
  br label %180

180:                                              ; preds = %150, %9
  %181 = phi <4 x float> [ %179, %150 ], [ zeroinitializer, %9 ]
  ret <4 x float> %181
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %0, ptr addrspace(1) %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5) unnamed_addr #0 {
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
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
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
  %22 = extractvalue { <4 x float>, i8 } %21, 0
  %23 = extractelement <4 x float> %22, i64 0
  %24 = fmul fast float %23, 5.000000e-01
  %25 = extractelement <4 x float> %22, i64 1
  %26 = fmul fast float %25, 8.000000e+00
  %27 = extractelement <4 x float> %22, i64 2
  %28 = extractelement <4 x float> %22, i64 3
  %29 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
  %30 = extractvalue { <4 x float>, i8 } %29, 0
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = extractelement <4 x float> %30, i64 1
  %35 = extractelement <4 x float> %30, i64 2
  %36 = extractelement <4 x float> %30, i64 3
  %37 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %0, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #5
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
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent nounwind willreturn memory(argmem: read) }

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
!15 = !{ptr @pl_melt_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_melt_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
