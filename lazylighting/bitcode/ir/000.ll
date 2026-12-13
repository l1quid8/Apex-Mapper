; ModuleID = 'air/000.bc'
source_filename = "pc_cloud_vertex"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pc_Uniforms = type { <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <{ <4 x float>, float, <3 x float>, float }> @pc_cloud_vertex(i32 noundef %0, ptr addrspace(1) %1, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %2, i64 0, i32 2
  %5 = load <4 x float>, ptr addrspace(2) %4, align 16, !alias.scope !27, !noalias !30
  %6 = extractelement <4 x float> %5, i64 0
  %7 = fmul fast float %6, 1.440000e+02
  %8 = fadd fast float %7, 1.120000e+02
  %9 = tail call fast float @air.fast_round.f32(float %8) #4
  %10 = tail call i32 @air.convert.u.i32.f.f32(float %9) #4
  %11 = urem i32 %0, %10
  %12 = tail call fast float @air.convert.f.f32.u.i32(i32 %11) #4
  %13 = insertelement <2 x float> undef, float %12, i64 0
  %14 = udiv i32 %0, %10
  %15 = tail call fast float @air.convert.f.f32.u.i32(i32 %14) #4
  %16 = insertelement <2 x float> %13, float %15, i64 1
  %17 = fadd fast <2 x float> %16, splat (float 5.000000e-01)
  %18 = tail call fast float @air.convert.f.f32.u.i32(i32 %10) #4
  %19 = insertelement <2 x float> poison, float %18, i64 0
  %20 = shufflevector <2 x float> %19, <2 x float> poison, <2 x i32> zeroinitializer
  %21 = fdiv fast <2 x float> %17, %20
  %22 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %1, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %21, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %23 = extractvalue { <4 x float>, i8 } %22, 0
  %24 = extractelement <4 x float> %23, i64 3
  %25 = fcmp fast ogt float %24, 1.000000e-01
  br i1 %25, label %26, label %30

26:                                               ; preds = %3
  %27 = extractelement <4 x float> %23, i64 0
  %28 = fdiv fast float %27, %24
  %29 = tail call fast float @air.fast_clamp.f32(float %28, float 0.000000e+00, float 1.000000e+00) #4
  br label %30

30:                                               ; preds = %26, %3
  %31 = phi float [ 0.000000e+00, %3 ], [ %24, %26 ]
  %32 = phi fast float [ 0.000000e+00, %3 ], [ %29, %26 ]
  %33 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %2, i64 0, i32 0
  %34 = load <4 x float>, ptr addrspace(2) %33, align 16, !alias.scope !27, !noalias !30
  %35 = extractelement <4 x float> %34, i64 0
  %36 = fmul fast float %35, 4.800000e-01
  %37 = tail call fast float @air.fast_sin.f32(float %36) #4
  %38 = getelementptr inbounds %struct.pc_Uniforms, ptr addrspace(2) %2, i64 0, i32 1
  %39 = load <4 x float>, ptr addrspace(2) %38, align 16, !alias.scope !27, !noalias !30
  %40 = extractelement <4 x float> %39, i64 1
  %41 = fmul fast float %40, %37
  %42 = extractelement <2 x float> %21, i64 0
  %43 = fadd fast float %42, -5.000000e-01
  %44 = fmul fast float %43, 2.000000e+00
  %45 = extractelement <2 x float> %21, i64 1
  %46 = fsub fast float 5.000000e-01, %45
  %47 = fmul fast float %46, 2.000000e+00
  %48 = fadd fast float %32, -5.000000e-01
  %49 = extractelement <4 x float> %39, i64 2
  %50 = fmul fast float %49, %48
  %51 = tail call fast float @air.fast_cos.f32(float %41) #4
  %52 = fmul fast float %51, %44
  %53 = tail call fast float @air.fast_sin.f32(float %41) #4
  %54 = fmul fast float %50, %53
  %55 = fadd fast float %54, %52
  %56 = fmul fast float %50, %51
  %57 = fmul fast float %53, %44
  %58 = fsub fast float %56, %57
  %59 = fmul fast float %58, 2.800000e-01
  %60 = fadd fast float %59, 1.000000e+00
  %61 = tail call fast float @air.fast_fmax.f32(float f0x3F333333, float %60) #4
  %62 = fdiv fast float 1.000000e+00, %61
  %63 = fmul fast float %55, %62
  %64 = fmul fast float %47, %62
  %65 = fmul fast float %58, 3.100000e-01
  %66 = fsub fast float 5.300000e-01, %65
  %67 = tail call fast float @air.fast_clamp.f32(float %66, float 2.000000e-02, float 9.800000e-01) #4
  %68 = insertelement <4 x float> <float poison, float poison, float poison, float 1.000000e+00>, float %63, i64 0
  %69 = insertelement <4 x float> %68, float %64, i64 1
  %70 = insertelement <4 x float> %69, float %67, i64 2
  %71 = extractelement <4 x float> %39, i64 3
  %72 = extractelement <4 x float> %34, i64 3
  %73 = fmul fast float %32, 5.500000e-01
  %74 = fadd fast float %73, f0x3F333333
  %75 = fmul fast float %72, f0x3B3B3EE7
  %76 = fmul fast float %75, %74
  %77 = fmul fast float %76, %71
  %78 = tail call fast float @air.fast_fmax.f32(float 1.400000e+00, float %77) #4
  %79 = tail call fast float @air.fast_fmin.f32(float 2.400000e+01, float %78) #4
  %80 = extractelement <4 x float> %5, i64 1
  %81 = fmul fast float %32, 2.600000e-01
  %82 = fadd fast float %81, %80
  %83 = insertelement <3 x float> poison, float %82, i64 0
  %84 = shufflevector <3 x float> %83, <3 x float> poison, <3 x i32> zeroinitializer
  %85 = fadd fast <3 x float> %84, <float 0.000000e+00, float 6.666670e-01, float 3.333330e-01>
  %86 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %85, i32 0) #7
  %87 = fmul fast <3 x float> %86, splat (float 6.000000e+00)
  %88 = fadd fast <3 x float> %87, splat (float -3.000000e+00)
  %89 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %88) #4
  %90 = fadd fast <3 x float> %89, splat (float -1.000000e+00)
  %91 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %90, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %92 = shufflevector <4 x float> %5, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %93 = fmul fast <3 x float> %91, %92
  %94 = insertvalue <{ <4 x float>, float, <3 x float>, float }> undef, <4 x float> %70, 0
  %95 = insertvalue <{ <4 x float>, float, <3 x float>, float }> %94, float %79, 1
  %96 = insertvalue <{ <4 x float>, float, <3 x float>, float }> %95, <3 x float> %93, 2
  %97 = insertvalue <{ <4 x float>, float, <3 x float>, float }> %96, float %31, 3
  ret <{ <4 x float>, float, <3 x float>, float }> %97
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #2 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #2 align 2 {
  %3 = extractelement <3 x float> %0, i64 0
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
  %22 = extractelement <3 x float> %0, i64 1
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
  %40 = extractelement <3 x float> %0, i64 2
  br i1 %4, label %41, label %43

41:                                               ; preds = %38
  %42 = tail call fastcc float @_Z18_target_fast_fractf(float %40)
  br label %56

43:                                               ; preds = %38
  %44 = bitcast float %40 to i32
  %45 = and i32 %44, 2147483647
  %46 = icmp eq i32 %45, 2139095040
  br i1 %46, label %47, label %50

47:                                               ; preds = %43
  %48 = and i32 %44, -2147483648
  %49 = bitcast i32 %48 to float
  br label %56

50:                                               ; preds = %43
  %51 = icmp ugt i32 %45, 2139095040
  br i1 %51, label %56, label %52

52:                                               ; preds = %50
  %53 = tail call fastcc float @_Z13_target_floorf(float %40)
  %54 = fsub float %40, %53
  %55 = tail call fastcc float @_Z11_target_minff(float %54, float f0x3F7FFFFF)
  br label %56

56:                                               ; preds = %52, %50, %47, %41
  %57 = phi float [ %42, %41 ], [ %49, %47 ], [ %55, %52 ], [ %40, %50 ]
  %58 = insertelement <3 x float> undef, float %21, i64 0
  %59 = insertelement <3 x float> %58, float %39, i64 1
  %60 = insertelement <3 x float> %59, float %57, i64 2
  ret <3 x float> %60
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
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #5

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.u.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_round.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #6 = { convergent nounwind willreturn memory(argmem: read) }
attributes #7 = { nounwind }
attributes #8 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.vertex = !{!15}
!air.sampler_states = !{!26}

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
!15 = !{ptr @pc_cloud_vertex, !16, !21}
!16 = !{!17, !18, !19, !20}
!17 = !{!"air.position", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!18 = !{!"air.point_size", !"air.arg_type_name", !"float", !"air.arg_name", !"size"}
!19 = !{!"air.vertex_output", !"generated(5colorDv3_f)", !"air.arg_type_name", !"float3", !"air.arg_name", !"color"}
!20 = !{!"air.vertex_output", !"generated(5alphaf)", !"air.arg_type_name", !"float", !"air.arg_name", !"alpha"}
!21 = !{!22, !23, !24}
!22 = !{i32 0, !"air.vertex_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"id"}
!23 = !{i32 1, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"map"}
!24 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !25, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pc_Uniforms", !"air.arg_name", !"u"}
!25 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB"}
!26 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!27 = !{!28}
!28 = distinct !{!28, !29, !"air-alias-scope-arg(2)"}
!29 = distinct !{!29, !"air-alias-scopes(pc_cloud_vertex)"}
!30 = !{!31}
!31 = distinct !{!31, !29, !"air-alias-scope-textures"}
