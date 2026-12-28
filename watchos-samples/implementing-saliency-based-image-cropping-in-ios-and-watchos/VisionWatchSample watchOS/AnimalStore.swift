/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A shared store that holds saliency crop results for each animal,
 computed on demand and retained for the lifetime of the app session.
*/

import SwiftUI

/// Holds saliency crop results for each animal, computed on first request and
/// retained for the app session.
///
/// Inject into the environment once at the root and read from any view that
/// needs a crop.
@MainActor
@Observable final class AnimalStore {
    var crops: [String: ImageCrop] = [:]

    func crop(for animal: Animal) async {
        let key = animal.imageName
        guard crops[key] == nil else { return }
        if let result = await SaliencyImageProcessor.crop(imageName: animal.imageName) {
            crops[key] = result
        }
    }
}
