//
//  WeWorkQRCodeClockIn.swift
//  weWork
//
//  Created by Charlotte  on 12/04/2026.
//

import SwiftUI
import AVFoundation

// :UIViewControllerRepresentable is a protocol that connects the SwiftUi and to the UIKit framework
struct WeWorkQRCodeClockIn: UIViewControllerRepresentable {
    @Binding var scannedCode: String? //stores the stored QR code after a successful scan. the question mark means that ut could also be nil.
    //  environment variable to close the QR scanner after a successful scan
    @Environment(\.dismiss) var dismiss // closes the QR scanner when done
    
    //Required methods for UIViewControllerRepresentable
    //  - Create the QRScannerViewController and set its delegate
    // A delegate is like a remote control for a function.
    // Instead of calling a function directly, you use a delegate that points to a function and can call it for you, 
    // in this case the didScanCode function in the Coordinator class.
    func makeUIViewController(context: Context) -> QRScannerViewController {
        let controller = QRScannerViewController()
        controller.delegate = context.coordinator
        return controller
    }
    
    //  - Update the view controller, it is a necessary method
    //  to have but we don't need to do anything here for our QR scanner
    func updateUIViewController(_ uiViewController: QRScannerViewController, context: Context) {}
    
    //  - Create the Coordinator which will handle the delegate callbacks from the QRScannerViewController
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    //  Coordinator class to handle delegate callbacks
    class Coordinator: NSObject, QRScannerDelegate {
        var parent: WeWorkQRCodeClockIn
        
        init(_ parent: WeWorkQRCodeClockIn) {
            self.parent = parent
        }
        //  This function is called when a QR code is successfully scanned
        func didScanCode(_ code: String) {
            parent.scannedCode = code
            parent.dismiss()
        }
    }
}

protocol QRScannerDelegate: AnyObject {
    func didScanCode(_ code: String)
}

// this class mamages the camera and QR code scanning functionality using AVFoundation   
class QRScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var captureSession: AVCaptureSession! //Coordinates the flow of data from camera input to QR detection outputs
    var previewLayer: AVCaptureVideoPreviewLayer! //Displays the camera input on the screen
    weak var delegate: QRScannerDelegate?
    
    //  - viewDidLoad sets up the camera and QR code scanning functionality
    override func viewDidLoad() {
        super.viewDidLoad()
        
        captureSession = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }
        
        if captureSession.canAddInput(videoInput) {
            captureSession.addInput(videoInput)
        } else {
            return
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if captureSession.canAddOutput(metadataOutput) {
            captureSession.addOutput(metadataOutput)
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            return
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession.startRunning()
        }
    }
    
    //  - viewWillDisappear stops the camera when the view is dismissed to save resources
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if captureSession.isRunning {
            captureSession.stopRunning()
        }
    }
    
    //  - metadataOutput is called when a QR code is detected
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            delegate?.didScanCode(stringValue)
        }
    }
}
