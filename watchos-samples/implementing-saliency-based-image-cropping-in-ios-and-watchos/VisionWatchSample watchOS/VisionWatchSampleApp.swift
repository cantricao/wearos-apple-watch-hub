/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
The main entry point for the watchOS app.
*/

import SwiftUI

@main
struct VisionWatchSampleApp: App {
    @State private var animalStore = AnimalStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(animalStore)
        }
    }
}
