; ModuleID = 'air/014.bc'
source_filename = "fx_kaleido"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.KaleidoParams = type { <2 x float>, float, float, float }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755246, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @fx_kaleido(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(24) "air-buffer-no-alias" %2, ptr addrspace(1) %3) local_unnamed_addr #0 {
  %5 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %6 = fadd fast <2 x float> %5, splat (float -1.000000e+00)
  %7 = extractelement <2 x float> %6, i64 0
  %8 = extractelement <2 x float> %6, i64 1
  %9 = getelementptr inbounds %struct.KaleidoParams, ptr addrspace(2) %2, i64 0, i32 2
  %10 = load float, ptr addrspace(2) %9, align 4, !tbaa !25, !alias.scope !30, !noalias !33
  %11 = tail call fast float @air.fast_atan2.f32(float %8, float %7) #4
  %12 = fcmp fast olt float %11, 0.000000e+00
  %13 = fadd fast float %11, f0x40C90FDB
  %14 = select i1 %12, float %13, float %11
  %15 = getelementptr inbounds %struct.KaleidoParams, ptr addrspace(2) %2, i64 0, i32 3
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !35, !alias.scope !30, !noalias !33
  %17 = fcmp fast oge float %16, 5.000000e-01
  %18 = select fast i1 %17, float f0x3F490FDB, float 0.000000e+00
  %19 = fsub fast float %14, %18
  %20 = fcmp fast olt float %19, 0.000000e+00
  %21 = fadd fast float %19, f0x40C90FDB
  %22 = select i1 %20, float %21, float %19
  %23 = fadd fast float %22, f0x3FC90FDB
  %24 = fcmp fast ult float %23, f0x40C90FDB
  %25 = fadd fast float %22, f0xC096CBE4
  %26 = select i1 %24, float %23, float %25
  %27 = getelementptr inbounds %struct.KaleidoParams, ptr addrspace(2) %2, i64 0, i32 1
  %28 = load float, ptr addrspace(2) %27, align 8, !tbaa !36, !alias.scope !30, !noalias !33
  %29 = tail call fast float @air.fast_round.f32(float %28) #4
  %30 = tail call i32 @air.convert.s.i32.f.f32(float %29) #4
  %31 = tail call i32 @air.max.s.i32(i32 1, i32 %30) #4
  %32 = tail call fast float @air.convert.f.f32.s.i32(i32 %31) #4
  %33 = fdiv fast float f0x40C90FDB, %32
  %34 = fmul fast float %33, 2.000000e+00
  %35 = tail call fast float @air.fast_fmod.f32(float %26, float %34) #4
  %36 = fcmp fast olt float %35, 0.000000e+00
  %37 = select i1 %36, float %34, float -0.000000e+00
  %38 = fadd fast float %37, %35
  %39 = fcmp fast ogt float %38, %33
  %40 = fsub fast float %34, %38
  %41 = select i1 %39, float %40, float %38
  %42 = fadd fast float %18, f0xBFC90FDB
  %43 = fadd fast float %42, %41
  %44 = tail call fast float @air.fast_cos.f32(float %43) #4
  %45 = tail call fast float @air.fast_sin.f32(float %43) #4
  %46 = tail call fast float @air.fast_fabs.f32(float %44) #4
  %47 = tail call fast float @air.fast_fabs.f32(float %45) #4
  %48 = tail call fast float @air.fast_fmax.f32(float %46, float %47) #4
  %49 = fcmp fast ogt float %48, f0x358637BD
  br i1 %49, label %50, label %56

50:                                               ; preds = %4
  %51 = insertelement <2 x float> undef, float %44, i64 0
  %52 = insertelement <2 x float> %51, float %45, i64 1
  %53 = insertelement <2 x float> poison, float %48, i64 0
  %54 = shufflevector <2 x float> %53, <2 x float> poison, <2 x i32> zeroinitializer
  %55 = fdiv fast <2 x float> %52, %54
  br label %56

56:                                               ; preds = %50, %4
  %57 = phi fast <2 x float> [ %55, %50 ], [ zeroinitializer, %4 ]
  %58 = tail call fast float @air.fast_fabs.f32(float %7) #4
  %59 = tail call fast float @air.fast_fabs.f32(float %8) #4
  %60 = tail call fast float @air.fast_fmax.f32(float %58, float %59) #4
  %61 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %10) #4
  %62 = fmul fast float %61, %60
  %63 = insertelement <2 x float> poison, float %62, i64 0
  %64 = shufflevector <2 x float> %63, <2 x float> poison, <2 x i32> zeroinitializer
  %65 = fmul fast <2 x float> %64, %57
  %66 = fadd fast <2 x float> %65, splat (float 1.000000e+00)
  %67 = fmul fast <2 x float> %66, splat (float 5.000000e-01)
  %68 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %67, i32 0) #6
  %69 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %68, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #7
  %70 = extractvalue { <4 x float>, i8 } %69, 0
  ret <4 x float> %70
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #2 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #2 align 2 {
  %3 = extractelement <2 x float> %0, i64 0
  %4 = icmp eq i32 %1, 0
  br i1 %4, label %5, label %7

5:                                                ; preds = %2
  %6 = tail call fastcc float @_Z18_target_fast_fractf(float %3)
  br label %20

7:                                                ; preds = %2
  %8 = bitcast float %3 to i32
  %9 = and i32 %8, 2147483647
  %10 = icmp eq i32 %9, 2139095040
  br i1 %10, label %11, label %14

11:                                               ; preds = %7
  %12 = and i32 %8, -2147483648
  %13 = bitcast i32 %12 to float
  br label %20

14:                                               ; preds = %7
  %15 = icmp ugt i32 %9, 2139095040
  br i1 %15, label %20, label %16

16:                                               ; preds = %14
  %17 = tail call fastcc float @_Z13_target_floorf(float %3)
  %18 = fsub float %3, %17
  %19 = tail call fastcc float @_Z11_target_minff(float %18, float f0x3F7FFFFF)
  br label %20

20:                                               ; preds = %16, %14, %11, %5
  %21 = phi float [ %6, %5 ], [ %13, %11 ], [ %19, %16 ], [ %3, %14 ]
  %22 = extractelement <2 x float> %0, i64 1
  br i1 %4, label %23, label %25

23:                                               ; preds = %20
  %24 = tail call fastcc float @_Z18_target_fast_fractf(float %22)
  br label %38

25:                                               ; preds = %20
  %26 = bitcast float %22 to i32
  %27 = and i32 %26, 2147483647
  %28 = icmp eq i32 %27, 2139095040
  br i1 %28, label %29, label %32

29:                                               ; preds = %25
  %30 = and i32 %26, -2147483648
  %31 = bitcast i32 %30 to float
  br label %38

32:                                               ; preds = %25
  %33 = icmp ugt i32 %27, 2139095040
  br i1 %33, label %38, label %34

34:                                               ; preds = %32
  %35 = tail call fastcc float @_Z13_target_floorf(float %22)
  %36 = fsub float %22, %35
  %37 = tail call fastcc float @_Z11_target_minff(float %36, float f0x3F7FFFFF)
  br label %38

38:                                               ; preds = %34, %32, %29, %23
  %39 = phi float [ %24, %23 ], [ %31, %29 ], [ %37, %34 ], [ %22, %32 ]
  %40 = insertelement <2 x float> undef, float %21, i64 0
  %41 = insertelement <2 x float> %40, float %39, i64 1
  ret <2 x float> %41
}

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #3 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #8
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #8
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #8
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmod.f32(float, float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.max.s.i32(i32, i32) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #5

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #6 = { nounwind }
attributes #7 = { convergent nounwind willreturn memory(argmem: read) }
attributes #8 = { nounwind memory(none) }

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
!15 = !{ptr @fx_kaleido, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !23}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 24, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 24, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"KaleidoParams", !"air.arg_name", !"k"}
!22 = !{i32 0, i32 8, i32 0, !"float2", !"dstSize", i32 8, i32 4, i32 0, !"float", !"slices", i32 12, i32 4, i32 0, !"float", !"overscan", i32 16, i32 4, i32 0, !"float", !"orientation"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"src"}
!24 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!25 = !{!26, !29, i64 12}
!26 = !{!"_ZTS13KaleidoParams", !27, i64 0, !29, i64 8, !29, i64 12, !29, i64 16}
!27 = !{!"omnipotent char", !28, i64 0}
!28 = !{!"Simple C++ TBAA"}
!29 = !{!"float", !27, i64 0}
!30 = !{!31}
!31 = distinct !{!31, !32, !"air-alias-scope-arg(2)"}
!32 = distinct !{!32, !"air-alias-scopes(fx_kaleido)"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"air-alias-scope-textures"}
!35 = !{!26, !29, i64 16}
!36 = !{!26, !29, i64 8}
