import AVFoundation
import SwiftUI

struct RemoteConnectionsSheet: View {
    @ObservedObject private var remote = RemoteSession.shared
    @Environment(\.dismiss) private var dismiss
    @State private var scanning = false
    @State private var manual = false
    @State private var unavailable = false
    @State private var invalidQR = false
    @State private var address = ""
    @State private var code = ""
    @State private var scanned = ""
    @State private var forgetTarget: RemoteMachine?

    var body: some View {
        NavigationStack {
            Form {
                Section("Pair a machine") {
                    Button("Scan QR Code", systemImage: "qrcode.viewfinder") {
                        Task { @MainActor in
                            invalidQR = false
                            let allowed = await AVCaptureDevice.requestAccess(for: .video)
                            unavailable = !allowed || AVCaptureDevice.default(for: .video) == nil
                            scanning = !unavailable
                        }
                    }
                    if invalidQR {
                        Text("Unrecognized code. Scan the QR code in the desktop Phones panel.")
                    }
                    if unavailable {
                        Text("Camera unavailable. Check Camera access in Settings or enter the pairing code.")
                    }
                    DisclosureGroup("Enter Pairing Code", isExpanded: $manual) {
                        TextField("Desktop address and port", text: $address)
                            .textInputAutocapitalization(.never).autocorrectionDisabled()
                        TextField("Six-digit code", text: $code).keyboardType(.numberPad)
                        Button("Check desktop identity") {
                            scanned = ""
                            remote.pair(address: address, code: code)
                            code = ""
                        }.disabled(address.isEmpty || code.count != 6 || !code.allSatisfy(\.isNumber))
                    }
                    Text(
                        "On the desktop, open Project → Phones and choose Pair a phone. Both devices need the same local network."
                    )
                    .font(.footnote).foregroundStyle(.secondary)
                }
                if remote.state == "connected", let machine = remote.selectedMachine {
                    Label("Connected to " + machine.name, systemImage: "checkmark.circle")
                }
                if let identity = remote.confirmation {
                    identitySection(identity.name, identity.address, identity.fingerprint)
                } else if let payload = RemoteQRPayload.parse(scanned) {
                    identitySection(payload.name, payload.address.normalized, payload.fingerprint)
                } else if !remote.message.isEmpty {
                    Section {
                        Text(remote.message)
                        if ["connecting", "pending"].contains(remote.state) {
                            Button("Cancel request") { remote.cancel() }
                        }
                    }
                }
                Section("Paired machines") {
                    if remote.machines.isEmpty { Text("No paired machines").foregroundStyle(.secondary) }
                    ForEach(remote.machines) { machine in
                        DisclosureGroup(machine.name) {
                            Text(machine.address).font(.callout.monospaced())
                            Text(remote.detail(for: machine))
                            Button("Forget machine", role: .destructive) { forgetTarget = machine }
                        }
                    }
                }
            }
            .navigationTitle("Remote Connections")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("Done") { dismiss() } }
            .confirmationDialog(
                "Forget this machine?",
                isPresented: Binding(get: { forgetTarget != nil }, set: { if !$0 { forgetTarget = nil } }),
                presenting: forgetTarget
            ) { machine in
                Button("Forget " + machine.name, role: .destructive) { remote.forget(machine.id) }
            }
            .fullScreenCover(isPresented: $scanning) {
                ZStack(alignment: .bottom) {
                    QRScannerView(
                        onPayload: { payload in
                            scanning = false
                            if RemoteQRPayload.parse(payload) == nil {
                                invalidQR = true
                            } else {
                                if remote.confirmation != nil { remote.cancel() }
                                scanned = payload
                            }
                        },
                        onDenied: {
                            unavailable = true
                            scanning = false
                        })
                    Button("Cancel") { scanning = false }.buttonStyle(.borderedProminent).padding()
                }
            }
        }
    }

    private func identitySection(_ name: String, _ address: String, _ fingerprint: String) -> some View {
        Section("Confirm desktop") {
            Text(name).font(.headline)
            Text(address)
            Text("Check that this fingerprint matches the desktop before connecting.")
            Text(fingerprint).font(.caption.monospaced()).textSelection(.enabled)
            Button("Connect to " + name) {
                if remote.confirmation != nil { remote.confirm() } else { remote.pair(qr: scanned) }
                scanned = ""
            }
            Button("Cancel", role: .cancel) {
                if remote.confirmation != nil { remote.cancel() }
                scanned = ""
            }
        }
    }
}

struct QRScannerView: UIViewRepresentable {
    let onPayload: (String) -> Void
    let onDenied: () -> Void

    func makeUIView(context: Context) -> ScannerUIView {
        let view = ScannerUIView()
        view.onPayload = onPayload
        view.onDenied = onDenied
        view.start()
        return view
    }

    func updateUIView(_ uiView: ScannerUIView, context: Context) {}

    static func dismantleUIView(_ uiView: ScannerUIView, coordinator: ()) {
        uiView.stop()
    }

    final class ScannerUIView: UIView, AVCaptureMetadataOutputObjectsDelegate {
        var onPayload: ((String) -> Void)?
        var onDenied: (() -> Void)?

        private let session = AVCaptureSession()
        private let queue = DispatchQueue(label: "apex.remote.scan")
        private var preview: AVCaptureVideoPreviewLayer?
        private var delivered = false

        override init(frame: CGRect) {
            super.init(frame: frame)
            backgroundColor = .black
            configure()
        }

        required init?(coder: NSCoder) { fatalError("not used") }

        private func configure() {
            guard let device = AVCaptureDevice.default(for: .video),
                let input = try? AVCaptureDeviceInput(device: device),
                session.canAddInput(input)
            else {
                DispatchQueue.main.async { [weak self] in self?.onDenied?() }
                return
            }
            session.addInput(input)
            let output = AVCaptureMetadataOutput()
            guard session.canAddOutput(output) else { return }
            session.addOutput(output)
            output.setMetadataObjectsDelegate(self, queue: .main)
            output.metadataObjectTypes = [.qr]

            let layer = AVCaptureVideoPreviewLayer(session: session)
            layer.videoGravity = .resizeAspectFill
            self.layer.addSublayer(layer)
            preview = layer
        }

        func start() {
            queue.async { [weak self] in
                guard let self, !self.session.isRunning else { return }
                self.session.startRunning()
            }
        }

        func stop() {
            queue.async { [weak self] in
                guard let self, self.session.isRunning else { return }
                self.session.stopRunning()
            }
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            preview?.frame = bounds
        }

        func metadataOutput(
            _ output: AVCaptureMetadataOutput,
            didOutput metadataObjects: [AVMetadataObject],
            from connection: AVCaptureConnection
        ) {
            guard !delivered,
                let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                let value = object.stringValue, !value.isEmpty
            else { return }
            delivered = true
            onPayload?(value)
        }
    }
}
