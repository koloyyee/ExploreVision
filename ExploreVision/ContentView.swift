//
//  ContentView.swift
//  ExploreVision
//
//  Created by Loy Yee Ko on 2025-12-14.
//

import SwiftUI
import SwiftData

struct ContentView: View {
	
	@State var isPaid = false
	@State var scannedText: [String] = []
	
	var body: some View {
		Text("Hello world")
		CodeScannerLauncher(isPaid: $isPaid, scannedText: $scannedText)
	}
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
