; ModuleID = 'air/113.bc'
source_filename = "rvd_display_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.KaleidoParams = type { <2 x float>, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @rvd_display_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(24) "air-buffer-no-alias" %2, ptr addrspace(1) readonly captures(none) %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = extractelement <4 x float> %6, i64 0
  %8 = tail call fast float @air.fast_clamp.f32(float %7, float 0.000000e+00, float 1.000000e+00) #4
  %9 = fsub fast float 1.000000e+00, %8
  %10 = fcmp fast ugt float %9, 2.000000e-03
  br i1 %10, label %11, label %88

11:                                               ; preds = %4
  %12 = getelementptr inbounds %struct.KaleidoParams, ptr addrspace(2) %2, i64 0, i32 2
  %13 = load float, ptr addrspace(2) %12, align 4, !tbaa !25, !alias.scope !30, !noalias !33
  %14 = tail call fast float @air.fast_clamp.f32(float %13, float 0.000000e+00, float 2.000000e+00) #4
  %15 = fmul fast float %14, 5.000000e-01
  %16 = tail call fast float @air.mix.f32(float 3.000000e-01, float 4.000000e-02, float %15) #4
  %17 = fsub fast float %8, %16
  %18 = fsub fast float 5.500000e-01, %16
  %19 = fdiv fast float %17, %18
  %20 = tail call fast float @air.fast_clamp.f32(float %19, float 0.000000e+00, float 1.000000e+00) #4
  %21 = fmul fast float %20, %20
  %22 = fmul fast float %20, 2.000000e+00
  %23 = fsub fast float 3.000000e+00, %22
  %24 = fmul fast float %21, %23
  %25 = fadd fast float %8, -5.500000e-01
  %26 = fmul fast float %25, f0x4014D653
  %27 = tail call fast float @air.fast_clamp.f32(float %26, float 0.000000e+00, float 1.000000e+00) #4
  %28 = fmul fast float %27, %27
  %29 = fmul fast float %27, 2.000000e+00
  %30 = fsub fast float 3.000000e+00, %29
  %31 = fmul fast float %28, %30
  %32 = fsub fast float 1.000000e+00, %31
  %33 = fmul fast float %24, %32
  %34 = getelementptr inbounds %struct.KaleidoParams, ptr addrspace(2) %2, i64 0, i32 1
  %35 = load float, ptr addrspace(2) %34, align 8, !tbaa !35, !alias.scope !30, !noalias !33
  %36 = fmul fast float %35, 2.600000e+00
  %37 = extractelement <2 x float> %1, i64 0
  %38 = extractelement <2 x float> %1, i64 1
  %39 = fadd fast float %37, %38
  %40 = fmul fast float %39, 1.400000e+01
  %41 = fadd fast float %36, %40
  %42 = tail call fast float @air.fast_sin.f32(float %41) #4
  %43 = fmul fast float %42, 1.500000e-01
  %44 = fadd fast float %43, 8.500000e-01
  %45 = fmul fast float %33, %44
  %46 = getelementptr inbounds %struct.KaleidoParams, ptr addrspace(2) %2, i64 0, i32 3
  %47 = load float, ptr addrspace(2) %46, align 8, !tbaa !36, !alias.scope !30, !noalias !33
  %48 = insertelement <3 x float> poison, float %47, i64 0
  %49 = shufflevector <3 x float> %48, <3 x float> poison, <3 x i32> zeroinitializer
  %50 = fadd fast <3 x float> %49, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %51 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %50, i32 0) #7
  %52 = fmul fast <3 x float> %51, splat (float 6.000000e+00)
  %53 = fadd fast <3 x float> %52, splat (float -3.000000e+00)
  %54 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %53) #4
  %55 = fadd fast <3 x float> %54, splat (float -1.000000e+00)
  %56 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %55, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %57 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %56, <3 x float> splat (float 8.500000e-01)) #4
  %58 = insertelement <3 x float> poison, float %45, i64 0
  %59 = shufflevector <3 x float> %58, <3 x float> poison, <3 x i32> zeroinitializer
  %60 = insertelement <3 x float> poison, float %13, i64 0
  %61 = shufflevector <3 x float> %60, <3 x float> poison, <3 x i32> zeroinitializer
  %62 = fmul fast <3 x float> %57, %61
  %63 = fmul fast <3 x float> %62, %59
  %64 = fadd fast float %47, 6.000000e-02
  %65 = tail call fast float @air.fast_fract.f32(float %64) #4
  %66 = insertelement <3 x float> poison, float %65, i64 0
  %67 = shufflevector <3 x float> %66, <3 x float> poison, <3 x i32> zeroinitializer
  %68 = fadd fast <3 x float> %67, <float 0.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %69 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %68, i32 0) #7
  %70 = fmul fast <3 x float> %69, splat (float 6.000000e+00)
  %71 = fadd fast <3 x float> %70, splat (float -3.000000e+00)
  %72 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %71) #4
  %73 = fadd fast <3 x float> %72, splat (float -1.000000e+00)
  %74 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %73, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %75 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %74, <3 x float> splat (float 4.500000e-01)) #4
  %76 = fmul fast <3 x float> %58, %58
  %77 = fmul fast float %13, 8.000000e-01
  %78 = insertelement <3 x float> poison, float %77, i64 0
  %79 = fmul fast <3 x float> %76, %78
  %80 = shufflevector <3 x float> %79, <3 x float> poison, <3 x i32> zeroinitializer
  %81 = fmul fast <3 x float> %80, %75
  %82 = fadd fast <3 x float> %81, %63
  %83 = tail call fast <3 x float> @air.fast_fmin.v3f32(<3 x float> %82, <3 x float> splat (float 1.000000e+00)) #4
  %84 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %83) #4
  %85 = shufflevector <3 x half> %84, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %86 = fptrunc float %9 to half
  %87 = insertelement <4 x half> %85, half %86, i64 3
  br label %88

88:                                               ; preds = %11, %4
  %89 = phi <4 x half> [ %87, %11 ], [ zeroinitializer, %4 ]
  ret <4 x half> %89
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmin.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #5

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #6 = { convergent nounwind willreturn memory(argmem: read) }
attributes #7 = { nounwind }
attributes #8 = { nounwind memory(none) }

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
!15 = !{ptr @rvd_display_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 24, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 24, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"RVDDisplayUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 8, i32 0, !"float2", !"resolution", i32 8, i32 4, i32 0, !"float", !"time", i32 12, i32 4, i32 0, !"float", !"glow", i32 16, i32 4, i32 0, !"float", !"hue"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"maskTex"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26, !29, i64 12}
!26 = !{!"_ZTS18RVDDisplayUniforms", !27, i64 0, !29, i64 8, !29, i64 12, !29, i64 16}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C++ TBAA"}
!29 = !{!"float", !27, i64 0}
!30 = !{!31}
!31 = distinct !{!31, !32, !"air-alias-scope-arg(2)"}
!32 = distinct !{!32, !"air-alias-scopes(rvd_display_frag)"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"air-alias-scope-textures"}
!35 = !{!26, !29, i64 8}
!36 = !{!26, !29, i64 16}
