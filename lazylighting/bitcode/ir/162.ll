; ModuleID = 'air/162.bc'
source_filename = "vhs_flow_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SCUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @vhs_flow_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %5 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %6 = load float, ptr addrspace(2) %5, align 4, !tbaa !23, !alias.scope !28
  %7 = tail call fast float @air.fast_fmax.f32(float %6, float 1.000000e+00) #4
  %8 = insertelement <2 x float> poison, float %7, i64 0
  %9 = shufflevector <2 x float> %8, <2 x float> poison, <2 x i32> zeroinitializer
  %10 = fdiv fast <2 x float> %4, %9
  %11 = fadd fast <2 x float> %10, splat (float 5.000000e-01)
  %12 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %13 = load float, ptr addrspace(2) %12, align 4, !tbaa !31, !alias.scope !28
  %14 = tail call fast float @air.fast_clamp.f32(float %13, float 0.000000e+00, float 1.000000e+00) #4
  %15 = fmul fast float %14, %14
  %16 = fmul fast float %14, 2.000000e+00
  %17 = fsub fast float 3.000000e+00, %16
  %18 = fmul fast float %15, %17
  %19 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %20 = load float, ptr addrspace(2) %19, align 8, !tbaa !32, !alias.scope !28
  %21 = extractelement <2 x float> %11, i64 1
  %22 = extractelement <2 x float> %11, i64 0
  %23 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %24 = load float, ptr addrspace(2) %23, align 4, !tbaa !33, !alias.scope !28
  %25 = tail call fast float @air.mix.f32(float 3.200000e+00, float 8.600000e+00, float %24) #4
  %26 = fmul fast float %25, %22
  %27 = tail call fast float @air.mix.f32(float 2.500000e-01, float 2.150000e+00, float %18) #4
  %28 = fmul fast float %27, %21
  %29 = tail call fast float @air.mix.f32(float 3.800000e-01, float f0x3F51EB85, float %18) #4
  %30 = fmul fast float %29, %20
  %31 = fadd fast float %26, 1.700000e+00
  %32 = fadd fast float %31, %28
  %33 = fadd fast float %32, %30
  %34 = tail call fast float @air.fast_sin.f32(float %33) #4
  %35 = tail call fast float @air.mix.f32(float 8.000000e-02, float 2.200000e-01, float %18) #4
  %36 = fmul fast float %35, %34
  %37 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %38 = load float, ptr addrspace(2) %37, align 8, !tbaa !34, !alias.scope !28
  %39 = tail call fast float @air.mix.f32(float 4.600000e+00, float 1.280000e+01, float %38) #4
  %40 = fmul fast float %39, %22
  %41 = tail call fast float @air.mix.f32(float 1.000000e-01, float 3.400000e+00, float %18) #4
  %42 = tail call fast float @air.mix.f32(float 1.800000e-01, float 5.800000e-01, float %18) #4
  %43 = fmul fast float %41, %21
  %44 = fmul fast float %42, %20
  %45 = fadd fast float %44, %43
  %46 = fadd fast float %40, 8.500000e-01
  %47 = fsub fast float %46, %45
  %48 = tail call fast float @air.fast_sin.f32(float %47) #4
  %49 = tail call fast float @air.mix.f32(float 3.000000e-02, float 1.600000e-01, float %18) #4
  %50 = fmul fast float %49, %48
  %51 = fadd fast float %50, %36
  %52 = fmul fast float %21, 6.500000e-01
  %53 = fadd fast float %52, %22
  %54 = tail call fast float @air.mix.f32(float 1.800000e+00, float 5.200000e+00, float %18) #4
  %55 = fmul fast float %54, %53
  %56 = fmul fast float %20, 3.000000e-01
  %57 = fadd fast float %56, 1.700000e+00
  %58 = fadd fast float %57, %55
  %59 = tail call fast float @air.fast_sin.f32(float %58) #4
  %60 = tail call fast float @air.mix.f32(float 2.000000e-02, float 1.400000e-01, float %18) #4
  %61 = fmul fast float %60, %59
  %62 = fadd fast float %51, %61
  %63 = fmul fast float %20, 2.200000e-01
  %64 = fadd fast float %63, 1.700000e+00
  %65 = tail call fast float @air.fast_sin.f32(float %64) #4
  %66 = tail call fast float @air.mix.f32(float 1.000000e-01, float 2.300000e-01, float %24) #4
  %67 = fmul fast float %65, -1.000000e-01
  %68 = fadd fast float %21, -2.800000e-01
  %69 = fadd fast float %68, %67
  %70 = tail call fast float @air.fast_fmax.f32(float %66, float 1.000000e-03) #4
  %71 = fdiv fast float %69, %70
  %72 = tail call fast float @air.fast_pow.f32(float %71, float 2.000000e+00) #4
  %73 = fneg fast float %72
  %74 = tail call fast float @air.fast_exp.f32(float %73) #4
  %75 = fmul fast float %20, 1.800000e-01
  %76 = fadd fast float %75, 3.700000e+00
  %77 = tail call fast float @air.fast_sin.f32(float %76) #4
  %78 = tail call fast float @air.mix.f32(float 1.200000e-01, float 2.600000e-01, float %24) #4
  %79 = fmul fast float %77, -8.000000e-02
  %80 = fadd fast float %21, f0xBF333333
  %81 = fadd fast float %80, %79
  %82 = tail call fast float @air.fast_fmax.f32(float %78, float 1.000000e-03) #4
  %83 = fdiv fast float %81, %82
  %84 = tail call fast float @air.fast_pow.f32(float %83, float 2.000000e+00) #4
  %85 = fneg fast float %84
  %86 = tail call fast float @air.fast_exp.f32(float %85) #4
  %87 = tail call fast float @air.mix.f32(float 3.400000e+00, float 9.000000e+00, float %38) #4
  %88 = fmul fast float %87, %22
  %89 = fmul fast float %18, %21
  %90 = fmul fast float %89, 2.200000e+00
  %91 = fmul fast float %20, -5.200000e-01
  %92 = fadd fast float %91, 1.700000e+00
  %93 = fadd fast float %92, %90
  %94 = fadd fast float %93, %88
  %95 = tail call fast float @air.fast_sin.f32(float %94) #4
  %96 = fmul fast float %95, %74
  %97 = tail call fast float @air.mix.f32(float 8.000000e-02, float 3.600000e-01, float %38) #4
  %98 = fmul fast float %96, %97
  %99 = fadd fast float %62, %98
  %100 = tail call fast float @air.mix.f32(float 3.000000e+00, float f0x41033333, float %38) #4
  %101 = fmul fast float %100, %22
  %102 = fmul fast float %89, -2.600000e+00
  %103 = fmul fast float %20, 4.800000e-01
  %104 = fadd fast float %103, 1.190000e+00
  %105 = fadd fast float %104, %102
  %106 = fadd fast float %105, %101
  %107 = tail call fast float @air.fast_sin.f32(float %106) #4
  %108 = tail call fast float @air.mix.f32(float 8.000000e-02, float 3.400000e-01, float %38) #4
  %109 = fneg fast float %107
  %110 = fmul fast float %86, %109
  %111 = fmul fast float %110, %108
  %112 = fadd fast float %99, %111
  %113 = tail call fast float @air.mix.f32(float 1.800000e-01, float 3.600000e-01, float %18) #4
  %114 = fmul fast float %112, %113
  %115 = fadd fast float %114, %21
  %116 = fmul fast float %115, 5.800000e+01
  %117 = tail call fast float @air.fast_fract.f32(float %116) #4
  %118 = fadd fast float %117, -5.000000e-01
  %119 = tail call fast float @air.fast_fabs.f32(float %118) #4
  %120 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %121 = load float, ptr addrspace(2) %120, align 8, !tbaa !35, !alias.scope !28
  %122 = tail call fast float @air.mix.f32(float 4.200000e-02, float 2.600000e-02, float %121) #4
  %123 = tail call fast float @air.fwidth.f32(float %116) #6
  %124 = fmul fast float %123, 7.500000e-01
  %125 = tail call fast float @air.fast_fmax.f32(float %124, float 2.000000e-03) #4
  %126 = fsub fast float %119, %122
  %127 = fdiv fast float %126, %125
  %128 = tail call fast float @air.fast_clamp.f32(float %127, float 0.000000e+00, float 1.000000e+00) #4
  %129 = fmul fast float %128, %128
  %130 = fmul fast float %128, 2.000000e+00
  %131 = fsub fast float 3.000000e+00, %130
  %132 = fmul fast float %129, %131
  %133 = fsub fast float 1.000000e+00, %132
  %134 = tail call fast float @air.fast_fmax.f32(float %126, float 0.000000e+00) #4
  %135 = fneg fast float %134
  %136 = tail call fast float @air.mix.f32(float 1.800000e+01, float 3.800000e+01, float %121) #4
  %137 = fmul fast float %136, %135
  %138 = tail call fast float @air.fast_exp.f32(float %137) #4
  %139 = fmul fast float %121, 3.400000e-01
  %140 = fmul fast float %139, %138
  %141 = tail call fast float @air.fast_fmax.f32(float %133, float %140) #4
  %142 = tail call fast float @air.fast_clamp.f32(float %141, float 0.000000e+00, float 1.000000e+00) #4
  %143 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %144 = load float, ptr addrspace(2) %143, align 4, !tbaa !36, !alias.scope !28
  %145 = fmul fast float %112, 1.100000e-01
  %146 = fmul fast float %22, 1.000000e-01
  %147 = fadd fast float %145, %146
  %148 = fadd fast float %147, %144
  %149 = fadd fast float %148, 5.800000e-01
  %150 = insertelement <3 x float> poison, float %149, i64 0
  %151 = shufflevector <3 x float> %150, <3 x float> poison, <3 x i32> zeroinitializer
  %152 = fadd fast <3 x float> %151, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %153 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %152, i32 0) #7
  %154 = fmul fast <3 x float> %153, splat (float 6.000000e+00)
  %155 = fadd fast <3 x float> %154, splat (float -3.000000e+00)
  %156 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %155) #4
  %157 = insertelement <3 x float> poison, float %142, i64 0
  %158 = shufflevector <3 x float> %157, <3 x float> poison, <3 x i32> zeroinitializer
  %159 = fadd fast <3 x float> %156, splat (float -1.000000e+00)
  %160 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %159, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %161 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %160, <3 x float> splat (float f0x3F51EB85)) #4
  %162 = fmul fast <3 x float> %161, %158
  %163 = fadd fast float %148, f0x3F451EB8
  %164 = fmul fast float %142, 8.600000e-01
  %165 = insertelement <3 x float> poison, float %163, i64 0
  %166 = shufflevector <3 x float> %165, <3 x float> poison, <3 x i32> zeroinitializer
  %167 = fadd fast <3 x float> %166, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %168 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %167, i32 0) #7
  %169 = fmul fast <3 x float> %168, splat (float 6.000000e+00)
  %170 = fadd fast <3 x float> %169, splat (float -3.000000e+00)
  %171 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %170) #4
  %172 = insertelement <3 x float> poison, float %164, i64 0
  %173 = shufflevector <3 x float> %172, <3 x float> poison, <3 x i32> zeroinitializer
  %174 = fadd fast <3 x float> %171, splat (float -1.000000e+00)
  %175 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %174, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %176 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %175, <3 x float> splat (float f0x3F51EB85)) #4
  %177 = fmul fast <3 x float> %176, %173
  %178 = fmul fast float %22, f0x40F1463B
  %179 = fmul fast float %112, 4.000000e+00
  %180 = fadd fast float %178, %63
  %181 = fadd fast float %180, %179
  %182 = tail call fast float @air.fast_sin.f32(float %181) #4
  %183 = fmul fast float %182, 5.000000e-01
  %184 = fadd fast float %183, 5.000000e-01
  %185 = insertelement <3 x float> poison, float %184, i64 0
  %186 = shufflevector <3 x float> %185, <3 x float> poison, <3 x i32> zeroinitializer
  %187 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %177, <3 x float> %162, <3 x float> %186) #4
  %188 = fadd fast float %148, 4.800000e-01
  %189 = fmul fast float %121, 7.500000e-01
  %190 = fmul fast float %142, %142
  %191 = fmul fast float %190, %189
  %192 = insertelement <3 x float> poison, float %188, i64 0
  %193 = shufflevector <3 x float> %192, <3 x float> poison, <3 x i32> zeroinitializer
  %194 = fadd fast <3 x float> %193, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %195 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %194, i32 0) #7
  %196 = fmul fast <3 x float> %195, splat (float 6.000000e+00)
  %197 = fadd fast <3 x float> %196, splat (float -3.000000e+00)
  %198 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %197) #4
  %199 = insertelement <3 x float> poison, float %191, i64 0
  %200 = shufflevector <3 x float> %199, <3 x float> poison, <3 x i32> zeroinitializer
  %201 = fadd fast <3 x float> %198, splat (float -1.000000e+00)
  %202 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %201, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %203 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %202, <3 x float> splat (float 7.200000e-01)) #4
  %204 = fmul fast <3 x float> %203, %200
  %205 = fadd fast <3 x float> %204, %187
  %206 = tail call fast float @air.fast_clamp.f32(float %142, float 0.000000e+00, float 1.000000e+00) #4
  %207 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %205, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %208 = shufflevector <3 x float> %207, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %209 = insertelement <4 x float> %208, float %206, i64 3
  ret <4 x float> %209
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #8
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #8
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #8
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
declare float @air.fwidth.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nounwind willreturn }
attributes #6 = { convergent nounwind willreturn }
attributes #7 = { nounwind }
attributes #8 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}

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
!15 = !{ptr @vhs_flow_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"VHSFlowUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"effect", i32 20, i32 4, i32 0, !"float", !"color", i32 24, i32 4, i32 0, !"float", !"speed", i32 28, i32 4, i32 0, !"float", !"flow", i32 32, i32 4, i32 0, !"float", !"waveDepth", i32 36, i32 4, i32 0, !"float", !"bandPush", i32 40, i32 4, i32 0, !"float", !"glow", i32 44, i32 4, i32 0, !"float", !"zoom"}
!23 = !{!24, !25, i64 44}
!24 = !{!"_ZTS15VHSFlowUniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36, !25, i64 40, !25, i64 44}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(vhs_flow_fragment)"}
!31 = !{!24, !25, i64 28}
!32 = !{!24, !25, i64 0}
!33 = !{!24, !25, i64 36}
!34 = !{!24, !25, i64 32}
!35 = !{!24, !25, i64 40}
!36 = !{!24, !25, i64 20}
