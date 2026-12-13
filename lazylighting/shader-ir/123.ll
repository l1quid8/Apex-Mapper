; ModuleID = 'air/123.bc'
source_filename = "wp_plasma_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.BJ_Uniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @wp_plasma_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(64) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 0
  %8 = load float, ptr addrspace(2) %7, align 8, !tbaa !29, !alias.scope !26
  %9 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %10 = fmul fast <2 x float> %9, splat (float 2.000000e+00)
  %11 = extractelement <2 x float> %6, i64 0
  %12 = extractelement <2 x float> %6, i64 1
  %13 = extractelement <2 x float> %10, i64 0
  %14 = fmul fast float %11, %13
  %15 = fdiv fast float %14, %12
  %16 = insertelement <2 x float> %10, float %15, i64 0
  %17 = tail call fast float @air.dot.v2f32(<2 x float> %16, <2 x float> %16) #4
  %18 = tail call fast float @air.fast_sqrt.f32(float %17) #4
  %19 = extractelement <2 x float> %10, i64 1
  %20 = tail call fast float @air.fast_atan2.f32(float %19, float %15) #4
  %21 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 11
  %22 = load float, ptr addrspace(2) %21, align 4, !tbaa !32, !alias.scope !26
  %23 = fmul fast float %22, %18
  %24 = fadd fast float %23, %20
  %25 = tail call fast float @air.fast_cos.f32(float %24) #4
  %26 = insertelement <2 x float> undef, float %25, i64 0
  %27 = tail call fast float @air.fast_sin.f32(float %24) #4
  %28 = insertelement <2 x float> %26, float %27, i64 1
  %29 = insertelement <2 x float> poison, float %18, i64 0
  %30 = shufflevector <2 x float> %29, <2 x float> poison, <2 x i32> zeroinitializer
  %31 = fmul fast <2 x float> %28, %30
  %32 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 4
  %33 = load float, ptr addrspace(2) %32, align 8, !tbaa !33, !alias.scope !26
  %34 = insertelement <2 x float> poison, float %33, i64 0
  %35 = shufflevector <2 x float> %34, <2 x float> poison, <2 x i32> zeroinitializer
  %36 = fmul fast <2 x float> %31, %35
  %37 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %8, i64 1
  %38 = fadd fast <2 x float> %36, %37
  %39 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 5
  %40 = load float, ptr addrspace(2) %39, align 4, !tbaa !34, !alias.scope !26
  %41 = tail call fast fastcc float @_ZL6wp_fbmDv2_ff(<2 x float> noundef %38, float noundef %40) #7
  %42 = insertelement <2 x float> undef, float %41, i64 0
  %43 = fneg fast float %8
  %44 = insertelement <2 x float> <float f0x40E66666, float poison>, float %43, i64 1
  %45 = fadd fast <2 x float> %36, %44
  %46 = tail call fast fastcc float @_ZL6wp_fbmDv2_ff(<2 x float> noundef %45, float noundef %40) #7
  %47 = insertelement <2 x float> %42, float %46, i64 1
  %48 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 2
  %49 = load float, ptr addrspace(2) %48, align 8, !tbaa !35, !alias.scope !26
  %50 = insertelement <2 x float> poison, float %49, i64 0
  %51 = shufflevector <2 x float> %50, <2 x float> poison, <2 x i32> zeroinitializer
  %52 = fmul fast <2 x float> %51, %47
  %53 = fadd fast <2 x float> %52, %36
  %54 = tail call fast fastcc float @_ZL6wp_fbmDv2_ff(<2 x float> noundef %53, float noundef %40) #7
  %55 = tail call fast float @air.fast_clamp.f32(float %54, float 0.000000e+00, float 1.000000e+00) #4
  %56 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 6
  %57 = load float, ptr addrspace(2) %56, align 8, !tbaa !36, !alias.scope !26
  %58 = tail call fast float @air.fast_pow.f32(float %55, float %57) #4
  %59 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 8
  %60 = load float, ptr addrspace(2) %59, align 8, !tbaa !37, !alias.scope !26
  %61 = fadd fast float %60, %58
  %62 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 12
  %63 = load float, ptr addrspace(2) %62, align 8, !tbaa !38, !alias.scope !26
  %64 = fadd fast float %61, %63
  %65 = tail call fast float @air.fast_fract.f32(float %64) #4
  %66 = insertelement <3 x float> poison, float %65, i64 0
  %67 = shufflevector <3 x float> %66, <3 x float> poison, <3 x i32> zeroinitializer
  %68 = fadd fast <3 x float> %67, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %69 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %68, i32 0) #8
  %70 = fmul fast <3 x float> %69, splat (float 6.000000e+00)
  %71 = fadd fast <3 x float> %70, splat (float -3.000000e+00)
  %72 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %71) #4
  %73 = fadd fast <3 x float> %72, splat (float -1.000000e+00)
  %74 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %73, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %75 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %74, <3 x float> splat (float f0x3F666666)) #4
  %76 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 7
  %77 = load float, ptr addrspace(2) %76, align 4, !tbaa !39, !alias.scope !26
  %78 = insertelement <3 x float> poison, float %77, i64 0
  %79 = shufflevector <3 x float> %78, <3 x float> poison, <3 x i32> zeroinitializer
  %80 = fmul fast <3 x float> %79, %75
  %81 = getelementptr inbounds %struct.BJ_Uniforms, ptr addrspace(2) %2, i64 0, i32 10
  %82 = load float, ptr addrspace(2) %81, align 8, !tbaa !40, !alias.scope !26
  %83 = fmul fast float %82, %58
  %84 = tail call fast float @air.fast_clamp.f32(float %83, float 0.000000e+00, float 1.000000e+00) #4
  %85 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %80) #4
  %86 = shufflevector <3 x half> %85, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %87 = fptrunc float %84 to half
  %88 = insertelement <4 x half> %86, half %87, i64 3
  ret <4 x half> %88
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #9
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #9
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #9
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent inlinehint mustprogress nounwind
define internal fastcc float @_ZL6wp_fbmDv2_ff(<2 x float> noundef %0, float noundef %1) unnamed_addr #5 {
  %3 = tail call fast float @air.fast_clamp.f32(float %1, float 1.000000e+00, float 6.000000e+00) #4
  br label %5

4:                                                ; preds = %5
  ret float %45

5:                                                ; preds = %5, %2
  %6 = phi <2 x float> [ %0, %2 ], [ %58, %5 ]
  %7 = phi i32 [ 0, %2 ], [ %60, %5 ]
  %8 = phi float [ 0.000000e+00, %2 ], [ %45, %5 ]
  %9 = phi float [ 5.000000e-01, %2 ], [ %59, %5 ]
  %10 = tail call fast float @air.convert.f.f32.s.i32(i32 %7) #4
  %11 = fsub fast float %3, %10
  %12 = tail call fast float @air.fast_clamp.f32(float %11, float 0.000000e+00, float 1.000000e+00) #4
  %13 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %6) #4
  %14 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %6, i32 0) #8
  %15 = fmul fast <2 x float> %14, %14
  %16 = fmul fast <2 x float> %14, splat (float 2.000000e+00)
  %17 = fsub fast <2 x float> splat (float 3.000000e+00), %16
  %18 = fmul fast <2 x float> %15, %17
  %19 = tail call fast float @air.dot.v2f32(<2 x float> %13, <2 x float> <float 1.271000e+02, float 3.117000e+02>) #4
  %20 = tail call fast float @air.fast_sin.f32(float %19) #4
  %21 = fmul fast float %20, f0x472AEE8C
  %22 = tail call fast float @air.fast_fract.f32(float %21) #4
  %23 = fadd fast <2 x float> %13, <float 1.000000e+00, float 0.000000e+00>
  %24 = tail call fast float @air.dot.v2f32(<2 x float> %23, <2 x float> <float 1.271000e+02, float 3.117000e+02>) #4
  %25 = tail call fast float @air.fast_sin.f32(float %24) #4
  %26 = fmul fast float %25, f0x472AEE8C
  %27 = tail call fast float @air.fast_fract.f32(float %26) #4
  %28 = fadd fast <2 x float> %13, <float 0.000000e+00, float 1.000000e+00>
  %29 = tail call fast float @air.dot.v2f32(<2 x float> %28, <2 x float> <float 1.271000e+02, float 3.117000e+02>) #4
  %30 = tail call fast float @air.fast_sin.f32(float %29) #4
  %31 = fmul fast float %30, f0x472AEE8C
  %32 = tail call fast float @air.fast_fract.f32(float %31) #4
  %33 = fadd fast <2 x float> %13, splat (float 1.000000e+00)
  %34 = tail call fast float @air.dot.v2f32(<2 x float> %33, <2 x float> <float 1.271000e+02, float 3.117000e+02>) #4
  %35 = tail call fast float @air.fast_sin.f32(float %34) #4
  %36 = fmul fast float %35, f0x472AEE8C
  %37 = tail call fast float @air.fast_fract.f32(float %36) #4
  %38 = extractelement <2 x float> %18, i64 0
  %39 = tail call fast float @air.mix.f32(float %22, float %27, float %38) #4
  %40 = tail call fast float @air.mix.f32(float %32, float %37, float %38) #4
  %41 = extractelement <2 x float> %18, i64 1
  %42 = tail call fast float @air.mix.f32(float %39, float %40, float %41) #4
  %43 = fmul fast float %12, %9
  %44 = fmul fast float %43, %42
  %45 = fadd fast float %44, %8
  %46 = fmul fast <2 x float> %6, splat (float 2.100000e+00)
  %47 = tail call fast float @air.fast_cos.f32(float 4.000000e-01) #4
  %48 = tail call fast float @air.fast_sin.f32(float 4.000000e-01) #4
  %49 = extractelement <2 x float> %46, i64 0
  %50 = fmul fast float %47, %49
  %51 = extractelement <2 x float> %46, i64 1
  %52 = fmul fast float %48, %51
  %53 = fsub fast float %50, %52
  %54 = insertelement <2 x float> undef, float %53, i64 0
  %55 = fmul fast float %48, %49
  %56 = fmul fast float %47, %51
  %57 = fadd fast float %55, %56
  %58 = insertelement <2 x float> %54, float %57, i64 1
  %59 = fmul fast float %9, 5.500000e-01
  %60 = add nuw nsw i32 %7, 1
  %61 = icmp eq i32 %60, 6
  br i1 %61, label %4, label %5, !llvm.loop !41
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #6 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #6 align 2 {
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

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent inlinehint mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="64" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #6 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #7 = { convergent nobuiltin "no-builtins" }
attributes #8 = { nounwind }
attributes #9 = { nounwind memory(none) }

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
!15 = !{ptr @wp_plasma_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"WPUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"warpAmount", i32 20, i32 4, i32 0, !"float", !"warpSpeed", i32 24, i32 4, i32 0, !"float", !"scale", i32 28, i32 4, i32 0, !"float", !"fbmOctaves", i32 32, i32 4, i32 0, !"float", !"contrast", i32 36, i32 4, i32 0, !"float", !"brightness", i32 40, i32 4, i32 0, !"float", !"hueShift", i32 44, i32 4, i32 0, !"float", !"hueSpeed", i32 48, i32 4, i32 0, !"float", !"alphaAmount", i32 52, i32 4, i32 0, !"float", !"swirl", i32 56, i32 4, i32 0, !"float", !"huePhase"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(wp_plasma_frag)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS10WPUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 52}
!33 = !{!30, !31, i64 24}
!34 = !{!30, !31, i64 28}
!35 = !{!30, !31, i64 16}
!36 = !{!30, !31, i64 32}
!37 = !{!30, !31, i64 40}
!38 = !{!30, !31, i64 56}
!39 = !{!30, !31, i64 36}
!40 = !{!30, !31, i64 48}
!41 = distinct !{!41, !42}
!42 = !{!"llvm.loop.mustprogress"}
