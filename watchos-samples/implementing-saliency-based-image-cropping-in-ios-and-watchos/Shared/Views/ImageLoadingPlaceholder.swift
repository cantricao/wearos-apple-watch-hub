/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
A placeholder view displayed while an image is loading or when loading fails.
*/

import SwiftUI

/// A rounded-rectangle placeholder shown while an image is loading or when loading
/// has failed.
///
/// Use this in the `else` branch of any view that conditionally shows a loaded
/// image.
struct ImageLoadingPlaceholder: View {
    var failed: Bool = false
    var fillColor: Color = Color("Placeholder")

    var body: some View {
        ContainerRelativeShape()
            .fill(fillColor)
            .overlay {
                if failed {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundStyle(.secondary)
                } else {
                    ProgressView()
                }
            }
    }
}
