; ModuleID = 'air/166.bc'
source_filename = "ld_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.CSeqUniforms = type { float, <2 x float>, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @ld_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(40) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #5
  %7 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %8 = load float, ptr addrspace(2) %7, align 4, !tbaa !29, !alias.scope !26
  %9 = fcmp fast oge float %8, 5.000000e-01
  %10 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %11 = load float, ptr addrspace(2) %10, align 8, !tbaa !32, !alias.scope !26
  %12 = tail call fast float @air.fast_round.f32(float %11) #5
  %13 = tail call i32 @air.convert.s.i32.f.f32(float %12) #5
  %14 = tail call i32 @air.min.s.i32(i32 48, i32 %13) #5
  %15 = tail call i32 @air.max.s.i32(i32 2, i32 %14) #5
  %16 = and i32 %15, -2
  %17 = tail call i32 @llvm.smax.i32(i32 %16, i32 2) #6
  %18 = tail call fast float @air.convert.f.f32.s.i32(i32 %17) #5
  %19 = fdiv fast float 1.000000e+00, %18
  %20 = extractelement <2 x float> %6, i64 1
  %21 = extractelement <2 x float> %6, i64 0
  %22 = select fast i1 %9, float %20, float %21
  %23 = fmul fast float %22, 2.000000e+00
  %24 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %25 = load float, ptr addrspace(2) %24, align 8, !tbaa !33, !alias.scope !26
  %26 = tail call fast float @air.fast_clamp.f32(float %25, float 0.000000e+00, float 1.000000e+00) #5
  %27 = fmul fast float %23, %26
  %28 = fdiv fast float %27, %22
  %29 = fmul fast float %19, %18
  %30 = add nsw i32 %17, -1
  %31 = tail call fast float @air.convert.f.f32.s.i32(i32 %30) #5
  %32 = fmul fast float %28, %31
  %33 = fadd fast float %32, %29
  %34 = fmul fast float %33, 5.000000e-01
  %35 = fsub fast float 5.000000e-01, %34
  %36 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %37 = load float, ptr addrspace(2) %36, align 4, !tbaa !34, !alias.scope !26
  %38 = tail call fast float @air.fast_clamp.f32(float %37, float 0.000000e+00, float 1.000000e+00) #5
  %39 = fmul fast float %38, 1.200000e+00
  %40 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %41 = load float, ptr addrspace(2) %40, align 4, !tbaa !35, !alias.scope !26
  %42 = tail call fast float @air.fast_fract.f32(float %41) #5
  %43 = insertelement <3 x float> poison, float %42, i64 0
  %44 = shufflevector <3 x float> %43, <3 x float> poison, <3 x i32> zeroinitializer
  %45 = fadd fast <3 x float> %44, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %46 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %45, i32 0) #6
  %47 = fmul fast <3 x float> %46, splat (float 6.000000e+00)
  %48 = fadd fast <3 x float> %47, splat (float -3.000000e+00)
  %49 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %48) #5
  %50 = fadd fast <3 x float> %49, splat (float -1.000000e+00)
  %51 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %50, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %52 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %51, <3 x float> splat (float 1.000000e+00)) #5
  %53 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %54 = load float, ptr addrspace(2) %53, align 8, !tbaa !36, !alias.scope !26
  %55 = tail call fast float @air.fast_clamp.f32(float %54, float 0.000000e+00, float 1.000000e+00) #5
  %56 = fcmp fast ugt float %55, 5.000000e-01
  br i1 %56, label %62, label %57

57:                                               ; preds = %3
  %58 = fmul fast float %55, 2.000000e+00
  %59 = insertelement <3 x float> poison, float %58, i64 0
  %60 = shufflevector <3 x float> %59, <3 x float> poison, <3 x i32> zeroinitializer
  %61 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> zeroinitializer, <3 x float> %52, <3 x float> %60) #5
  br label %68

62:                                               ; preds = %3
  %63 = fadd fast float %55, -5.000000e-01
  %64 = fmul fast float %63, 2.000000e+00
  %65 = insertelement <3 x float> poison, float %64, i64 0
  %66 = shufflevector <3 x float> %65, <3 x float> poison, <3 x i32> zeroinitializer
  %67 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %52, <3 x float> splat (float 1.000000e+00), <3 x float> %66) #5
  br label %68

68:                                               ; preds = %62, %57
  %69 = phi <3 x float> [ %61, %57 ], [ %67, %62 ]
  %70 = fadd fast float %28, %19
  %71 = extractelement <2 x float> %1, i64 0
  %72 = extractelement <2 x float> %1, i64 1
  %73 = shufflevector <3 x float> %69, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %74 = insertelement <4 x float> %73, float 1.000000e+00, i64 3
  %75 = call i32 @llvm.umin.i32(i32 %30, i32 47)
  %76 = fneg fast float %39
  br label %80

77:                                               ; preds = %103
  %78 = add nuw nsw i32 %82, 1
  %79 = icmp eq i32 %82, %75
  br i1 %79, label %106, label %80, !llvm.loop !37

80:                                               ; preds = %77, %68
  %81 = phi <4 x float> [ undef, %68 ], [ %105, %77 ]
  %82 = phi i32 [ 0, %68 ], [ %78, %77 ]
  %83 = tail call fast float @air.convert.f.f32.s.i32(i32 %82) #5
  %84 = fmul fast float %83, %70
  %85 = fadd fast float %84, %35
  %86 = fadd fast float %85, %19
  %87 = and i32 %82, 1
  %88 = icmp eq i32 %87, 0
  %89 = select fast i1 %88, float %39, float %76
  %90 = fadd fast float %89, 1.000000e+00
  %91 = select i1 %9, float %89, float %85
  %92 = select i1 %9, float %90, float %86
  %93 = fcmp fast oge float %71, %91
  %94 = fcmp fast olt float %71, %92
  %95 = select i1 %93, i1 %94, i1 false
  br i1 %95, label %96, label %103

96:                                               ; preds = %80
  %97 = select i1 %9, float %86, float %90
  %98 = select i1 %9, float %85, float %89
  %99 = fcmp fast ult float %72, %98
  %100 = fcmp fast ugt float %72, %97
  %101 = select i1 %99, i1 true, i1 %100
  %102 = select i1 %101, <4 x float> %81, <4 x float> %74
  br label %103

103:                                              ; preds = %96, %80
  %104 = phi i1 [ true, %80 ], [ %101, %96 ]
  %105 = phi <4 x float> [ %81, %80 ], [ %102, %96 ]
  br i1 %104, label %77, label %106

106:                                              ; preds = %103, %77
  %107 = phi <4 x float> [ zeroinitializer, %77 ], [ %105, %103 ]
  ret <4 x float> %107
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.umin.i32(i32, i32) #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #3 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #3 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #4 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #7
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #7
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #7
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none)
declare i32 @llvm.smax.i32(i32, i32) #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.max.s.i32(i32, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.min.s.i32(i32, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { nocallback nocreateundeforpoison nofree nosync nounwind speculatable willreturn memory(none) }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { nounwind }
attributes #7 = { nounwind memory(none) }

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
!15 = !{ptr @ld_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 40, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 40, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"LineDropUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"lineCount", i32 20, i32 4, i32 0, !"float", !"vDrop", i32 24, i32 4, i32 0, !"float", !"spread", i32 28, i32 4, i32 0, !"float", !"hue", i32 32, i32 4, i32 0, !"float", !"brightness", i32 36, i32 4, i32 0, !"float", !"horizontal"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(ld_fragment)"}
!29 = !{!30, !31, i64 36}
!30 = !{!"_ZTS16LineDropUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 16}
!33 = !{!30, !31, i64 24}
!34 = !{!30, !31, i64 20}
!35 = !{!30, !31, i64 28}
!36 = !{!30, !31, i64 32}
!37 = distinct !{!37, !38}
!38 = !{!"llvm.loop.mustprogress"}
