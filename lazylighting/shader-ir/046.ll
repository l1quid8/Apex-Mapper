; ModuleID = 'air/046.bc'
source_filename = "pl_glitch_fragment"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64_v26-apple-ios17.0.0"

%struct.pl_Uniforms = type { <4 x float>, <4 x float>, <4 x float>, <4 x float> }

@__air_sampler_state = internal addrspace(2) constant i64 -9188470239253755319, align 8

; Function Attrs: convergent mustprogress nounwind
define <4 x float> @pl_glitch_fragment(<4 x float> %0, <2 x float> %1, ptr addrspace(1) readonly captures(none) %2, ptr addrspace(1) readonly captures(none) %3, ptr addrspace(1) readnone captures(none) %4, ptr addrspace(1) readnone captures(none) %5, ptr addrspace(1) %6, ptr addrspace(1) readnone captures(none) %7, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %8) local_unnamed_addr #0 {
  %10 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %2, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %11 = extractvalue { <4 x float>, i8 } %10, 0
  %12 = extractelement <4 x float> %11, i64 3
  %13 = fcmp fast olt float %12, 4.000000e-03
  br i1 %13, label %236, label %14

14:                                               ; preds = %9
  %15 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 0
  %16 = load <4 x float>, ptr addrspace(2) %15, align 16, !alias.scope !30, !noalias !33
  %17 = extractelement <4 x float> %16, i64 0
  %18 = extractelement <4 x float> %16, i64 1
  %19 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 1
  %20 = load <4 x float>, ptr addrspace(2) %19, align 16, !alias.scope !30, !noalias !33
  %21 = extractelement <4 x float> %20, i64 1
  %22 = extractelement <4 x float> %20, i64 2
  %23 = tail call fast float @air.fast_fmax.f32(float %22, float 5.000000e-03) #5
  %24 = extractelement <4 x float> %20, i64 3
  %25 = getelementptr inbounds %struct.pl_Uniforms, ptr addrspace(2) %8, i64 0, i32 2
  %26 = load <4 x float>, ptr addrspace(2) %25, align 16, !alias.scope !30, !noalias !33
  %27 = extractelement <4 x float> %26, i64 0
  %28 = extractelement <4 x float> %26, i64 1
  %29 = extractelement <4 x float> %26, i64 2
  %30 = fcmp fast ult float %18, 1.000000e+00
  br i1 %30, label %35, label %31

31:                                               ; preds = %14
  %32 = extractelement <2 x float> %1, i64 1
  %33 = fdiv fast float %32, %18
  %34 = insertelement <2 x float> %1, float %33, i64 1
  br label %39

35:                                               ; preds = %14
  %36 = extractelement <2 x float> %1, i64 0
  %37 = fmul fast float %18, %36
  %38 = insertelement <2 x float> %1, float %37, i64 0
  br label %39

39:                                               ; preds = %35, %31
  %40 = phi fast <2 x float> [ %34, %31 ], [ %38, %35 ]
  %41 = fmul fast float %17, 6.000000e+00
  %42 = tail call fast float @air.fast_floor.f32(float %41) #5
  %43 = fmul fast float %21, 8.000000e-01
  %44 = fsub fast float 1.000000e+00, %43
  %45 = fmul fast float %42, 2.160700e+02
  %46 = fadd fast float %45, 3.813000e+01
  %47 = tail call fast float @air.fast_sin.f32(float %46) #5
  %48 = fmul fast float %47, f0x472AEE8C
  %49 = tail call fast float @air.fast_fract.f32(float %48) #5
  %50 = fcmp fast oge float %49, %44
  %51 = tail call fast float @air.convert.f.f32.u.i1(i1 %50) #5
  %52 = fmul fast float %23, 3.000000e+00
  %53 = insertelement <2 x float> undef, float %52, i64 0
  %54 = insertelement <2 x float> %53, float %23, i64 1
  %55 = fdiv fast <2 x float> %40, %54
  %56 = tail call fast <2 x float> @air.fast_floor.v2f32(<2 x float> %55) #5
  %57 = fadd fast <2 x float> %56, splat (float 5.000000e-01)
  %58 = fmul fast <2 x float> %57, %54
  br i1 %30, label %63, label %59

59:                                               ; preds = %39
  %60 = extractelement <2 x float> %58, i64 1
  %61 = fmul fast float %60, %18
  %62 = insertelement <2 x float> %58, float %61, i64 1
  br label %67

63:                                               ; preds = %39
  %64 = extractelement <2 x float> %58, i64 0
  %65 = fdiv fast float %64, %18
  %66 = insertelement <2 x float> %58, float %65, i64 0
  br label %67

67:                                               ; preds = %63, %59
  %68 = phi fast <2 x float> [ %62, %59 ], [ %66, %63 ]
  %69 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %68, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %70 = extractvalue { <4 x float>, i8 } %69, 0
  %71 = extractelement <4 x float> %70, i64 3
  %72 = tail call fast float @air.mix.f32(float 1.000000e+00, float %71, float %29) #5
  %73 = fmul fast float %72, 5.000000e-01
  %74 = fsub fast float 6.500000e-01, %73
  %75 = extractelement <2 x float> %56, i64 1
  %76 = fmul fast float %75, f0x3F35C28F
  %77 = insertelement <2 x float> undef, float %76, i64 0
  %78 = insertelement <2 x float> %77, float %42, i64 1
  %79 = fmul fast <2 x float> %78, <float 1.233400e+02, float 4.562100e+02>
  %80 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %79, i32 0) #7
  %81 = fadd fast <2 x float> %80, splat (float 4.532000e+01)
  %82 = tail call fast float @air.dot.v2f32(<2 x float> %80, <2 x float> %81) #5
  %83 = insertelement <2 x float> poison, float %82, i64 0
  %84 = shufflevector <2 x float> %83, <2 x float> poison, <2 x i32> zeroinitializer
  %85 = fadd fast <2 x float> %84, %80
  %86 = extractelement <2 x float> %85, i64 0
  %87 = extractelement <2 x float> %85, i64 1
  %88 = fmul fast float %86, %87
  %89 = tail call fast float @air.fast_fract.f32(float %88) #5
  %90 = fcmp fast oge float %89, %74
  %91 = tail call fast float @air.convert.f.f32.u.i1(i1 %90) #5
  %92 = fmul fast float %91, %51
  %93 = insertelement <2 x float> poison, float %42, i64 0
  %94 = shufflevector <2 x float> %93, <2 x float> poison, <2 x i32> zeroinitializer
  %95 = fadd fast <2 x float> %56, %94
  %96 = fmul fast <2 x float> %95, <float 1.233400e+02, float 4.562100e+02>
  %97 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %96, i32 0) #7
  %98 = fadd fast <2 x float> %97, splat (float 4.532000e+01)
  %99 = tail call fast float @air.dot.v2f32(<2 x float> %97, <2 x float> %98) #5
  %100 = insertelement <2 x float> poison, float %99, i64 0
  %101 = shufflevector <2 x float> %100, <2 x float> poison, <2 x i32> zeroinitializer
  %102 = fadd fast <2 x float> %101, %97
  %103 = extractelement <2 x float> %102, i64 0
  %104 = extractelement <2 x float> %102, i64 1
  %105 = fmul fast float %103, %104
  %106 = tail call fast float @air.fast_fract.f32(float %105) #5
  %107 = fadd fast float %106, -5.000000e-01
  %108 = fmul fast float %27, 1.500000e-01
  %109 = fmul fast float %108, %92
  %110 = fmul fast float %109, %107
  %111 = insertelement <2 x float> <float poison, float 0.000000e+00>, float %110, i64 0
  br i1 %30, label %114, label %112

112:                                              ; preds = %67
  %113 = insertelement <2 x float> %111, float 0.000000e+00, i64 1
  br label %117

114:                                              ; preds = %67
  %115 = fdiv fast float %110, %18
  %116 = insertelement <2 x float> %111, float %115, i64 0
  br label %117

117:                                              ; preds = %114, %112
  %118 = phi fast <2 x float> [ %113, %112 ], [ %116, %114 ]
  %119 = fadd fast <2 x float> %118, %1
  %120 = fmul fast float %24, 1.200000e-02
  %121 = fadd fast float %92, 3.000000e-01
  %122 = fmul fast float %120, %121
  %123 = insertelement <2 x float> <float poison, float 0.000000e+00>, float %122, i64 0
  br i1 %30, label %126, label %124

124:                                              ; preds = %117
  %125 = insertelement <2 x float> %123, float 0.000000e+00, i64 1
  br label %129

126:                                              ; preds = %117
  %127 = fdiv fast float %122, %18
  %128 = insertelement <2 x float> %123, float %127, i64 0
  br label %129

129:                                              ; preds = %126, %124
  %130 = phi fast <2 x float> [ %125, %124 ], [ %128, %126 ]
  %131 = fadd fast <2 x float> %130, %119
  %132 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %131, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %133 = extractvalue { <4 x float>, i8 } %132, 0
  %134 = extractelement <4 x float> %133, i64 3
  %135 = fcmp fast ogt float %134, f0x3C23D70A
  br i1 %135, label %136, label %141

136:                                              ; preds = %129
  %137 = shufflevector <4 x float> %133, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %138 = shufflevector <4 x float> %133, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %139 = fdiv fast <3 x float> %137, %138
  %140 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %139, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  br label %141

141:                                              ; preds = %136, %129
  %142 = phi fast <3 x float> [ %140, %136 ], [ zeroinitializer, %129 ]
  %143 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %119, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %144 = extractvalue { <4 x float>, i8 } %143, 0
  %145 = extractelement <4 x float> %144, i64 3
  %146 = fcmp fast ogt float %145, f0x3C23D70A
  br i1 %146, label %147, label %152

147:                                              ; preds = %141
  %148 = shufflevector <4 x float> %144, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %149 = shufflevector <4 x float> %144, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %150 = fdiv fast <3 x float> %148, %149
  %151 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %150, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  br label %152

152:                                              ; preds = %147, %141
  %153 = phi fast <3 x float> [ %151, %147 ], [ zeroinitializer, %141 ]
  %154 = shufflevector <3 x float> %142, <3 x float> %153, <3 x i32> <i32 0, i32 4, i32 poison>
  %155 = fsub fast <2 x float> %119, %130
  %156 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %3, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %155, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %157 = extractvalue { <4 x float>, i8 } %156, 0
  %158 = extractelement <4 x float> %157, i64 3
  %159 = fcmp fast ogt float %158, f0x3C23D70A
  br i1 %159, label %160, label %165

160:                                              ; preds = %152
  %161 = shufflevector <4 x float> %157, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %162 = shufflevector <4 x float> %157, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %163 = fdiv fast <3 x float> %161, %162
  %164 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %163, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  br label %165

165:                                              ; preds = %160, %152
  %166 = phi fast <3 x float> [ %164, %160 ], [ zeroinitializer, %152 ]
  %167 = shufflevector <3 x float> %154, <3 x float> %166, <3 x i32> <i32 0, i32 1, i32 5>
  %168 = fmul fast <2 x float> %56, splat (float 1.300000e+00)
  %169 = fmul fast float %42, 2.100000e+00
  %170 = insertelement <2 x float> poison, float %169, i64 0
  %171 = shufflevector <2 x float> %170, <2 x float> poison, <2 x i32> zeroinitializer
  %172 = fadd fast <2 x float> %168, %171
  %173 = fmul fast <2 x float> %172, <float 1.233400e+02, float 4.562100e+02>
  %174 = tail call fast fastcc <2 x float> @___metal_fract_v2float(<2 x float> %173, i32 0) #7
  %175 = fadd fast <2 x float> %174, splat (float 4.532000e+01)
  %176 = tail call fast float @air.dot.v2f32(<2 x float> %174, <2 x float> %175) #5
  %177 = insertelement <2 x float> poison, float %176, i64 0
  %178 = shufflevector <2 x float> %177, <2 x float> poison, <2 x i32> zeroinitializer
  %179 = fadd fast <2 x float> %178, %174
  %180 = extractelement <2 x float> %179, i64 0
  %181 = extractelement <2 x float> %179, i64 1
  %182 = fmul fast float %180, %181
  %183 = tail call fast float @air.fast_fract.f32(float %182) #5
  %184 = fcmp fast ogt float %92, 5.000000e-01
  %185 = fcmp fast ogt float %183, 8.000000e-01
  %186 = select i1 %184, i1 %185, i1 false
  br i1 %186, label %187, label %189

187:                                              ; preds = %165
  %188 = fsub fast <3 x float> splat (float 1.000000e+00), %167
  br label %197

189:                                              ; preds = %165
  %190 = fcmp fast ogt float %183, 5.500000e-01
  %191 = select i1 %184, i1 %190, i1 false
  br i1 %191, label %192, label %197

192:                                              ; preds = %189
  %193 = fmul fast <3 x float> %167, splat (float 3.000000e+00)
  %194 = fadd fast <3 x float> %193, splat (float 5.000000e-01)
  %195 = tail call fast <3 x float> @air.fast_floor.v3f32(<3 x float> %194) #5
  %196 = fmul fast <3 x float> %195, splat (float f0x3EAAAAAB)
  br label %197

197:                                              ; preds = %192, %189, %187
  %198 = phi <3 x float> [ %188, %187 ], [ %196, %192 ], [ %167, %189 ]
  %199 = fmul fast float %28, 6.000000e-01
  %200 = extractelement <2 x float> %40, i64 1
  %201 = fmul fast float %200, 3.000000e+02
  %202 = tail call fast float @air.fast_fract.f32(float %201) #5
  %203 = fcmp fast oge float %202, 5.000000e-01
  %204 = tail call fast float @air.convert.f.f32.u.i1(i1 %203) #5
  %205 = fmul fast float %199, %204
  %206 = fsub fast float 1.000000e+00, %205
  %207 = insertelement <3 x float> poison, float %206, i64 0
  %208 = shufflevector <3 x float> %207, <3 x float> poison, <3 x i32> zeroinitializer
  %209 = fmul fast <3 x float> %208, %198
  %210 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %1, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #6
  %211 = extractvalue { <4 x float>, i8 } %210, 0
  %212 = extractelement <4 x float> %211, i64 3
  %213 = fmul fast float %51, 2.500000e-01
  %214 = fadd fast float %213, 1.500000e-01
  %215 = fmul fast float %214, %29
  %216 = fmul fast float %215, %212
  %217 = insertelement <3 x float> poison, float %216, i64 0
  %218 = shufflevector <3 x float> %217, <3 x float> poison, <3 x i32> zeroinitializer
  %219 = fmul fast <3 x float> %218, <float 2.000000e-01, float 1.000000e+00, float f0x3F666666>
  %220 = fadd fast <3 x float> %219, %209
  %221 = fmul fast <3 x float> %220, splat (float f0x3F733333)
  %222 = tail call fast <3 x float> @air.fast_clamp.v3f32(<3 x float> %221, <3 x float> zeroinitializer, <3 x float> splat (float 1.000000e+00)) #5
  %223 = tail call fast float @air.fast_clamp.f32(float %12, float 0.000000e+00, float 1.000000e+00) #5
  %224 = insertelement <3 x float> poison, float %223, i64 0
  %225 = shufflevector <3 x float> %224, <3 x float> poison, <3 x i32> zeroinitializer
  %226 = shufflevector <4 x float> %16, <4 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %227 = fmul fast <3 x float> %222, %226
  %228 = fmul fast <3 x float> %227, %225
  %229 = shufflevector <3 x float> %228, <3 x float> poison, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %230 = extractelement <3 x float> %228, i64 0
  %231 = extractelement <3 x float> %228, i64 1
  %232 = extractelement <3 x float> %228, i64 2
  %233 = tail call fast float @air.fast_fmax.f32(float %231, float %232) #5
  %234 = tail call fast float @air.fast_fmax.f32(float %230, float %233) #5
  %235 = insertelement <4 x float> %229, float %234, i64 3
  br label %236

236:                                              ; preds = %197, %9
  %237 = phi <4 x float> [ %235, %197 ], [ zeroinitializer, %9 ]
  ret <4 x float> %237
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_clamp.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_floor.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

define internal fastcc <2 x float> @___metal_fract_v2float(<2 x float> %0, i32 %1) unnamed_addr #3 {
  %3 = tail call fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1)
  ret <2 x float> %3
}

define internal fastcc <2 x float> @_ZN11_fract_implIDv2_fvE4implIJLi0ELi1EEEES0_S0_i17_integer_sequenceIiJXspT_EEE(<2 x float> %0, i32 %1) unnamed_addr #3 align 2 {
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
define internal fastcc float @_Z11_target_minff(float %0, float %1) unnamed_addr #4 {
  %3 = tail call float @air.fmin.f32(float %0, float %1) #8
  ret float %3
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.fmin.f32(float, float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z13_target_floorf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.floor.f32(float %0) #8
  ret float %2
}

; Function Attrs: nounwind willreturn memory(none)
declare float @air.floor.f32(float) local_unnamed_addr #5

; Function Attrs: nounwind memory(none)
define internal fastcc float @_Z18_target_fast_fractf(float %0) unnamed_addr #4 {
  %2 = tail call float @air.fast_fract.f32(float %0) #8
  ret float %2
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <2 x float> @air.fast_floor.v2f32(<2 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_floor.f32(float) local_unnamed_addr #1

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #3 = { "frame-pointer"="all" "min-legal-vector-width"="64" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #4 = { nounwind memory(none) "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent nounwind willreturn memory(argmem: read) }
attributes #7 = { nounwind }
attributes #8 = { nounwind memory(none) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7, !8}
!llvm.ident = !{!9}
!air.version = !{!10}
!air.language_version = !{!11}
!air.compile_options = !{!12, !13, !14}
!air.fragment = !{!15}
!air.sampler_states = !{!29}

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
!15 = !{ptr @pl_glitch_fragment, !16, !18}
!16 = !{!17}
!17 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4"}
!18 = !{!19, !20, !21, !22, !23, !24, !25, !26, !27}
!19 = !{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"position", !"air.arg_unused"}
!20 = !{i32 1, !"air.fragment_input", !"generated(2uvDv2_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!21 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"depthMap"}
!22 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"photo"}
!23 = !{i32 4, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"fieldMap", !"air.arg_unused"}
!24 = !{i32 5, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"infoMap", !"air.arg_unused"}
!25 = !{i32 6, !"air.texture", !"air.location_index", i32 4, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"flowMap"}
!26 = !{i32 7, !"air.texture", !"air.location_index", i32 5, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"cornerMap", !"air.arg_unused"}
!27 = !{i32 8, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !28, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"pl_Uniforms", !"air.arg_name", !"u"}
!28 = !{i32 0, i32 16, i32 0, !"float4", !"settings", i32 16, i32 16, i32 0, !"float4", !"controlsA", i32 32, i32 16, i32 0, !"float4", !"controlsB", i32 48, i32 16, i32 0, !"float4", !"field"}
!29 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!30 = !{!31}
!31 = distinct !{!31, !32, !"air-alias-scope-arg(8)"}
!32 = distinct !{!32, !"air-alias-scopes(pl_glitch_fragment)"}
!33 = !{!34}
!34 = distinct !{!34, !32, !"air-alias-scope-textures"}
