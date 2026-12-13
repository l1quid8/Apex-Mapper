; ModuleID = 'air/117.bc'
source_filename = "sw_sinewarp_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SCUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x half> @sw_sinewarp_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #2
  %7 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %8 = fmul fast <2 x float> %7, splat (float 2.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %8, float %13, i64 0
  %15 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = tail call fast float @air.fast_fmod.f32(float %16, float f0x45C4597C) #2
  %18 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %19 = load float, ptr addrspace(2) %18, align 8, !tbaa !32, !alias.scope !26
  %20 = tail call fast float @air.fast_fmax.f32(float %19, float f0x38D1B717) #2
  %21 = insertelement <2 x float> poison, float %20, i64 0
  %22 = shufflevector <2 x float> %21, <2 x float> poison, <2 x i32> zeroinitializer
  %23 = fdiv fast <2 x float> %14, %22
  %24 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %25 = load float, ptr addrspace(2) %24, align 4, !tbaa !33, !alias.scope !26
  %26 = tail call fast float @air.fast_sin.f32(float %25) #2
  %27 = tail call fast float @air.fast_cos.f32(float %25) #2
  %28 = extractelement <2 x float> %23, i64 0
  %29 = fmul fast float %28, %27
  %30 = extractelement <2 x float> %23, i64 1
  %31 = fmul fast float %30, %26
  %32 = fsub fast float %29, %31
  %33 = insertelement <2 x float> undef, float %32, i64 0
  %34 = fmul fast float %28, %26
  %35 = fmul fast float %30, %27
  %36 = fadd fast float %35, %34
  %37 = insertelement <2 x float> %33, float %36, i64 1
  %38 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %39 = load float, ptr addrspace(2) %38, align 8, !tbaa !34, !alias.scope !26
  %40 = insertelement <2 x float> poison, float %39, i64 0
  %41 = shufflevector <2 x float> %40, <2 x float> poison, <2 x i32> zeroinitializer
  %42 = fmul fast <2 x float> %37, %41
  %43 = insertelement <2 x float> poison, float %17, i64 0
  %44 = shufflevector <2 x float> %43, <2 x float> poison, <2 x i32> zeroinitializer
  %45 = fadd fast <2 x float> %42, %44
  %46 = tail call fast <2 x float> @air.fast_sin.v2f32(<2 x float> %45) #2
  %47 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %48 = load float, ptr addrspace(2) %47, align 4, !tbaa !35, !alias.scope !26
  %49 = insertelement <2 x float> poison, float %48, i64 0
  %50 = shufflevector <2 x float> %49, <2 x float> poison, <2 x i32> zeroinitializer
  %51 = fmul fast <2 x float> %50, %46
  %52 = fadd fast <2 x float> %51, %37
  %53 = extractelement <2 x float> %52, i64 0
  %54 = extractelement <2 x float> %52, i64 1
  %55 = fadd fast float %54, %17
  %56 = fadd fast float %55, %53
  %57 = fmul fast float %56, f0x40490FDB
  %58 = insertelement <3 x float> poison, float %57, i64 0
  %59 = shufflevector <3 x float> %58, <3 x float> poison, <3 x i32> zeroinitializer
  %60 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %61 = load float, ptr addrspace(2) %60, align 4, !tbaa !36, !alias.scope !26
  %62 = insertelement <3 x float> <float -1.256000e+00, float poison, float -2.100000e+00>, float %61, i64 1
  %63 = fadd fast <3 x float> %59, %62
  %64 = tail call fast <3 x float> @air.fast_sin.v3f32(<3 x float> %63) #2
  %65 = fmul fast <3 x float> %64, splat (float 5.000000e-01)
  %66 = fadd fast <3 x float> %65, splat (float 5.000000e-01)
  %67 = extractelement <3 x float> %66, i64 0
  %68 = extractelement <3 x float> %66, i64 1
  %69 = extractelement <3 x float> %66, i64 2
  %70 = tail call fast float @air.fast_fmax.f32(float %68, float %69) #2
  %71 = tail call fast float @air.fast_fmax.f32(float %67, float %70) #2
  %72 = tail call fast float @air.fast_fmax.f32(float %71, float f0x38D1B717) #2
  %73 = insertelement <3 x float> poison, float %72, i64 0
  %74 = shufflevector <3 x float> %73, <3 x float> poison, <3 x i32> zeroinitializer
  %75 = fdiv fast <3 x float> %66, %74
  %76 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %77 = load float, ptr addrspace(2) %76, align 8, !tbaa !37, !alias.scope !26
  %78 = insertelement <3 x float> poison, float %77, i64 0
  %79 = shufflevector <3 x float> %78, <3 x float> poison, <3 x i32> zeroinitializer
  %80 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %66, <3 x float> %75, <3 x float> %79) #2
  %81 = tail call fast float @air.dot.v2f32(<2 x float> %7, <2 x float> %7) #2
  %82 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %83 = load float, ptr addrspace(2) %82, align 4, !tbaa !38, !alias.scope !26
  %84 = fmul fast float %83, 2.000000e+00
  %85 = fadd fast float %84, 1.000000e+00
  %86 = fmul fast float %85, %81
  %87 = fsub fast float 1.000000e+00, %86
  %88 = tail call fast float @air.fast_clamp.f32(float %87, float 0.000000e+00, float 1.000000e+00) #2
  %89 = fmul fast float %88, %88
  %90 = fmul fast float %88, 2.000000e+00
  %91 = fsub fast float 3.000000e+00, %90
  %92 = fmul fast float %89, %91
  %93 = insertelement <3 x float> poison, float %92, i64 0
  %94 = shufflevector <3 x float> %93, <3 x float> poison, <3 x i32> zeroinitializer
  %95 = fmul fast <3 x float> %94, %80
  %96 = extractelement <3 x float> %95, i64 0
  %97 = fptrunc float %96 to half
  %98 = extractelement <3 x float> %95, i64 1
  %99 = fptrunc float %98 to half
  %100 = extractelement <3 x float> %95, i64 2
  %101 = fptrunc float %100 to half
  %102 = insertelement <4 x half> <half poison, half poison, half poison, half 1.000000e+00>, half %97, i64 0
  %103 = insertelement <4 x half> %102, half %99, i64 1
  %104 = insertelement <4 x half> %103, half %101, i64 2
  ret <4 x half> %104
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sin.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_sin.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmod.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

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
!15 = !{ptr @sw_sinewarp_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SWUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"warpScale", i32 20, i32 4, i32 0, !"float", !"warpAmount", i32 24, i32 4, i32 0, !"float", !"speed", i32 28, i32 4, i32 0, !"float", !"phaseG", i32 32, i32 4, i32 0, !"float", !"saturation", i32 36, i32 4, i32 0, !"float", !"rotate", i32 40, i32 4, i32 0, !"float", !"zoom", i32 44, i32 4, i32 0, !"float", !"vignette"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(sw_sinewarp_frag)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS10SWUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 40}
!33 = !{!30, !31, i64 36}
!34 = !{!30, !31, i64 16}
!35 = !{!30, !31, i64 20}
!36 = !{!30, !31, i64 28}
!37 = !{!30, !31, i64 32}
!38 = !{!30, !31, i64 44}
