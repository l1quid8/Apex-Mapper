import SwiftUI
import ApexCore
import ApexMedia

/// Compact Play-mode inspector for visual slots: Source (shader/video), Crop, and split Pre/Post-Crop FX.
struct PlayInspectorView: View {
    enum SubTab: String, CaseIterable, Identifiable {
        case source = "Source"
        case crop = "Crop"
        case fx = "FX"

        var id: String { rawValue }
    }

    @ObservedObject var store: ProjectStore
    let onImportVideo: () -> Void

    @State private var activeTab: SubTab = .source

    var body: some View {
        VStack(spacing: 10) {
            slotAndTabBar

            if let slot = store.activeSlot {
                switch activeTab {
                case .source:
                    sourceSection(slot: slot)
                case .crop:
                    cropSection(slot: slot)
                case .fx:
                    fxSection(slot: slot)
                }
            }
        }
    }

    private var slotAndTabBar: some View {
        HStack(spacing: 8) {
            // Slot chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(Array(store.document.play.slots.enumerated()), id: \.element.slotID) { idx, slot in
                        let isSelected = idx == store.activeSlotIndex
                        Button {
                            store.selectSlot(at: idx)
                        } label: {
                            Text(slot.name.isEmpty ? "Slot \(idx + 1)" : slot.name)
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background(
                                    isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.07),
                                    in: Capsule()
                                )
                                .foregroundStyle(.white)
                        }
                    }

                    Button {
                        store.addSlot()
                    } label: {
                        Image(systemName: "plus")
                            .font(.caption2.weight(.bold))
                            .frame(width: 24, height: 24)
                            .background(Color.white.opacity(0.08), in: Circle())
                            .foregroundStyle(.cyan)
                    }
                    .accessibilityLabel("Add Visual Slot")
                }
            }

            // Compact Source / Crop / FX sub-tabs
            HStack(spacing: 4) {
                ForEach(SubTab.allCases) { tab in
                    let selected = activeTab == tab
                    Button {
                        activeTab = tab
                    } label: {
                        HStack(spacing: 3) {
                            Text(tab.rawValue)
                                .font(.caption2.weight(.semibold))
                            if tab == .fx, let count = store.activeSlot?.fxStack.count, count > 0 {
                                Text("\(count)")
                                    .font(.system(size: 10, weight: .bold).monospacedDigit())
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(selected ? Color.black.opacity(0.22) : Color.cyan.opacity(0.25), in: Capsule())
                            }
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(selected ? Color.cyan : Color.white.opacity(0.08), in: Capsule())
                        .foregroundStyle(selected ? Color.black : Color.white)
                    }
                }
            }
        }
        .padding(.horizontal, 14)
    }

    // MARK: - Source Tab

    private func sourceSection(slot: VisualSlot) -> some View {
        VStack(spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(StarterShaderID.allCases) { shader in
                        let isActive = slot.input.kind == .shader && slot.input.name == shader.rawValue
                        Button {
                            store.setActiveShader(shader)
                        } label: {
                            Text(shader.displayName)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(
                                    isActive ? Color.cyan : Color.white.opacity(0.08),
                                    in: Capsule()
                                )
                                .foregroundStyle(isActive ? Color.black : Color.white)
                        }
                    }

                    let isDemoVideo = slot.input.kind == .video && slot.input.name == MediaAssetStore.demoLoopName
                    Button {
                        store.loadDemoVideoForActiveSlot()
                    } label: {
                        Label("Demo Video", systemImage: "film.stack")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                isDemoVideo ? Color.cyan : Color.white.opacity(0.08),
                                in: Capsule()
                            )
                            .foregroundStyle(isDemoVideo ? Color.black : Color.white)
                    }

                    Button {
                        onImportVideo()
                    } label: {
                        Label("Import Video", systemImage: "folder.badge.plus")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Color.white.opacity(0.08), in: Capsule())
                            .foregroundStyle(.cyan)
                    }
                }
                .padding(.horizontal, 14)
            }

            if slot.input.kind == .video {
                HStack(spacing: 6) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.caption2)
                        .foregroundStyle(.cyan)
                    Text("Video: \(slot.input.name).\(slot.input.ext ?? "mp4")")
                        .font(.caption2.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer()
                }
                .padding(.horizontal, 14)
            }

            HStack(spacing: 12) {
                Text("Opacity")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Slider(
                    value: Binding(
                        get: { slot.opacity },
                        set: { store.setActiveSlotOpacity($0) }
                    ),
                    in: 0.0...1.0
                )
                .tint(.cyan)
                Text("\(Int((slot.opacity * 100).rounded()))%")
                    .font(.caption.monospacedDigit())
                    .frame(width: 38, alignment: .trailing)

                Button {
                    store.toggleActiveSlotBorderGlow()
                } label: {
                    Label("Glow", systemImage: "sparkles")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .tint(slot.borderGlowEnabled ? .cyan : .gray)
            }
            .padding(.horizontal, 14)
        }
    }

    // MARK: - Crop Tab

    private func cropSection(slot: VisualSlot) -> some View {
        let crop = slot.cropRect.clampedCrop()
        return VStack(spacing: 8) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(NormalizedRect.CropPreset.allCases) { preset in
                        let isMatch = abs(crop.x - preset.rect.x) < 0.01 &&
                            abs(crop.y - preset.rect.y) < 0.01 &&
                            abs(crop.w - preset.rect.w) < 0.01 &&
                            abs(crop.h - preset.rect.h) < 0.01
                        Button {
                            store.applyCropPreset(preset)
                        } label: {
                            Text(preset.rawValue)
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6)
                                .background(
                                    isMatch ? Color.cyan : Color.white.opacity(0.08),
                                    in: Capsule()
                                )
                                .foregroundStyle(isMatch ? Color.black : Color.white)
                        }
                    }
                }
                .padding(.horizontal, 14)
            }

            VStack(spacing: 4) {
                HStack(spacing: 12) {
                    cropSlider(label: "X", value: crop.x, range: 0.0...max(0.0, 1.0 - crop.w)) { newX in
                        store.setActiveSlotCrop(NormalizedRect(x: newX, y: crop.y, w: crop.w, h: crop.h))
                    }
                    cropSlider(label: "Y", value: crop.y, range: 0.0...max(0.0, 1.0 - crop.h)) { newY in
                        store.setActiveSlotCrop(NormalizedRect(x: crop.x, y: newY, w: crop.w, h: crop.h))
                    }
                }
                HStack(spacing: 12) {
                    cropSlider(label: "W", value: crop.w, range: 0.1...1.0) { newW in
                        store.setActiveSlotCrop(NormalizedRect(x: crop.x, y: crop.y, w: newW, h: crop.h))
                    }
                    cropSlider(label: "H", value: crop.h, range: 0.1...1.0) { newH in
                        store.setActiveSlotCrop(NormalizedRect(x: crop.x, y: crop.y, w: crop.w, h: newH))
                    }
                }
            }
            .padding(.horizontal, 14)
        }
    }

    private func cropSlider(
        label: String,
        value: Double,
        range: ClosedRange<Double>,
        onChange: @escaping (Double) -> Void
    ) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 14, alignment: .leading)
            if range.upperBound > range.lowerBound + 0.001 {
                Slider(
                    value: Binding(
                        get: { min(max(value, range.lowerBound), range.upperBound) },
                        set: { onChange($0) }
                    ),
                    in: range
                )
                .tint(.cyan)
            } else {
                Slider(value: .constant(range.lowerBound), in: 0...1)
                    .disabled(true)
                    .opacity(0.35)
            }
            Text("\(Int((value * 100).rounded()))%")
                .font(.caption2.monospacedDigit())
                .frame(width: 32, alignment: .trailing)
        }
    }

    // MARK: - Split Pre/Post-Crop FX Tab

    private func fxSection(slot: VisualSlot) -> some View {
        let split = min(max(slot.fxCropSplitIndex, 0), slot.fxStack.count)
        return VStack(spacing: 8) {
            // Quick-add FX strip
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(PostFXKind.allCases) { kind in
                        Button {
                            store.addFXToActiveSlot(kind, preCrop: false)
                        } label: {
                            Label(kind.displayName, systemImage: kind.symbolName)
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.08), in: Capsule())
                                .foregroundStyle(.white)
                        }
                    }
                }
                .padding(.horizontal, 14)
            }

            if slot.fxStack.isEmpty {
                Text("Tap an effect above to build a pre-crop or post-crop FX chain.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 4)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 6) {
                        ForEach(Array(slot.fxStack.enumerated()), id: \.offset) { idx, item in
                            let isPreCrop = idx < split
                            fxRow(index: idx, item: item, isPreCrop: isPreCrop)
                        }
                    }
                    .padding(.horizontal, 14)
                }
                .frame(maxHeight: 118)
            }
        }
    }

    private func fxRow(index: Int, item: FXItem, isPreCrop: Bool) -> some View {
        HStack(spacing: 8) {
            Button {
                store.toggleFXEnabled(at: index)
            } label: {
                Image(systemName: item.isEnabled ? "checkmark.circle.fill" : "circle")
                    .font(.caption)
                    .foregroundStyle(item.isEnabled ? .cyan : .secondary)
            }
            .accessibilityLabel(item.isEnabled ? "Disable effect" : "Enable effect")

            Text(item.postFXKind?.displayName ?? item.kind)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(item.isEnabled ? .white : .secondary)
                .frame(width: 66, alignment: .leading)
                .lineLimit(1)

            Button {
                store.moveFXAcrossCropBoundary(at: index)
            } label: {
                Text(isPreCrop ? "Pre-Crop" : "Post-Crop")
                    .font(.system(size: 10, weight: .semibold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(
                        isPreCrop ? Color.orange.opacity(0.22) : Color.cyan.opacity(0.22),
                        in: Capsule()
                    )
                    .foregroundStyle(isPreCrop ? .orange : .cyan)
            }
            .accessibilityLabel("Switch between Pre-Crop and Post-Crop")

            Slider(
                value: Binding(
                    get: { item.resolvedIntensity },
                    set: { store.setFXIntensity(at: index, intensity: $0) }
                ),
                in: 0.0...1.0
            )
            .tint(.cyan)
            .disabled(!item.isEnabled)

            Button {
                store.removeFX(at: index)
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Remove effect")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}
