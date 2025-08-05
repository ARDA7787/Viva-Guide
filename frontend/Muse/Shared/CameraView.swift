import SwiftUI
import AVFoundation

struct CameraView: View {
    @StateObject private var cameraViewModel = CameraViewModel()
    @Binding var isPresented: Bool
    @State private var showSiteDetail = false
    
    var body: some View {
        ZStack {
            CameraPreview(session: cameraViewModel.session)
                .edgesIgnoringSafeArea(.all)

            VStack {
                Spacer()
                Button(action: {
                    cameraViewModel.capturePhoto()
                }) {
                    Image(systemName: "camera.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                }
                .padding(.bottom)
            }
            
            if let site = cameraViewModel.recognizedSite {
                NavigationLink(destination: SiteDetailView(site: site), isActive: $showSiteDetail) {
                    EmptyView()
                }
            }
        }
        .onAppear(perform: cameraViewModel.startSession)
        .onDisappear(perform: cameraViewModel.stopSession)
        .alert(item: $cameraViewModel.recognizedSite) { site in
            Alert(
                title: Text("Site Recognized!"),
                message: Text("We found a match: \(site.name)"),
                dismissButton: .default(Text("Show Details")) {
                    isPresented = false
                    showSiteDetail = true
                }
            )
        }
    }
}

class CameraViewModel: ObservableObject {
    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    @Published var capturedImage: UIImage?
    @Published var recognizedSite: Site?

    func startSession() {
        guard let device = AVCaptureDevice.default(for: .video) else { return }
        
        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) {
                session.addInput(input)
            }
            if session.canAddOutput(output) {
                session.addOutput(output)
            }
            
            DispatchQueue.global(qos: .background).async {
                self.session.startRunning()
            }
        } catch {
            print(error.localizedDescription)
        }
    }

    func stopSession() {
        if session.isRunning {
            session.stopRunning()
        }
    }

    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        output.capturePhoto(with: settings, delegate: self)
    }
    
    func recognizeImage(_ image: UIImage) {
        APIService.shared.recognizeImage(image) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let site):
                    self?.recognizedSite = site
                case .failure(let error):
                    print("Error recognizing image: \(error.localizedDescription)")
                }
            }
        }
    }
}

extension CameraViewModel: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(), let image = UIImage(data: imageData) else { return }
        DispatchQueue.main.async {
            // self.capturedImage = image // Keep this if you want to display the captured image
            self.recognizeImage(image)
        }
    }
}


struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: UIScreen.main.bounds)
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.frame = view.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
} 