; ModuleID = 'air/078.bc'
source_filename = "pulse_slope_current_vertex"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <{ <4 x float>, <2 x float> }> @pulse_slope_current_vertex(i32 noundef %0) local_unnamed_addr #0 {
  %2 = alloca [3 x <2 x float>], align 8
  %3 = bitcast ptr %2 to ptr
  call void @llvm.lifetime.start.p0(ptr %2)
  %4 = getelementptr inbounds [3 x <2 x float>], ptr %2, i64 0, i64 0
  store <2 x float> splat (float -1.000000e+00), ptr %4, align 8
  %5 = getelementptr inbounds [3 x <2 x float>], ptr %2, i64 0, i64 1
  store <2 x float> <float 3.000000e+00, float -1.000000e+00>, ptr %5, align 8
  %6 = getelementptr inbounds [3 x <2 x float>], ptr %2, i64 0, i64 2
  store <2 x float> <float -1.000000e+00, float 3.000000e+00>, ptr %6, align 8
  %7 = zext i32 %0 to i64
  %8 = getelementptr inbounds [3 x <2 x float>], ptr %2, i64 0, i64 %7
  %9 = load <2 x float>, ptr %8, align 8, !tbaa !21
  %10 = shufflevector <2 x float> %9, <2 x float> poison, <4 x i32> <i32 0, i32 1, i32 poison, i32 poison>
  %11 = shufflevector <4 x float> %10, <4 x float> <float poison, float poison, float 0.000000e+00, float 1.000000e+00>, <4 x i32> <i32 0, i32 1, i32 6, i32 7>
  %12 = extractelement <2 x float> %9, i64 0
  %13 = fmul fast float %12, 5.000000e-01
  %14 = fadd fast float %13, 5.000000e-01
  %15 = insertelement <2 x float> undef, float %14, i64 0
  %16 = extractelement <2 x float> %9, i64 1
  %17 = fmul fast float %16, 5.000000e-01
  %18 = fsub fast float 5.000000e-01, %17
  %19 = insertelement <2 x float> %15, float %18, i64 1
  call void @llvm.lifetime.end.p0(ptr %2)
  %20 = insertvalue <{ <4 x float>, <2 x float> }> undef, <4 x float> %11, 0
  %21 = insertvalue <{ <4 x float>, <2 x float> }> %20, <2 x float> %19, 1
  ret <{ <4 x float>, <2 x float> }> %21
}

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(ptr captures(none)) #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(ptr captures(none)) #1

attributes #0 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="0" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }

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
!15 = !{ptr @pulse_slope_current_vertex, !16, !19}
!16 = !{!17, !18}
!17 = !{!"air.position", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!18 = !{!"air.vertex_output", !"generated(2uvDv2_f)", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!19 = !{!20}
!20 = !{i32 0, !"air.vertex_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"id"}
!21 = !{!22, !22, i64 0}
!22 = !{!"omnipotent char", !23, i64 0}
!23 = !{!"Simple C++ TBAA"}
