; ModuleID = 'air/164.bc'
source_filename = "ip_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.NeonGridUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float }

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define <4 x float> @ip_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(56) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = fmul fast <2 x float> %1, splat (float 2.000000e+00)
  %5 = fadd fast <2 x float> %4, splat (float -1.000000e+00)
  %6 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %7 = load <2 x float>, ptr addrspace(2) %6, align 8, !alias.scope !23
  %8 = extractelement <2 x float> %7, i64 0
  %9 = extractelement <2 x float> %7, i64 1
  %10 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %9) #2
  %11 = extractelement <2 x float> %5, i64 0
  %12 = fmul fast float %8, %11
  %13 = fdiv fast float %12, %10
  %14 = insertelement <2 x float> %5, float %13, i64 0
  %15 = fdiv fast float 2.000000e+00, %10
  %16 = tail call fast float @air.fast_sqrt.f32(float 5.000000e-01) #2
  %17 = insertelement <2 x float> <float 1.000000e+00, float poison>, float %16, i64 1
  %18 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 0
  %19 = load float, ptr addrspace(2) %18, align 8, !tbaa !26, !alias.scope !23
  %20 = fadd fast float %19, 1.000000e+02
  %21 = insertelement <2 x float> poison, float %20, i64 0
  %22 = shufflevector <2 x float> %21, <2 x float> poison, <2 x i32> zeroinitializer
  %23 = fmul fast <2 x float> %22, %17
  %24 = tail call fast <2 x float> @air.fast_sin.v2f32(<2 x float> %23) #2
  %25 = fadd fast <2 x float> %24, %14
  %26 = fmul fast <2 x float> %17, splat (float 1.200000e+00)
  %27 = fadd fast float %19, 2.000000e+02
  %28 = insertelement <2 x float> poison, float %27, i64 0
  %29 = shufflevector <2 x float> %28, <2 x float> poison, <2 x i32> zeroinitializer
  %30 = fmul fast <2 x float> %26, %29
  %31 = tail call fast <2 x float> @air.fast_sin.v2f32(<2 x float> %30) #2
  %32 = fadd fast <2 x float> %31, %14
  %33 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %34 = load float, ptr addrspace(2) %33, align 8, !tbaa !31, !alias.scope !23
  %35 = tail call fast float @air.dot.v2f32(<2 x float> %14, <2 x float> %14) #2
  %36 = tail call fast float @air.fast_sqrt.f32(float %35) #2
  %37 = fmul fast float %36, %34
  %38 = tail call fast float @air.fast_fmax.f32(float f0x3727C5AC, float %37) #2
  %39 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %40 = load float, ptr addrspace(2) %39, align 4, !tbaa !32, !alias.scope !23
  %41 = tail call fast float @air.fast_fmax.f32(float f0x38D1B717, float %40) #2
  %42 = tail call fast float @air.dot.v2f32(<2 x float> %25, <2 x float> %25) #2
  %43 = tail call fast float @air.fast_sqrt.f32(float %42) #2
  %44 = fmul fast float %41, 5.000000e-01
  %45 = fadd fast float %43, %44
  %46 = tail call fast float @air.fast_fmod.f32(float %45, float %41) #2
  %47 = fsub fast float %46, %44
  %48 = tail call fast float @air.fast_fabs.f32(float %47) #2
  %49 = fmul fast float %41, 2.500000e-01
  %50 = fsub fast float %48, %49
  %51 = tail call fast float @air.dot.v2f32(<2 x float> %32, <2 x float> %32) #2
  %52 = tail call fast float @air.fast_sqrt.f32(float %51) #2
  %53 = fadd fast float %52, %44
  %54 = tail call fast float @air.fast_fmod.f32(float %53, float %41) #2
  %55 = fsub fast float %54, %44
  %56 = tail call fast float @air.fast_fabs.f32(float %55) #2
  %57 = fsub fast float %56, %49
  %58 = fneg fast float %50
  %59 = fneg fast float %57
  %60 = tail call fast float @air.fast_fmax.f32(float %38, float f0x3727C5AC) #2
  %61 = fsub fast float %48, %56
  %62 = fmul fast float %61, 5.000000e-01
  %63 = fdiv fast float %62, %60
  %64 = fadd fast float %63, 5.000000e-01
  %65 = tail call fast float @air.fast_clamp.f32(float %64, float 0.000000e+00, float 1.000000e+00) #2
  %66 = tail call fast float @air.mix.f32(float %59, float %58, float %65) #2
  %67 = fmul fast float %65, %60
  %68 = fsub fast float 1.000000e+00, %65
  %69 = fmul fast float %67, %68
  %70 = fsub fast float %69, %66
  %71 = fsub fast float %56, %48
  %72 = fmul fast float %71, 5.000000e-01
  %73 = fdiv fast float %72, %60
  %74 = fadd fast float %73, 5.000000e-01
  %75 = tail call fast float @air.fast_clamp.f32(float %74, float 0.000000e+00, float 1.000000e+00) #2
  %76 = tail call fast float @air.mix.f32(float %57, float %50, float %75) #2
  %77 = fmul fast float %75, %60
  %78 = fsub fast float 1.000000e+00, %75
  %79 = fmul fast float %77, %78
  %80 = fsub fast float %79, %76
  %81 = tail call fast float @air.fast_fmin.f32(float %70, float %80) #2
  %82 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 5
  %83 = load float, ptr addrspace(2) %82, align 4, !tbaa !33, !alias.scope !23
  %84 = tail call fast float @air.fast_fmax.f32(float 1.000000e-03, float %83) #2
  %85 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 8
  %86 = load float, ptr addrspace(2) %85, align 8, !tbaa !34, !alias.scope !23
  %87 = fmul fast float %86, f0x40C90FDB
  %88 = fmul fast float %84, %42
  %89 = fadd fast float %88, f0x38D1B717
  %90 = fmul fast float %84, %51
  %91 = fadd fast float %90, f0x38D1B717
  %92 = insertelement <3 x float> poison, float %87, i64 0
  %93 = shufflevector <3 x float> %92, <3 x float> poison, <3 x i32> zeroinitializer
  %94 = fadd fast <3 x float> %93, <float 8.000000e-02, float 1.000000e+00, float 2.120000e+00>
  %95 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 6
  %96 = load float, ptr addrspace(2) %95, align 8, !tbaa !35, !alias.scope !23
  %97 = fmul fast float %96, %43
  %98 = insertelement <3 x float> poison, float %97, i64 0
  %99 = shufflevector <3 x float> %98, <3 x float> poison, <3 x i32> zeroinitializer
  %100 = insertelement <3 x float> poison, float %19, i64 0
  %101 = shufflevector <3 x float> %100, <3 x float> poison, <3 x i32> zeroinitializer
  %102 = fsub fast <3 x float> splat (float 1.080000e+00), %101
  %103 = fadd fast <3 x float> %102, %99
  %104 = fadd fast <3 x float> %103, %94
  %105 = tail call fast <3 x float> @air.fast_sin.v3f32(<3 x float> %104) #2
  %106 = fadd fast <3 x float> %105, splat (float 1.000000e+00)
  %107 = insertelement <3 x float> poison, float %89, i64 0
  %108 = shufflevector <3 x float> %107, <3 x float> poison, <3 x i32> zeroinitializer
  %109 = fdiv fast <3 x float> %106, %108
  %110 = fmul fast float %96, %52
  %111 = insertelement <3 x float> poison, float %110, i64 0
  %112 = shufflevector <3 x float> %111, <3 x float> poison, <3 x i32> zeroinitializer
  %113 = fadd fast <3 x float> %101, splat (float 2.920000e+00)
  %114 = fadd fast <3 x float> %113, %112
  %115 = fadd fast <3 x float> %114, %94
  %116 = tail call fast <3 x float> @air.fast_sin.v3f32(<3 x float> %115) #2
  %117 = fadd fast <3 x float> %116, splat (float 1.000000e+00)
  %118 = insertelement <3 x float> poison, float %91, i64 0
  %119 = shufflevector <3 x float> %118, <3 x float> poison, <3 x i32> zeroinitializer
  %120 = fdiv fast <3 x float> %117, %119
  %121 = fadd fast <3 x float> %120, %109
  %122 = fmul fast <3 x float> %121, splat (float 5.000000e-03)
  %123 = fadd fast float %80, 5.000000e-03
  %124 = tail call fast float @air.fast_fmax.f32(float %123, float 0.000000e+00) #2
  %125 = fadd fast float %124, f0x38D1B717
  %126 = insertelement <3 x float> poison, float %125, i64 0
  %127 = shufflevector <3 x float> %126, <3 x float> poison, <3 x i32> zeroinitializer
  %128 = fdiv fast <3 x float> %122, %127
  %129 = fsub fast float %81, %15
  %130 = fmul fast float %15, -2.000000e+00
  %131 = fdiv fast float %129, %130
  %132 = tail call fast float @air.fast_clamp.f32(float %131, float 0.000000e+00, float 1.000000e+00) #2
  %133 = fmul fast float %132, %132
  %134 = fmul fast float %132, 2.000000e+00
  %135 = fsub fast float 3.000000e+00, %134
  %136 = fmul fast float %133, %135
  %137 = insertelement <3 x float> poison, float %136, i64 0
  %138 = shufflevector <3 x float> %137, <3 x float> poison, <3 x i32> zeroinitializer
  %139 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %128, <3 x float> %121, <3 x float> %138) #2
  %140 = tail call fast float @air.dot.v2f32(<2 x float> %5, <2 x float> %5) #2
  %141 = tail call fast float @air.fast_sqrt.f32(float %140) #2
  %142 = insertelement <3 x float> poison, float %141, i64 0
  %143 = shufflevector <3 x float> %142, <3 x float> poison, <3 x i32> zeroinitializer
  %144 = fmul fast <3 x float> %143, <float 4.600000e-01, float 2.116000e-01, float 2.760000e-02>
  %145 = fsub fast <3 x float> %139, %144
  %146 = fsub fast float 1.500000e+00, %141
  %147 = tail call fast float @air.fast_clamp.f32(float %146, float 0.000000e+00, float 1.000000e+00) #2
  %148 = fmul fast float %147, %147
  %149 = fmul fast float %147, 2.000000e+00
  %150 = fsub fast float 3.000000e+00, %149
  %151 = fmul fast float %148, %150
  %152 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %153 = load float, ptr addrspace(2) %152, align 4, !tbaa !36, !alias.scope !23
  %154 = tail call fast float @air.fast_clamp.f32(float %153, float 0.000000e+00, float 1.000000e+00) #2
  %155 = tail call fast float @air.mix.f32(float 1.000000e+00, float %151, float %154) #2
  %156 = insertelement <3 x float> poison, float %155, i64 0
  %157 = shufflevector <3 x float> %156, <3 x float> poison, <3 x i32> zeroinitializer
  %158 = fmul fast <3 x float> %157, %145
  %159 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %158, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #2
  %160 = tail call fast <3 x float> @air.fast_sqrt.v3f32(<3 x float> %159) #2
  %161 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %159, <3 x float> %160, <3 x float> splat (float 9.200000e-01)) #2
  %162 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %163 = load float, ptr addrspace(2) %162, align 4, !tbaa !37, !alias.scope !23
  %164 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %163) #2
  %165 = insertelement <3 x float> poison, float %164, i64 0
  %166 = shufflevector <3 x float> %165, <3 x float> poison, <3 x i32> zeroinitializer
  %167 = fmul fast <3 x float> %166, %161
  %168 = getelementptr inbounds %struct.NeonGridUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %169 = load float, ptr addrspace(2) %168, align 8, !tbaa !38, !alias.scope !23
  %170 = tail call fast float @air.fast_clamp.f32(float %169, float 0.000000e+00, float 3.000000e+00) #2
  %171 = fadd fast <3 x float> %167, splat (float -5.000000e-01)
  %172 = insertelement <3 x float> poison, float %170, i64 0
  %173 = shufflevector <3 x float> %172, <3 x float> poison, <3 x i32> zeroinitializer
  %174 = fmul fast <3 x float> %173, %171
  %175 = fadd fast <3 x float> %174, splat (float 5.000000e-01)
  %176 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %175, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #2
  %177 = shufflevector <3 x float> %176, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %178 = insertelement <4 x float> %177, float 1.000000e+00, i64 3
  ret <4 x float> %178
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sqrt.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_sin.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmod.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_sin.v2f32(<2 x float>) local_unnamed_addr #1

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
!15 = !{ptr @ip_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 56, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 56, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"InterferenceUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"speed", i32 20, i32 4, i32 0, !"float", !"cellSize", i32 24, i32 4, i32 0, !"float", !"smoothness", i32 28, i32 4, i32 0, !"float", !"falloff", i32 32, i32 4, i32 0, !"float", !"colorFreq", i32 36, i32 4, i32 0, !"float", !"vignette", i32 40, i32 4, i32 0, !"float", !"hueShift", i32 44, i32 4, i32 0, !"float", !"brightness", i32 48, i32 4, i32 0, !"float", !"contrast"}
!23 = !{!24}
!24 = distinct !{!24, !25, !"air-alias-scope-arg(2)"}
!25 = distinct !{!25, !"air-alias-scopes(ip_fragment)"}
!26 = !{!27, !28, i64 0}
!27 = !{!"_ZTS20InterferenceUniforms", !28, i64 0, !29, i64 8, !28, i64 16, !28, i64 20, !28, i64 24, !28, i64 28, !28, i64 32, !28, i64 36, !28, i64 40, !28, i64 44, !28, i64 48}
!28 = !{!"float", !29, i64 0}
!29 = !{!"omnipotent char", !30, i64 0}
!30 = !{!"Simple C++ TBAA"}
!31 = !{!27, !28, i64 24}
!32 = !{!27, !28, i64 20}
!33 = !{!27, !28, i64 28}
!34 = !{!27, !28, i64 40}
!35 = !{!27, !28, i64 32}
!36 = !{!27, !28, i64 36}
!37 = !{!27, !28, i64 44}
!38 = !{!27, !28, i64 48}
