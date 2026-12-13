; ModuleID = 'air/172.bc'
source_filename = "fg_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SCUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x float> @fg_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #2
  %7 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %8 = fadd fast <2 x float> %7, splat (float -1.000000e+00)
  %9 = extractelement <2 x float> %6, i64 0
  %10 = extractelement <2 x float> %6, i64 1
  %11 = extractelement <2 x float> %8, i64 0
  %12 = fmul fast float %9, %11
  %13 = fdiv fast float %12, %10
  %14 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %15 = load float, ptr addrspace(2) %14, align 8, !tbaa !29, !alias.scope !26
  %16 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %17 = load float, ptr addrspace(2) %16, align 8, !tbaa !32, !alias.scope !26
  %18 = tail call fast float @air.fast_clamp.f32(float %17, float 0.000000e+00, float 1.000000e+00) #2
  %19 = fmul fast float %18, f0x40C90FDB
  %20 = fadd fast float %19, f0x3F490FDB
  %21 = tail call fast float @air.fast_sin.f32(float %20) #2
  %22 = tail call fast float @air.fast_cos.f32(float %20) #2
  %23 = fmul fast float %22, %13
  %24 = extractelement <2 x float> %8, i64 1
  %25 = fmul fast float %21, %24
  %26 = fsub fast float %23, %25
  %27 = insertelement <2 x float> undef, float %26, i64 0
  %28 = fmul fast float %21, %13
  %29 = fmul fast float %22, %24
  %30 = fadd fast float %29, %28
  %31 = insertelement <2 x float> %27, float %30, i64 1
  %32 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %33 = load float, ptr addrspace(2) %32, align 4, !tbaa !33, !alias.scope !26
  %34 = tail call fast float @air.fast_fmax.f32(float 5.000000e-02, float %33) #2
  %35 = insertelement <2 x float> poison, float %34, i64 0
  %36 = shufflevector <2 x float> %35, <2 x float> poison, <2 x i32> zeroinitializer
  %37 = fmul fast <2 x float> %31, %36
  %38 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %39 = load float, ptr addrspace(2) %38, align 4, !tbaa !34, !alias.scope !26
  %40 = tail call fast float @air.fast_clamp.f32(float %39, float 0.000000e+00, float 1.000000e+00) #2
  %41 = fmul fast float %15, 4.300000e-01
  %42 = tail call fast float @air.fast_sin.f32(float %41) #2
  %43 = insertelement <2 x float> undef, float %42, i64 0
  %44 = fmul fast float %15, 3.100000e-01
  %45 = fmul fast float %15, 1.700000e-01
  %46 = tail call fast float @air.fast_sin.f32(float %45) #2
  %47 = fmul fast float %46, 1.400000e+00
  %48 = fadd fast float %47, %44
  %49 = tail call fast float @air.fast_sin.f32(float %48) #2
  %50 = insertelement <2 x float> %43, float %49, i64 1
  %51 = fmul fast float %40, 6.200000e-01
  %52 = insertelement <2 x float> poison, float %51, i64 0
  %53 = shufflevector <2 x float> %52, <2 x float> poison, <2 x i32> zeroinitializer
  %54 = fmul fast <2 x float> %50, %53
  %55 = fadd fast <2 x float> %54, %37
  %56 = extractelement <2 x float> %55, i64 1
  %57 = fmul fast float %56, 1.800000e+00
  %58 = fmul fast float %15, 5.200000e-01
  %59 = fadd fast float %57, %58
  %60 = tail call fast float @air.fast_sin.f32(float %59) #2
  %61 = insertelement <2 x float> undef, float %60, i64 0
  %62 = extractelement <2 x float> %55, i64 0
  %63 = fmul fast float %62, 1.550000e+00
  %64 = fmul fast float %15, 4.100000e-01
  %65 = fsub fast float %63, %64
  %66 = tail call fast float @air.fast_cos.f32(float %65) #2
  %67 = insertelement <2 x float> %61, float %66, i64 1
  %68 = fmul fast float %40, 2.000000e-01
  %69 = insertelement <2 x float> poison, float %68, i64 0
  %70 = shufflevector <2 x float> %69, <2 x float> poison, <2 x i32> zeroinitializer
  %71 = fmul fast <2 x float> %67, %70
  %72 = fadd fast <2 x float> %71, %55
  %73 = extractelement <2 x float> %72, i64 1
  %74 = fmul fast float %73, %73
  %75 = extractelement <2 x float> %72, i64 0
  %76 = fmul fast float %74, %75
  %77 = fsub fast float %76, %75
  %78 = insertelement <3 x float> poison, float %77, i64 0
  %79 = shufflevector <3 x float> %78, <3 x float> poison, <3 x i32> zeroinitializer
  %80 = fmul fast float %15, 2.500000e-01
  %81 = insertelement <3 x float> poison, float %80, i64 0
  %82 = shufflevector <3 x float> %81, <3 x float> poison, <3 x i32> zeroinitializer
  %83 = fsub fast <3 x float> <float 0.000000e+00, float 1.000000e+00, float 2.000000e+00>, %82
  %84 = fadd fast <3 x float> %83, %79
  %85 = tail call fast <3 x float> @air.fast_cos.v3f32(<3 x float> %84) #2
  %86 = fadd fast <3 x float> %85, splat (float 1.000000e+00)
  %87 = fmul fast <3 x float> %86, splat (float 5.000000e-01)
  %88 = tail call fast float @air.fast_sqrt.f32(float 5.000000e-01) #2
  %89 = insertelement <3 x float> poison, float %88, i64 0
  %90 = shufflevector <3 x float> %89, <3 x float> poison, <3 x i32> zeroinitializer
  %91 = fmul fast <3 x float> %87, %87
  %92 = fmul fast <3 x float> %91, %90
  %93 = fmul fast float %73, 8.500000e-01
  %94 = fmul fast float %15, 3.500000e-01
  %95 = fadd fast float %93, %94
  %96 = tail call fast float @air.fast_sin.f32(float %95) #2
  %97 = fmul fast float %96, 5.000000e-01
  %98 = fadd fast float %97, 5.000000e-01
  %99 = tail call fast float @air.fast_clamp.f32(float %98, float 0.000000e+00, float 1.000000e+00) #2
  %100 = insertelement <3 x float> poison, float %99, i64 0
  %101 = shufflevector <3 x float> %100, <3 x float> poison, <3 x i32> zeroinitializer
  %102 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %87, <3 x float> %92, <3 x float> %101) #2
  %103 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %104 = load float, ptr addrspace(2) %103, align 4, !tbaa !35, !alias.scope !26
  %105 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %104) #2
  %106 = insertelement <3 x float> poison, float %105, i64 0
  %107 = shufflevector <3 x float> %106, <3 x float> poison, <3 x i32> zeroinitializer
  %108 = fmul fast <3 x float> %107, %102
  %109 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %110 = load float, ptr addrspace(2) %109, align 4, !tbaa !36, !alias.scope !26
  %111 = tail call fast float @air.fast_clamp.f32(float %110, float 0.000000e+00, float 1.000000e+00) #2
  %112 = tail call fast float @air.dot.v3f32(<3 x float> %108, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #2
  %113 = insertelement <3 x float> poison, float %112, i64 0
  %114 = shufflevector <3 x float> %113, <3 x float> poison, <3 x i32> zeroinitializer
  %115 = fmul fast float %111, 5.500000e-01
  %116 = insertelement <3 x float> poison, float %115, i64 0
  %117 = shufflevector <3 x float> %116, <3 x float> poison, <3 x i32> zeroinitializer
  %118 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %108, <3 x float> %114, <3 x float> %117) #2
  %119 = fmul fast float %111, 6.500000e-01
  %120 = fsub fast float 1.000000e+00, %119
  %121 = insertelement <3 x float> poison, float %120, i64 0
  %122 = shufflevector <3 x float> %121, <3 x float> poison, <3 x i32> zeroinitializer
  %123 = fmul fast <3 x float> %122, %118
  %124 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %125 = load float, ptr addrspace(2) %124, align 8, !tbaa !37, !alias.scope !26
  %126 = tail call fast float @air.fast_clamp.f32(float %125, float 0.000000e+00, float 3.000000e+00) #2
  %127 = fadd fast <3 x float> %123, splat (float -5.000000e-01)
  %128 = insertelement <3 x float> poison, float %126, i64 0
  %129 = shufflevector <3 x float> %128, <3 x float> poison, <3 x i32> zeroinitializer
  %130 = fmul fast <3 x float> %129, %127
  %131 = fadd fast <3 x float> %130, splat (float 5.000000e-01)
  %132 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %131, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #2
  %133 = tail call fast <3 x float> @air.fast_sqrt.v3f32(<3 x float> %132) #2
  %134 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %135 = load float, ptr addrspace(2) %134, align 8, !tbaa !38, !alias.scope !26
  %136 = tail call fast float @air.fast_clamp.f32(float %135, float 0.000000e+00, float 1.000000e+00) #2
  %137 = tail call fast float @air.dot.v3f32(<3 x float> %133, <3 x float> <float 2.126000e-01, float 7.152000e-01, float 7.220000e-02>) #2
  %138 = fmul fast float %137, 7.500000e-01
  %139 = fadd fast float %138, 2.500000e-01
  %140 = fmul fast float %139, %136
  %141 = shufflevector <3 x float> %133, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %142 = insertelement <4 x float> %141, float %140, i64 3
  ret <4 x float> %142
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sqrt.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_cos.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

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
!15 = !{ptr @fg_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"FlowGradientUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"speed", i32 20, i32 4, i32 0, !"float", !"scale", i32 24, i32 4, i32 0, !"float", !"rotate", i32 28, i32 4, i32 0, !"float", !"intensity", i32 32, i32 4, i32 0, !"float", !"contrast", i32 36, i32 4, i32 0, !"float", !"darkness", i32 40, i32 4, i32 0, !"float", !"alpha", i32 44, i32 4, i32 0, !"float", !"wander"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(fg_fragment)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS20FlowGradientUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 24}
!33 = !{!30, !31, i64 20}
!34 = !{!30, !31, i64 44}
!35 = !{!30, !31, i64 28}
!36 = !{!30, !31, i64 36}
!37 = !{!30, !31, i64 32}
!38 = !{!30, !31, i64 40}
