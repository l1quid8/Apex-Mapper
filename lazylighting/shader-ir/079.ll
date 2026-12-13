; ModuleID = 'air/079.bc'
source_filename = "sc_current_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pc_Uniforms = type { <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @sc_current_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = extractelement <4 x float> %6, i64 3
  %8 = fcmp fast olt float %7, 5.000000e-03
  br i1 %8, label %211, label %9

9:                                                ; preds = %4
  %10 = extractelement <4 x float> %6, i64 0
  %11 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e-03) #4
  %12 = fdiv fast float %10, %11
  %13 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #4
  %14 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %2, i32 0) #9, !alias.scope !25, !noalias !28
  %15 = tail call fast float @air.convert.f.f32.u.i32(i32 %14) #4
  %16 = insertelement <2 x float> undef, float %15, i64 0
  %17 = tail call i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none) %2, i32 0) #9, !alias.scope !25, !noalias !28
  %18 = tail call fast float @air.convert.f.f32.u.i32(i32 %17) #4
  %19 = insertelement <2 x float> %16, float %18, i64 1
  %20 = fdiv fast <2 x float> splat (float 1.000000e+00), %19
  %21 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %20, <2 x float> splat (float 5.000000e-03)) #4
  %22 = insertelement <2 x float> %21, float 0.000000e+00, i64 1
  %23 = fadd fast <2 x float> %22, %1
  %24 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %23, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %25 = extractvalue { <4 x float>, i8 } %24, 0
  %26 = extractelement <4 x float> %25, i64 3
  %27 = fcmp fast ogt float %26, 1.500000e-01
  br i1 %27, label %28, label %32

28:                                               ; preds = %9
  %29 = extractelement <4 x float> %25, i64 0
  %30 = fdiv fast float %29, %26
  %31 = tail call fast float @air.fast_clamp.f32(float %30, float 0.000000e+00, float 1.000000e+00) #4
  br label %32

32:                                               ; preds = %28, %9
  %33 = phi fast float [ %31, %28 ], [ %13, %9 ]
  %34 = fsub fast <2 x float> %1, %22
  %35 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %34, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %36 = extractvalue { <4 x float>, i8 } %35, 0
  %37 = extractelement <4 x float> %36, i64 3
  %38 = fcmp fast ogt float %37, 1.500000e-01
  br i1 %38, label %39, label %43

39:                                               ; preds = %32
  %40 = extractelement <4 x float> %36, i64 0
  %41 = fdiv fast float %40, %37
  %42 = tail call fast float @air.fast_clamp.f32(float %41, float 0.000000e+00, float 1.000000e+00) #4
  br label %43

43:                                               ; preds = %39, %32
  %44 = phi fast float [ %42, %39 ], [ %13, %32 ]
  %45 = fsub fast float %33, %44
  %46 = insertelement <2 x float> undef, float %45, i64 0
  %47 = insertelement <2 x float> %21, float 0.000000e+00, i64 0
  %48 = fadd fast <2 x float> %47, %1
  %49 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %48, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %50 = extractvalue { <4 x float>, i8 } %49, 0
  %51 = extractelement <4 x float> %50, i64 3
  %52 = fcmp fast ogt float %51, 1.500000e-01
  br i1 %52, label %53, label %57

53:                                               ; preds = %43
  %54 = extractelement <4 x float> %50, i64 0
  %55 = fdiv fast float %54, %51
  %56 = tail call fast float @air.fast_clamp.f32(float %55, float 0.000000e+00, float 1.000000e+00) #4
  br label %57

57:                                               ; preds = %53, %43
  %58 = phi fast float [ %56, %53 ], [ %13, %43 ]
  %59 = fsub fast <2 x float> %1, %47
  %60 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %59, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #8
  %61 = extractvalue { <4 x float>, i8 } %60, 0
  %62 = extractelement <4 x float> %61, i64 3
  %63 = fcmp fast ogt float %62, 1.500000e-01
  br i1 %63, label %64, label %68

64:                                               ; preds = %57
  %65 = extractelement <4 x float> %61, i64 0
  %66 = fdiv fast float %65, %62
  %67 = tail call fast float @air.fast_clamp.f32(float %66, float 0.000000e+00, float 1.000000e+00) #4
  br label %68

68:                                               ; preds = %64, %57
  %69 = phi fast float [ %67, %64 ], [ %13, %57 ]
  %70 = fsub fast float %58, %69
  %71 = insertelement <2 x float> %46, float %70, i64 1
  %72 = tail call fast float @air.dot.v2f32(<2 x float> %71, <2 x float> %71) #4
  %73 = tail call fast float @air.fast_sqrt.f32(float %72) #4
  %74 = fmul fast float %73, 9.000000e+00
  %75 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 1
  %76 = load <4 x float>, ptr addrspace(2) %75, align 16, !alias.scope !28, !noalias !25
  %77 = extractelement <4 x float> %76, i64 2
  %78 = fmul fast float %74, %77
  %79 = tail call fast float @air.fast_clamp.f32(float %78, float 0.000000e+00, float 1.000000e+00) #4
  %80 = fneg fast float %70
  %81 = insertelement <2 x float> undef, float %80, i64 0
  %82 = insertelement <2 x float> %81, float %45, i64 1
  %83 = fadd fast <2 x float> %82, <float 8.000000e-02, float 1.300000e-01>
  %84 = tail call fast float @air.dot.v2f32(<2 x float> %83, <2 x float> %83) #4
  %85 = tail call fast float @air.fast_rsqrt.f32(float %84) #4
  %86 = insertelement <2 x float> poison, float %85, i64 0
  %87 = shufflevector <2 x float> %86, <2 x float> poison, <2 x i32> zeroinitializer
  %88 = fmul fast <2 x float> %87, %83
  %89 = extractelement <2 x float> %88, i64 1
  %90 = fneg fast float %89
  %91 = insertelement <2 x float> undef, float %90, i64 0
  %92 = shufflevector <2 x float> %91, <2 x float> %88, <2 x i32> <i32 0, i32 2>
  %93 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 0
  %94 = load <4 x float>, ptr addrspace(2) %93, align 16, !alias.scope !28, !noalias !25
  %95 = extractelement <4 x float> %94, i64 0
  %96 = tail call fast float @air.dot.v2f32(<2 x float> %1, <2 x float> <float 1.300000e+01, float 1.700000e+01>) #4
  %97 = fmul fast float %95, 8.000000e-01
  %98 = fadd fast float %97, %96
  %99 = tail call fast float @air.fast_sin.f32(float %98) #4
  %100 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %3, i64 0, i32 2
  %101 = load <4 x float>, ptr addrspace(2) %100, align 16, !alias.scope !28, !noalias !25
  %102 = extractelement <4 x float> %101, i64 0
  %103 = fmul fast float %99, 1.200000e-01
  %104 = fmul fast float %103, %102
  %105 = tail call fast float @air.dot.v2f32(<2 x float> %1, <2 x float> %92) #4
  %106 = extractelement <4 x float> %76, i64 1
  %107 = fmul fast float %105, %106
  %108 = fmul fast float %13, 2.300000e+00
  %109 = fadd fast float %107, %108
  %110 = fadd fast float %109, %104
  %111 = tail call fast float @air.dot.v2f32(<2 x float> %1, <2 x float> %88) #4
  %112 = fmul fast float %111, %106
  %113 = fmul fast float %79, 1.400000e+00
  %114 = fadd fast float %113, 8.000000e-01
  %115 = fmul fast float %95, %114
  %116 = fsub fast float %112, %115
  %117 = tail call fast float @air.fast_fract.f32(float %110) #4
  %118 = fadd fast float %117, -5.000000e-01
  %119 = tail call fast float @air.fast_fabs.f32(float %118) #4
  %120 = tail call fast float @air.fwidth.f32(float %110) #10
  %121 = tail call fast float @air.fast_fmax.f32(float %120, float 2.000000e-02) #4
  %122 = fadd fast float %119, -6.000000e-02
  %123 = fdiv fast float %122, %121
  %124 = tail call fast float @air.fast_clamp.f32(float %123, float 0.000000e+00, float 1.000000e+00) #4
  %125 = fmul fast float %124, %124
  %126 = fmul fast float %124, 2.000000e+00
  %127 = fsub fast float 3.000000e+00, %126
  %128 = fmul fast float %125, %127
  %129 = fsub fast float 1.000000e+00, %128
  %130 = fadd fast float %119, -7.000000e-02
  %131 = fmul fast float %130, f0x40D55555
  %132 = tail call fast float @air.fast_clamp.f32(float %131, float 0.000000e+00, float 1.000000e+00) #4
  %133 = fmul fast float %132, %132
  %134 = fmul fast float %132, 2.000000e+00
  %135 = fsub fast float 3.000000e+00, %134
  %136 = fmul fast float %133, %135
  %137 = fsub fast float 1.000000e+00, %136
  %138 = extractelement <4 x float> %76, i64 3
  %139 = fmul fast float %116, %138
  %140 = tail call fast float @air.fast_fract.f32(float %139) #4
  %141 = fadd fast float %140, -1.000000e-01
  %142 = fmul fast float %141, 3.125000e+00
  %143 = tail call fast float @air.fast_clamp.f32(float %142, float 0.000000e+00, float 1.000000e+00) #4
  %144 = fmul fast float %143, 2.000000e+00
  %145 = fsub fast float 3.000000e+00, %144
  %146 = fadd fast float %140, -7.200000e-01
  %147 = fmul fast float %146, f0x40855557
  %148 = tail call fast float @air.fast_clamp.f32(float %147, float 0.000000e+00, float 1.000000e+00) #4
  %149 = fmul fast float %148, %148
  %150 = fmul fast float %148, 2.000000e+00
  %151 = fsub fast float 3.000000e+00, %150
  %152 = fmul fast float %149, %151
  %153 = fsub fast float 1.000000e+00, %152
  %154 = fmul fast float %79, 7.500000e-01
  %155 = fadd fast float %154, 2.500000e-01
  %156 = fmul fast float %143, %143
  %157 = fmul fast float %156, %155
  %158 = fmul fast float %157, %129
  %159 = fmul fast float %158, %145
  %160 = fmul fast float %159, %153
  %161 = extractelement <4 x float> %101, i64 1
  %162 = fmul fast float %13, 1.500000e-01
  %163 = fadd fast float %161, %162
  %164 = insertelement <3 x float> poison, float %163, i64 0
  %165 = shufflevector <3 x float> %164, <3 x float> poison, <3 x i32> zeroinitializer
  %166 = fadd fast <3 x float> %165, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %167 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %166, i32 0) #11
  %168 = fmul fast <3 x float> %167, splat (float 6.000000e+00)
  %169 = fadd fast <3 x float> %168, splat (float -3.000000e+00)
  %170 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %169) #4
  %171 = fadd fast <3 x float> %170, splat (float -1.000000e+00)
  %172 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %171, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %173 = fmul fast float %13, 1.200000e-01
  %174 = fadd fast float %173, 6.500000e-02
  %175 = fmul fast float %79, 1.600000e-01
  %176 = fmul fast float %175, %137
  %177 = fadd fast float %174, %176
  %178 = extractelement <4 x float> %101, i64 2
  %179 = fmul fast float %178, 5.500000e-01
  %180 = fadd fast float %179, 7.500000e-01
  %181 = fmul fast float %160, %180
  %182 = fadd fast float %177, %181
  %183 = insertelement <3 x float> poison, float %182, i64 0
  %184 = shufflevector <3 x float> %183, <3 x float> poison, <3 x i32> zeroinitializer
  %185 = fmul fast <3 x float> %184, %172
  %186 = insertelement <3 x float> poison, float %160, i64 0
  %187 = shufflevector <3 x float> %186, <3 x float> poison, <3 x i32> zeroinitializer
  %188 = shufflevector <4 x float> %101, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %189 = fmul fast <3 x float> %188, <float 3.872000e-01, float 4.400000e-01, float 3.520000e-01>
  %190 = fmul fast <3 x float> %189, %187
  %191 = fadd fast <3 x float> %185, %190
  %192 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %191, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %193 = extractelement <3 x float> %192, i64 0
  %194 = extractelement <3 x float> %192, i64 1
  %195 = extractelement <3 x float> %192, i64 2
  %196 = tail call fast float @air.fast_fmax.f32(float %194, float %195) #4
  %197 = tail call fast float @air.fast_fmax.f32(float %193, float %196) #4
  %198 = fadd fast float %197, -5.000000e-03
  %199 = fmul fast float %198, f0x3FEADCC5
  %200 = tail call fast float @air.fast_clamp.f32(float %199, float 0.000000e+00, float 1.000000e+00) #4
  %201 = fmul fast float %200, 2.000000e+00
  %202 = fsub fast float 3.000000e+00, %201
  %203 = fmul fast float %200, %200
  %204 = fmul fast float %203, %7
  %205 = fmul fast float %204, %202
  %206 = insertelement <3 x float> poison, float %205, i64 0
  %207 = shufflevector <3 x float> %206, <3 x float> poison, <3 x i32> zeroinitializer
  %208 = fmul fast <3 x float> %207, %192
  %209 = shufflevector <3 x float> %208, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %210 = insertelement <4 x float> %209, float %205, i64 3
  br label %211

211:                                              ; preds = %68, %4
  %212 = phi <4 x float> [ %210, %68 ], [ zeroinitializer, %4 ]
  ret <4 x float> %212
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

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

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #6

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_height_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #7

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #7

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #7 = { mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #8 = { convergent nounwind willreturn memory(argmem: read) }
attributes #9 = { nounwind willreturn memory(argmem: read) }
attributes #10 = { convergent nounwind willreturn }
attributes #11 = { nounwind }
attributes #12 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!24}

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
!15 = !{ptr @sc_current_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"map"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"sc_Uniforms", !"air.arg_name", !"u"}
!23 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26}
!26 = distinct !{!26, !27, !"air-alias-scope-textures"}
!27 = distinct !{!27, !"air-alias-scopes(sc_current_fragment)"}
!28 = !{!29}
!29 = distinct !{!29, !27, !"air-alias-scope-arg(3)"}
