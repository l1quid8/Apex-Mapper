; ModuleID = 'air/023.bc'
source_filename = "frag_sample_texture"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.WarpParams = type { %"struct.metal::matrix", <4 x float>, <4 x float>, <2 x float>, float, float, <4 x float>, <4 x float>, <4 x float> }
%"struct.metal::matrix" = type { [3 x <3 x float>] }

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define <4 x half> @frag_sample_texture(<4 x float> %0, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(144) "air-buffer-no-alias" %1, ptr addrspace(1) %2, ptr addrspace(1) %3, ptr addrspace(1) %4, ptr addrspace(1) %5, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) "air-buffer-no-alias" %6, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) "air-buffer-no-alias" %7, ptr addrspace(2) readonly captures(none) %8, ptr addrspace(2) readonly captures(none) %9) local_unnamed_addr #0 {
  %11 = shufflevector <4 x float> %0, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %12 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 0, i32 0, i64 0
  %13 = load <3 x float>, ptr addrspace(2) %12, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %14 = shufflevector <4 x float> %0, <4 x float> undef, <3 x i32> zeroinitializer
  %15 = fmul fast <3 x float> %13, %14
  %16 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 0, i32 0, i64 1
  %17 = load <3 x float>, ptr addrspace(2) %16, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %18 = shufflevector <4 x float> %0, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %19 = fmul fast <3 x float> %17, %18
  %20 = fadd fast <3 x float> %19, %15
  %21 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 0, i32 0, i64 2
  %22 = load <3 x float>, ptr addrspace(2) %21, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %23 = fadd fast <3 x float> %20, %22
  %24 = extractelement <3 x float> %23, i64 2
  %25 = tail call fast float @air.fast_fabs.f32(float %24) #4
  %26 = fcmp fast olt float %25, f0x358637BD
  br i1 %26, label %192, label %27

27:                                               ; preds = %10
  %28 = shufflevector <3 x float> %23, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %29 = shufflevector <3 x float> %23, <3 x float> undef, <2 x i32> <i32 2, i32 2>
  %30 = fdiv fast <2 x float> %28, %29
  %31 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 6
  %32 = load <4 x float>, ptr addrspace(2) %31, align 16, !alias.scope !33, !noalias !36
  %33 = extractelement <4 x float> %32, i64 3
  %34 = fcmp fast ogt float %33, 5.000000e-01
  br i1 %34, label %35, label %40

35:                                               ; preds = %27
  %36 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 3
  %37 = load <2 x float>, ptr addrspace(2) %36, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %38 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %37, <2 x float> splat (float 1.000000e+00)) #4
  %39 = fdiv fast <2 x float> %11, %38
  br label %40

40:                                               ; preds = %35, %27
  %41 = phi fast <2 x float> [ %39, %35 ], [ %30, %27 ]
  %42 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %3, i32 0) #5, !alias.scope !41, !noalias !42
  %43 = icmp eq i32 %42, 0
  br i1 %43, label %48, label %44

44:                                               ; preds = %40
  %45 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) %9, <2 x float> %41, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6, !alias.scope !43, !noalias !44
  %46 = extractvalue { <4 x float>, i8 } %45, 0
  %47 = extractelement <4 x float> %46, i64 0
  br label %48

48:                                               ; preds = %44, %40
  %49 = phi float [ %47, %44 ], [ 1.000000e+00, %40 ]
  %50 = load i32, ptr addrspace(2) %6, align 4, !tbaa !45, !alias.scope !47, !noalias !48
  %51 = icmp eq i32 %50, 0
  %52 = fsub fast float 1.000000e+00, %49
  %53 = select i1 %51, float %49, float %52
  %54 = tail call i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none) %5, i32 0) #5, !alias.scope !41, !noalias !42
  %55 = icmp eq i32 %54, 0
  br i1 %55, label %60, label %56

56:                                               ; preds = %48
  %57 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %5, ptr addrspace(2) readonly captures(none) %9, <2 x float> %30, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6, !alias.scope !43, !noalias !44
  %58 = extractvalue { <4 x float>, i8 } %57, 0
  %59 = extractelement <4 x float> %58, i64 0
  br label %60

60:                                               ; preds = %56, %48
  %61 = phi float [ %59, %56 ], [ 1.000000e+00, %48 ]
  %62 = fmul fast float %61, %53
  %63 = fcmp fast ugt float %62, 1.000000e-03
  br i1 %63, label %64, label %192

64:                                               ; preds = %60
  %65 = extractelement <4 x float> %32, i64 0
  %66 = fcmp fast ogt float %65, 5.000000e-01
  br i1 %66, label %67, label %71

67:                                               ; preds = %64
  %68 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %4, ptr addrspace(2) readonly captures(none) %8, <2 x float> %30, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6, !alias.scope !43, !noalias !44
  %69 = extractvalue { <4 x float>, i8 } %68, 0
  %70 = shufflevector <4 x float> %69, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  br label %120

71:                                               ; preds = %64
  %72 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 2
  %73 = load <4 x float>, ptr addrspace(2) %72, align 16, !alias.scope !33, !noalias !36
  %74 = extractelement <4 x float> %73, i64 0
  %75 = fcmp fast ogt float %74, 5.000000e-01
  br i1 %75, label %76, label %120

76:                                               ; preds = %71
  %77 = extractelement <4 x float> %73, i64 1
  %78 = extractelement <4 x float> %73, i64 2
  %79 = fadd fast <2 x float> %30, splat (float -5.000000e-01)
  %80 = fmul fast <2 x float> %79, splat (float 2.000000e+00)
  %81 = tail call fast float @air.dot.v2f32(<2 x float> %80, <2 x float> %80) #4
  %82 = fcmp fast ult float %81, 1.000000e+00
  br i1 %82, label %83, label %116

83:                                               ; preds = %76
  %84 = fsub fast float 1.000000e+00, %81
  %85 = tail call fast float @air.fast_fmax.f32(float 0.000000e+00, float %84) #4
  %86 = tail call fast float @air.fast_sqrt.f32(float %85) #4
  %87 = extractelement <2 x float> %80, i64 0
  %88 = extractelement <2 x float> %80, i64 1
  %89 = tail call fast float @air.fast_atan2.f32(float %87, float %86) #4
  %90 = fmul fast float %89, f0x3EA2F983
  %91 = fadd fast float %90, 5.000000e-01
  %92 = tail call fast float @air.fast_clamp.f32(float %88, float -1.000000e+00, float 1.000000e+00) #4
  %93 = tail call fast float @air.fast_asin.f32(float %92) #4
  %94 = fmul fast float %93, f0x3EA2F983
  %95 = fadd fast float %94, 5.000000e-01
  %96 = insertelement <2 x float> undef, float %91, i64 0
  %97 = insertelement <2 x float> %96, float %95, i64 1
  %98 = fadd fast <2 x float> %97, splat (float -5.000000e-01)
  %99 = tail call fast float @air.dot.v2f32(<2 x float> %98, <2 x float> %98) #4
  %100 = tail call fast float @air.fast_sqrt.f32(float %99) #4
  %101 = fcmp fast ogt float %100, f0x358637BD
  br i1 %101, label %102, label %109

102:                                              ; preds = %83
  %103 = tail call fast float @air.fast_fmax.f32(float %78, float f0x3C23D70A) #4
  %104 = tail call fast float @air.fast_pow.f32(float %100, float %103) #4
  %105 = fdiv fast float %104, %100
  %106 = insertelement <2 x float> poison, float %105, i64 0
  %107 = shufflevector <2 x float> %106, <2 x float> poison, <2 x i32> zeroinitializer
  %108 = fmul fast <2 x float> %107, %98
  br label %109

109:                                              ; preds = %102, %83
  %110 = phi <2 x float> [ %108, %102 ], [ %98, %83 ]
  %111 = fadd fast <2 x float> %110, splat (float 5.000000e-01)
  %112 = tail call fast float @air.fast_clamp.f32(float %77, float 0.000000e+00, float 1.000000e+00) #4
  %113 = insertelement <2 x float> poison, float %112, i64 0
  %114 = shufflevector <2 x float> %113, <2 x float> poison, <2 x i32> zeroinitializer
  %115 = tail call fast <2 x float> @air.mix.v2f32(<2 x float> %30, <2 x float> %111, <2 x float> %114) #4
  br label %116

116:                                              ; preds = %109, %76
  %117 = phi <2 x float> [ %115, %109 ], [ splat (float -1.000000e+00), %76 ]
  %118 = extractelement <2 x float> %117, i64 0
  %119 = fcmp fast olt float %118, 0.000000e+00
  br i1 %119, label %192, label %120

120:                                              ; preds = %116, %71, %67
  %121 = phi <2 x float> [ %70, %67 ], [ %117, %116 ], [ %30, %71 ]
  %122 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 1
  %123 = load <4 x float>, ptr addrspace(2) %122, align 16, !alias.scope !33, !noalias !36
  %124 = shufflevector <4 x float> %123, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %125 = shufflevector <4 x float> %123, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %126 = fmul fast <2 x float> %125, %121
  %127 = fadd fast <2 x float> %126, %124
  %128 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 4
  %129 = load float, ptr addrspace(2) %128, align 8, !tbaa !49, !alias.scope !33, !noalias !36
  %130 = fcmp fast ogt float %129, 5.000000e-01
  br i1 %130, label %131, label %136

131:                                              ; preds = %120
  %132 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 3
  %133 = load <2 x float>, ptr addrspace(2) %132, align 16, !tbaa !30, !alias.scope !33, !noalias !36
  %134 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %133, <2 x float> splat (float 1.000000e+00)) #4
  %135 = fdiv fast <2 x float> %11, %134
  br label %136

136:                                              ; preds = %131, %120
  %137 = phi <2 x float> [ %135, %131 ], [ %127, %120 ]
  %138 = tail call { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) %8, <2 x float> %137, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6, !alias.scope !43, !noalias !44
  %139 = extractvalue { <4 x half>, i8 } %138, 0
  %140 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 8
  %141 = load <4 x float>, ptr addrspace(2) %140, align 16, !alias.scope !33, !noalias !36
  %142 = extractelement <4 x float> %141, i64 0
  %143 = fcmp fast ogt float %142, 5.000000e-01
  br i1 %143, label %144, label %154

144:                                              ; preds = %136
  %145 = extractelement <4 x half> %139, i64 0
  %146 = extractelement <4 x half> %139, i64 1
  %147 = extractelement <4 x half> %139, i64 2
  %148 = tail call fast half @air.fmax.f16(half %146, half %147) #4
  %149 = tail call fast half @air.fmax.f16(half %145, half %148) #4
  %150 = fadd fast half %149, -2.000430e-02
  %151 = fmul fast half %150, 1.020510e+00
  %152 = tail call fast half @air.clamp.f16(half %151, half 0.000000e+00, half 1.000000e+00) #4
  %153 = insertelement <4 x half> %139, half %152, i64 3
  br label %154

154:                                              ; preds = %144, %136
  %155 = phi <4 x half> [ %153, %144 ], [ %139, %136 ]
  %156 = extractelement <4 x half> %155, i64 3
  %157 = fcmp fast ogt half %156, 1.000170e-04
  %158 = shufflevector <4 x half> %155, <4 x half> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %159 = shufflevector <4 x half> %155, <4 x half> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %160 = fdiv fast <3 x half> %159, %158
  %161 = shufflevector <3 x half> %160, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %162 = select i1 %157, <4 x half> %161, <4 x half> %155
  %163 = shufflevector <4 x half> %162, <4 x half> %155, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  %164 = getelementptr inbounds %struct.WarpParams, ptr addrspace(2) %1, i64 0, i32 5
  %165 = load float, ptr addrspace(2) %164, align 4, !tbaa !53, !alias.scope !33, !noalias !36
  %166 = fcmp fast ogt float %165, 0.000000e+00
  %167 = fptrunc float %62 to half
  br i1 %166, label %168, label %184

168:                                              ; preds = %154
  %169 = fptrunc float %165 to half
  %170 = fmul fast half %169, %167
  %171 = shufflevector <4 x half> %162, <4 x half> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %172 = fmul fast half %170, 2.199220e+00
  %173 = fadd fast half %172, 1.000000e+00
  %174 = insertelement <3 x half> poison, half %173, i64 0
  %175 = shufflevector <3 x half> %174, <3 x half> poison, <3 x i32> zeroinitializer
  %176 = fmul fast <3 x half> %175, %171
  %177 = fmul fast half %170, %170
  %178 = fmul fast half %177, 7.001950e-01
  %179 = insertelement <3 x half> poison, half %178, i64 0
  %180 = shufflevector <3 x half> %179, <3 x half> poison, <3 x i32> zeroinitializer
  %181 = fadd fast <3 x half> %176, %180
  %182 = shufflevector <3 x half> %181, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %183 = shufflevector <4 x half> %182, <4 x half> %163, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  br label %184

184:                                              ; preds = %168, %154
  %185 = phi <4 x half> [ %183, %168 ], [ %163, %154 ]
  %186 = extractelement <4 x half> %185, i64 3
  %187 = fmul fast half %186, %167
  %188 = load float, ptr addrspace(2) %7, align 4, !tbaa !54, !alias.scope !55, !noalias !56
  %189 = fptrunc float %188 to half
  %190 = fmul fast half %187, %189
  %191 = insertelement <4 x half> %185, half %190, i64 3
  br label %192

192:                                              ; preds = %184, %116, %60, %10
  %193 = phi <4 x half> [ zeroinitializer, %10 ], [ zeroinitializer, %60 ], [ %191, %184 ], [ zeroinitializer, %116 ]
  ret <4 x half> %193
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.clamp.f16(half, half, half) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.fmax.f16(half, half) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.mix.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_asin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_atan2.f32(float, float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nounwind willreturn memory(argmem: read)
declare i32 @air.get_width_texture_2d(ptr addrspace(1) readonly captures(none), i32) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fabs.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { nounwind willreturn memory(argmem: read) }
attributes #6 = { convergent nounwind willreturn memory(argmem: read) }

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
!15 = !{ptr @frag_sample_texture, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !22, !23, !24, !25, !26, !27, !28, !29}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!20 = !{i32 1, !"air.buffer", !"air.buffer_size", i32 144, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !21, !"air.arg_type_size", i32 144, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"WarpParams", !"air.arg_name", !"p"}
!21 = !{i32 0, i32 48, i32 0, !"float3x3", !"H", i32 48, i32 16, i32 0, !"float4", !"crop", i32 64, i32 16, i32 0, !"float4", !"sphere", i32 80, i32 8, i32 0, !"float2", !"renderSize", i32 88, i32 4, i32 0, !"float", !"sampleMode", i32 92, i32 4, i32 0, !"float", !"glow", i32 96, i32 16, i32 0, !"float4", !"warpField", i32 112, i32 16, i32 0, !"float4", !"glowParams", i32 128, i32 16, i32 0, !"float4", !"key"}
!22 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<half, sample>", !"air.arg_name", !"tex"}
!23 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"maskTex"}
!24 = !{i32 4, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"warpTex"}
!25 = !{i32 5, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"shapeMaskTex"}
!26 = !{i32 6, !"air.buffer", !"air.buffer_size", i32 4, !"air.location_index", i32 1, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"uint", !"air.arg_name", !"invertMask"}
!27 = !{i32 7, !"air.buffer", !"air.buffer_size", i32 4, !"air.location_index", i32 2, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"float", !"air.arg_name", !"opacity"}
!28 = !{i32 8, !"air.sampler", !"air.location_index", i32 0, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"texSamp"}
!29 = !{i32 9, !"air.sampler", !"air.location_index", i32 1, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"maskSamp"}
!30 = !{!31, !31, i64 0}
!31 = !{!"omnipotent char", !32, i64 0}
!32 = !{!"Simple C++ TBAA"}
!33 = !{!34}
!34 = distinct !{!34, !35, !"air-alias-scope-arg(1)"}
!35 = distinct !{!35, !"air-alias-scopes(frag_sample_texture)"}
!36 = !{!37, !38, !39, !40}
!37 = distinct !{!37, !35, !"air-alias-scope-textures"}
!38 = distinct !{!38, !35, !"air-alias-scope-arg(6)"}
!39 = distinct !{!39, !35, !"air-alias-scope-arg(7)"}
!40 = distinct !{!40, !35, !"air-alias-scope-samplers"}
!41 = !{!37}
!42 = !{!34, !38, !39, !40}
!43 = !{!37, !40}
!44 = !{!34, !38, !39}
!45 = !{!46, !46, i64 0}
!46 = !{!"int", !31, i64 0}
!47 = !{!38}
!48 = !{!34, !37, !39, !40}
!49 = !{!50, !52, i64 88}
!50 = !{!"_ZTS10WarpParams", !51, i64 0, !31, i64 48, !31, i64 64, !31, i64 80, !52, i64 88, !52, i64 92, !31, i64 96, !31, i64 112, !31, i64 128}
!51 = !{!"_ZTSN5metal6matrixIfLi3ELi3EvEE", !31, i64 0}
!52 = !{!"float", !31, i64 0}
!53 = !{!50, !52, i64 92}
!54 = !{!52, !52, i64 0}
!55 = !{!39}
!56 = !{!34, !37, !38, !40}
