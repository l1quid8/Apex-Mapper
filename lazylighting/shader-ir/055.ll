; ModuleID = 'air/055.bc'
source_filename = "ldt_applyForceVector"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.ldt_BufferData = type { [5 x <2 x float>], [5 x <2 x float>], <2 x float>, <2 x float>, <2 x float>, float, float, <3 x float>, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
define <2 x half> @ldt_applyForceVector(<4 x float> %0, <2 x float> %1, ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(160) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 4
  %6 = load <2 x float>, ptr addrspace(2) %5, align 16, !tbaa !25, !alias.scope !28, !noalias !31
  %7 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %6) #3
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = shufflevector <4 x float> %9, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %11 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %10) #3
  %12 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 5
  %13 = load float, ptr addrspace(2) %12, align 8, !tbaa !33, !alias.scope !28, !noalias !31
  %14 = fmul fast float %13, %13
  %15 = fptrunc float %14 to half
  %16 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 6
  %17 = load float, ptr addrspace(2) %16, align 4
  %18 = fptrunc float %17 to half
  %19 = insertelement <2 x half> poison, half %18, i64 0
  %20 = shufflevector <2 x half> %19, <2 x half> poison, <2 x i32> zeroinitializer
  br label %28

21:                                               ; preds = %61
  %22 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 12
  %23 = load float, ptr addrspace(2) %22, align 16, !tbaa !36, !alias.scope !28, !noalias !31
  %24 = fptrunc float %23 to half
  %25 = insertelement <2 x half> poison, half %24, i64 0
  %26 = shufflevector <2 x half> %25, <2 x half> poison, <2 x i32> zeroinitializer
  %27 = fmul fast <2 x half> %26, %62
  ret <2 x half> %27

28:                                               ; preds = %61, %4
  %29 = phi <2 x half> [ %11, %4 ], [ %62, %61 ]
  %30 = phi i32 [ 0, %4 ], [ %63, %61 ]
  %31 = zext i32 %30 to i64
  %32 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 0, i64 %31
  %33 = load <2 x float>, ptr addrspace(2) %32, align 8, !tbaa !25, !alias.scope !28, !noalias !31
  %34 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %33) #3
  %35 = extractelement <2 x half> %34, i64 0
  %36 = extractelement <2 x half> %34, i64 1
  %37 = fcmp fast oeq half %35, %36
  %38 = fcmp fast oeq half %35, 0.000000e+00
  %39 = select i1 %37, i1 %38, i1 false
  br i1 %39, label %61, label %40

40:                                               ; preds = %28
  %41 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 1, i64 %31
  %42 = load <2 x float>, ptr addrspace(2) %41, align 8, !tbaa !25, !alias.scope !28, !noalias !31
  %43 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %42) #3
  %44 = fmul fast <2 x half> %43, %20
  %45 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %1) #3
  %46 = fmul fast <2 x half> %45, %7
  %47 = fsub fast <2 x half> %34, %46
  %48 = tail call fast half @air.dot.v2f16(<2 x half> %47, <2 x half> %47) #3
  %49 = fneg fast half %48
  %50 = tail call fast half @air.fmax.f16(half %15, half 1.000170e-04) #3
  %51 = fdiv fast half %49, %50
  %52 = fpext half %51 to float
  %53 = tail call fast float @air.fast_exp.f32(float %52) #3
  %54 = fptrunc float %53 to half
  %55 = fmul fast half %54, %54
  %56 = fmul fast half %55, %54
  %57 = insertelement <2 x half> poison, half %56, i64 0
  %58 = shufflevector <2 x half> %57, <2 x half> poison, <2 x i32> zeroinitializer
  %59 = fmul fast <2 x half> %44, %58
  %60 = fadd fast <2 x half> %59, %29
  br label %61

61:                                               ; preds = %40, %28
  %62 = phi <2 x half> [ %60, %40 ], [ %29, %28 ]
  %63 = add nuw nsw i32 %30, 1
  %64 = icmp eq i32 %63, 5
  br i1 %64, label %21, label %28, !llvm.loop !37
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.fmax.f16(half, half) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.dot.v2f16(<2 x half>, <2 x half>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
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
!15 = !{ptr @ldt_applyForceVector, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half2"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"input"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 160, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 160, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"ldt_BufferData", !"air.arg_name", !"bd"}
!23 = !{i32 0, i32 8, i32 5, !"float2", !"positions", i32 40, i32 8, i32 5, !"float2", !"impulses", i32 80, i32 8, i32 0, !"float2", !"impulseScalar", i32 88, i32 8, i32 0, !"float2", !"offsets", i32 96, i32 8, i32 0, !"float2", !"screenSize", i32 104, i32 4, i32 0, !"float", !"inkRadius", i32 108, i32 4, i32 0, !"float", !"forceScale", i32 112, i32 16, i32 0, !"float3", !"dyeColor", i32 128, i32 4, i32 0, !"float", !"dyeStrength", i32 132, i32 4, i32 0, !"float", !"flowScaleVel", i32 136, i32 4, i32 0, !"float", !"flowScaleDye", i32 140, i32 4, i32 0, !"float", !"vorticityScale", i32 144, i32 4, i32 0, !"float", !"velDamping", i32 148, i32 4, i32 0, !"float", !"dyeDamping", i32 152, i32 4, i32 0, !"float", !"inkBrightness"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26, !26, i64 0}
!26 = !{!"omnipotent char", !27, i64 0}
!27 = !{!"Simple C++ TBAA"}
!28 = !{!29}
!29 = distinct !{!29, !30, !"air-alias-scope-arg(3)"}
!30 = distinct !{!30, !"air-alias-scopes(ldt_applyForceVector)"}
!31 = !{!32}
!32 = distinct !{!32, !30, !"air-alias-scope-textures"}
!33 = !{!34, !35, i64 104}
!34 = !{!"_ZTS14ldt_BufferData", !26, i64 0, !26, i64 40, !26, i64 80, !26, i64 88, !26, i64 96, !35, i64 104, !35, i64 108, !26, i64 112, !35, i64 128, !35, i64 132, !35, i64 136, !35, i64 140, !35, i64 144, !35, i64 148, !35, i64 152}
!35 = !{!"float", !26, i64 0}
!36 = !{!34, !35, i64 144}
!37 = distinct !{!37, !38}
!38 = !{!"llvm.loop.mustprogress"}
