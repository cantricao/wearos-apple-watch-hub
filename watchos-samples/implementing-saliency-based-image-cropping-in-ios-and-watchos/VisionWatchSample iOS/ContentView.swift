/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
The iOS root view showing a navigable list of animals with saliency-cropped thumbnails.
*/

import SwiftUI

/// The root view of the iOS app. Displays the full animal catalog as a navigable
/// list.
struct ContentView: View {
    var body: some View {
        NavigationStack {
            List(Animal.catalog) { animal in
                NavigationLink(destination: AnimalDetailView(animal: animal)) {
                    AnimalRow(animal: animal)
                }
            }
            .navigationTitle("Nature Guide")
        }
    }
}

/// A single row in the animal list, showing a thumbnail and the animal's common
/// and scientific names.
private struct AnimalRow: View {
    let animal: Animal
    @State private var thumbnail: Image?

    var body: some View {
        HStack(spacing: 12) {
            ThumbnailView(thumbnail: thumbnail)

            VStack(alignment: .leading, spacing: 2) {
                Text(animal.commonName)
                    .font(.headline)
                Text(animal.scientificName)
                    .font(.caption)
                    .italic()
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .task(priority: .utility) { await loadThumbnail() }
    }

    private func loadThumbnail() async {
        guard thumbnail == nil,
              let url = Bundle.main.url(forResource: animal.imageName, withExtension: "jpeg"),
              let result = try? await SaliencyImageProcessor.generateThumbnail(
                  at: url, size: CGSize(width: 180, height: 180), cacheKey: animal.imageName)
        else { return }
        thumbnail = Image(uiImage: result)
    }
}

struct ThumbnailView: View {
    let thumbnail: Image?

    var body: some View {
        if let image = thumbnail {
            image
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(ContainerRelativeShape())
        } else {
            ImageLoadingPlaceholder()
                .frame(width: 60, height: 60)
        }
    }
}
