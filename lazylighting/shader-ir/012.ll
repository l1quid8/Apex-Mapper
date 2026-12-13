; ModuleID = 'air/012.bc'
source_filename = "fx_vintage"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.FilterParams = type { <4 x float>, <4 x float> }

@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
define <4 x float> @fx_vintage(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(32) "air-buffer-no-alias" %2, ptr addrspace(1) readonly captures(none) %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = getelementptr inbounds %struct.FilterParams, ptr addrspace(2) %2, i64 0, i32 0
  %8 = load <4 x float>, ptr addrspace(2) %7, align 16, !alias.scope !25, !noalias !28
  %9 = extractelement <4 x float> %8, i64 0
  %10 = tail call fast float @air.fast_clamp.f32(float %9, float 0.000000e+00, float 1.000000e+00) #4
  %11 = extractelement <4 x float> %8, i64 1
  %12 = getelementptr inbounds %struct.FilterParams, ptr addrspace(2) %2, i64 0, i32 1
  %13 = load <4 x float>, ptr addrspace(2) %12, align 16, !alias.scope !25, !noalias !28
  %14 = shufflevector <4 x float> %13, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %15 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %14, <2 x float> splat (float 1.000000e+00)) #4
  %16 = shufflevector <4 x float> %6, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %17 = tail call fast float @air.dot.v3f32(<3 x float> %16, <3 x float> <float 3.930000e-01, float f0x3F44DD2F, float 1.890000e-01>) #4
  %18 = insertelement <3 x float> undef, float %17, i64 0
  %19 = tail call fast float @air.dot.v3f32(<3 x float> %16, <3 x float> <float 3.490000e-01, float 6.860000e-01, float 1.680000e-01>) #4
  %20 = insertelement <3 x float> %18, float %19, i64 1
  %21 = tail call fast float @air.dot.v3f32(<3 x float> %16, <3 x float> <float 2.720000e-01, float 5.340000e-01, float 1.310000e-01>) #4
  %22 = insertelement <3 x float> %20, float %21, i64 2
  %23 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %24 = fadd fast <2 x float> %23, splat (float -1.000000e+00)
  %25 = tail call fast float @air.dot.v2f32(<2 x float> %24, <2 x float> %24) #4
  %26 = tail call fast float @air.fast_sqrt.f32(float %25) #4
  %27 = fadd fast float %26, -2.500000e-01
  %28 = tail call fast float @air.fast_clamp.f32(float %27, float 0.000000e+00, float 1.000000e+00) #4
  %29 = fmul fast float %28, %28
  %30 = fmul fast float %28, 2.000000e+00
  %31 = fsub fast float 3.000000e+00, %30
  %32 = fmul fast float %29, %31
  %33 = fsub fast float 1.000000e+00, %32
  %34 = fmul fast <2 x float> %1, splat (float 8.000000e-01)
  %35 = fmul fast <2 x float> %34, %15
  %36 = fmul fast float %11, 1.200000e+01
  %37 = insertelement <2 x float> poison, float %36, i64 0
  %38 = shufflevector <2 x float> %37, <2 x float> poison, <2 x i32> zeroinitializer
  %39 = fadd fast <2 x float> %35, %38
  %40 = tail call fast float @air.dot.v2f32(<2 x float> %39, <2 x float> <float 1.271000e+02, float 3.117000e+02>) #4
  %41 = tail call fast float @air.fast_sin.f32(float %40) #4
  %42 = fmul fast float %41, f0x472AEE8C
  %43 = tail call fast float @air.fast_fract.f32(float %42) #4
  %44 = fadd fast float %43, -5.000000e-01
  %45 = fmul fast float %10, 7.200000e-01
  %46 = insertelement <3 x float> poison, float %45, i64 0
  %47 = shufflevector <3 x float> %46, <3 x float> poison, <3 x i32> zeroinitializer
  %48 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %16, <3 x float> %22, <3 x float> %47) #4
  %49 = fmul fast <3 x float> %48, <float 1.080000e+00, float f0x3F75C28F, float f0x3F51EB85>
  %50 = fmul fast float %10, 4.200000e-01
  %51 = insertelement <3 x float> poison, float %50, i64 0
  %52 = shufflevector <3 x float> %51, <3 x float> poison, <3 x i32> zeroinitializer
  %53 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %48, <3 x float> %49, <3 x float> %52) #4
  %54 = fmul fast float %10, 3.200000e-01
  %55 = tail call fast float @air.mix.f32(float 1.000000e+00, float %33, float %54) #4
  %56 = insertelement <3 x float> poison, float %55, i64 0
  %57 = shufflevector <3 x float> %56, <3 x float> poison, <3 x i32> zeroinitializer
  %58 = fmul fast <3 x float> %57, %53
  %59 = fmul fast float %10, 8.000000e-02
  %60 = fmul fast float %59, %44
  %61 = insertelement <3 x float> poison, float %60, i64 0
  %62 = shufflevector <3 x float> %61, <3 x float> poison, <3 x i32> zeroinitializer
  %63 = fadd fast <3 x float> %58, %62
  %64 = fadd fast <3 x float> %63, splat (float -2.000000e-02)
  %65 = fmul fast <3 x float> %64, splat (float f0x3F882B93)
  %66 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %65, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %67 = fmul fast <3 x float> %66, %66
  %68 = fmul fast <3 x float> %66, splat (float 2.000000e+00)
  %69 = fsub fast <3 x float> splat (float 3.000000e+00), %68
  %70 = fmul fast <3 x float> %67, %69
  %71 = fmul fast float %10, 2.200000e-01
  %72 = insertelement <3 x float> poison, float %71, i64 0
  %73 = shufflevector <3 x float> %72, <3 x float> poison, <3 x i32> zeroinitializer
  %74 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %63, <3 x float> %70, <3 x float> %73) #4
  %75 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %74, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %76 = shufflevector <3 x float> %75, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %77 = shufflevector <4 x float> %76, <4 x float> %6, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  ret <4 x float> %77
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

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
!15 = !{ptr @fx_vintage, !16, !18}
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
!27 = distinct !{!27, !"air-alias-scopes(fx_vintage)"}
!28 = !{!29}
!29 = distinct !{!29, !27, !"air-alias-scope-textures"}
