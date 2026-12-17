import OutLoudServices
import SwiftUI

/// The logo cropper (PROF-04, screens 37 and 37b). It opens with the whole image fitted in
/// the frame; dragging and pinching are optional, and everything works by tapping or with VoiceOver.
struct LogoCropView: View {
    @Environment(AppModel.self) private var app
    @Environment(\.dismiss) private var dismiss
    let image: CGImage
    @State var shape: LogoShape
    @State private var placement = LogoPlacement.fitted
    @State private var dragStart: LogoPlacement?
    @State private var pinchStart: LogoPlacement?
    @State private var saving = false
    @State private var failed = false

    init(image: CGImage, startsWide: Bool) {
        self.image = image
        _shape = State(initialValue: startsWide ? .wide : .square)
    }

    private var imageSize: CGSize { CGSize(width: image.width, height: image.height) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Drag and pinch to fit your logo in the frame.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 12)
                Spacer(minLength: 0)
                GeometryReader { proxy in
                    // Fits the height too: in landscape the height is the short side (ADAPT-05).
                    let width = min(proxy.size.width, 420, proxy.size.height * shape.aspect)
                    let frame = CGSize(width: width, height: width / shape.aspect)
                    cropFrame(frame)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxHeight: 420)
                Spacer(minLength: 0)
                HStack(spacing: 12) {
                    Picker("Shape", selection: $shape) {
                        Text("Square").tag(LogoShape.square)
                        Text("Wide").tag(LogoShape.wide)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("logo-shape")
                    Button("Fit") { placement = .fitted }
                        .buttonStyle(.bordered)
                        .disabled(placement == .fitted)
                        .accessibilityIdentifier("logo-fit")
                }
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Crop Logo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    // Not while Use is saving: closing would hide a failure and still save the logo.
                    Button("Cancel") { dismiss() }
                        .disabled(saving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Use") {
                        saving = true
                        Task {
                            if await app.saveLogo(image, shape: shape, placement: placement) {
                                dismiss()
                            } else {
                                failed = true
                            }
                            saving = false
                        }
                    }
                    .disabled(saving)
                    .accessibilityIdentifier("logo-use")
                }
            }
            .alert("The logo couldn't be saved", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Save your logo as a PNG or JPEG and choose it again. Your current logo was kept.")
            }
            .onChange(of: shape) { _, _ in placement = .fitted }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        // Dark for this screen only: a preferred scheme would stay on Settings after it closes.
        .environment(\.colorScheme, .dark)
    }

    private func cropFrame(_ frame: CGSize) -> some View {
        let rect = placement.imageRect(imageSize: imageSize, in: frame)
        // What the image does not cover prints as white paper. The image is an overlay so a
        // picture larger than the frame cannot move the frame's own layout.
        return Palette.paper
            .frame(width: frame.width, height: frame.height)
            .overlay(alignment: .topLeading) {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            }
            .clipped()
            .overlay(Rectangle().strokeBorder(Palette.accent, lineWidth: 2))
            .contentShape(.rect)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let start = dragStart ?? placement
                        dragStart = start
                        var next = placement
                        next.offset = CGSize(
                            width: start.offset.width + value.translation.width / frame.width,
                            height: start.offset.height + value.translation.height / frame.height)
                        placement = next.clamped(imageSize: imageSize, in: frame)
                    }
                    .onEnded { _ in dragStart = nil }
                    .simultaneously(
                        with: MagnifyGesture()
                            .onChanged { value in
                                let start = pinchStart ?? placement
                                pinchStart = start
                                var next = placement
                                next.zoom = start.zoom * value.magnification
                                placement = next.clamped(imageSize: imageSize, in: frame)
                            }
                            .onEnded { _ in pinchStart = nil })
            )
            .accessibilityElement()
            .accessibilityLabel("Your logo in the frame")
            .accessibilityValue(Text("Zoom \(Int((placement.zoom * 100).rounded())) percent"))
            .accessibilityAdjustableAction { direction in
                var next = placement
                next.zoom *= direction == .increment ? 1.1 : 1 / 1.1
                placement = next.clamped(imageSize: imageSize, in: frame)
            }
            .accessibilityAction(named: "Move left") { nudge(-0.05, 0, frame) }
            .accessibilityAction(named: "Move right") { nudge(0.05, 0, frame) }
            .accessibilityAction(named: "Move up") { nudge(0, -0.05, frame) }
            .accessibilityAction(named: "Move down") { nudge(0, 0.05, frame) }
            .accessibilityIdentifier("logo-frame")
    }

    private func nudge(_ x: CGFloat, _ y: CGFloat, _ frame: CGSize) {
        var next = placement
        next.offset.width += x
        next.offset.height += y
        placement = next.clamped(imageSize: imageSize, in: frame)
    }
}
