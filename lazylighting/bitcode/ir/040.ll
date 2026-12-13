; ModuleID = 'air/040.bc'
source_filename = "pl_halftone_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8
@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent nounwind
define <4 x float> @pl_halftone_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call fastcc { float, <3 x float>, float, float, float, float, float, float, float, float, float } @_ZL7pl_readDv2_fN5metal9texture2dIfLNS0_6accessE0EvEES3_S3_S3_S3_(<2 x float> noundef %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(1) %6) #8
  %11 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 0
  %12 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 2
  %13 = extractvalue { float, <3 x float>, float, float, float, float, float, float, float, float, float } %10, 5
  %14 = fcmp fast olt float %11, 4.000000e-03
  br i1 %14, label %205, label %15

15:                                               ; preds = %9
  %16 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %17 = load <4 x float>, ptr addrspace(2) %16, align 16, !alias.scope !31, !noalias !34
  %18 = extractelement <4 x float> %17, i64 0
  %19 = extractelement <4 x float> %17, i64 1
  %20 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %21 = load <4 x float>, ptr addrspace(2) %20, align 16, !alias.scope !31, !noalias !34
  %22 = extractelement <4 x float> %21, i64 1
  %23 = fmul fast float %22, 1.600000e-02
  %24 = tail call fast float @air.fast_fmax.f32(float %23, float 3.000000e-03) #5
  %25 = extractelement <4 x float> %21, i64 2
  %26 = extractelement <4 x float> %21, i64 3
  %27 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %28 = load <4 x float>, ptr addrspace(2) %27, align 16, !alias.scope !31, !noalias !34
  %29 = extractelement <4 x float> %28, i64 0
  %30 = extractelement <4 x float> %28, i64 1
  %31 = extractelement <4 x float> %28, i64 2
  %32 = fcmp fast ult float %19, 1.000000e+00
  br i1 %32, label %37, label %33

33:                                               ; preds = %15
  %34 = extractelement <2 x float> %1, i64 1
  %35 = fdiv fast float %34, %19
  %36 = insertelement <2 x float> %1, float %35, i64 1
  br label %41

37:                                               ; preds = %15
  %38 = extractelement <2 x float> %1, i64 0
  %39 = fmul fast float %19, %38
  %40 = insertelement <2 x float> %1, float %39, i64 0
  br label %41

41:                                               ; preds = %37, %33
  %42 = phi fast <2 x float> [ %36, %33 ], [ %40, %37 ]
  %43 = fmul fast float %18, 1.500000e-01
  %44 = fmul fast float %43, %25
  %45 = fmul fast float %24, f0x3F333333
  %46 = fmul fast float %45, %26
  %47 = insertelement <2 x float> poison, float %46, i64 0
  %48 = shufflevector <2 x float> %47, <2 x float> poison, <2 x i32> zeroinitializer
  %49 = fmul fast float %18, f0x3F333333
  %50 = fmul fast float %18, f0x3F666666
  %51 = insertelement <2 x float> poison, float %24, i64 0
  %52 = shufflevector <2 x float> %51, <2 x float> poison, <2 x i32> zeroinitializer
  %53 = fmul fast float %29, 3.000000e-01
  %54 = fmul fast float %18, 2.200000e+00
  %55 = fadd fast float %44, 2.618000e-01
  br label %96

56:                                               ; preds = %157
  %57 = tail call fast float @air.fwidth.f32(float %12) #9
  %58 = tail call fast float @air.fast_fmax.f32(float %57, float 4.000000e-04) #5
  %59 = fmul fast float %58, 1.500000e+00
  %60 = fadd fast float %12, -1.800000e-03
  %61 = fdiv fast float %60, %59
  %62 = tail call fast float @air.fast_clamp.f32(float %61, float 0.000000e+00, float 1.000000e+00) #5
  %63 = fmul fast float %62, %62
  %64 = fmul fast float %62, 2.000000e+00
  %65 = fsub fast float 3.000000e+00, %64
  %66 = fmul fast float %63, %65
  %67 = fsub fast float 1.000000e+00, %66
  %68 = fadd fast float %13, -2.500000e-01
  %69 = fmul fast float %68, f0x40A00001
  %70 = tail call fast float @air.fast_clamp.f32(float %69, float 0.000000e+00, float 1.000000e+00) #5
  %71 = fmul fast float %70, 2.000000e+00
  %72 = fsub fast float 3.000000e+00, %71
  %73 = fmul fast float %31, f0x3F666666
  %74 = fmul fast float %70, %70
  %75 = fmul fast float %74, %73
  %76 = fmul fast float %75, %72
  %77 = fmul fast float %76, %67
  %78 = fsub fast float 1.000000e+00, %77
  %79 = insertelement <3 x float> poison, float %78, i64 0
  %80 = shufflevector <3 x float> %79, <3 x float> poison, <3 x i32> zeroinitializer
  %81 = fmul fast <3 x float> %80, %202
  %82 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %81, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %83 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #5
  %84 = insertelement <3 x float> poison, float %83, i64 0
  %85 = shufflevector <3 x float> %84, <3 x float> poison, <3 x i32> zeroinitializer
  %86 = shufflevector <4 x float> %17, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %87 = fmul fast <3 x float> %82, %86
  %88 = fmul fast <3 x float> %87, %85
  %89 = shufflevector <3 x float> %88, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %90 = extractelement <3 x float> %88, i64 0
  %91 = extractelement <3 x float> %88, i64 1
  %92 = extractelement <3 x float> %88, i64 2
  %93 = tail call fast float @air.fast_fmax.f32(float %91, float %92) #5
  %94 = tail call fast float @air.fast_fmax.f32(float %90, float %93) #5
  %95 = insertelement <4 x float> %89, float %94, i64 3
  br label %205

96:                                               ; preds = %157, %41
  %97 = phi <3 x float> [ zeroinitializer, %41 ], [ %202, %157 ]
  %98 = phi i32 [ 0, %41 ], [ %203, %157 ]
  %99 = tail call fast float @air.convert.f.f32.s.i32(i32 %98) #5
  %100 = fmul fast float %99, 1.047200e+00
  %101 = fadd fast float %55, %100
  %102 = fmul fast float %99, 2.094000e+00
  %103 = fadd fast float %102, %49
  %104 = tail call fast float @air.fast_cos.f32(float %103) #5
  %105 = insertelement <2 x float> undef, float %104, i64 0
  %106 = fadd fast float %102, %50
  %107 = tail call fast float @air.fast_sin.f32(float %106) #5
  %108 = insertelement <2 x float> %105, float %107, i64 1
  %109 = fmul fast <2 x float> %108, %48
  %110 = tail call fast float @air.fast_cos.f32(float %101) #5
  %111 = insertelement <2 x float> undef, float %110, i64 0
  %112 = tail call fast float @air.fast_sin.f32(float %101) #5
  %113 = insertelement <2 x float> %111, float %112, i64 1
  %114 = fneg fast float %112
  %115 = insertelement <2 x float> undef, float %114, i64 0
  %116 = insertelement <2 x float> %115, float %110, i64 1
  %117 = fadd fast <2 x float> %109, %42
  %118 = shufflevector <2 x float> %117, <2 x float> poison, <2 x i32> zeroinitializer
  %119 = fmul fast <2 x float> %118, %113
  %120 = shufflevector <2 x float> %117, <2 x float> undef, <2 x i32> <i32 1, i32 1>
  %121 = fmul fast <2 x float> %116, %120
  %122 = fadd fast <2 x float> %119, %121
  %123 = fdiv fast <2 x float> %122, %52
  %124 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %123) #5
  %125 = fadd fast <2 x float> %124, splat (float 5.000000e-01)
  %126 = insertelement <2 x float> %111, float %114, i64 1
  %127 = insertelement <2 x float> %116, float %112, i64 0
  %128 = fmul fast <2 x float> %125, %52
  %129 = shufflevector <2 x float> %128, <2 x float> poison, <2 x i32> zeroinitializer
  %130 = fmul fast <2 x float> %129, %126
  %131 = shufflevector <2 x float> %128, <2 x float> undef, <2 x i32> <i32 1, i32 1>
  %132 = fmul fast <2 x float> %131, %127
  %133 = fsub fast <2 x float> %132, %109
  %134 = fadd fast <2 x float> %133, %130
  br i1 %32, label %139, label %135

135:                                              ; preds = %96
  %136 = extractelement <2 x float> %134, i64 1
  %137 = fmul fast float %136, %19
  %138 = insertelement <2 x float> %134, float %137, i64 1
  br label %143

139:                                              ; preds = %96
  %140 = extractelement <2 x float> %134, i64 0
  %141 = fdiv fast float %140, %19
  %142 = insertelement <2 x float> %134, float %141, i64 0
  br label %143

143:                                              ; preds = %139, %135
  %144 = phi fast <2 x float> [ %138, %135 ], [ %142, %139 ]
  %145 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %144, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %146 = extractvalue { <4 x float>, i8 } %145, 0
  %147 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %144, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #10
  %148 = extractvalue { <4 x float>, i8 } %147, 0
  %149 = extractelement <4 x float> %148, i64 3
  %150 = extractelement <4 x float> %146, i64 3
  %151 = fcmp fast ogt float %150, f0x3C23D70A
  br i1 %151, label %152, label %157

152:                                              ; preds = %143
  %153 = shufflevector <4 x float> %146, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %154 = shufflevector <4 x float> %146, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %155 = fdiv fast <3 x float> %153, %154
  %156 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %155, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  br label %157

157:                                              ; preds = %152, %143
  %158 = phi fast <3 x float> [ %156, %152 ], [ zeroinitializer, %143 ]
  %159 = extractelement <3 x float> %158, i32 %98
  %160 = fmul fast float %159, %149
  %161 = tail call fast float @air.fast_pow.f32(float %160, float %30) #5
  %162 = fmul fast float %99, 7.000000e+00
  %163 = insertelement <2 x float> poison, float %162, i64 0
  %164 = shufflevector <2 x float> %163, <2 x float> poison, <2 x i32> zeroinitializer
  %165 = fadd fast <2 x float> %125, %164
  %166 = fmul fast <2 x float> %165, <float 1.233400e+02, float 4.562100e+02>
  %167 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %166, i32 0) #11
  %168 = fadd fast <2 x float> %167, splat (float 4.532000e+01)
  %169 = tail call fast float @air.dot.v2f32(<2 x float> %167, <2 x float> %168) #5
  %170 = insertelement <2 x float> poison, float %169, i64 0
  %171 = shufflevector <2 x float> %170, <2 x float> poison, <2 x i32> zeroinitializer
  %172 = fadd fast <2 x float> %171, %167
  %173 = extractelement <2 x float> %172, i64 0
  %174 = extractelement <2 x float> %172, i64 1
  %175 = fmul fast float %173, %174
  %176 = tail call fast float @air.fast_fract.f32(float %175) #5
  %177 = fmul fast float %176, 6.283200e+00
  %178 = fadd fast float %177, %54
  %179 = tail call fast float @air.fast_sin.f32(float %178) #5
  %180 = fmul fast float %53, %179
  %181 = fadd fast float %180, 1.000000e+00
  %182 = tail call fast float @air.fast_sqrt.f32(float %161) #5
  %183 = tail call fast <2 x float> @air.fwidth.v2f32(<2 x float> %123) #9
  %184 = tail call fast float @air.dot.v2f32(<2 x float> %183, <2 x float> %183) #5
  %185 = tail call fast float @air.fast_sqrt.f32(float %184) #5
  %186 = tail call fast float @air.fast_fmax.f32(float %185, float 2.000000e-02) #5
  %187 = fsub fast <2 x float> %123, %125
  %188 = tail call fast float @air.dot.v2f32(<2 x float> %187, <2 x float> %187) #5
  %189 = tail call fast float @air.fast_sqrt.f32(float %188) #5
  %190 = fmul fast float %182, -6.200000e-01
  %191 = fmul fast float %190, %181
  %192 = fadd fast float %186, %191
  %193 = fadd fast float %192, %189
  %194 = fmul fast float %186, 2.000000e+00
  %195 = fdiv fast float %193, %194
  %196 = tail call fast float @air.fast_clamp.f32(float %195, float 0.000000e+00, float 1.000000e+00) #5
  %197 = fmul fast float %196, %196
  %198 = fmul fast float %196, 2.000000e+00
  %199 = fsub fast float 3.000000e+00, %198
  %200 = fmul fast float %197, %199
  %201 = fsub fast float 1.000000e+00, %200
  %202 = insertelement <3 x float> %97, float %201, i32 %98
  %203 = add nuw nsw i32 %98, 1
  %204 = icmp eq i32 %203, 3
  br i1 %204, label %56, label %96, !llvm.loop !36

205:                                              ; preds = %56, %9
  %206 = phi <4 x float> [ %95, %56 ], [ zeroinitializer, %9 ]
  ret <4 x float> %206
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare <2 x float> @air.fwidth.v2f32(<2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #12
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #12
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #12
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #2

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
  %16 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %15, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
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

attributes #0 = { convergent nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind willreturn }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #8 = { convergent nobuiltin "no-builtins" }
attributes #9 = { convergent nounwind willreturn }
attributes #10 = { convergent nounwind willreturn memory(argmem: read) }
attributes #11 = { nounwind }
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
!15 = !{ptr @pl_halftone_fragment, !16, !18}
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
!33 = distinct !{!33, !"air-alias-scopes(pl_halftone_fragment)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = distinct !{!36, !37}
!37 = !{!"llvm.loop.mustprogress"}
