; ModuleID = 'air/154.bc'
source_filename = "sx_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.SimplexUniforms = type { float, <2 x float>, float, float, float, float, float, float, float, float, float, float, float, float, float, float, float }

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @sx_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(2) noundef readonly align 8 captures(none) dereferenceable(80) "air-buffer-no-alias" %2) local_unnamed_addr #0 {
  %4 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 1
  %5 = load <2 x float>, ptr addrspace(2) %4, align 8, !tbaa !23, !alias.scope !26
  %6 = tail call fast <2 x float> @air.fast_fmax.v2f32(<2 x float> %5, <2 x float> splat (float 1.000000e+00)) #4
  %7 = extractelement <2 x float> %1, i64 0
  %8 = extractelement <2 x float> %6, i64 0
  %9 = fmul fast float %8, %7
  %10 = insertelement <2 x float> undef, float %9, i64 0
  %11 = extractelement <2 x float> %1, i64 1
  %12 = extractelement <2 x float> %6, i64 1
  %13 = fmul fast float %12, %11
  %14 = insertelement <2 x float> %10, float %13, i64 1
  %15 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 2
  %16 = load float, ptr addrspace(2) %15, align 8, !tbaa !29, !alias.scope !26
  %17 = fneg fast float %16
  %18 = fmul fast float %12, %17
  %19 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %18, i64 1
  %20 = fadd fast <2 x float> %14, %19
  %21 = shufflevector <2 x float> %6, <2 x float> undef, <2 x i32> <i32 1, i32 1>
  %22 = fmul fast <2 x float> %20, splat (float 2.000000e+00)
  %23 = fdiv fast <2 x float> %22, %21
  %24 = fadd fast <2 x float> %23, splat (float -1.000000e+00)
  %25 = fmul fast <2 x float> %24, splat (float 5.000000e-01)
  %26 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 14
  %27 = load float, ptr addrspace(2) %26, align 8, !tbaa !32, !alias.scope !26
  %28 = insertelement <2 x float> <float poison, float 0.000000e+00>, float %27, i64 0
  %29 = fadd fast <2 x float> %25, %28
  %30 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 9
  %31 = load float, ptr addrspace(2) %30, align 4, !tbaa !33, !alias.scope !26
  %32 = tail call fast float @air.fast_fmax.f32(float f0x38D1B717, float %31) #4
  %33 = insertelement <2 x float> poison, float %32, i64 0
  %34 = shufflevector <2 x float> %33, <2 x float> poison, <2 x i32> zeroinitializer
  %35 = fmul fast <2 x float> %29, %34
  %36 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 13
  %37 = load float, ptr addrspace(2) %36, align 4, !tbaa !34, !alias.scope !26
  %38 = fcmp fast ult float %37, 5.000000e-01
  %39 = shufflevector <2 x float> %35, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %40 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 15
  %41 = load float, ptr addrspace(2) %40, align 4, !tbaa !35
  br i1 %38, label %267, label %42

42:                                               ; preds = %3
  %43 = fmul fast float %41, 3.000000e-01
  %44 = insertelement <3 x float> %39, float %43, i64 2
  %45 = fmul fast <3 x float> %44, splat (float 1.500000e+00)
  %46 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %45) #4
  %47 = fadd fast <3 x float> %46, splat (float 1.000000e+00)
  %48 = fmul fast <3 x float> %46, splat (float f0x3B62C4A7)
  %49 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %48) #4
  %50 = fmul fast <3 x float> %49, splat (float 2.890000e+02)
  %51 = fsub fast <3 x float> %46, %50
  %52 = fmul fast <3 x float> %47, splat (float f0x3B62C4A7)
  %53 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %52) #4
  %54 = fmul fast <3 x float> %53, splat (float 2.890000e+02)
  %55 = fsub fast <3 x float> %47, %54
  %56 = tail call fast fastcc <3 x float> @___metal_fract_v3float(<3 x float> %45, i32 0) #6
  %57 = fadd fast <3 x float> %56, splat (float -1.000000e+00)
  %58 = shufflevector <3 x float> %51, <3 x float> %55, <4 x i32> <i32 0, i32 3, i32 0, i32 3>
  %59 = shufflevector <3 x float> %51, <3 x float> poison, <4 x i32> <i32 1, i32 1, i32 poison, i32 poison>
  %60 = shufflevector <3 x float> %55, <3 x float> poison, <4 x i32> <i32 1, i32 1, i32 poison, i32 poison>
  %61 = shufflevector <4 x float> %59, <4 x float> %60, <4 x i32> <i32 0, i32 1, i32 4, i32 5>
  %62 = shufflevector <3 x float> %51, <3 x float> poison, <4 x i32> <i32 2, i32 2, i32 2, i32 2>
  %63 = shufflevector <3 x float> %55, <3 x float> poison, <4 x i32> <i32 2, i32 2, i32 2, i32 2>
  %64 = fmul fast <4 x float> %58, splat (float 3.400000e+01)
  %65 = fadd fast <4 x float> %64, splat (float 1.000000e+01)
  %66 = fmul fast <4 x float> %65, %58
  %67 = fmul fast <4 x float> %66, splat (float f0x3B62C4A7)
  %68 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %67) #4
  %69 = fmul fast <4 x float> %68, splat (float 2.890000e+02)
  %70 = fsub fast <4 x float> %66, %69
  %71 = fadd fast <4 x float> %70, %61
  %72 = fmul fast <4 x float> %71, splat (float 3.400000e+01)
  %73 = fadd fast <4 x float> %72, splat (float 1.000000e+01)
  %74 = fmul fast <4 x float> %73, %71
  %75 = fmul fast <4 x float> %74, splat (float f0x3B62C4A7)
  %76 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %75) #4
  %77 = fmul fast <4 x float> %76, splat (float 2.890000e+02)
  %78 = fsub fast <4 x float> %74, %77
  %79 = fadd fast <4 x float> %78, %62
  %80 = fmul fast <4 x float> %79, splat (float 3.400000e+01)
  %81 = fadd fast <4 x float> %80, splat (float 1.000000e+01)
  %82 = fmul fast <4 x float> %81, %79
  %83 = fmul fast <4 x float> %82, splat (float f0x3B62C4A7)
  %84 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %83) #4
  %85 = fmul fast <4 x float> %84, splat (float 2.890000e+02)
  %86 = fsub fast <4 x float> %82, %85
  %87 = fadd fast <4 x float> %78, %63
  %88 = fmul fast <4 x float> %87, splat (float 3.400000e+01)
  %89 = fadd fast <4 x float> %88, splat (float 1.000000e+01)
  %90 = fmul fast <4 x float> %89, %87
  %91 = fmul fast <4 x float> %90, splat (float f0x3B62C4A7)
  %92 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %91) #4
  %93 = fmul fast <4 x float> %92, splat (float 2.890000e+02)
  %94 = fsub fast <4 x float> %90, %93
  %95 = fmul fast <4 x float> %86, splat (float f0x3E124925)
  %96 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %95) #4
  %97 = fmul fast <4 x float> %96, splat (float f0x3E124925)
  %98 = tail call fast fastcc <4 x float> @___metal_fract_v4float(<4 x float> %97, i32 0) #6
  %99 = fadd fast <4 x float> %98, splat (float -5.000000e-01)
  %100 = tail call fast fastcc <4 x float> @___metal_fract_v4float(<4 x float> %95, i32 0) #6
  %101 = tail call fast <4 x float> @air.fast_fabs.v4f32(<4 x float> %100) #4
  %102 = tail call fast <4 x float> @air.fast_fabs.v4f32(<4 x float> %99) #4
  %103 = fadd fast <4 x float> %101, %102
  %104 = fsub fast <4 x float> splat (float 5.000000e-01), %103
  %105 = fcmp fast ole <4 x float> %104, zeroinitializer
  %106 = tail call fast <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1> %105) #4
  %107 = fcmp fast oge <4 x float> %100, zeroinitializer
  %108 = tail call fast <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1> %107) #4
  %109 = fadd fast <4 x float> %108, splat (float -5.000000e-01)
  %110 = fmul fast <4 x float> %109, %106
  %111 = fsub fast <4 x float> %100, %110
  %112 = fcmp fast oge <4 x float> %99, zeroinitializer
  %113 = tail call fast <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1> %112) #4
  %114 = fadd fast <4 x float> %113, splat (float -5.000000e-01)
  %115 = fmul fast <4 x float> %114, %106
  %116 = fsub fast <4 x float> %99, %115
  %117 = fmul fast <4 x float> %94, splat (float f0x3E124925)
  %118 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %117) #4
  %119 = fmul fast <4 x float> %118, splat (float f0x3E124925)
  %120 = tail call fast fastcc <4 x float> @___metal_fract_v4float(<4 x float> %119, i32 0) #6
  %121 = fadd fast <4 x float> %120, splat (float -5.000000e-01)
  %122 = tail call fast fastcc <4 x float> @___metal_fract_v4float(<4 x float> %117, i32 0) #6
  %123 = tail call fast <4 x float> @air.fast_fabs.v4f32(<4 x float> %122) #4
  %124 = tail call fast <4 x float> @air.fast_fabs.v4f32(<4 x float> %121) #4
  %125 = fadd fast <4 x float> %123, %124
  %126 = fsub fast <4 x float> splat (float 5.000000e-01), %125
  %127 = fcmp fast ole <4 x float> %126, zeroinitializer
  %128 = tail call fast <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1> %127) #4
  %129 = fcmp fast oge <4 x float> %122, zeroinitializer
  %130 = tail call fast <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1> %129) #4
  %131 = fadd fast <4 x float> %130, splat (float -5.000000e-01)
  %132 = fmul fast <4 x float> %131, %128
  %133 = fsub fast <4 x float> %122, %132
  %134 = fcmp fast oge <4 x float> %121, zeroinitializer
  %135 = tail call fast <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1> %134) #4
  %136 = fadd fast <4 x float> %135, splat (float -5.000000e-01)
  %137 = fmul fast <4 x float> %136, %128
  %138 = fsub fast <4 x float> %121, %137
  %139 = extractelement <4 x float> %111, i64 0
  %140 = insertelement <3 x float> undef, float %139, i64 0
  %141 = extractelement <4 x float> %116, i64 0
  %142 = insertelement <3 x float> %140, float %141, i64 1
  %143 = extractelement <4 x float> %104, i64 0
  %144 = insertelement <3 x float> %142, float %143, i64 2
  %145 = extractelement <4 x float> %111, i64 1
  %146 = insertelement <3 x float> undef, float %145, i64 0
  %147 = extractelement <4 x float> %116, i64 1
  %148 = insertelement <3 x float> %146, float %147, i64 1
  %149 = extractelement <4 x float> %104, i64 1
  %150 = insertelement <3 x float> %148, float %149, i64 2
  %151 = extractelement <4 x float> %111, i64 2
  %152 = insertelement <3 x float> undef, float %151, i64 0
  %153 = extractelement <4 x float> %116, i64 2
  %154 = insertelement <3 x float> %152, float %153, i64 1
  %155 = extractelement <4 x float> %104, i64 2
  %156 = insertelement <3 x float> %154, float %155, i64 2
  %157 = extractelement <4 x float> %111, i64 3
  %158 = insertelement <3 x float> undef, float %157, i64 0
  %159 = extractelement <4 x float> %116, i64 3
  %160 = insertelement <3 x float> %158, float %159, i64 1
  %161 = extractelement <4 x float> %104, i64 3
  %162 = insertelement <3 x float> %160, float %161, i64 2
  %163 = extractelement <4 x float> %133, i64 0
  %164 = insertelement <3 x float> undef, float %163, i64 0
  %165 = extractelement <4 x float> %138, i64 0
  %166 = insertelement <3 x float> %164, float %165, i64 1
  %167 = extractelement <4 x float> %126, i64 0
  %168 = insertelement <3 x float> %166, float %167, i64 2
  %169 = extractelement <4 x float> %133, i64 1
  %170 = insertelement <3 x float> undef, float %169, i64 0
  %171 = extractelement <4 x float> %138, i64 1
  %172 = insertelement <3 x float> %170, float %171, i64 1
  %173 = extractelement <4 x float> %126, i64 1
  %174 = insertelement <3 x float> %172, float %173, i64 2
  %175 = extractelement <4 x float> %133, i64 2
  %176 = insertelement <3 x float> undef, float %175, i64 0
  %177 = extractelement <4 x float> %138, i64 2
  %178 = insertelement <3 x float> %176, float %177, i64 1
  %179 = extractelement <4 x float> %126, i64 2
  %180 = insertelement <3 x float> %178, float %179, i64 2
  %181 = extractelement <4 x float> %133, i64 3
  %182 = insertelement <3 x float> undef, float %181, i64 0
  %183 = extractelement <4 x float> %138, i64 3
  %184 = insertelement <3 x float> %182, float %183, i64 1
  %185 = extractelement <4 x float> %126, i64 3
  %186 = insertelement <3 x float> %184, float %185, i64 2
  %187 = tail call fast float @air.dot.v3f32(<3 x float> %144, <3 x float> %144) #4
  %188 = insertelement <4 x float> undef, float %187, i64 0
  %189 = tail call fast float @air.dot.v3f32(<3 x float> %156, <3 x float> %156) #4
  %190 = insertelement <4 x float> %188, float %189, i64 1
  %191 = tail call fast float @air.dot.v3f32(<3 x float> %150, <3 x float> %150) #4
  %192 = insertelement <4 x float> %190, float %191, i64 2
  %193 = tail call fast float @air.dot.v3f32(<3 x float> %162, <3 x float> %162) #4
  %194 = insertelement <4 x float> %192, float %193, i64 3
  %195 = fmul fast <4 x float> %194, splat (float f0x3F5A8E5C)
  %196 = fsub fast <4 x float> splat (float f0x3FE57BE0), %195
  %197 = shufflevector <4 x float> %196, <4 x float> undef, <3 x i32> zeroinitializer
  %198 = fmul fast <3 x float> %197, %144
  %199 = shufflevector <4 x float> %196, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %200 = fmul fast <3 x float> %199, %156
  %201 = shufflevector <4 x float> %196, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %202 = fmul fast <3 x float> %201, %150
  %203 = shufflevector <4 x float> %196, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %204 = fmul fast <3 x float> %203, %162
  %205 = tail call fast float @air.dot.v3f32(<3 x float> %168, <3 x float> %168) #4
  %206 = insertelement <4 x float> undef, float %205, i64 0
  %207 = tail call fast float @air.dot.v3f32(<3 x float> %180, <3 x float> %180) #4
  %208 = insertelement <4 x float> %206, float %207, i64 1
  %209 = tail call fast float @air.dot.v3f32(<3 x float> %174, <3 x float> %174) #4
  %210 = insertelement <4 x float> %208, float %209, i64 2
  %211 = tail call fast float @air.dot.v3f32(<3 x float> %186, <3 x float> %186) #4
  %212 = insertelement <4 x float> %210, float %211, i64 3
  %213 = fmul fast <4 x float> %212, splat (float f0x3F5A8E5C)
  %214 = fsub fast <4 x float> splat (float f0x3FE57BE0), %213
  %215 = shufflevector <4 x float> %214, <4 x float> undef, <3 x i32> zeroinitializer
  %216 = fmul fast <3 x float> %215, %168
  %217 = shufflevector <4 x float> %214, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %218 = fmul fast <3 x float> %217, %180
  %219 = shufflevector <4 x float> %214, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %220 = fmul fast <3 x float> %219, %174
  %221 = shufflevector <4 x float> %214, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %222 = fmul fast <3 x float> %221, %186
  %223 = tail call fast float @air.dot.v3f32(<3 x float> %198, <3 x float> %56) #4
  %224 = shufflevector <3 x float> %56, <3 x float> poison, <2 x i32> <i32 1, i32 2>
  %225 = shufflevector <2 x float> %224, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %226 = shufflevector <3 x float> %57, <3 x float> %225, <3 x i32> <i32 0, i32 3, i32 4>
  %227 = tail call fast float @air.dot.v3f32(<3 x float> %202, <3 x float> %226) #4
  %228 = fadd reassoc nsz arcp contract afn <3 x float> %56, <float -0.000000e+00, float -1.000000e+00, float -0.000000e+00>
  %229 = tail call fast float @air.dot.v3f32(<3 x float> %200, <3 x float> %228) #4
  %230 = fadd fast <3 x float> %56, <float -1.000000e+00, float -1.000000e+00, float -0.000000e+00>
  %231 = tail call fast float @air.dot.v3f32(<3 x float> %204, <3 x float> %230) #4
  %232 = fadd fast <3 x float> %56, <float -0.000000e+00, float -0.000000e+00, float -1.000000e+00>
  %233 = tail call fast float @air.dot.v3f32(<3 x float> %216, <3 x float> %232) #4
  %234 = fadd reassoc nsz arcp contract afn <3 x float> %56, <float -1.000000e+00, float -0.000000e+00, float -1.000000e+00>
  %235 = tail call fast float @air.dot.v3f32(<3 x float> %220, <3 x float> %234) #4
  %236 = shufflevector <3 x float> %57, <3 x float> poison, <2 x i32> <i32 1, i32 2>
  %237 = shufflevector <2 x float> %236, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %238 = shufflevector <3 x float> %56, <3 x float> %237, <3 x i32> <i32 0, i32 3, i32 4>
  %239 = tail call fast float @air.dot.v3f32(<3 x float> %218, <3 x float> %238) #4
  %240 = tail call fast float @air.dot.v3f32(<3 x float> %222, <3 x float> %57) #4
  %241 = fmul fast <3 x float> %56, %56
  %242 = fmul fast <3 x float> %241, %56
  %243 = fmul fast <3 x float> %56, splat (float 6.000000e+00)
  %244 = fadd fast <3 x float> %243, splat (float -1.500000e+01)
  %245 = fmul fast <3 x float> %244, %56
  %246 = fadd fast <3 x float> %245, splat (float 1.000000e+01)
  %247 = fmul fast <3 x float> %242, %246
  %248 = insertelement <4 x float> undef, float %223, i64 0
  %249 = insertelement <4 x float> %248, float %227, i64 1
  %250 = insertelement <4 x float> %249, float %229, i64 2
  %251 = insertelement <4 x float> %250, float %231, i64 3
  %252 = insertelement <4 x float> undef, float %233, i64 0
  %253 = insertelement <4 x float> %252, float %235, i64 1
  %254 = insertelement <4 x float> %253, float %239, i64 2
  %255 = insertelement <4 x float> %254, float %240, i64 3
  %256 = shufflevector <3 x float> %247, <3 x float> undef, <4 x i32> <i32 2, i32 2, i32 2, i32 2>
  %257 = tail call fast <4 x float> @air.mix.v4f32(<4 x float> %251, <4 x float> %255, <4 x float> %256) #4
  %258 = shufflevector <4 x float> %257, <4 x float> poison, <2 x i32> <i32 0, i32 1>
  %259 = shufflevector <4 x float> %257, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %260 = shufflevector <3 x float> %247, <3 x float> undef, <2 x i32> <i32 1, i32 1>
  %261 = tail call fast <2 x float> @air.mix.v2f32(<2 x float> %258, <2 x float> %259, <2 x float> %260) #4
  %262 = extractelement <2 x float> %261, i64 0
  %263 = extractelement <2 x float> %261, i64 1
  %264 = extractelement <3 x float> %247, i64 0
  %265 = tail call fast float @air.mix.f32(float %262, float %263, float %264) #4
  %266 = fmul fast float %265, 2.200000e+00
  br label %430

267:                                              ; preds = %3
  %268 = insertelement <3 x float> %39, float %41, i64 2
  %269 = tail call fast float @air.dot.v3f32(<3 x float> %268, <3 x float> splat (float f0x3EAAAAAB)) #4
  %270 = insertelement <3 x float> poison, float %269, i64 0
  %271 = shufflevector <3 x float> %270, <3 x float> poison, <3 x i32> zeroinitializer
  %272 = fadd fast <3 x float> %271, %268
  %273 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %272) #4
  %274 = fsub fast <3 x float> %268, %273
  %275 = tail call fast float @air.dot.v3f32(<3 x float> %273, <3 x float> splat (float f0x3E2AAAAB)) #4
  %276 = insertelement <3 x float> poison, float %275, i64 0
  %277 = shufflevector <3 x float> %276, <3 x float> poison, <3 x i32> zeroinitializer
  %278 = fadd fast <3 x float> %277, %274
  %279 = shufflevector <3 x float> %278, <3 x float> poison, <3 x i32> <i32 1, i32 2, i32 0>
  %280 = fcmp fast oge <3 x float> %278, %279
  %281 = tail call fast <3 x float> @air.convert.f.v3f32.u.v3i1(<3 x i1> %280) #4
  %282 = fsub fast <3 x float> splat (float 1.000000e+00), %281
  %283 = shufflevector <3 x float> %282, <3 x float> poison, <3 x i32> <i32 2, i32 0, i32 1>
  %284 = tail call fast <3 x float> @air.fast_fmin.v3f32(<3 x float> %281, <3 x float> %283) #4
  %285 = shufflevector <3 x float> %284, <3 x float> poison, <4 x i32> <i32 0, i32 poison, i32 poison, i32 poison>
  %286 = shufflevector <3 x float> %284, <3 x float> poison, <4 x i32> <i32 poison, i32 1, i32 poison, i32 poison>
  %287 = shufflevector <3 x float> %284, <3 x float> poison, <4 x i32> <i32 poison, i32 poison, i32 2, i32 poison>
  %288 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %281, <3 x float> %283) #4
  %289 = shufflevector <3 x float> %288, <3 x float> poison, <4 x i32> <i32 0, i32 poison, i32 poison, i32 poison>
  %290 = shufflevector <3 x float> %288, <3 x float> poison, <4 x i32> <i32 poison, i32 1, i32 poison, i32 poison>
  %291 = shufflevector <3 x float> %288, <3 x float> poison, <4 x i32> <i32 poison, i32 poison, i32 2, i32 poison>
  %292 = fsub fast <3 x float> %278, %284
  %293 = fadd fast <3 x float> %292, splat (float f0x3E2AAAAB)
  %294 = fsub fast <3 x float> %278, %288
  %295 = fadd fast <3 x float> %294, splat (float f0x3EAAAAAB)
  %296 = fadd fast <3 x float> %278, splat (float -5.000000e-01)
  %297 = fmul fast <3 x float> %273, splat (float f0x3B62C4A7)
  %298 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %297) #4
  %299 = fmul fast <3 x float> %298, splat (float 2.890000e+02)
  %300 = fsub fast <3 x float> %273, %299
  %301 = shufflevector <3 x float> %300, <3 x float> undef, <4 x i32> <i32 2, i32 2, i32 2, i32 2>
  %302 = shufflevector <4 x float> <float 0.000000e+00, float poison, float poison, float 1.000000e+00>, <4 x float> %287, <4 x i32> <i32 0, i32 6, i32 poison, i32 3>
  %303 = shufflevector <4 x float> %302, <4 x float> %291, <4 x i32> <i32 0, i32 1, i32 6, i32 3>
  %304 = fadd fast <4 x float> %301, %303
  %305 = fmul fast <4 x float> %304, splat (float 3.400000e+01)
  %306 = fadd fast <4 x float> %305, splat (float 1.000000e+01)
  %307 = fmul fast <4 x float> %306, %304
  %308 = fmul fast <4 x float> %307, splat (float f0x3B62C4A7)
  %309 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %308) #4
  %310 = fmul fast <4 x float> %309, splat (float -2.890000e+02)
  %311 = shufflevector <3 x float> %300, <3 x float> undef, <4 x i32> <i32 1, i32 1, i32 1, i32 1>
  %312 = shufflevector <4 x float> <float 0.000000e+00, float poison, float poison, float 1.000000e+00>, <4 x float> %286, <4 x i32> <i32 0, i32 5, i32 poison, i32 3>
  %313 = shufflevector <4 x float> %312, <4 x float> %290, <4 x i32> <i32 0, i32 1, i32 5, i32 3>
  %314 = fadd fast <4 x float> %310, %313
  %315 = fadd fast <4 x float> %314, %311
  %316 = fadd fast <4 x float> %315, %307
  %317 = fmul fast <4 x float> %316, splat (float 3.400000e+01)
  %318 = fadd fast <4 x float> %317, splat (float 1.000000e+01)
  %319 = fmul fast <4 x float> %318, %316
  %320 = fmul fast <4 x float> %319, splat (float f0x3B62C4A7)
  %321 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %320) #4
  %322 = fmul fast <4 x float> %321, splat (float -2.890000e+02)
  %323 = shufflevector <3 x float> %300, <3 x float> undef, <4 x i32> zeroinitializer
  %324 = shufflevector <4 x float> <float 0.000000e+00, float poison, float poison, float 1.000000e+00>, <4 x float> %285, <4 x i32> <i32 0, i32 4, i32 poison, i32 3>
  %325 = shufflevector <4 x float> %324, <4 x float> %289, <4 x i32> <i32 0, i32 1, i32 4, i32 3>
  %326 = fadd fast <4 x float> %322, %325
  %327 = fadd fast <4 x float> %326, %323
  %328 = fadd fast <4 x float> %327, %319
  %329 = fmul fast <4 x float> %328, splat (float 3.400000e+01)
  %330 = fadd fast <4 x float> %329, splat (float 1.000000e+01)
  %331 = fmul fast <4 x float> %330, %328
  %332 = fmul fast <4 x float> %331, splat (float f0x3B62C4A7)
  %333 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %332) #4
  %334 = fmul fast <4 x float> %333, splat (float 2.890000e+02)
  %335 = fsub fast <4 x float> %331, %334
  %336 = fmul fast <4 x float> %335, splat (float f0x3CA72F06)
  %337 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %336) #4
  %338 = fmul fast <4 x float> %337, splat (float 4.900000e+01)
  %339 = fsub fast <4 x float> %335, %338
  %340 = fmul fast <4 x float> %339, splat (float f0x3E124925)
  %341 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %340) #4
  %342 = fmul fast <4 x float> %341, splat (float 7.000000e+00)
  %343 = fsub fast <4 x float> %339, %342
  %344 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %343) #4
  %345 = fmul fast <4 x float> %341, splat (float f0x3E924925)
  %346 = fadd fast <4 x float> %345, splat (float f0xBF6DB6DB)
  %347 = fmul fast <4 x float> %344, splat (float f0x3E924925)
  %348 = fadd fast <4 x float> %347, splat (float f0xBF6DB6DB)
  %349 = tail call fast <4 x float> @air.fast_fabs.v4f32(<4 x float> %346) #4
  %350 = tail call fast <4 x float> @air.fast_fabs.v4f32(<4 x float> %348) #4
  %351 = fadd fast <4 x float> %349, %350
  %352 = fsub fast <4 x float> splat (float 1.000000e+00), %351
  %353 = shufflevector <4 x float> %346, <4 x float> %348, <4 x i32> <i32 0, i32 1, i32 4, i32 5>
  %354 = shufflevector <4 x float> %346, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %355 = shufflevector <4 x float> %348, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %356 = shufflevector <2 x float> %354, <2 x float> %355, <4 x i32> <i32 0, i32 1, i32 2, i32 3>
  %357 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %353) #4
  %358 = fmul fast <4 x float> %357, splat (float 2.000000e+00)
  %359 = fadd fast <4 x float> %358, splat (float 1.000000e+00)
  %360 = tail call fast <4 x float> @air.fast_floor.v4f32(<4 x float> %356) #4
  %361 = fmul fast <4 x float> %360, splat (float 2.000000e+00)
  %362 = fadd fast <4 x float> %361, splat (float 1.000000e+00)
  %363 = fcmp fast ole <4 x float> %352, zeroinitializer
  %364 = tail call fast <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1> %363) #4
  %365 = fneg fast <4 x float> %364
  %366 = shufflevector <4 x float> %353, <4 x float> poison, <4 x i32> <i32 0, i32 2, i32 1, i32 3>
  %367 = shufflevector <4 x float> %359, <4 x float> poison, <4 x i32> <i32 0, i32 2, i32 1, i32 3>
  %368 = shufflevector <4 x float> %365, <4 x float> poison, <4 x i32> <i32 0, i32 0, i32 1, i32 1>
  %369 = fmul fast <4 x float> %367, %368
  %370 = fadd fast <4 x float> %369, %366
  %371 = shufflevector <2 x float> %354, <2 x float> %355, <4 x i32> <i32 0, i32 2, i32 1, i32 3>
  %372 = shufflevector <4 x float> %362, <4 x float> poison, <4 x i32> <i32 0, i32 2, i32 1, i32 3>
  %373 = shufflevector <4 x float> %365, <4 x float> poison, <4 x i32> <i32 2, i32 2, i32 3, i32 3>
  %374 = fmul fast <4 x float> %372, %373
  %375 = fadd fast <4 x float> %374, %371
  %376 = shufflevector <4 x float> %370, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %377 = extractelement <4 x float> %352, i64 0
  %378 = insertelement <3 x float> %376, float %377, i64 2
  %379 = shufflevector <4 x float> %370, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %380 = shufflevector <2 x float> %379, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %381 = extractelement <4 x float> %352, i64 1
  %382 = insertelement <3 x float> %380, float %381, i64 2
  %383 = shufflevector <4 x float> %375, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %384 = extractelement <4 x float> %352, i64 2
  %385 = insertelement <3 x float> %383, float %384, i64 2
  %386 = shufflevector <4 x float> %375, <4 x float> poison, <2 x i32> <i32 2, i32 3>
  %387 = shufflevector <2 x float> %386, <2 x float> poison, <3 x i32> <i32 0, i32 1, i32 poison>
  %388 = extractelement <4 x float> %352, i64 3
  %389 = insertelement <3 x float> %387, float %388, i64 2
  %390 = tail call fast float @air.dot.v3f32(<3 x float> %378, <3 x float> %378) #4
  %391 = insertelement <4 x float> undef, float %390, i64 0
  %392 = tail call fast float @air.dot.v3f32(<3 x float> %382, <3 x float> %382) #4
  %393 = insertelement <4 x float> %391, float %392, i64 1
  %394 = tail call fast float @air.dot.v3f32(<3 x float> %385, <3 x float> %385) #4
  %395 = insertelement <4 x float> %393, float %394, i64 2
  %396 = tail call fast float @air.dot.v3f32(<3 x float> %389, <3 x float> %389) #4
  %397 = insertelement <4 x float> %395, float %396, i64 3
  %398 = fmul fast <4 x float> %397, splat (float f0x3F5A8E5C)
  %399 = fsub fast <4 x float> splat (float f0x3FE57BE0), %398
  %400 = shufflevector <4 x float> %399, <4 x float> undef, <3 x i32> zeroinitializer
  %401 = fmul fast <3 x float> %400, %378
  %402 = shufflevector <4 x float> %399, <4 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %403 = fmul fast <3 x float> %402, %382
  %404 = shufflevector <4 x float> %399, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %405 = fmul fast <3 x float> %404, %385
  %406 = shufflevector <4 x float> %399, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %407 = fmul fast <3 x float> %406, %389
  %408 = tail call fast float @air.dot.v3f32(<3 x float> %278, <3 x float> %278) #4
  %409 = insertelement <4 x float> undef, float %408, i64 0
  %410 = tail call fast float @air.dot.v3f32(<3 x float> %293, <3 x float> %293) #4
  %411 = insertelement <4 x float> %409, float %410, i64 1
  %412 = tail call fast float @air.dot.v3f32(<3 x float> %295, <3 x float> %295) #4
  %413 = insertelement <4 x float> %411, float %412, i64 2
  %414 = tail call fast float @air.dot.v3f32(<3 x float> %296, <3 x float> %296) #4
  %415 = insertelement <4 x float> %413, float %414, i64 3
  %416 = fsub fast <4 x float> splat (float 5.000000e-01), %415
  %417 = tail call fast <4 x float> @air.fast_fmax.v4f32(<4 x float> %416, <4 x float> zeroinitializer) #4
  %418 = fmul fast <4 x float> %417, %417
  %419 = fmul fast <4 x float> %418, %418
  %420 = tail call fast float @air.dot.v3f32(<3 x float> %401, <3 x float> %278) #4
  %421 = insertelement <4 x float> undef, float %420, i64 0
  %422 = tail call fast float @air.dot.v3f32(<3 x float> %403, <3 x float> %293) #4
  %423 = insertelement <4 x float> %421, float %422, i64 1
  %424 = tail call fast float @air.dot.v3f32(<3 x float> %405, <3 x float> %295) #4
  %425 = insertelement <4 x float> %423, float %424, i64 2
  %426 = tail call fast float @air.dot.v3f32(<3 x float> %407, <3 x float> %296) #4
  %427 = insertelement <4 x float> %425, float %426, i64 3
  %428 = tail call fast float @air.dot.v4f32(<4 x float> %419, <4 x float> %427) #4
  %429 = fmul fast float %428, 1.050000e+02
  br label %430

430:                                              ; preds = %267, %42
  %431 = phi float [ %266, %42 ], [ %429, %267 ]
  %432 = fmul fast float %431, f0x3F333333
  %433 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 7
  %434 = load float, ptr addrspace(2) %433, align 4, !tbaa !36, !alias.scope !26
  %435 = tail call fast float @air.fast_fmax.f32(float 1.000000e+00, float %434) #4
  %436 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 16
  %437 = load float, ptr addrspace(2) %436, align 8, !tbaa !37, !alias.scope !26
  %438 = tail call fast float @air.fast_sin.f32(float %437) #4
  %439 = fadd fast float %435, -1.000000e+00
  %440 = fmul fast float %438, %439
  %441 = fadd fast float %440, %432
  %442 = fdiv fast float %441, %435
  %443 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 12
  %444 = load float, ptr addrspace(2) %443, align 8, !tbaa !38, !alias.scope !26
  %445 = tail call fast float @air.fast_clamp.f32(float %444, float 0.000000e+00, float 1.000000e+00) #4
  %446 = fmul fast float %437, 1.700000e-01
  %447 = extractelement <2 x float> %35, i64 0
  %448 = fmul fast float %447, 2.400000e-01
  %449 = extractelement <2 x float> %35, i64 1
  %450 = fmul fast float %449, -1.800000e-01
  %451 = fmul fast float %449, 2.100000e+00
  %452 = fmul fast float %437, 6.300000e-01
  %453 = fadd fast float %452, %451
  %454 = tail call fast float @air.fast_sin.f32(float %453) #4
  %455 = fmul fast float %454, 1.600000e-01
  %456 = fmul fast float %447, 1.700000e+00
  %457 = fmul fast float %437, 4.100000e-01
  %458 = fsub fast float %456, %457
  %459 = tail call fast float @air.fast_cos.f32(float %458) #4
  %460 = fmul fast float %459, 1.200000e-01
  %461 = fadd fast float %450, %448
  %462 = fadd fast float %461, %446
  %463 = fadd fast float %462, %455
  %464 = fadd fast float %463, %460
  %465 = fmul fast float %464, %445
  %466 = fadd fast float %465, %442
  %467 = tail call fast float @air.fast_fract.f32(float %466) #4
  %468 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 11
  %469 = load float, ptr addrspace(2) %468, align 4, !tbaa !39, !alias.scope !26
  %470 = tail call fast float @air.fast_clamp.f32(float %469, float 0.000000e+00, float 1.000000e+00) #4
  %471 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 10
  %472 = load float, ptr addrspace(2) %471, align 8, !tbaa !40, !alias.scope !26
  %473 = tail call fast float @air.fast_clamp.f32(float %472, float 0.000000e+00, float 1.000000e+00) #4
  %474 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 4
  %475 = load float, ptr addrspace(2) %474, align 8, !tbaa !41, !alias.scope !26
  %476 = fcmp fast ult float %475, 5.000000e-01
  %477 = fmul fast float %473, 5.000000e-01
  %478 = select i1 %476, float %473, float %477
  %479 = fcmp fast oeq float %478, 0.000000e+00
  br i1 %479, label %480, label %483

480:                                              ; preds = %430
  %481 = insertelement <3 x float> undef, float %470, i64 0
  %482 = shufflevector <3 x float> %481, <3 x float> poison, <3 x i32> zeroinitializer
  br label %588

483:                                              ; preds = %430
  %484 = fcmp fast olt float %470, 5.000000e-01
  br i1 %484, label %485, label %488

485:                                              ; preds = %483
  %486 = fadd fast float %478, 1.000000e+00
  %487 = fmul fast float %486, %470
  br label %492

488:                                              ; preds = %483
  %489 = fadd fast float %478, %470
  %490 = fmul fast float %478, %470
  %491 = fsub fast float %489, %490
  br label %492

492:                                              ; preds = %488, %485
  %493 = phi float [ %487, %485 ], [ %491, %488 ]
  %494 = fmul fast float %470, 2.000000e+00
  %495 = fsub fast float %494, %493
  %496 = fadd fast float %467, f0x3EAAAAAB
  %497 = fcmp fast olt float %496, 0.000000e+00
  br i1 %497, label %498, label %500

498:                                              ; preds = %492
  %499 = fadd fast float %467, f0x3FAAAAAB
  br label %504

500:                                              ; preds = %492
  %501 = fcmp fast ogt float %496, 1.000000e+00
  br i1 %501, label %502, label %504

502:                                              ; preds = %500
  %503 = fadd fast float %467, f0xBF2AAAAA
  br label %504

504:                                              ; preds = %502, %500, %498
  %505 = phi float [ %499, %498 ], [ %503, %502 ], [ %496, %500 ]
  %506 = fmul fast float %505, 6.000000e+00
  %507 = fcmp fast olt float %506, 1.000000e+00
  br i1 %507, label %508, label %512

508:                                              ; preds = %504
  %509 = fsub fast float %493, %495
  %510 = fmul fast float %506, %509
  %511 = fadd fast float %510, %495
  br label %524

512:                                              ; preds = %504
  %513 = fmul fast float %505, 2.000000e+00
  %514 = fcmp fast olt float %513, 1.000000e+00
  br i1 %514, label %524, label %515

515:                                              ; preds = %512
  %516 = fmul fast float %505, 3.000000e+00
  %517 = fcmp fast olt float %516, 2.000000e+00
  br i1 %517, label %518, label %524

518:                                              ; preds = %515
  %519 = fsub fast float %493, %495
  %520 = fmul fast float %519, 6.000000e+00
  %521 = fsub fast float f0x3F2AAAAB, %505
  %522 = fmul fast float %520, %521
  %523 = fadd fast float %522, %495
  br label %524

524:                                              ; preds = %518, %515, %512, %508
  %525 = phi float [ %511, %508 ], [ %523, %518 ], [ %493, %512 ], [ %495, %515 ]
  %526 = insertelement <3 x float> undef, float %525, i64 0
  %527 = fcmp fast olt float %467, 0.000000e+00
  br i1 %527, label %528, label %530

528:                                              ; preds = %524
  %529 = fadd fast float %467, 1.000000e+00
  br label %534

530:                                              ; preds = %524
  %531 = fcmp fast ogt float %467, 1.000000e+00
  br i1 %531, label %532, label %534

532:                                              ; preds = %530
  %533 = fadd fast float %467, -1.000000e+00
  br label %534

534:                                              ; preds = %532, %530, %528
  %535 = phi float [ %529, %528 ], [ %533, %532 ], [ %467, %530 ]
  %536 = fmul fast float %535, 6.000000e+00
  %537 = fcmp fast olt float %536, 1.000000e+00
  br i1 %537, label %538, label %542

538:                                              ; preds = %534
  %539 = fsub fast float %493, %495
  %540 = fmul fast float %536, %539
  %541 = fadd fast float %540, %495
  br label %554

542:                                              ; preds = %534
  %543 = fmul fast float %535, 2.000000e+00
  %544 = fcmp fast olt float %543, 1.000000e+00
  br i1 %544, label %554, label %545

545:                                              ; preds = %542
  %546 = fmul fast float %535, 3.000000e+00
  %547 = fcmp fast olt float %546, 2.000000e+00
  br i1 %547, label %548, label %554

548:                                              ; preds = %545
  %549 = fsub fast float %493, %495
  %550 = fmul fast float %549, 6.000000e+00
  %551 = fsub fast float f0x3F2AAAAB, %535
  %552 = fmul fast float %550, %551
  %553 = fadd fast float %552, %495
  br label %554

554:                                              ; preds = %548, %545, %542, %538
  %555 = phi float [ %541, %538 ], [ %553, %548 ], [ %493, %542 ], [ %495, %545 ]
  %556 = insertelement <3 x float> %526, float %555, i64 1
  %557 = fadd fast float %467, f0xBEAAAAAB
  %558 = fcmp fast olt float %557, 0.000000e+00
  br i1 %558, label %559, label %561

559:                                              ; preds = %554
  %560 = fadd fast float %467, f0x3F2AAAAA
  br label %565

561:                                              ; preds = %554
  %562 = fcmp fast ogt float %557, 1.000000e+00
  br i1 %562, label %563, label %565

563:                                              ; preds = %561
  %564 = fadd fast float %467, f0xBFAAAAAB
  br label %565

565:                                              ; preds = %563, %561, %559
  %566 = phi float [ %560, %559 ], [ %564, %563 ], [ %557, %561 ]
  %567 = fmul fast float %566, 6.000000e+00
  %568 = fcmp fast olt float %567, 1.000000e+00
  br i1 %568, label %569, label %573

569:                                              ; preds = %565
  %570 = fsub fast float %493, %495
  %571 = fmul fast float %567, %570
  %572 = fadd fast float %571, %495
  br label %585

573:                                              ; preds = %565
  %574 = fmul fast float %566, 2.000000e+00
  %575 = fcmp fast olt float %574, 1.000000e+00
  br i1 %575, label %585, label %576

576:                                              ; preds = %573
  %577 = fmul fast float %566, 3.000000e+00
  %578 = fcmp fast olt float %577, 2.000000e+00
  br i1 %578, label %579, label %585

579:                                              ; preds = %576
  %580 = fsub fast float %493, %495
  %581 = fmul fast float %580, 6.000000e+00
  %582 = fsub fast float f0x3F2AAAAB, %566
  %583 = fmul fast float %581, %582
  %584 = fadd fast float %583, %495
  br label %585

585:                                              ; preds = %579, %576, %573, %569
  %586 = phi float [ %572, %569 ], [ %584, %579 ], [ %493, %573 ], [ %495, %576 ]
  %587 = insertelement <3 x float> %556, float %586, i64 2
  br label %588

588:                                              ; preds = %585, %480
  %589 = phi <3 x float> [ %482, %480 ], [ %587, %585 ]
  %590 = getelementptr inbounds %struct.SimplexUniforms, ptr addrspace(2) %2, i64 0, i32 3
  %591 = load float, ptr addrspace(2) %590, align 4, !tbaa !42, !alias.scope !26
  %592 = fcmp fast ult float %591, 5.000000e-01
  %593 = fsub fast <3 x float> splat (float 1.000000e+00), %589
  %594 = select i1 %592, <3 x float> %589, <3 x float> %593
  %595 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %594, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #4
  %596 = shufflevector <3 x float> %595, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %597 = insertelement <4 x float> %596, float 1.000000e+00, i64 3
  ret <4 x float> %597
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_cos.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v4f32(<4 x float>, <4 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.fast_fmax.v4f32(<4 x float>, <4 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.convert.f.v4f32.u.v4i1(<4 x i1>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.fast_floor.v4f32(<4 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.fast_fabs.v4f32(<4 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_floor.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmin.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.convert.f.v3f32.u.v3i1(<3 x i1>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.mix.v2f32(<2 x float>, <2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.mix.v4f32(<4 x float>, <4 x float>, <4 x float>) local_unnamed_addr #1

define internal fastcc <4 x float> @___metal_fract_v4float(<4 x float> %0, i32 %1) unnamed_addr #2 {
  %3 = tail call fastcc <4 x float> @_ZN11_fract_implIDv4_fvE4implIJLi0ELi1ELi2ELi3EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<4 x float> %0, i32 %1)
  ret <4 x float> %3
}

define internal fastcc <4 x float> @_ZN11_fract_implIDv4_fvE4implIJLi0ELi1ELi2ELi3EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<4 x float> %0, i32 %1) unnamed_addr #2 align 2 {
  %3 = extractelement <4 x float> %0, i64 0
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
  %22 = extractelement <4 x float> %0, i64 1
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
  %40 = extractelement <4 x float> %0, i64 2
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
  %58 = extractelement <4 x float> %0, i64 3
  br i1 %4, label %59, label %61

59:                                               ; preds = %56
  %60 = tail call fastcc float @_Z18_target_fast_fractf(float %58)
  br label %74

61:                                               ; preds = %56
  %62 = bitcast float %58 to i32
  %63 = and i32 %62, 2147483647
  %64 = icmp eq i32 %63, 2139095040
  br i1 %64, label %65, label %68

65:                                               ; preds = %61
  %66 = and i32 %62, -2147483648
  %67 = bitcast i32 %66 to float
  br label %74

68:                                               ; preds = %61
  %69 = icmp ugt i32 %63, 2139095040
  br i1 %69, label %74, label %70

70:                                               ; preds = %68
  %71 = tail call fastcc float @_Z13_target_floorf(float %58)
  %72 = fsub float %58, %71
  %73 = tail call fastcc float @_Z11_target_minff(float %72, float f0x3F7FFFFF)
  br label %74

74:                                               ; preds = %70, %68, %65, %59
  %75 = phi float [ %60, %59 ], [ %67, %65 ], [ %73, %70 ], [ %58, %68 ]
  %76 = insertelement <4 x float> undef, float %21, i64 0
  %77 = insertelement <4 x float> %76, float %39, i64 1
  %78 = insertelement <4 x float> %77, float %57, i64 2
  %79 = insertelement <4 x float> %78, float %75, i64 3
  ret <4 x float> %79
}

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #3 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #7
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.floor.f32(float %0) #7
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #4

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #3 {
  %2 = tail call float @air.fast_fract.f32(float %0) #7
  ret float %2
}

define internal fastcc <3 x float> @___metal_fract_v3float(<3 x float> %0, i32 %1) unnamed_addr #5 {
  %3 = tail call fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1)
  ret <3 x float> %3
}

define internal fastcc <3 x float> @_ZN11_fract_implIDv3_fvE4implIJLi0ELi1ELi2EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<3 x float> %0, i32 %1) unnamed_addr #5 align 2 {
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

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_fmax.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { "frame-pointer"="all" "min-legal-vector-width"="128" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #3 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind willreturn memory(none) }
attributes #5 = { "frame-pointer"="all" "min-legal-vector-width"="96" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #6 = { nounwind }
attributes #7 = { nounwind memory(none) }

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
!15 = !{ptr @sx_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 80, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !22, !"air.arg_type_size", i32 80, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"SimplexUniforms", !"air.arg_name", !"u"}
!22 = !{i32 0, i32 4, i32 0, !"float", !"time", i32 8, i32 8, i32 0, !"float2", !"resolution", i32 16, i32 4, i32 0, !"float", !"scroll", i32 20, i32 4, i32 0, !"float", !"lightMode", i32 24, i32 4, i32 0, !"float", !"darkMode", i32 28, i32 4, i32 0, !"float", !"animSpeed", i32 32, i32 4, i32 0, !"float", !"zSpeed", i32 36, i32 4, i32 0, !"float", !"colorAmount", i32 40, i32 4, i32 0, !"float", !"colorSpeed", i32 44, i32 4, i32 0, !"float", !"scale", i32 48, i32 4, i32 0, !"float", !"saturation", i32 52, i32 4, i32 0, !"float", !"lightness", i32 56, i32 4, i32 0, !"float", !"rainbow", i32 60, i32 4, i32 0, !"float", !"usePerlin", i32 64, i32 4, i32 0, !"float", !"animPhase", i32 68, i32 4, i32 0, !"float", !"zPhase", i32 72, i32 4, i32 0, !"float", !"colorPhase"}
!23 = !{!24, !24, i64 0}
!24 = !{!"omnipotent char", !25, i64 0}
!25 = !{!"Simple C++ TBAA"}
!26 = !{!27}
!27 = distinct !{!27, !28, !"air-alias-scope-arg(2)"}
!28 = distinct !{!28, !"air-alias-scopes(sx_fragment)"}
!29 = !{!30, !31, i64 16}
!30 = !{!"_ZTS15SimplexUniforms", !31, i64 0, !24, i64 8, !31, i64 16, !31, i64 20, !31, i64 24, !31, i64 28, !31, i64 32, !31, i64 36, !31, i64 40, !31, i64 44, !31, i64 48, !31, i64 52, !31, i64 56, !31, i64 60, !31, i64 64, !31, i64 68, !31, i64 72}
!31 = !{!"float", !24, i64 0}
!32 = !{!30, !31, i64 64}
!33 = !{!30, !31, i64 44}
!34 = !{!30, !31, i64 60}
!35 = !{!30, !31, i64 68}
!36 = !{!30, !31, i64 36}
!37 = !{!30, !31, i64 72}
!38 = !{!30, !31, i64 56}
!39 = !{!30, !31, i64 52}
!40 = !{!30, !31, i64 48}
!41 = !{!30, !31, i64 24}
!42 = !{!30, !31, i64 20}
