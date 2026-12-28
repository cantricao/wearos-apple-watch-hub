/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
The iOS detail view that displays an animal's full-width photo and information.
*/

import SwiftUI

/// Displays a full-width photo of the animal followed by its name, scientific name,
/// habitat, and multi-paragraph description. The original, uncropped image is used
/// on iOS where screen real estate is plentiful.
struct AnimalDetailView: View {
    let animal: Animal

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AsyncImage(url: Bundle.main.url(forResource: animal.imageName, withExtension: "jpeg")) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .accessibilityLabel(animal.photoAccessibilityLabel)
                    } else {
                        ImageLoadingPlaceholder(failed: phase.error != nil)
                            .frame(maxWidth: .infinity)
                            .frame(height: 300)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(animal.commonName)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text(animal.scientificName)
                        .font(.title3)
                        .italic()
                        .foregroundStyle(.secondary)

                    Label(animal.habitat, systemImage: "map")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.quaternary, in: Capsule())

                    Divider()

                    Text(animal.description)
                        .font(.body)
                        .lineSpacing(4)
                }
                .padding([.horizontal, .bottom])
            }
        }
        .navigationTitle(animal.commonName)
        .navigationBarTitleDisplayMode(.inline)
    }
}
