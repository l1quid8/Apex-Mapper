; ModuleID = 'air/062.bc'
source_filename = "ldt_vorticityConfinement"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.ldt_BufferData = type { [5 x <2 x float>], [5 x <2 x float>], <2 x float>, <2 x float>, <2 x float>, float, float, <3 x float>, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <2 x half> @ldt_vorticityConfinement(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(160) "air-buffer-no-alias" %4) local_unnamed_addr #0 {
  %6 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %4, i64 0, i32 4
  %7 = load <2 x float>, ptr addrspace(2) %6, align 16, !tbaa !26, !alias.scope !29, !noalias !32
  %8 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %4, i64 0, i32 3
  %9 = load <2 x float>, ptr addrspace(2) %8, align 8, !tbaa !26, !alias.scope !29, !noalias !32
  %10 = insertelement <2 x float> %9, float 0.000000e+00, i64 1
  %11 = insertelement <2 x float> %9, float 0.000000e+00, i64 0
  %12 = fsub fast <2 x float> %1, %10
  %13 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %12, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %14 = fadd fast <2 x float> %10, %1
  %15 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %14, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %16 = fsub fast <2 x float> %1, %11
  %17 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %16, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %18 = fadd fast <2 x float> %11, %1
  %19 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %18, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %20 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %21 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %22 = fmul fast <2 x float> %7, %1
  %23 = extractelement <2 x float> %22, i64 0
  %24 = fcmp fast ugt float %23, 1.000000e+00
  br i1 %24, label %25, label %73

25:                                               ; preds = %5
  %26 = extractvalue { <4 x float>, i8 } %21, 0
  %27 = shufflevector <4 x float> %26, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %28 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %4, i64 0, i32 11
  %29 = load float, ptr addrspace(2) %28, align 4, !tbaa !34, !alias.scope !29, !noalias !32
  %30 = insertelement <2 x float> poison, float %29, i64 0
  %31 = shufflevector <2 x float> %30, <2 x float> poison, <2 x i32> zeroinitializer
  %32 = extractvalue { <4 x float>, i8 } %19, 0
  %33 = extractelement <4 x float> %32, i64 0
  %34 = tail call fast float @air.fast_fabs.f32(float %33) #4
  %35 = extractvalue { <4 x float>, i8 } %17, 0
  %36 = extractelement <4 x float> %35, i64 0
  %37 = tail call fast float @air.fast_fabs.f32(float %36) #4
  %38 = fsub fast float %34, %37
  %39 = insertelement <2 x float> undef, float %38, i64 0
  %40 = extractvalue { <4 x float>, i8 } %15, 0
  %41 = extractelement <4 x float> %40, i64 0
  %42 = tail call fast float @air.fast_fabs.f32(float %41) #4
  %43 = extractvalue { <4 x float>, i8 } %13, 0
  %44 = extractelement <4 x float> %43, i64 0
  %45 = tail call fast float @air.fast_fabs.f32(float %44) #4
  %46 = fsub fast float %42, %45
  %47 = insertelement <2 x float> %39, float %46, i64 1
  %48 = fmul fast <2 x float> %47, %31
  %49 = tail call fast float @air.dot.v2f32(<2 x float> %48, <2 x float> %48) #4
  %50 = tail call fast float @air.fast_fmax.f32(float 2.441400e-04, float %49) #4
  %51 = tail call fast float @air.fast_rsqrt.f32(float %50) #4
  %52 = insertelement <2 x float> poison, float %51, i64 0
  %53 = fmul fast <2 x float> %52, <float 1.000000e-01, float poison>
  %54 = shufflevector <2 x float> %53, <2 x float> poison, <2 x i32> zeroinitializer
  %55 = extractvalue { <4 x float>, i8 } %20, 0
  %56 = shufflevector <4 x float> %55, <4 x float> undef, <2 x i32> zeroinitializer
  %57 = fmul fast <2 x float> %48, %56
  %58 = fmul fast <2 x float> %57, %54
  %59 = extractelement <2 x float> %58, i64 1
  %60 = fneg fast float %59
  %61 = insertelement <2 x float> %58, float %60, i64 1
  %62 = fadd fast <2 x float> %61, %27
  %63 = extractelement <2 x float> %22, i64 1
  %64 = fcmp fast ugt float %63, 1.000000e+00
  %65 = extractelement <2 x float> %7, i64 0
  %66 = fadd fast float %65, -1.000000e+00
  %67 = fcmp fast ult float %23, %66
  %68 = select i1 %64, i1 %67, i1 false
  %69 = extractelement <2 x float> %7, i64 1
  %70 = fadd fast float %69, -1.000000e+00
  %71 = fcmp fast ult float %63, %70
  %72 = select i1 %68, i1 %71, i1 false
  br i1 %72, label %74, label %73

73:                                               ; preds = %25, %5
  br label %74

74:                                               ; preds = %73, %25
  %75 = phi <2 x float> [ zeroinitializer, %73 ], [ %62, %25 ]
  %76 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %75) #4
  ret <2 x half> %76
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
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
!air.sampler_states = !{!25}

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
!15 = !{ptr @ldt_vorticityConfinement, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half2"}
!18 = !{!19, !20, !21, !22, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"velocity"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"vort"}
!23 = !{i32 4, !"air.buffer", !"air.buffer_size", i32 160, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !24, !"air.arg_type_size", i32 160, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"ldt_BufferData", !"air.arg_name", !"bd"}
!24 = !{i32 0, i32 8, i32 5, !"float2", !"positions", i32 40, i32 8, i32 5, !"float2", !"impulses", i32 80, i32 8, i32 0, !"float2", !"impulseScalar", i32 88, i32 8, i32 0, !"float2", !"offsets", i32 96, i32 8, i32 0, !"float2", !"screenSize", i32 104, i32 4, i32 0, !"float", !"inkRadius", i32 108, i32 4, i32 0, !"float", !"forceScale", i32 112, i32 16, i32 0, !"float3", !"dyeColor", i32 128, i32 4, i32 0, !"float", !"dyeStrength", i32 132, i32 4, i32 0, !"float", !"flowScaleVel", i32 136, i32 4, i32 0, !"float", !"flowScaleDye", i32 140, i32 4, i32 0, !"float", !"vorticityScale", i32 144, i32 4, i32 0, !"float", !"velDamping", i32 148, i32 4, i32 0, !"float", !"dyeDamping", i32 152, i32 4, i32 0, !"float", !"inkBrightness"}
!25 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!26 = !{!27, !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C++ TBAA"}
!29 = !{!30}
!30 = distinct !{!30, !31, !"air-alias-scope-arg(4)"}
!31 = distinct !{!31, !"air-alias-scopes(ldt_vorticityConfinement)"}
!32 = !{!33}
!33 = distinct !{!33, !31, !"air-alias-scope-textures"}
!34 = !{!35, !36, i64 140}
!35 = !{!"_ZTS14ldt_BufferData", !27, i64 0, !27, i64 40, !27, i64 80, !27, i64 88, !27, i64 96, !36, i64 104, !36, i64 108, !27, i64 112, !36, i64 128, !36, i64 132, !36, i64 136, !36, i64 140, !36, i64 144, !36, i64 148, !36, i64 152}
!36 = !{!"float", !27, i64 0}
