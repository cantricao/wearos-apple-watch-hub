/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
The watchOS detail view that displays a saliency-cropped animal photo and information.
*/

import SwiftUI

/// Displays an animal's photo — cropped to its salient subject via Vision — followed by
/// its name, scientific name, habitat, and description.
///
/// Saliency analysis runs asynchronously when the view appears. A placeholder is shown
/// until the cropped image is ready.
struct AnimalDetailView: View {
    let animal: Animal
    @Environment(AnimalStore.self) private var store

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                CroppedImageView(
                    imageName: animal.imageName,
                    crop: store.crops[animal.imageName]
                )
                VStack(alignment: .leading, spacing: 8) {
                    Text(animal.commonName).font(.headline)
                    Text(animal.scientificName).font(.caption).italic()
                    Text(animal.habitat)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(animal.description).font(.caption2)
                }
                .scenePadding(.horizontal)
            }
        }
        .task { await store.crop(for: animal) }
        .navigationTitle(animal.commonName)
    }
}

/// Shows the saliency-cropped image once available, or a spinner while loading.
struct CroppedImageView: View {
    let imageName: String
    let crop: ImageCrop?

    var body: some View {
        if let crop {
            let url = Bundle.main.url(forResource: imageName, withExtension: "jpeg")
            GeometryReader { geo in
                let scale = geo.size.width / crop.rect.width
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable()
                            .frame(
                                width: crop.imageSize.width * scale,
                                height: crop.imageSize.height * scale
                            )
                            .offset(
                                x: -crop.rect.origin.x * scale,
                                y: -crop.rect.origin.y * scale
                            )
                    } else {
                        ImageLoadingPlaceholder(
                            failed: phase.error != nil,
                            fillColor: Color(white: 0.2)
                        )
                        .frame(width: geo.size.width, height: geo.size.height)
                    }
                }
            }
            .aspectRatio(crop.rect.width / crop.rect.height, contentMode: .fit)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .frame(maxWidth: .infinity)
        } else {
            ImageLoadingPlaceholder(fillColor: Color(white: 0.2))
                .frame(maxWidth: .infinity)
                .frame(height: 80)
        }
    }
}
