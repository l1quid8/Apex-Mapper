; ModuleID = 'air/069.bc'
source_filename = "bd_ball_vertex"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.FilterParams = type { <4 x float>, <4 x float> }
%struct.BDUniforms = type { <2 x float>, float, float, float, float, float, float, <4 x float> }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <{ <4 x float>, <2 x float>, <4 x float>, float }> @bd_ball_vertex(i32 noundef %0, i32 noundef %1, ptr addrspace(2) noundef readonly captures(none) "air-buffer-no-alias" %2, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = alloca [6 x <2 x float>], align 8
  %6 = bitcast ptr %5 to ptr
  call void @llvm.lifetime.start.p0(ptr %5)
  %7 = getelementptr inbounds [6 x <2 x float>], ptr %5, i64 0, i64 0
  store <2 x float> splat (float -1.000000e+00), ptr %7, align 8
  %8 = getelementptr inbounds [6 x <2 x float>], ptr %5, i64 0, i64 1
  store <2 x float> <float 1.000000e+00, float -1.000000e+00>, ptr %8, align 8
  %9 = getelementptr inbounds [6 x <2 x float>], ptr %5, i64 0, i64 2
  store <2 x float> <float -1.000000e+00, float 1.000000e+00>, ptr %9, align 8
  %10 = getelementptr inbounds [6 x <2 x float>], ptr %5, i64 0, i64 3
  store <2 x float> <float -1.000000e+00, float 1.000000e+00>, ptr %10, align 8
  %11 = getelementptr inbounds [6 x <2 x float>], ptr %5, i64 0, i64 4
  store <2 x float> <float 1.000000e+00, float -1.000000e+00>, ptr %11, align 8
  %12 = getelementptr inbounds [6 x <2 x float>], ptr %5, i64 0, i64 5
  store <2 x float> splat (float 1.000000e+00), ptr %12, align 8
  %13 = zext i32 %1 to i64
  %14 = getelementptr inbounds %struct.FilterParams, ptr addrspace(2) %2, i64 %13, i32 0
  %15 = load <4 x float>, ptr addrspace(2) %14, align 16, !tbaa.struct !28, !alias.scope !32, !noalias !35
  %16 = getelementptr inbounds %struct.FilterParams, ptr addrspace(2) %2, i64 %13, i32 1
  %17 = load <4 x float>, ptr addrspace(2) %16, align 16, !tbaa.struct !37, !alias.scope !32, !noalias !35
  %18 = zext i32 %0 to i64
  %19 = getelementptr inbounds [6 x <2 x float>], ptr %5, i64 0, i64 %18
  %20 = load <2 x float>, ptr %19, align 8, !tbaa !29
  %21 = extractelement <4 x float> %15, i64 2
  %22 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %3, i64 0, i32 0
  %23 = load <2 x float>, ptr addrspace(2) %22, align 16, !alias.scope !35, !noalias !32
  %24 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %3, i64 0, i32 3
  %25 = load float, ptr addrspace(2) %24, align 16, !tbaa !38, !alias.scope !35, !noalias !32
  %26 = fcmp fast ogt float %25, 1.500000e+00
  br i1 %26, label %31, label %27

27:                                               ; preds = %4
  %28 = shufflevector <4 x float> %15, <4 x float> undef, <2 x i32> <i32 2, i32 2>
  %29 = fmul fast <2 x float> %20, %28
  %30 = extractelement <4 x float> %15, i64 3
  br label %61

31:                                               ; preds = %4
  %32 = getelementptr inbounds %struct.BDUniforms, ptr addrspace(2) %3, i64 0, i32 7
  %33 = load <4 x float>, ptr addrspace(2) %32, align 16, !alias.scope !35, !noalias !32
  %34 = extractelement <4 x float> %33, i64 0
  %35 = tail call fast float @air.fast_fmax.f32(float %34, float f0x38D1B717) #3
  %36 = fcmp fast ogt float %35, 1.000000e+00
  br i1 %36, label %37, label %41

37:                                               ; preds = %31
  %38 = insertelement <2 x float> undef, float %21, i64 0
  %39 = fdiv fast float %21, %35
  %40 = insertelement <2 x float> %38, float %39, i64 1
  br label %45

41:                                               ; preds = %31
  %42 = fmul fast float %35, %21
  %43 = insertelement <2 x float> undef, float %42, i64 0
  %44 = insertelement <2 x float> %43, float %21, i64 1
  br label %45

45:                                               ; preds = %41, %37
  %46 = phi fast <2 x float> [ %40, %37 ], [ %44, %41 ]
  %47 = fmul fast <2 x float> %46, %20
  %48 = extractelement <4 x float> %15, i64 3
  %49 = tail call fast float @air.fast_sin.f32(float %48) #3
  %50 = tail call fast float @air.fast_cos.f32(float %48) #3
  %51 = extractelement <2 x float> %47, i64 0
  %52 = fmul fast float %51, %50
  %53 = extractelement <2 x float> %47, i64 1
  %54 = fmul fast float %53, %49
  %55 = fsub fast float %52, %54
  %56 = insertelement <2 x float> undef, float %55, i64 0
  %57 = fmul fast float %51, %49
  %58 = fmul fast float %53, %50
  %59 = fadd fast float %57, %58
  %60 = insertelement <2 x float> %56, float %59, i64 1
  br label %61

61:                                               ; preds = %45, %27
  %62 = phi float [ %30, %27 ], [ %48, %45 ]
  %63 = phi <2 x float> [ %29, %27 ], [ %60, %45 ]
  %64 = extractelement <2 x float> %23, i64 0
  %65 = extractelement <2 x float> %23, i64 1
  %66 = tail call fast float @air.fast_fmax.f32(float %65, float 1.000000e+00) #3
  %67 = fdiv fast float %64, %66
  %68 = tail call fast float @air.fast_fmax.f32(float %67, float f0x38D1B717) #3
  %69 = shufflevector <4 x float> %15, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %70 = extractelement <2 x float> %63, i64 0
  %71 = fdiv fast float %70, %68
  %72 = insertelement <2 x float> %63, float %71, i64 0
  %73 = fadd fast <2 x float> %72, %69
  %74 = extractelement <2 x float> %73, i64 0
  %75 = fmul fast float %74, 2.000000e+00
  %76 = fadd fast float %75, -1.000000e+00
  %77 = extractelement <2 x float> %73, i64 1
  %78 = fmul fast float %77, 2.000000e+00
  %79 = fsub fast float 1.000000e+00, %78
  %80 = insertelement <4 x float> <float poison, float poison, float 0.000000e+00, float 1.000000e+00>, float %76, i64 0
  %81 = insertelement <4 x float> %80, float %79, i64 1
  call void @llvm.lifetime.end.p0(ptr %5)
  %82 = insertvalue <{ <4 x float>, <2 x float>, <4 x float>, float }> undef, <4 x float> %81, 0
  %83 = insertvalue <{ <4 x float>, <2 x float>, <4 x float>, float }> %82, <2 x float> %20, 1
  %84 = insertvalue <{ <4 x float>, <2 x float>, <4 x float>, float }> %83, <4 x float> %17, 2
  %85 = insertvalue <{ <4 x float>, <2 x float>, <4 x float>, float }> %84, float %62, 3
  ret <{ <4 x float>, <2 x float>, <4 x float>, float }> %85
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #2

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #2

attributes #0 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="0" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #3 = { nounwind willreturn memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.vertex = !{!15}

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
!15 = !{ptr @bd_ball_vertex, !16, !21}
!16 = !{!17, !18, !19, !20}
!17 = !{!"air.position", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!18 = !{!"air.vertex_output", !"generated(5localDv2_f)", !"air.arg_type_name", !"float2", !"air.arg_name", !"local"}
!19 = !{!"air.vertex_output", !"generated(5colorDv4_f)", !"air.arg_type_name", !"float4", !"air.arg_name", !"color"}
!20 = !{!"air.vertex_output", !"generated(8rotationf)", !"air.arg_type_name", !"float", !"air.arg_name", !"rotation"}
!21 = !{!22, !23, !24, !26}
!22 = !{i32 0, !"air.vertex_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"vertexID"}
!23 = !{i32 1, !"air.instance_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"instanceID"}
!24 = !{i32 2, !"air.buffer", !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !25, !"air.arg_type_size", i32 32, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"BDBall", !"air.arg_name", !"balls"}
!25 = !{i32 0, i32 16, i32 0, !"float4", !"data0", i32 16, i32 16, i32 0, !"float4", !"data1"}
!26 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 1, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !27, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"BDUniforms", !"air.arg_name", !"uniforms"}
!27 = !{i32 0, i32 8, i32 0, !"float2", !"resolution", i32 8, i32 4, i32 0, !"float", !"glow", i32 12, i32 4, i32 0, !"float", !"alpha", i32 16, i32 4, i32 0, !"float", !"textureMode", i32 20, i32 4, i32 0, !"float", !"textureColumns", i32 24, i32 4, i32 0, !"float", !"textureRows", i32 28, i32 4, i32 0, !"float", !"textureFill", i32 32, i32 16, i32 0, !"float4", !"textureInfo"}
!28 = !{i64 0, i64 16, !29, i64 16, i64 16, !29}
!29 = !{!30, !30, i64 0}
!30 = !{!"omnipotent char", !31, i64 0}
!31 = !{!"Simple C++ TBAA"}
!32 = !{!33}
!33 = distinct !{!33, !34, !"air-alias-scope-arg(2)"}
!34 = distinct !{!34, !"air-alias-scopes(bd_ball_vertex)"}
!35 = !{!36}
!36 = distinct !{!36, !34, !"air-alias-scope-arg(3)"}
!37 = !{i64 0, i64 16, !29}
!38 = !{!39, !40, i64 16}
!39 = !{!"_ZTS10BDUniforms", !30, i64 0, !40, i64 8, !40, i64 12, !40, i64 16, !40, i64 20, !40, i64 24, !40, i64 28, !30, i64 32}
!40 = !{!"float", !30, i64 0}
