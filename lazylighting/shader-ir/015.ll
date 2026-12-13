; ModuleID = 'air/015.bc'
source_filename = "fx_precrop"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.PreCropParams = type { <4 x float>, i32, i32, <2 x i32>, float, float, <2 x float> }

@__air_sampler_state.1 = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <4 x float> @fx_precrop(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %2, ptr addrspace(1) %3) local_unnamed_addr #0 {
  %5 = getelementptr inbounds %struct.PreCropParams, ptr addrspace(2) %2, i64 0, i32 2
  %6 = load i32, ptr addrspace(2) %5, align 4, !tbaa !25, !alias.scope !31, !noalias !34
  %7 = icmp eq i32 %6, 0
  br i1 %7, label %53, label %8

8:                                                ; preds = %4
  %9 = getelementptr inbounds %struct.PreCropParams, ptr addrspace(2) %2, i64 0, i32 0
  %10 = load <4 x float>, ptr addrspace(2) %9, align 16, !alias.scope !31, !noalias !34
  %11 = shufflevector <4 x float> %10, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %12 = shufflevector <4 x float> %10, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %13 = fmul fast <2 x float> %12, %1
  %14 = fadd fast <2 x float> %13, %11
  %15 = getelementptr inbounds %struct.PreCropParams, ptr addrspace(2) %2, i64 0, i32 4
  %16 = load float, ptr addrspace(2) %15, align 16, !tbaa !36, !alias.scope !31, !noalias !34
  %17 = tail call fast float @air.fast_fmax.f32(float %16, float f0x38D1B717) #3
  %18 = getelementptr inbounds %struct.PreCropParams, ptr addrspace(2) %2, i64 0, i32 5
  %19 = load float, ptr addrspace(2) %18, align 4, !tbaa !37, !alias.scope !31, !noalias !34
  %20 = tail call fast float @air.fast_fmax.f32(float %19, float f0x38D1B717) #3
  %21 = fcmp fast ogt float %17, %20
  br i1 %21, label %22, label %34

22:                                               ; preds = %8
  %23 = fdiv fast float %20, %17
  %24 = fsub fast float 1.000000e+00, %23
  %25 = fmul fast float %24, 5.000000e-01
  %26 = extractelement <2 x float> %14, i64 1
  %27 = fcmp fast olt float %26, %25
  %28 = fadd fast float %25, %23
  %29 = fcmp fast ogt float %26, %28
  %30 = select i1 %27, i1 true, i1 %29
  %31 = fsub fast float %26, %25
  %32 = fdiv fast float %31, %23
  %33 = insertelement <2 x float> %14, float %32, i64 1
  br i1 %30, label %50, label %48

34:                                               ; preds = %8
  %35 = fcmp fast olt float %17, %20
  br i1 %35, label %36, label %48

36:                                               ; preds = %34
  %37 = fdiv fast float %17, %20
  %38 = fsub fast float 1.000000e+00, %37
  %39 = fmul fast float %38, 5.000000e-01
  %40 = extractelement <2 x float> %14, i64 0
  %41 = fcmp fast olt float %40, %39
  %42 = fadd fast float %39, %37
  %43 = fcmp fast ogt float %40, %42
  %44 = select i1 %41, i1 true, i1 %43
  %45 = fsub fast float %40, %39
  %46 = fdiv fast float %45, %37
  %47 = insertelement <2 x float> %14, float %46, i64 0
  br i1 %44, label %50, label %48

48:                                               ; preds = %36, %34, %22
  %49 = phi <2 x float> [ %33, %22 ], [ %47, %36 ], [ %14, %34 ]
  br label %50

50:                                               ; preds = %48, %36, %22
  %51 = phi i1 [ false, %22 ], [ false, %36 ], [ true, %48 ]
  %52 = phi <2 x float> [ %14, %22 ], [ %14, %36 ], [ %49, %48 ]
  br i1 %51, label %83, label %87

53:                                               ; preds = %4
  %54 = getelementptr inbounds %struct.PreCropParams, ptr addrspace(2) %2, i64 0, i32 1
  %55 = load i32, ptr addrspace(2) %54, align 16, !tbaa !38, !alias.scope !31, !noalias !34
  %56 = and i32 %55, 3
  switch i32 %56, label %75 [
    i32 1, label %57
    i32 2, label %63
    i32 3, label %70
  ]

57:                                               ; preds = %53
  %58 = extractelement <2 x float> %1, i64 1
  %59 = insertelement <2 x float> undef, float %58, i64 0
  %60 = extractelement <2 x float> %1, i64 0
  %61 = fsub fast float 1.000000e+00, %60
  %62 = insertelement <2 x float> %59, float %61, i64 1
  br label %75

63:                                               ; preds = %53
  %64 = extractelement <2 x float> %1, i64 0
  %65 = fsub fast float 1.000000e+00, %64
  %66 = insertelement <2 x float> undef, float %65, i64 0
  %67 = extractelement <2 x float> %1, i64 1
  %68 = fsub fast float 1.000000e+00, %67
  %69 = insertelement <2 x float> %66, float %68, i64 1
  br label %75

70:                                               ; preds = %53
  %71 = extractelement <2 x float> %1, i64 1
  %72 = fsub fast float 1.000000e+00, %71
  %73 = insertelement <2 x float> undef, float %72, i64 0
  %74 = shufflevector <2 x float> %73, <2 x float> %1, <2 x i32> <i32 0, i32 2>
  br label %75

75:                                               ; preds = %70, %63, %57, %53
  %76 = phi <2 x float> [ %74, %70 ], [ %69, %63 ], [ %62, %57 ], [ %1, %53 ]
  %77 = getelementptr inbounds %struct.PreCropParams, ptr addrspace(2) %2, i64 0, i32 0
  %78 = load <4 x float>, ptr addrspace(2) %77, align 16, !alias.scope !31, !noalias !34
  %79 = shufflevector <4 x float> %78, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %80 = shufflevector <4 x float> %78, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %81 = fmul fast <2 x float> %80, %76
  %82 = fadd fast <2 x float> %81, %79
  br label %83

83:                                               ; preds = %75, %50
  %84 = phi <2 x float> [ %52, %50 ], [ %82, %75 ]
  %85 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state.1, <2 x float> %84, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %86 = extractvalue { <4 x float>, i8 } %85, 0
  br label %87

87:                                               ; preds = %83, %50
  %88 = phi <4 x float> [ %86, %83 ], [ <float 0.000000e+00, float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>, %50 ]
  ret <4 x float> %88
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) }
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
!15 = !{ptr @fx_precrop, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"PreCropParams", !"air.arg_name", !"p"}
!22 = !{i32 0, i32 16, i32 0, !"float4", !"crop", i32 16, i32 4, i32 0, !"uint", !"rotateQuarterTurns", i32 20, i32 4, i32 0, !"uint", !"fitContentMode", i32 24, i32 8, i32 0, !"uint2", !"_pad", i32 32, i32 4, i32 0, !"float", !"contentAspectRatio", i32 36, i32 4, i32 0, !"float", !"outputAspectRatio", i32 40, i32 8, i32 0, !"float2", !"_pad2"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"src"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state.1}
!25 = !{!26, !29, i64 20}
!26 = !{!"_ZTS13PreCropParams", !27, i64 0, !29, i64 16, !29, i64 20, !27, i64 24, !30, i64 32, !30, i64 36, !27, i64 40}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C++ TBAA"}
!29 = !{!"int", !27, i64 0}
!30 = !{!"float", !27, i64 0}
!31 = !{!32}
!32 = distinct !{!32, !33, !"air-alias-scope-arg(2)"}
!33 = distinct !{!33, !"air-alias-scopes(fx_precrop)"}
!34 = !{!35}
!35 = distinct !{!35, !33, !"air-alias-scope-textures"}
!36 = !{!26, !30, i64 32}
!37 = !{!26, !30, i64 36}
!38 = !{!26, !29, i64 16}
