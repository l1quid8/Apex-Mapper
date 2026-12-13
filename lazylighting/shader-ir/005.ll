; ModuleID = 'air/005.bc'
source_filename = "fx_zoom"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SlideParams = type { float, float }

@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <4 x float> @fx_zoom(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(8) "air-buffer-no-alias" %2, ptr addrspace(1) %3) local_unnamed_addr #0 {
  %5 = getelementptr inbounds %struct.SlideParams, ptr addrspace(2) %2, i64 0, i32 0
  %6 = load float, ptr addrspace(2) %5, align 4, !tbaa !25, !alias.scope !30, !noalias !33
  %7 = tail call fast float @air.fast_clamp.f32(float %6, float -1.000000e+00, float 1.000000e+00) #3
  %8 = fcmp fast olt float %7, 0.000000e+00
  br i1 %8, label %9, label %11

9:                                                ; preds = %4
  %10 = fmul fast float %7, 7.500000e-01
  br label %17

11:                                               ; preds = %4
  %12 = getelementptr inbounds %struct.SlideParams, ptr addrspace(2) %2, i64 0, i32 1
  %13 = load float, ptr addrspace(2) %12, align 4, !tbaa !35, !alias.scope !30, !noalias !33
  %14 = fadd fast float %13, -1.000000e+00
  %15 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %14) #3
  %16 = fmul fast float %15, %7
  br label %17

17:                                               ; preds = %11, %9
  %18 = phi float [ %10, %9 ], [ %16, %11 ]
  %19 = fadd fast float %18, 1.000000e+00
  %20 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %21 = insertelement <2 x float> poison, float %19, i64 0
  %22 = shufflevector <2 x float> %21, <2 x float> poison, <2 x i32> zeroinitializer
  %23 = fdiv fast <2 x float> %20, %22
  %24 = fadd fast <2 x float> %23, splat (float 5.000000e-01)
  %25 = fcmp fast olt <2 x float> %24, zeroinitializer
  %26 = tail call i1 @air.any.v2i1(<2 x i1> %25) #3
  br i1 %26, label %33, label %27

27:                                               ; preds = %17
  %28 = fcmp fast ogt <2 x float> %24, splat (float 1.000000e+00)
  %29 = tail call i1 @air.any.v2i1(<2 x i1> %28) #3
  br i1 %29, label %33, label %30

30:                                               ; preds = %27
  %31 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %24, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %32 = extractvalue { <4 x float>, i8 } %31, 0
  br label %33

33:                                               ; preds = %30, %27, %17
  %34 = phi <4 x float> [ %32, %30 ], [ <float 0.000000e+00, float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>, %27 ], [ <float 0.000000e+00, float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>, %17 ]
  ret <4 x float> %34
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i1 @air.any.v2i1(<2 x i1>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #3 = { nounwind willreturn memory(none) }
attributes #4 = { convergent nounwind willreturn memory(argmem: read) }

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
!15 = !{ptr @fx_zoom, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 8, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 8, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"ZoomParams", !"air.arg_name", !"z"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"amount", i32 4, i32 4, i32 0, !"float", !"maxScale"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"src"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!25 = !{!26, !27, i64 0}
!26 = !{!"_ZTS10ZoomParams", !27, i64 0, !27, i64 4}
!27 = !{!"float", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C++ TBAA"}
!30 = !{!31}
!31 = distinct !{!31, !32, !"air-alias-scope-arg(2)"}
!32 = distinct !{!32, !"air-alias-scopes(fx_zoom)"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"air-alias-scope-textures"}
!35 = !{!26, !27, i64 4}
