; ModuleID = 'air/150.bc'
source_filename = "amoeba_walk_frag"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.AmoebaUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x half> @amoeba_walk_frag(<4 x float> %0, <2 x float> %1, <2 x float> %2, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(72) "air-buffer-no-alias" %3) local_unnamed_addr #0 {
  %5 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 1
  %6 = load <2 x float>, ptr addrspace(2) %5, align 8, !tbaa !24, !alias.scope !27
  %7 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %6, <2 x float> splat (float 1.000000e+00)) #4
  %8 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 0
  %9 = load float, ptr addrspace(2) %8, align 8, !tbaa !30, !alias.scope !27
  %10 = fadd fast <2 x float> %2, splat (float 1.000000e+00)
  %11 = fmul fast <2 x float> %10, splat (float 5.000000e-01)
  %12 = extractelement <2 x float> %7, i64 0
  %13 = extractelement <2 x float> %7, i64 1
  %14 = extractelement <2 x float> %2, i64 0
  %15 = fmul fast float %12, %14
  %16 = fdiv fast float %15, %13
  %17 = insertelement <2 x float> %2, float %16, i64 0
  %18 = fdiv fast float 2.000000e+00, %13
  %19 = fmul fast <2 x float> %17, splat (float f0x3F36DB6E)
  %20 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 7
  %21 = load float, ptr addrspace(2) %20, align 4, !tbaa !33, !alias.scope !27
  %22 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 11
  %23 = load float, ptr addrspace(2) %22, align 4, !tbaa !34, !alias.scope !27
  %24 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 8
  %25 = load float, ptr addrspace(2) %24, align 8, !tbaa !35, !alias.scope !27
  %26 = tail call fast float @air.fast_clamp.f32(float %25, float 1.000000e+00, float 2.400000e+01) #4
  %27 = tail call i32 @air.convert.s.i32.f.f32(float %26) #4
  %28 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 9
  %29 = load float, ptr addrspace(2) %28, align 4, !tbaa !36, !alias.scope !27
  %30 = tail call fast float @air.fast_fmax.f32(float %29, float f0x38D1B717) #4
  %31 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 10
  %32 = load float, ptr addrspace(2) %31, align 8, !tbaa !37, !alias.scope !27
  %33 = tail call fast float @air.fast_fmax.f32(float %32, float f0x38D1B717) #4
  %34 = icmp sgt i32 %27, 0
  br i1 %34, label %35, label %68

35:                                               ; preds = %4
  %36 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 6
  %37 = load float, ptr addrspace(2) %36, align 8, !tbaa !38, !alias.scope !27
  %38 = fadd fast float %37, %9
  %39 = tail call fast float @air.fast_sqrt.f32(float 5.000000e-01) #4
  %40 = fmul fast float %38, %39
  br label %41

41:                                               ; preds = %41, %35
  %42 = phi float [ 1.000000e+06, %35 ], [ %65, %41 ]
  %43 = phi i32 [ 0, %35 ], [ %66, %41 ]
  %44 = tail call fast float @air.convert.f.f32.s.i32(i32 %43) #4
  %45 = fadd fast float %44, %9
  %46 = tail call fast float @air.fast_sin.f32(float %45) #4
  %47 = insertelement <2 x float> undef, float %46, i64 0
  %48 = fmul fast float %44, %44
  %49 = fadd fast float %48, %40
  %50 = tail call fast float @air.fast_sin.f32(float %49) #4
  %51 = insertelement <2 x float> %47, float %50, i64 1
  %52 = fsub fast <2 x float> %19, %51
  %53 = tail call fast float @air.dot.v2f32(<2 x float> %52, <2 x float> %52) #4
  %54 = tail call fast float @air.fast_sqrt.f32(float %53) #4
  %55 = fsub fast float %54, %30
  %56 = fsub fast float %55, %42
  %57 = fmul fast float %56, 5.000000e-01
  %58 = fdiv fast float %57, %33
  %59 = fadd fast float %58, 5.000000e-01
  %60 = tail call fast float @air.fast_clamp.f32(float %59, float 0.000000e+00, float 1.000000e+00) #4
  %61 = tail call fast float @air.mix.f32(float %55, float %42, float %60) #4
  %62 = fmul fast float %60, %33
  %63 = fsub fast float 1.000000e+00, %60
  %64 = fmul fast float %62, %63
  %65 = fsub fast float %61, %64
  %66 = add nuw nsw i32 %43, 1
  %67 = icmp eq i32 %66, %27
  br i1 %67, label %68, label %41, !llvm.loop !39

68:                                               ; preds = %41, %4
  %69 = phi float [ 1.000000e+06, %4 ], [ %65, %41 ]
  %70 = tail call fast float @air.fast_fmax.f32(float %21, float f0x38D1B717) #4
  %71 = insertelement <2 x float> poison, float %70, i64 0
  %72 = shufflevector <2 x float> %71, <2 x float> poison, <2 x i32> zeroinitializer
  %73 = fmul fast <2 x float> %72, splat (float 5.000000e-01)
  %74 = fadd fast <2 x float> %73, %19
  %75 = fdiv fast <2 x float> %74, %72
  %76 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %75) #4
  %77 = fmul fast <2 x float> %72, %76
  %78 = fsub fast <2 x float> %19, %77
  %79 = tail call fast float @air.dot.v2f32(<2 x float> %78, <2 x float> %78) #4
  %80 = tail call fast float @air.fast_sqrt.f32(float %79) #4
  %81 = tail call fast float @air.fast_fmax.f32(float %23, float 0.000000e+00) #4
  %82 = fsub fast float %80, %81
  %83 = tail call fast float @air.fast_fmin.f32(float 1.000000e+06, float %82) #4
  %84 = fsub fast float %69, %83
  %85 = fmul fast float %84, 5.000000e-01
  %86 = fdiv fast float %85, %33
  %87 = fadd fast float %86, 5.000000e-01
  %88 = tail call fast float @air.fast_clamp.f32(float %87, float 0.000000e+00, float 1.000000e+00) #4
  %89 = tail call fast float @air.mix.f32(float %69, float %83, float %88) #4
  %90 = fmul fast float %88, %33
  %91 = fsub fast float 1.000000e+00, %88
  %92 = fmul fast float %90, %91
  %93 = fsub fast float %89, %92
  %94 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 12
  %95 = load float, ptr addrspace(2) %94, align 8, !tbaa !41, !alias.scope !27
  %96 = tail call fast float @air.fast_clamp.f32(float %95, float 0.000000e+00, float 1.000000e+00) #4
  %97 = insertelement <3 x float> poison, float %96, i64 0
  %98 = shufflevector <3 x float> %97, <3 x float> poison, <3 x i32> zeroinitializer
  %99 = fmul fast float %93, -1.400000e+00
  %100 = fadd fast float %99, %18
  %101 = fmul fast float %18, 2.000000e+00
  %102 = fdiv fast float %100, %101
  %103 = tail call fast float @air.fast_clamp.f32(float %102, float 0.000000e+00, float 1.000000e+00) #4
  %104 = fmul fast float %103, %103
  %105 = fmul fast float %103, 2.000000e+00
  %106 = fsub fast float 3.000000e+00, %105
  %107 = fmul fast float %104, %106
  %108 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 2
  %109 = load float, ptr addrspace(2) %108, align 8, !tbaa !42, !alias.scope !27
  %110 = tail call fast float @air.fast_fract.f32(float %109) #4
  %111 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 3
  %112 = load float, ptr addrspace(2) %111, align 4, !tbaa !43, !alias.scope !27
  %113 = tail call fast float @air.fast_clamp.f32(float %112, float 0.000000e+00, float 2.000000e+00) #4
  %114 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 4
  %115 = load float, ptr addrspace(2) %114, align 8, !tbaa !44, !alias.scope !27
  %116 = tail call fast float @air.fast_clamp.f32(float %115, float 0.000000e+00, float 2.000000e+00) #4
  %117 = insertelement <3 x float> undef, float %110, i64 0
  %118 = shufflevector <3 x float> %117, <3 x float> poison, <3 x i32> zeroinitializer
  %119 = fadd fast <3 x float> %118, <float 1.000000e+00, float f0x3F2AAAAB, float f0x3EAAAAAB>
  %120 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %119, i32 0) #5
  %121 = fmul fast <3 x float> %120, splat (float 6.000000e+00)
  %122 = fadd fast <3 x float> %121, splat (float -3.000000e+00)
  %123 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %122) #4
  %124 = insertelement <3 x float> undef, float %116, i64 0
  %125 = shufflevector <3 x float> %124, <3 x float> poison, <3 x i32> zeroinitializer
  %126 = fadd fast <3 x float> %123, splat (float -1.000000e+00)
  %127 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %126, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %128 = insertelement <3 x float> undef, float %113, i64 0
  %129 = shufflevector <3 x float> %128, <3 x float> poison, <3 x i32> zeroinitializer
  %130 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 1.000000e+00), <3 x float> %127, <3 x float> %129) #4
  %131 = fmul fast <3 x float> %130, %125
  %132 = insertelement <3 x float> poison, float %107, i64 0
  %133 = shufflevector <3 x float> %132, <3 x float> poison, <3 x i32> zeroinitializer
  %134 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %98, <3 x float> %131, <3 x float> %133) #4
  %135 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 13
  %136 = load float, ptr addrspace(2) %135, align 4, !tbaa !45, !alias.scope !27
  %137 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %134, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %138 = tail call fast <3 x float> @air.fast_pow.v3f32(<3 x float> %137, <3 x float> splat (float f0x3EE8BA2E)) #4
  %139 = fmul fast <3 x float> %138, splat (float 2.000000e+00)
  %140 = fsub fast <3 x float> splat (float 3.000000e+00), %139
  %141 = fmul fast <3 x float> %138, splat (float 4.000000e-01)
  %142 = fmul fast <3 x float> %141, %140
  %143 = fadd fast <3 x float> %142, splat (float 6.000000e-01)
  %144 = fmul fast <3 x float> %143, %138
  %145 = tail call fast float @air.dot.v3f32(<3 x float> %144, <3 x float> splat (float 3.300000e-01)) #4
  %146 = insertelement <3 x float> poison, float %145, i64 0
  %147 = shufflevector <3 x float> %146, <3 x float> poison, <3 x i32> zeroinitializer
  %148 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %144, <3 x float> %147, <3 x float> splat (float -4.000000e-01)) #4
  %149 = extractelement <2 x float> %11, i64 0
  %150 = fmul fast float %149, 1.900000e+01
  %151 = extractelement <2 x float> %11, i64 1
  %152 = fmul fast float %150, %151
  %153 = fsub fast float 1.000000e+00, %149
  %154 = fmul fast float %152, %153
  %155 = fsub fast float 1.000000e+00, %151
  %156 = fmul fast float %154, %155
  %157 = tail call fast float @air.fast_pow.f32(float %156, float f0x3F333333) #4
  %158 = fmul fast float %157, 5.000000e-01
  %159 = fadd fast float %158, 5.000000e-01
  %160 = tail call fast float @air.fast_clamp.f32(float %136, float 0.000000e+00, float 1.000000e+00) #4
  %161 = tail call fast float @air.mix.f32(float 1.000000e+00, float %159, float %160) #4
  %162 = insertelement <3 x float> poison, float %161, i64 0
  %163 = shufflevector <3 x float> %162, <3 x float> poison, <3 x i32> zeroinitializer
  %164 = fmul fast <3 x float> %163, %148
  %165 = getelementptr inbounds %struct.AmoebaUniforms, ptr addrspace(2) %3, i64 0, i32 14
  %166 = load float, ptr addrspace(2) %165, align 8, !tbaa !46, !alias.scope !27
  %167 = tail call fast float @air.fast_clamp.f32(float %166, float 0.000000e+00, float 1.000000e+00) #4
  %168 = fcmp fast ogt float %167, 0.000000e+00
  br i1 %168, label %169, label %180

169:                                              ; preds = %68
  %170 = fmul fast float %18, 6.000000e+00
  %171 = tail call fast float @air.mix.f32(float %18, float %170, float %167) #4
  %172 = fadd fast float %171, %99
  %173 = fmul fast float %171, 2.000000e+00
  %174 = fdiv fast float %172, %173
  %175 = tail call fast float @air.fast_clamp.f32(float %174, float 0.000000e+00, float 1.000000e+00) #4
  %176 = fmul fast float %175, %175
  %177 = fmul fast float %175, 2.000000e+00
  %178 = fsub fast float 3.000000e+00, %177
  %179 = fmul fast float %176, %178
  br label %180

180:                                              ; preds = %169, %68
  %181 = phi float [ %179, %169 ], [ %107, %68 ]
  %182 = tail call fast float @air.fast_clamp.f32(float %181, float 0.000000e+00, float 1.000000e+00) #4
  %183 = fcmp fast olt float %182, 5.000000e-05
  br i1 %183, label %189, label %184

184:                                              ; preds = %180
  %185 = fptrunc float %182 to half
  %186 = tail call fast <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float> %164) #4
  %187 = shufflevector <3 x half> %186, <3 x half> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %188 = insertelement <4 x half> %187, half %185, i64 3
  br label %189

189:                                              ; preds = %184, %180
  %190 = phi <4 x half> [ %188, %184 ], [ zeroinitializer, %180 ]
  ret <4 x half> %190
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x half> @air.convert.f.v3f16.f.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_pow.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_pow.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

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
  %3 = tail call float @air.fmin.f32(float %0, float %1) #6
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #6
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #6
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.s.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { nounwind }
attributes #6 = { nounwind memory(none) }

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
!15 = !{ptr @amoeba_walk_frag, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!18 = !{!19, !20, !21, !22}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv", !"air.arg_unused"}
!21 = !{i32 2, !"air.fragment_input", !"generated(3ndcDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"ndc"}
!22 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 72, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 72, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"AmoebaUniforms", !"air.arg_name", !"u"}
!23 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"hue", i32 20, i32 4, i32 0, !"float", !"saturation", i32 24, i32 4, i32 0, !"float", !"value", i32 28, i32 4, i32 0, !"float", !"speed", i32 32, i32 4, i32 0, !"float", !"wobble", i32 36, i32 4, i32 0, !"float", !"density", i32 40, i32 4, i32 0, !"float", !"blobCount", i32 44, i32 4, i32 0, !"float", !"blobRadius", i32 48, i32 4, i32 0, !"float", !"smoothK", i32 52, i32 4, i32 0, !"float", !"dotRadius", i32 56, i32 4, i32 0, !"float", !"bgLevel", i32 60, i32 4, i32 0, !"float", !"vignette", i32 64, i32 4, i32 0, !"float", !"alphaSoftness"}
!24 = !{!25, !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C++ TBAA"}
!27 = !{!28}
!28 = distinct !{!28, !29, !"air-alias-scope-arg(3)"}
!29 = distinct !{!29, !"air-alias-scopes(amoeba_walk_frag)"}
!30 = !{!31, !32, i64 0}
!31 = !{!"_ZTS14AmoebaUniforms", !32, i64 0, !25, i64 8, !32, i64 16, !32, i64 20, !32, i64 24, !32, i64 28, !32, i64 32, !32, i64 36, !32, i64 40, !32, i64 44, !32, i64 48, !32, i64 52, !32, i64 56, !32, i64 60, !32, i64 64}
!32 = !{!"float", !25, i64 0}
!33 = !{!31, !32, i64 36}
!34 = !{!31, !32, i64 52}
!35 = !{!31, !32, i64 40}
!36 = !{!31, !32, i64 44}
!37 = !{!31, !32, i64 48}
!38 = !{!31, !32, i64 32}
!39 = distinct !{!39, !40}
!40 = !{!"llvm.loop.mustprogress"}
!41 = !{!31, !32, i64 56}
!42 = !{!31, !32, i64 16}
!43 = !{!31, !32, i64 20}
!44 = !{!31, !32, i64 24}
!45 = !{!31, !32, i64 60}
!46 = !{!31, !32, i64 64}
