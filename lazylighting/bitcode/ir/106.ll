; ModuleID = 'air/106.bc'
source_filename = "sc_squiggle_contours_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SCUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x half> @sc_squiggle_contours_frag(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(48) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #2
  %7 = fdiv fast <2 x float> splat (float 1.000000e+00), %6
  %8 = fadd fast <2 x float> %1, splat (float -5.000000e-01)
  %9 = fmul fast <2 x float> %8, splat (float 2.000000e+00)
  %10 = extractelement <2 x float> %6, i64 0
  %11 = extractelement <2 x float> %6, i64 1
  %12 = extractelement <2 x float> %9, i64 0
  %13 = fmul fast float %10, %12
  %14 = fdiv fast float %13, %11
  %15 = insertelement <2 x float> %9, float %14, i64 0
  %16 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %17 = load float, ptr addrspace(2) %16, align 8, !tbaa !29, !alias.scope !26
  %18 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %19 = load float, ptr addrspace(2) %18, align 8, !tbaa !32, !alias.scope !26
  %20 = tail call fast float @air.fast_fmax.f32(float %19, float 5.000000e-04) #2
  %21 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %22 = load float, ptr addrspace(2) %21, align 4, !tbaa !33, !alias.scope !26
  %23 = tail call fast float @air.fast_clamp.f32(float %22, float f0x38D1B717, float f0x3F733333) #2
  %24 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %25 = load float, ptr addrspace(2) %24, align 4, !tbaa !34, !alias.scope !26
  %26 = tail call fast float @air.fast_fmax.f32(float %25, float 0.000000e+00) #2
  %27 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %28 = load float, ptr addrspace(2) %27, align 8, !tbaa !35, !alias.scope !26
  %29 = tail call fast float @air.fast_fmax.f32(float %28, float 0.000000e+00) #2
  %30 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %31 = load float, ptr addrspace(2) %30, align 8, !tbaa !36, !alias.scope !26
  %32 = tail call fast float @air.fast_clamp.f32(float %31, float 0.000000e+00, float 1.000000e+00) #2
  %33 = tail call fast float @air.fast_clamp.f32(float %32, float 0.000000e+00, float 1.000000e+00) #2
  %34 = fmul fast float %33, %33
  %35 = fmul fast float %33, 2.000000e+00
  %36 = fsub fast float 3.000000e+00, %35
  %37 = fmul fast float %34, %36
  %38 = tail call fast float @air.dot.v2f32(<2 x float> %15, <2 x float> %15) #2
  %39 = tail call fast float @air.fast_sqrt.f32(float %38) #2
  %40 = tail call fast float @air.fast_fabs.f32(float %14) #2
  %41 = extractelement <2 x float> %9, i64 1
  %42 = tail call fast float @air.fast_fabs.f32(float %41) #2
  %43 = tail call fast float @air.fast_fmax.f32(float %40, float %42) #2
  %44 = tail call fast float @air.mix.f32(float %39, float %43, float %37) #2
  %45 = tail call fast float @air.fast_atan2.f32(float %41, float %14) #2
  %46 = fadd fast float %44, %17
  %47 = fdiv fast float %46, %20
  %48 = tail call fast float @air.fast_floor.f32(float %47) #2
  %49 = getelementptr inbounds %struct.SCUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %50 = load float, ptr addrspace(2) %49, align 4, !tbaa !37, !alias.scope !26
  %51 = fmul fast float %48, f0x3FE20FA9
  %52 = fadd fast float %51, 3.196100e-02
  %53 = tail call fast float @air.fast_fract.f32(float %52) #2
  %54 = fadd fast float %53, 3.333000e+01
  %55 = fmul fast float %54, %53
  %56 = fmul fast float %55, %55
  %57 = fmul fast float %56, 2.000000e+00
  %58 = tail call fast float @air.fast_fract.f32(float %57) #2
  %59 = fmul fast float %58, f0x40C90FDB
  %60 = fmul fast float %50, 1.300000e+00
  %61 = fadd fast float %59, %60
  %62 = tail call fast float @air.fast_fmax.f32(float %29, float 0.000000e+00) #2
  %63 = fmul fast float %62, 5.000000e-01
  %64 = tail call fast float @air.fast_floor.f32(float %63) #2
  %65 = fmul fast float %64, 2.000000e+00
  %66 = fadd fast float %65, 2.000000e+00
  %67 = tail call fast float @air.fast_fract.f32(float %63) #2
  %68 = tail call fast float @air.fast_clamp.f32(float %67, float 0.000000e+00, float 1.000000e+00) #2
  %69 = fmul fast float %68, %68
  %70 = fmul fast float %68, 2.000000e+00
  %71 = fsub fast float 3.000000e+00, %70
  %72 = fmul fast float %69, %71
  %73 = fmul fast float %65, %45
  %74 = tail call fast float @air.fast_cos.f32(float %73) #2
  %75 = fmul fast float %66, %45
  %76 = tail call fast float @air.fast_cos.f32(float %75) #2
  %77 = tail call fast float @air.mix.f32(float %74, float %76, float %72) #2
  %78 = tail call fast float @air.fast_sin.f32(float %61) #2
  %79 = fmul fast float %77, 5.500000e-01
  %80 = fmul fast float %79, %78
  %81 = fmul fast float %29, 2.100000e+00
  %82 = fmul fast float %50, f0x3F666666
  %83 = fmul fast float %58, f0x408CBE4C
  %84 = fsub fast float %83, %82
  %85 = tail call fast float @air.fast_fmax.f32(float %81, float 0.000000e+00) #2
  %86 = fmul fast float %85, 5.000000e-01
  %87 = tail call fast float @air.fast_floor.f32(float %86) #2
  %88 = fmul fast float %87, 2.000000e+00
  %89 = fadd fast float %88, 2.000000e+00
  %90 = tail call fast float @air.fast_fract.f32(float %86) #2
  %91 = tail call fast float @air.fast_clamp.f32(float %90, float 0.000000e+00, float 1.000000e+00) #2
  %92 = fmul fast float %91, %91
  %93 = fmul fast float %91, 2.000000e+00
  %94 = fsub fast float 3.000000e+00, %93
  %95 = fmul fast float %92, %94
  %96 = fmul fast float %88, %45
  %97 = tail call fast float @air.fast_cos.f32(float %96) #2
  %98 = fmul fast float %89, %45
  %99 = tail call fast float @air.fast_cos.f32(float %98) #2
  %100 = tail call fast float @air.mix.f32(float %97, float %99, float %95) #2
  %101 = tail call fast float @air.fast_sin.f32(float %84) #2
  %102 = fmul fast float %100, 3.000000e-01
  %103 = fmul fast float %102, %101
  %104 = fadd fast float %103, %80
  %105 = fmul fast float %29, 3.700000e+00
  %106 = fmul fast float %50, 5.000000e-01
  %107 = fmul fast float %58, f0x4020D97C
  %108 = fsub fast float %106, %107
  %109 = tail call fast float @air.fast_fmax.f32(float %105, float 0.000000e+00) #2
  %110 = fmul fast float %109, 5.000000e-01
  %111 = tail call fast float @air.fast_floor.f32(float %110) #2
  %112 = fmul fast float %111, 2.000000e+00
  %113 = fadd fast float %112, 2.000000e+00
  %114 = tail call fast float @air.fast_fract.f32(float %110) #2
  %115 = tail call fast float @air.fast_clamp.f32(float %114, float 0.000000e+00, float 1.000000e+00) #2
  %116 = fmul fast float %115, %115
  %117 = fmul fast float %115, 2.000000e+00
  %118 = fsub fast float 3.000000e+00, %117
  %119 = fmul fast float %116, %118
  %120 = fmul fast float %112, %45
  %121 = tail call fast float @air.fast_cos.f32(float %120) #2
  %122 = fmul fast float %113, %45
  %123 = tail call fast float @air.fast_cos.f32(float %122) #2
  %124 = tail call fast float @air.mix.f32(float %121, float %123, float %119) #2
  %125 = tail call fast float @air.fast_sin.f32(float %108) #2
  %126 = fmul fast float %124, 1.500000e-01
  %127 = fmul fast float %126, %125
  %128 = fadd fast float %104, %127
  %129 = fmul fast float %26, 1.200000e-01
  %130 = fmul fast float %129, %128
  %131 = fadd fast float %130, %47
  %132 = tail call fast float @air.fast_fract.f32(float %131) #2
  %133 = fsub fast float 1.000000e+00, %132
  %134 = tail call fast float @air.fast_fmin.f32(float %132, float %133) #2
  %135 = fsub fast float %134, %23
  %136 = fmul fast float %135, %20
  %137 = extractelement <2 x float> %7, i64 0
  %138 = extractelement <2 x float> %7, i64 1
  %139 = tail call fast float @air.fast_fmin.f32(float %137, float %138) #2
  %140 = fmul fast float %139, 3.200000e+00
  %141 = fdiv fast float %136, %140
  %142 = tail call fast float @air.fast_clamp.f32(float %141, float 0.000000e+00, float 1.000000e+00) #2
  %143 = fmul fast float %142, %142
  %144 = fmul fast float %142, 2.000000e+00
  %145 = fsub fast float 3.000000e+00, %144
  %146 = fmul fast float %143, %145
  %147 = fsub fast float 1.000000e+00, %146
  %148 = fcmp fast ugt float %147, 5.000000e-05
  %149 = fptrunc float %147 to half
  %150 = insertelement <4 x half> undef, half %149, i64 0
  %151 = shufflevector <4 x half> %150, <4 x half> poison, <4 x i32> zeroinitializer
  %152 = select i1 %148, <4 x half> %151, <4 x half> zeroinitializer
  ret <4 x half> %152
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { nounwind willreturn memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}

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
!15 = !{ptr @sc_squiggle_contours_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 48, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 48, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SCUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"spacing", i32 20, i32 4, i32 0, !"float", !"thickness", i32 24, i32 4, i32 0, !"float", !"speed", i32 28, i32 4, i32 0, !"float", !"wiggleAmount", i32 32, i32 4, i32 0, !"float", !"wiggleFreq", i32 36, i32 4, i32 0, !"float", !"wiggleSpeed", i32 40, i32 4, i32 0, !"float", !"squareMode", i32 44, i32 4, i32 0, !"float", !"wigglePhase"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(sc_squiggle_contours_frag)"}
!29 = !{!30, !31, i64 0}
!30 = !{!"_ZTS10SCUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 16}
!33 = !{!30, !31, i64 20}
!34 = !{!30, !31, i64 28}
!35 = !{!30, !31, i64 32}
!36 = !{!30, !31, i64 40}
!37 = !{!30, !31, i64 44}
