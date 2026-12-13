; ModuleID = 'air/064.bc'
source_filename = "ldt_visualizeDye"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.ldt_Globals = type { float, float, float, <2 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
define <4 x float> @ldt_visualizeDye(<4 x float> %0, <2 x float> %1, ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(24) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = shufflevector <4 x float> %6, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %8 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %7) #4
  %9 = getelementptr inbounds %struct.ldt_Globals, ptr addrspace(2) %3, i64 0, i32 2
  %10 = load float, ptr addrspace(2) %9, align 8, !tbaa !25, !alias.scope !30, !noalias !33
  %11 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %10) #4
  %12 = insertelement <3 x float> poison, float %11, i64 0
  %13 = shufflevector <3 x float> %12, <3 x float> poison, <3 x i32> zeroinitializer
  %14 = fmul fast <3 x float> %13, %8
  %15 = getelementptr inbounds %struct.ldt_Globals, ptr addrspace(2) %3, i64 0, i32 0
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !35, !alias.scope !30, !noalias !33
  %17 = getelementptr inbounds %struct.ldt_Globals, ptr addrspace(2) %3, i64 0, i32 1
  %18 = load float, ptr addrspace(2) %17, align 4, !tbaa !36, !alias.scope !30, !noalias !33
  %19 = tail call fast float @air.dot.v3f32(<3 x float> %14, <3 x float> <float 2.990000e-01, float 5.870000e-01, float 1.140000e-01>) #4
  %20 = insertelement <3 x float> undef, float %19, i64 0
  %21 = tail call fast float @air.dot.v3f32(<3 x float> %14, <3 x float> <float 5.960000e-01, float -2.740000e-01, float -3.220000e-01>) #4
  %22 = tail call fast float @air.dot.v3f32(<3 x float> %14, <3 x float> <float 2.110000e-01, float -5.230000e-01, float 3.120000e-01>) #4
  %23 = tail call fast float @air.fast_cos.f32(float %16) #4
  %24 = tail call fast float @air.fast_sin.f32(float %16) #4
  %25 = fmul fast float %23, %21
  %26 = fmul fast float %24, %22
  %27 = fsub fast float %25, %26
  %28 = fmul fast float %24, %21
  %29 = fmul fast float %23, %22
  %30 = fadd fast float %28, %29
  %31 = insertelement <3 x float> %20, float %27, i64 1
  %32 = insertelement <3 x float> %31, float %30, i64 2
  %33 = tail call fast float @air.dot.v3f32(<3 x float> %32, <3 x float> <float 1.000000e+00, float f0x3F74BC6A, float f0x3F1EF9DB>) #4
  %34 = insertelement <3 x float> undef, float %33, i64 0
  %35 = tail call fast float @air.dot.v3f32(<3 x float> %32, <3 x float> <float 1.000000e+00, float -2.720000e-01, float -6.470000e-01>) #4
  %36 = insertelement <3 x float> %34, float %35, i64 1
  %37 = tail call fast float @air.dot.v3f32(<3 x float> %32, <3 x float> <float 1.000000e+00, float -1.106000e+00, float 1.703000e+00>) #4
  %38 = insertelement <3 x float> %36, float %37, i64 2
  %39 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %14) #4
  %40 = tail call fast <3 x float> @air.fast_saturate.v3f32(<3 x float> %38) #4
  %41 = insertelement <3 x float> poison, float %18, i64 0
  %42 = shufflevector <3 x float> %41, <3 x float> poison, <3 x i32> zeroinitializer
  %43 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %39, <3 x float> %40, <3 x float> %42) #4
  %44 = extractelement <4 x float> %6, i64 3
  %45 = fadd fast float %44, -4.000000e-01
  %46 = fmul fast float %45, f0x40D55555
  %47 = tail call fast float @air.fast_clamp.f32(float %46, float 0.000000e+00, float 1.000000e+00) #4
  %48 = fmul fast float %47, %47
  %49 = fmul fast float %47, 2.000000e+00
  %50 = fsub fast float 3.000000e+00, %49
  %51 = fmul fast float %48, %50
  %52 = shufflevector <3 x float> %43, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %53 = insertelement <4 x float> %52, float %51, i64 3
  ret <4 x float> %53
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_saturate.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { convergent nounwind willreturn memory(argmem: read) }
attributes #4 = { nounwind willreturn memory(none) }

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
!15 = !{ptr @ldt_visualizeDye, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"dye"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 24, !"air.location_index", i32 1, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 24, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"ldt_Globals", !"air.arg_name", !"G"}
!23 = !{i32 0, i32 4, i32 0, !"float", !"huePhase", i32 4, i32 4, i32 0, !"float", !"hueStrength", i32 8, i32 4, i32 0, !"float", !"brightness", i32 16, i32 8, i32 0, !"float2", !"_pad"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26, !27, i64 8}
!26 = !{!"_ZTS11ldt_Globals", !27, i64 0, !27, i64 4, !27, i64 8, !28, i64 16}
!27 = !{!"float", !28, i64 0}
!28 = !{!"omnipotent char", !29, i64 0}
!29 = !{!"Simple C++ TBAA"}
!30 = !{!31}
!31 = distinct !{!31, !32, !"air-alias-scope-arg(3)"}
!32 = distinct !{!32, !"air-alias-scopes(ldt_visualizeDye)"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"air-alias-scope-textures"}
!35 = !{!26, !27, i64 0}
!36 = !{!26, !27, i64 4}
