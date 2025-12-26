//
//  QR.swift
//  ExploreVision
//
//  Created by Loy Yee Ko on 2025-12-26.
//

import SwiftUI
import Vision
import VisionKit

struct CodeScannerLauncher: View {
	@State private var showSanner = false
	@State private var recognisedText: String? = nil

	@Binding var isPaid: Bool
	@Binding var scannedText: [String]

	var body: some View {
		Button("Scan") { showSanner.toggle() }
			.fullScreenCover(isPresented: $showSanner) {
				VKQR(onRecognise: { value in
					recognisedText = value
					if let text = recognisedText {
						print(scannedText)
						if !isPaid, scannedText.count >= 5 { scannedText.removeFirst() }
						if !scannedText.contains(text) { scannedText.append(text) }
					}
				})
			}
		//		Text("\(recognisedText, default: "")")
		ForEach(scannedText, id: \.self) {
			Text($0)
		}
	}
}

struct VKQR: UIViewControllerRepresentable {
	let onRecognise: (String) -> Void
	let scanner: CodeScanner

	init(onRecognise: @escaping (String) -> Void) {
		self.onRecognise = onRecognise
		self.scanner = CodeScanner(onRecognise: onRecognise)
	}

	func makeUIViewController(context: Context) -> UIViewController {
		do {
			try scanner.viewController.startScanning()
		} catch {
			print("Error: \(error)")
		}
		return scanner.viewController
	}

	func updateUIViewController(_ uiViewController: UIViewController, context: Context) {

	}
}

// MARK: Using VisionKit native wrapper
final class CodeScanner: DataScannerViewControllerDelegate {

	let onRecognise: (String) -> Void
	let viewController: DataScannerViewController
	/// Handle when the scanner becomes unavailable
	/// Before presenting an interface for scanning, confirm that the device supports scanning and that your app has access to the camera.
	var scannerAvailable: Bool {
		DataScannerViewController.isSupported && DataScannerViewController.isAvailable
	}

	init(onRecognise: @escaping (String) -> Void) {
		self.onRecognise = onRecognise
		viewController = DataScannerViewController(
			recognizedDataTypes: [.text(textContentType: .URL), .barcode(symbologies: [.qr])],
			qualityLevel: .fast,
			recognizesMultipleItems: false,
			isHighFrameRateTrackingEnabled: false,
			isHighlightingEnabled: true,
		)

		viewController.delegate = self
	}

	func dataScanner(_ dataScanner: DataScannerViewController, becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable) {
		print("Request for camera access again.")
	}

	func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
		for item in addedItems {
			//			print(type(of: item))
			switch item {
			case .barcode(let barcode):
				if let value = barcode.payloadStringValue {
					//					print("Barcode value: \(value)")
					onRecognise(value)
				}
			case .text(let text):
				//				print("Recognized text: \(text.transcript)")
				//				onRecognise(text.transcript)
				fallthrough
			default:
				break
			}
		}
	}

	func dataScanner(_ dataScanner: DataScannerViewController, didRemove removedItems: [RecognizedItem], allItems: [RecognizedItem]) {
		print("didRemove")
		//		dump(allItems)
	}

	func dataScanner(_ dataScanner: DataScannerViewController, didUpdate updatedItems: [RecognizedItem], allItems: [RecognizedItem]) {
		print("didUpdate")
		//		dump(allItems)
	}

	func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
		print("didTapOn")
		//		dump(item)
		dataScanner.stopScanning()
		dataScanner.dismiss(animated: true)
	}
}

#Preview {
	@Previewable @State var p = false
	@Previewable @State var s: [String] = []
	CodeScannerLauncher(isPaid: $p, scannedText: $s)
}
