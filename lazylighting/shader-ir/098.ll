; ModuleID = 'air/098.bc'
source_filename = "draw_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.DrawUniforms = type { <2 x float>, float, float, <2 x float> }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x float> @draw_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(24) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.DrawUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = getelementptr inbounds %struct.DrawUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %7 = load <2 x float>, ptr addrspace(2) %6, align 8, !tbaa !23, !alias.scope !26
  %8 = getelementptr inbounds %struct.DrawUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %9 = load float, ptr addrspace(2) %8, align 8, !tbaa !29, !alias.scope !26
  %10 = getelementptr inbounds %struct.DrawUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %11 = load float, ptr addrspace(2) %10, align 4, !tbaa !32, !alias.scope !26
  %12 = tail call fast float @air.fast_fract.f32(float %11) #2
  %13 = fmul fast float %12, 6.000000e+00
  %14 = tail call fast float @air.fast_floor.f32(float %13) #2
  %15 = tail call i32 @air.convert.s.i32.f.f32(float %14) #2
  %16 = tail call fast float @air.convert.f.f32.s.i32(i32 %15) #2
  %17 = fsub fast float %13, %16
  %18 = fsub fast float 1.000000e+00, %17
  %19 = srem i32 %15, 6
  switch i32 %19, label %30 [
    i32 0, label %20
    i32 1, label %22
    i32 2, label %24
    i32 3, label %26
    i32 4, label %28
  ]

20:                                               ; preds = %3
  %21 = insertelement <3 x float> <float 1.000000e+00, float poison, float 0.000000e+00>, float %17, i64 1
  br label %32

22:                                               ; preds = %3
  %23 = insertelement <3 x float> <float poison, float 1.000000e+00, float 0.000000e+00>, float %18, i64 0
  br label %32

24:                                               ; preds = %3
  %25 = insertelement <3 x float> <float 0.000000e+00, float 1.000000e+00, float poison>, float %17, i64 2
  br label %32

26:                                               ; preds = %3
  %27 = insertelement <3 x float> <float 0.000000e+00, float poison, float 1.000000e+00>, float %18, i64 1
  br label %32

28:                                               ; preds = %3
  %29 = insertelement <3 x float> <float poison, float 0.000000e+00, float 1.000000e+00>, float %17, i64 0
  br label %32

30:                                               ; preds = %3
  %31 = insertelement <3 x float> <float 1.000000e+00, float 0.000000e+00, float poison>, float %18, i64 2
  br label %32

32:                                               ; preds = %30, %28, %26, %24, %22, %20
  %33 = phi <3 x float> [ %31, %30 ], [ %29, %28 ], [ %27, %26 ], [ %25, %24 ], [ %23, %22 ], [ %21, %20 ]
  %34 = fsub fast <2 x float> %1, %7
  %35 = fmul fast <2 x float> %34, %5
  %36 = tail call fast float @air.dot.v2f32(<2 x float> %35, <2 x float> %35) #2
  %37 = tail call fast float @air.fast_sqrt.f32(float %36) #2
  %38 = tail call fast float @air.fast_fmax.f32(float %9, float 1.000000e-03) #2
  %39 = fmul fast float %38, 6.000000e-01
  %40 = fsub fast float %37, %39
  %41 = fmul fast float %38, f0x3ECCCCCC
  %42 = fdiv fast float %40, %41
  %43 = tail call fast float @air.fast_clamp.f32(float %42, float 0.000000e+00, float 1.000000e+00) #2
  %44 = fmul fast float %43, %43
  %45 = fmul fast float %43, 2.000000e+00
  %46 = fsub fast float 3.000000e+00, %45
  %47 = fmul fast float %44, %46
  %48 = fsub fast float 1.000000e+00, %47
  %49 = insertelement <3 x float> poison, float %48, i64 0
  %50 = shufflevector <3 x float> %49, <3 x float> poison, <3 x i32> zeroinitializer
  %51 = fmul fast <3 x float> %50, %33
  %52 = shufflevector <3 x float> %51, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %53 = insertelement <4 x float> %52, float %48, i64 3
  ret <4 x float> %53
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

attributes #0 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { nounwind willreturn memory(none) }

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
!15 = !{ptr @draw_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 24, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 24, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"DrawUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 8, i32 0, !"float2", !"uv", i32 8, i32 4, i32 0, !"float", !"sizePx", i32 12, i32 4, i32 0, !"float", !"hue", i32 16, i32 8, i32 0, !"float2", !"dstSize"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(draw_fragment)"}
!29 = !{!30, !31, i64 8}
!30 = !{!"_ZTS12DrawUniforms", !24, i64 0, !31, i64 8, !31, i64 12, !24, i64 16}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 12}
