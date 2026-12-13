; ModuleID = 'air/112.bc'
source_filename = "rvd_evolve_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.RVDEvolveUniforms = type { <2 x float>, <2 x float>, <2 x float>, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <4 x half> @rvd_evolve_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(56) "air-buffer-no-alias" %2, ptr addrspace(1) %3) local_unnamed_addr #0 {
  %5 = extractelement <2 x float> %1, i64 1
  %6 = fmul fast float %5, 2.100000e+01
  %7 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %8 = load float, ptr addrspace(2) %7, align 8, !tbaa !25, !alias.scope !30, !noalias !33
  %9 = fmul fast float %8, 1.400000e+00
  %10 = fadd fast float %9, %6
  %11 = tail call fast float @air.fast_sin.f32(float %10) #3
  %12 = fmul fast float %5, 4.700000e+01
  %13 = fmul fast float %8, f0x3F666666
  %14 = fsub fast float %12, %13
  %15 = tail call fast float @air.fast_sin.f32(float %14) #3
  %16 = fmul fast float %15, 5.000000e-01
  %17 = fadd fast float %16, %11
  %18 = insertelement <2 x float> undef, float %17, i64 0
  %19 = extractelement <2 x float> %1, i64 0
  %20 = fmul fast float %19, 1.700000e+01
  %21 = fmul fast float %8, 1.100000e+00
  %22 = fsub fast float %20, %21
  %23 = tail call fast float @air.fast_cos.f32(float %22) #3
  %24 = fmul fast float %19, 3.900000e+01
  %25 = fmul fast float %8, f0x3F333333
  %26 = fadd fast float %25, %24
  %27 = tail call fast float @air.fast_cos.f32(float %26) #3
  %28 = fmul fast float %27, 5.000000e-01
  %29 = fadd fast float %28, %23
  %30 = insertelement <2 x float> %18, float %29, i64 1
  %31 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %32 = load float, ptr addrspace(2) %31, align 4, !tbaa !35, !alias.scope !30, !noalias !33
  %33 = fmul fast float %32, 1.600000e+00
  %34 = insertelement <2 x float> poison, float %33, i64 0
  %35 = shufflevector <2 x float> %34, <2 x float> poison, <2 x i32> zeroinitializer
  %36 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %37 = load <2 x float>, ptr addrspace(2) %36, align 8, !tbaa !36, !alias.scope !30, !noalias !33
  %38 = fmul fast <2 x float> %30, %37
  %39 = fmul fast <2 x float> %38, %35
  %40 = fadd fast <2 x float> %39, %1
  %41 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %40, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %42 = extractvalue { <4 x float>, i8 } %41, 0
  %43 = extractelement <4 x float> %42, i64 0
  %44 = insertelement <2 x float> %37, float 0.000000e+00, i64 1
  %45 = fmul fast float %32, 2.000000e+00
  %46 = fadd fast float %45, 1.000000e+00
  %47 = insertelement <2 x float> poison, float %46, i64 0
  %48 = shufflevector <2 x float> %47, <2 x float> poison, <2 x i32> zeroinitializer
  %49 = fmul fast <2 x float> %48, %44
  %50 = insertelement <2 x float> %37, float 0.000000e+00, i64 0
  %51 = fmul fast <2 x float> %48, %50
  %52 = fadd fast <2 x float> %49, %1
  %53 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %52, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %54 = extractvalue { <4 x float>, i8 } %53, 0
  %55 = extractelement <4 x float> %54, i64 0
  %56 = fsub fast <2 x float> %1, %49
  %57 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %56, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %58 = extractvalue { <4 x float>, i8 } %57, 0
  %59 = extractelement <4 x float> %58, i64 0
  %60 = fadd fast float %59, %55
  %61 = fadd fast <2 x float> %51, %1
  %62 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %61, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %63 = extractvalue { <4 x float>, i8 } %62, 0
  %64 = extractelement <4 x float> %63, i64 0
  %65 = fadd fast float %60, %64
  %66 = fsub fast <2 x float> %1, %51
  %67 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %66, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %68 = extractvalue { <4 x float>, i8 } %67, 0
  %69 = extractelement <4 x float> %68, i64 0
  %70 = fadd fast float %65, %69
  %71 = fmul fast float %70, 2.500000e-01
  %72 = fmul fast float %32, 4.000000e-01
  %73 = tail call fast float @air.mix.f32(float %43, float %71, float %72) #3
  %74 = fadd fast float %70, -3.000000e+00
  %75 = tail call fast float @air.fast_clamp.f32(float %74, float 0.000000e+00, float 1.000000e+00) #3
  %76 = fmul fast float %75, %75
  %77 = fmul fast float %75, 2.000000e+00
  %78 = fsub fast float 3.000000e+00, %77
  %79 = fmul fast float %76, %78
  %80 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %81 = load float, ptr addrspace(2) %80, align 8, !tbaa !37, !alias.scope !30, !noalias !33
  %82 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %83 = load float, ptr addrspace(2) %82, align 8, !tbaa !38, !alias.scope !30, !noalias !33
  %84 = fmul fast float %83, %81
  %85 = tail call fast float @air.mix.f32(float 1.000000e+00, float 1.200000e-01, float %79) #3
  %86 = fmul fast float %84, %85
  %87 = fsub fast float %73, %86
  %88 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %89 = load float, ptr addrspace(2) %88, align 4, !tbaa !39, !alias.scope !30, !noalias !33
  %90 = fcmp fast ogt float %89, 5.000000e-01
  br i1 %90, label %91, label %133

91:                                               ; preds = %4
  %92 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %93 = load float, ptr addrspace(2) %92, align 8, !tbaa !40, !alias.scope !30, !noalias !33
  %94 = fmul fast float %93, %19
  %95 = insertelement <2 x float> %1, float %94, i64 0
  %96 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %97 = load <2 x float>, ptr addrspace(2) %96, align 8, !alias.scope !30, !noalias !33
  %98 = extractelement <2 x float> %97, i64 0
  %99 = fmul fast float %98, %93
  %100 = insertelement <2 x float> %97, float %99, i64 0
  %101 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %102 = load <2 x float>, ptr addrspace(2) %101, align 8, !alias.scope !30, !noalias !33
  %103 = extractelement <2 x float> %102, i64 0
  %104 = fmul fast float %103, %93
  %105 = insertelement <2 x float> %102, float %104, i64 0
  %106 = fsub fast <2 x float> %105, %100
  %107 = fsub fast <2 x float> %95, %100
  %108 = tail call fast float @air.dot.v2f32(<2 x float> %107, <2 x float> %106) #3
  %109 = tail call fast float @air.dot.v2f32(<2 x float> %106, <2 x float> %106) #3
  %110 = tail call fast float @air.fast_fmax.f32(float %109, float f0x358637BD) #3
  %111 = fdiv fast float %108, %110
  %112 = tail call fast float @air.fast_clamp.f32(float %111, float 0.000000e+00, float 1.000000e+00) #3
  %113 = insertelement <2 x float> poison, float %112, i64 0
  %114 = shufflevector <2 x float> %113, <2 x float> poison, <2 x i32> zeroinitializer
  %115 = fmul fast <2 x float> %106, %114
  %116 = fadd fast <2 x float> %100, %115
  %117 = fsub fast <2 x float> %95, %116
  %118 = tail call fast float @air.dot.v2f32(<2 x float> %117, <2 x float> %117) #3
  %119 = tail call fast float @air.fast_sqrt.f32(float %118) #3
  %120 = getelementptr inbounds %struct.RVDEvolveUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %121 = load float, ptr addrspace(2) %120, align 4, !tbaa !41, !alias.scope !30, !noalias !33
  %122 = fmul fast float %121, f0x3F6147AE
  %123 = fsub fast float %119, %122
  %124 = fmul fast float %121, f0x3DF5C290
  %125 = fdiv fast float %123, %124
  %126 = tail call fast float @air.fast_clamp.f32(float %125, float 0.000000e+00, float 1.000000e+00) #3
  %127 = fmul fast float %126, %126
  %128 = fmul fast float %126, 2.000000e+00
  %129 = fsub fast float 3.000000e+00, %128
  %130 = fmul fast float %127, %129
  %131 = fsub fast float 1.000000e+00, %130
  %132 = tail call fast float @air.fast_fmax.f32(float %87, float %131) #3
  br label %133

133:                                              ; preds = %91, %4
  %134 = phi float [ %132, %91 ], [ %87, %4 ]
  %135 = tail call fast float @air.fast_clamp.f32(float %134, float 0.000000e+00, float 1.000000e+00) #3
  %136 = fptrunc float %135 to half
  %137 = insertelement <4 x half> <half poison, half 0.000000e+00, half 0.000000e+00, half 1.000000e+00>, half %136, i64 0
  ret <4 x half> %137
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
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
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
!15 = !{ptr @rvd_evolve_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 56, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 56, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"RVDEvolveUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 8, i32 0, !"float2", !"texel", i32 8, i32 8, i32 0, !"float2", !"strokeA", i32 16, i32 8, i32 0, !"float2", !"strokeB", i32 24, i32 4, i32 0, !"float", !"aspect", i32 28, i32 4, i32 0, !"float", !"brushRadiusUV", i32 32, i32 4, i32 0, !"float", !"returnRate", i32 36, i32 4, i32 0, !"float", !"flow", i32 40, i32 4, i32 0, !"float", !"dt", i32 44, i32 4, i32 0, !"float", !"stampActive", i32 48, i32 4, i32 0, !"float", !"time"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"prev"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26, !29, i64 48}
!26 = !{!"_ZTS17RVDEvolveUniforms", !27, i64 0, !27, i64 8, !27, i64 16, !29, i64 24, !29, i64 28, !29, i64 32, !29, i64 36, !29, i64 40, !29, i64 44, !29, i64 48}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C++ TBAA"}
!29 = !{!"float", !27, i64 0}
!30 = !{!31}
!31 = distinct !{!31, !32, !"air-alias-scope-arg(2)"}
!32 = distinct !{!32, !"air-alias-scopes(rvd_evolve_frag)"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"air-alias-scope-textures"}
!35 = !{!26, !29, i64 36}
!36 = !{!27, !27, i64 0}
!37 = !{!26, !29, i64 32}
!38 = !{!26, !29, i64 40}
!39 = !{!26, !29, i64 44}
!40 = !{!26, !29, i64 24}
!41 = !{!26, !29, i64 28}
