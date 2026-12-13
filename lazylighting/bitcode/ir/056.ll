; ModuleID = 'air/056.bc'
source_filename = "ldt_applyForceDye"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.ldt_BufferData = type { [5 x <2 x float>], [5 x <2 x float>], <2 x float>, <2 x float>, <2 x float>, float, float, <3 x float>, float, float, float, float, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253757879, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
define <4 x half> @ldt_applyForceDye(<4 x float> %0, <2 x float> %1, ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(160) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #3
  %6 = extractvalue { <4 x float>, i8 } %5, 0
  %7 = tail call fast <4 x half> @air.convert.f.v4f16.f.v4f32(<4 x float> %6) #4
  %8 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 4
  %9 = load <2 x float>, ptr addrspace(2) %8, align 16, !tbaa !25, !alias.scope !28, !noalias !31
  %10 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %9) #4
  %11 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 5
  %12 = load float, ptr addrspace(2) %11, align 8, !tbaa !33, !alias.scope !28, !noalias !31
  %13 = fmul fast float %12, %12
  %14 = fptrunc float %13 to half
  %15 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 14
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !36, !alias.scope !28, !noalias !31
  %17 = fptrunc float %16 to half
  %18 = tail call fast half @air.clamp.f16(half %17, half 0.000000e+00, half 2.000000e+00) #4
  %19 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 7
  %20 = load <3 x float>, ptr addrspace(2) %19, align 16, !tbaa !25, !alias.scope !28, !noalias !31
  %21 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %20) #4
  %22 = insertelement <3 x half> poison, half %18, i64 0
  %23 = shufflevector <3 x half> %22, <3 x half> poison, <3 x i32> zeroinitializer
  %24 = fmul fast <3 x half> %21, %23
  %25 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 8
  %26 = load float, ptr addrspace(2) %25, align 16, !tbaa !37, !alias.scope !28, !noalias !31
  %27 = fptrunc float %26 to half
  br label %39

28:                                               ; preds = %74
  %29 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 13
  %30 = load float, ptr addrspace(2) %29, align 4, !tbaa !38, !alias.scope !28, !noalias !31
  %31 = fptrunc float %30 to half
  %32 = insertelement <3 x half> poison, half %31, i64 0
  %33 = shufflevector <3 x half> %32, <3 x half> poison, <3 x i32> zeroinitializer
  %34 = shufflevector <4 x half> %75, <4 x half> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %35 = fmul fast <3 x half> %33, %34
  %36 = tail call fast <3 x half> @air.clamp.v3f16(<3 x half> %35, <3 x half> zeroinitializer, <3 x half> splat (half 1.000000e+00)) #4
  %37 = shufflevector <3 x half> %36, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %38 = shufflevector <4 x half> %37, <4 x half> %75, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  ret <4 x half> %38

39:                                               ; preds = %74, %4
  %40 = phi <4 x half> [ %7, %4 ], [ %75, %74 ]
  %41 = phi i32 [ 0, %4 ], [ %76, %74 ]
  %42 = zext i32 %41 to i64
  %43 = getelementptr inbounds %struct.ldt_BufferData, ptr addrspace(2) %3, i64 0, i32 0, i64 %42
  %44 = load <2 x float>, ptr addrspace(2) %43, align 8, !tbaa !25, !alias.scope !28, !noalias !31
  %45 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %44) #4
  %46 = extractelement <2 x half> %45, i64 0
  %47 = extractelement <2 x half> %45, i64 1
  %48 = fcmp fast oeq half %46, %47
  %49 = fcmp fast oeq half %46, 0.000000e+00
  %50 = select i1 %48, i1 %49, i1 false
  br i1 %50, label %74, label %51

51:                                               ; preds = %39
  %52 = tail call fast <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float> %1) #4
  %53 = fmul fast <2 x half> %52, %10
  %54 = fsub fast <2 x half> %45, %53
  %55 = tail call fast half @air.dot.v2f16(<2 x half> %54, <2 x half> %54) #4
  %56 = fneg fast half %55
  %57 = tail call fast half @air.fmax.f16(half %14, half 1.000170e-04) #4
  %58 = fdiv fast half %56, %57
  %59 = fpext half %58 to float
  %60 = tail call fast float @air.fast_exp.f32(float %59) #4
  %61 = fptrunc float %60 to half
  %62 = fmul fast half %61, %61
  %63 = fmul fast half %62, %61
  %64 = fmul fast half %63, %27
  %65 = tail call fast half @air.clamp.f16(half %64, half 0.000000e+00, half 1.000000e+00) #4
  %66 = shufflevector <4 x half> %40, <4 x half> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %67 = insertelement <3 x half> poison, half %65, i64 0
  %68 = shufflevector <3 x half> %67, <3 x half> poison, <3 x i32> zeroinitializer
  %69 = tail call fast <3 x half> @air.mix.v3f16(<3 x half> %66, <3 x half> %24, <3 x half> %68) #4
  %70 = shufflevector <3 x half> %69, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %71 = extractelement <4 x half> %40, i64 3
  %72 = tail call fast half @air.fmax.f16(half %71, half %63) #4
  %73 = insertelement <4 x half> %70, half %72, i64 3
  br label %74

74:                                               ; preds = %51, %39
  %75 = phi <4 x half> [ %73, %51 ], [ %40, %39 ]
  %76 = add nuw nsw i32 %41, 1
  %77 = icmp eq i32 %76, 5
  br i1 %77, label %28, label %39, !llvm.loop !39
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.fmax.f16(half, half) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.mix.v3f16(<3 x half>, <3 x half>, <3 x half>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.clamp.f16(half, half, half) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.dot.v2f16(<2 x half>, <2 x half>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x half> @air.convert.f.v2f16.f.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.clamp.v3f16(<3 x half>, <3 x half>, <3 x half>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x half> @air.convert.f.v4f16.f.v4f32(<4 x float>) local_unnamed_addr #1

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
!15 = !{ptr @ldt_applyForceDye, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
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
!30 = distinct !{!30, !"air-alias-scopes(ldt_applyForceDye)"}
!31 = !{!32}
!32 = distinct !{!32, !30, !"air-alias-scope-textures"}
!33 = !{!34, !35, i64 104}
!34 = !{!"_ZTS14ldt_BufferData", !26, i64 0, !26, i64 40, !26, i64 80, !26, i64 88, !26, i64 96, !35, i64 104, !35, i64 108, !26, i64 112, !35, i64 128, !35, i64 132, !35, i64 136, !35, i64 140, !35, i64 144, !35, i64 148, !35, i64 152}
!35 = !{!"float", !26, i64 0}
!36 = !{!34, !35, i64 152}
!37 = !{!34, !35, i64 128}
!38 = !{!34, !35, i64 148}
!39 = distinct !{!39, !40}
!40 = !{!"llvm.loop.mustprogress"}
