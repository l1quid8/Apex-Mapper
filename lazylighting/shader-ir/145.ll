; ModuleID = 'air/145.bc'
source_filename = "rb_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.CSeqUniforms = type { float, <2 x float>, float, float, float, float, float, float }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x float> @rb_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(40) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %5 = load float, ptr addrspace(2) %4, align 4, !tbaa !23, !alias.scope !28
  %6 = fmul fast float %5, f0x40C90FDB
  %7 = tail call fast float @air.fast_cos.f32(float %6) #2
  %8 = insertelement <2 x float> undef, float %7, i64 0
  %9 = tail call fast float @air.fast_sin.f32(float %6) #2
  %10 = insertelement <2 x float> %8, float %9, i64 1
  %11 = tail call fast float @air.dot.v2f32(<2 x float> %10, <2 x float> %10) #2
  %12 = tail call fast float @air.fast_rsqrt.f32(float %11) #2
  %13 = insertelement <2 x float> poison, float %12, i64 0
  %14 = shufflevector <2 x float> %13, <2 x float> poison, <2 x i32> zeroinitializer
  %15 = fmul fast <2 x float> %14, %10
  %16 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %17 = tail call fast float @air.dot.v2f32(<2 x float> %16, <2 x float> %15) #2
  %18 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %19 = load float, ptr addrspace(2) %18, align 8, !tbaa !31, !alias.scope !28
  %20 = tail call fast float @air.fast_fmax.f32(float f0x38D1B717, float %19) #2
  %21 = fmul fast float %20, %17
  %22 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %23 = load float, ptr addrspace(2) %22, align 8, !tbaa !32, !alias.scope !28
  %24 = fadd fast float %21, %23
  %25 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %26 = load float, ptr addrspace(2) %25, align 4, !tbaa !33, !alias.scope !28
  %27 = fadd fast float %24, %26
  %28 = fmul fast float %27, f0x40C90FDB
  %29 = insertelement <3 x float> poison, float %28, i64 0
  %30 = shufflevector <3 x float> %29, <3 x float> poison, <3 x i32> zeroinitializer
  %31 = fadd fast <3 x float> %30, <float 0.000000e+00, float f0x40060A92, float f0x40860A92>
  %32 = tail call fast <3 x float> @air.fast_cos.v3f32(<3 x float> %31) #2
  %33 = fmul fast <3 x float> %32, splat (float 5.000000e-01)
  %34 = fadd fast <3 x float> %33, splat (float 5.000000e-01)
  %35 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %36 = load float, ptr addrspace(2) %35, align 8, !tbaa !34, !alias.scope !28
  %37 = tail call fast float @air.fast_clamp.f32(float %36, float 0.000000e+00, float 1.000000e+00) #2
  %38 = tail call fast float @air.dot.v3f32(<3 x float> %34, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #2
  %39 = insertelement <3 x float> poison, float %38, i64 0
  %40 = shufflevector <3 x float> %39, <3 x float> poison, <3 x i32> zeroinitializer
  %41 = fmul fast float %37, 5.500000e-01
  %42 = insertelement <3 x float> poison, float %41, i64 0
  %43 = shufflevector <3 x float> %42, <3 x float> poison, <3 x i32> zeroinitializer
  %44 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %34, <3 x float> %40, <3 x float> %43) #2
  %45 = fmul fast float %37, 6.500000e-01
  %46 = fsub fast float 1.000000e+00, %45
  %47 = insertelement <3 x float> poison, float %46, i64 0
  %48 = shufflevector <3 x float> %47, <3 x float> poison, <3 x i32> zeroinitializer
  %49 = fmul fast <3 x float> %48, %44
  %50 = getelementptr inbounds %struct.CSeqUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %51 = load float, ptr addrspace(2) %50, align 4, !tbaa !35, !alias.scope !28
  %52 = tail call fast float @air.fast_clamp.f32(float %51, float 0.000000e+00, float 3.000000e+00) #2
  %53 = fadd fast <3 x float> %49, splat (float -5.000000e-01)
  %54 = insertelement <3 x float> poison, float %52, i64 0
  %55 = shufflevector <3 x float> %54, <3 x float> poison, <3 x i32> zeroinitializer
  %56 = fmul fast <3 x float> %55, %53
  %57 = fadd fast <3 x float> %56, splat (float 5.000000e-01)
  %58 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %57, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #2
  %59 = shufflevector <3 x float> %58, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %60 = insertelement <4 x float> %59, float 1.000000e+00, i64 3
  ret <4 x float> %60
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_cos.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @rb_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 40, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 40, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"RainbowUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"speed", i32 20, i32 4, i32 0, !"float", !"rotation", i32 24, i32 4, i32 0, !"float", !"width", i32 28, i32 4, i32 0, !"float", !"hueShift", i32 32, i32 4, i32 0, !"float", !"darkness", i32 36, i32 4, i32 0, !"float", !"contrast"}
!23 = !{!24, !25, i64 20}
!24 = !{!"_ZTS15RainbowUniforms", !25, i64 0, !26, i64 8, !25, i64 16, !25, i64 20, !25, i64 24, !25, i64 28, !25, i64 32, !25, i64 36}
!25 = !{!"float", !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(2)"}
!30 = distinct !{!30, !"air-alias-scopes(rb_fragment)"}
!31 = !{!24, !25, i64 24}
!32 = !{!24, !25, i64 0}
!33 = !{!24, !25, i64 28}
!34 = !{!24, !25, i64 32}
!35 = !{!24, !25, i64 36}
