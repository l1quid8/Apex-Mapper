; ModuleID = 'air/060.bc'
source_filename = "ldt_jacobi"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.ldt_BufferData = type { [5 x <2 x float>], [5 x <2 x float>], <2 x float>, <2 x float>, <2 x float>, float, float, <3 x float>, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define half @ldt_jacobi(<4 x float> %0, <2 x float> %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(160) "air-buffer-no-alias" %4) local_unnamed_addr #0 {
  %6 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %4, i64 0, i32 3
  %7 = load <2 x float>, ptr addrspace(2) %6, align 8, !tbaa !26, !alias.scope !29, !noalias !32
  %8 = insertelement <2 x float> %7, float 0.000000e+00, i64 1
  %9 = insertelement <2 x float> %7, float 0.000000e+00, i64 0
  %10 = fsub fast <2 x float> %1, %8
  %11 = tail call { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %10, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %12 = extractvalue { <4 x half>, i8 } %11, 0
  %13 = extractelement <4 x half> %12, i64 0
  %14 = fadd fast <2 x float> %8, %1
  %15 = tail call { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %14, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %16 = extractvalue { <4 x half>, i8 } %15, 0
  %17 = extractelement <4 x half> %16, i64 0
  %18 = fsub fast <2 x float> %1, %9
  %19 = tail call { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %18, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %20 = extractvalue { <4 x half>, i8 } %19, 0
  %21 = extractelement <4 x half> %20, i64 0
  %22 = fadd fast <2 x float> %9, %1
  %23 = tail call { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %22, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %24 = extractvalue { <4 x half>, i8 } %23, 0
  %25 = extractelement <4 x half> %24, i64 0
  %26 = tail call { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %27 = extractvalue { <4 x half>, i8 } %26, 0
  %28 = extractelement <4 x half> %27, i64 0
  %29 = fadd fast half %17, %13
  %30 = fadd fast half %29, %21
  %31 = fadd fast half %30, %25
  %32 = fsub fast half %31, %28
  %33 = fmul fast half %32, 2.500000e-01
  ret half %33
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #2 = { convergent nounwind willreturn memory(argmem: read) }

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
!15 = !{ptr @ldt_jacobi, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half"}
!18 = !{!19, !20, !21, !22, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<half, sample>", !"air.arg_name", !"x"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<half, sample>", !"air.arg_name", !"b"}
!23 = !{i32 4, !"air.buffer", !"air.buffer_size", i32 160, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !24, !"air.arg_type_size", i32 160, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"ldt_BufferData", !"air.arg_name", !"bd"}
!24 = !{i32 0, i32 8, i32 5, !"float2", !"positions", i32 40, i32 8, i32 5, !"float2", !"impulses", i32 80, i32 8, i32 0, !"float2", !"impulseScalar", i32 88, i32 8, i32 0, !"float2", !"offsets", i32 96, i32 8, i32 0, !"float2", !"screenSize", i32 104, i32 4, i32 0, !"float", !"inkRadius", i32 108, i32 4, i32 0, !"float", !"forceScale", i32 112, i32 16, i32 0, !"float3", !"dyeColor", i32 128, i32 4, i32 0, !"float", !"dyeStrength", i32 132, i32 4, i32 0, !"float", !"flowScaleVel", i32 136, i32 4, i32 0, !"float", !"flowScaleDye", i32 140, i32 4, i32 0, !"float", !"vorticityScale", i32 144, i32 4, i32 0, !"float", !"velDamping", i32 148, i32 4, i32 0, !"float", !"dyeDamping", i32 152, i32 4, i32 0, !"float", !"inkBrightness"}
!25 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!26 = !{!27, !27, i64 0}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C++ TBAA"}
!29 = !{!30}
!30 = distinct !{!30, !31, !"air-alias-scope-arg(4)"}
!31 = distinct !{!31, !"air-alias-scopes(ldt_jacobi)"}
!32 = !{!33}
!33 = distinct !{!33, !31, !"air-alias-scope-textures"}
