; ModuleID = 'air/010.bc'
source_filename = "fx_fisheye"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.FilterParams = type { <4 x float>, <4 x float> }

@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <4 x float> @fx_fisheye(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(32) "air-buffer-no-alias" %2, ptr addrspace(1) %3) local_unnamed_addr #0 {
  %5 = getelementptr inbounds %struct.FilterParams, ptr addrspace(2) %2, i64 0, i32 0
  %6 = load <4 x float>, ptr addrspace(2) %5, align 16, !alias.scope !25, !noalias !28
  %7 = extractelement <4 x float> %6, i64 1
  %8 = tail call fast float @air.fast_fmax.f32(float %7, float 1.000000e-03) #3
  %9 = shufflevector <4 x float> %6, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %10 = tail call fast <2 x float> @air.fast_clamp.v2f32(<2 x float> %9, <2 x float> zeroinitializer, <2 x float> splat (float 1.000000e+00)) #3
  %11 = getelementptr inbounds %struct.FilterParams, ptr addrspace(2) %2, i64 0, i32 1
  %12 = load <4 x float>, ptr addrspace(2) %11, align 16, !alias.scope !25, !noalias !28
  %13 = shufflevector <4 x float> %12, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %14 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %13, <2 x float> splat (float 1.000000e+00)) #3
  %15 = extractelement <2 x float> %14, i64 0
  %16 = extractelement <2 x float> %14, i64 1
  %17 = fsub fast <2 x float> %1, %10
  %18 = extractelement <2 x float> %17, i64 0
  %19 = fmul fast float %15, %18
  %20 = fdiv fast float %19, %16
  %21 = insertelement <2 x float> %17, float %20, i64 0
  %22 = tail call fast float @air.dot.v2f32(<2 x float> %21, <2 x float> %21) #3
  %23 = tail call fast float @air.fast_sqrt.f32(float %22) #3
  %24 = fcmp fast olt float %23, %8
  br i1 %24, label %25, label %46

25:                                               ; preds = %4
  %26 = extractelement <4 x float> %6, i64 0
  %27 = tail call fast float @air.fast_clamp.f32(float %26, float 0.000000e+00, float 1.000000e+00) #3
  %28 = fdiv fast float %23, %8
  %29 = tail call fast float @air.fast_clamp.f32(float %28, float 0.000000e+00, float 1.000000e+00) #3
  %30 = tail call fast float @air.mix.f32(float 1.000000e+00, float %29, float %27) #3
  %31 = fadd fast float %29, f0xBF51EB85
  %32 = fmul fast float %31, f0x40B1C71C
  %33 = tail call fast float @air.fast_clamp.f32(float %32, float 0.000000e+00, float 1.000000e+00) #3
  %34 = fmul fast float %33, %33
  %35 = fmul fast float %33, 2.000000e+00
  %36 = fsub fast float 3.000000e+00, %35
  %37 = fmul fast float %34, %36
  %38 = fsub fast float 1.000000e+00, %37
  %39 = insertelement <2 x float> poison, float %30, i64 0
  %40 = shufflevector <2 x float> %39, <2 x float> poison, <2 x i32> zeroinitializer
  %41 = fmul fast <2 x float> %40, %17
  %42 = fadd fast <2 x float> %41, %10
  %43 = insertelement <2 x float> poison, float %38, i64 0
  %44 = shufflevector <2 x float> %43, <2 x float> poison, <2 x i32> zeroinitializer
  %45 = tail call fast <2 x float> @air.mix.v2f32(<2 x float> %1, <2 x float> %42, <2 x float> %44) #3
  br label %46

46:                                               ; preds = %25, %4
  %47 = phi <2 x float> [ %45, %25 ], [ %1, %4 ]
  %48 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %47, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %49 = extractvalue { <4 x float>, i8 } %48, 0
  ret <4 x float> %49
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.mix.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_clamp.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #2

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
!15 = !{ptr @fx_fisheye, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 32, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 32, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"FilterParams", !"air.arg_name", !"p"}
!22 = !{i32 0, i32 16, i32 0, !"float4", !"values", i32 16, i32 16, i32 0, !"float4", !"aux"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"src"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!25 = !{!26}
!26 = distinct !{!26, !27, !"air-alias-scope-arg(2)"}
!27 = distinct !{!27, !"air-alias-scopes(fx_fisheye)"}
!28 = !{!29}
!29 = distinct !{!29, !27, !"air-alias-scope-textures"}
