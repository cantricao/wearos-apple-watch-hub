/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
Crops images to their most visually salient region using Vision framework saliency analysis.
*/

import CoreGraphics
import ImageIO
#if os(iOS)
import UIKit
#endif
import Vision

/// A process-lifetime cache of cropped `CGImage` results, keyed by a string
/// that encodes both the crop style and the image name (e.g. `"square:bobcat"`).
///
/// Caching avoids re-running Vision saliency analysis for images the
/// processor already analyzed during the current app session.
#if os(iOS)
private final class CroppedImageCache: @unchecked Sendable {
    static let shared = CroppedImageCache()
    private let cache = NSCache<NSString, UIImage>()

    /// Returns the cached cropped image for `key`, or `nil` if not yet stored.
    func image(for key: String) -> UIImage? {
        cache.object(forKey: key as NSString)
    }

    /// Stores `image` in the cache under `key`.
    func store(_ image: UIImage, for key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}
#endif

/// The salient crop region within an image and the image's full pixel dimensions.
struct ImageCrop {
    /// The crop region in pixel coordinates with a top-left origin.
    let rect: CGRect
    /// The source image's full pixel dimensions.
    let imageSize: CGSize
}

/// Crops images to their most visually salient region using Vision's
/// objectness-based saliency analysis.
struct SaliencyImageProcessor {

    /// Padding applied on each side of the salient bounding box, as a fraction
    /// of the image dimension.
    private static let salientPadding: CGFloat = 0.05

    /// Returns the pixel dimensions of the image at `url` by reading image source
    /// properties without decoding pixel data.
    private static func imageSize(at url: URL) async -> CGSize? {
        guard
            let source = CGImageSourceCreateWithURL(url as CFURL, nil),
            let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
            let width = props[kCGImagePropertyPixelWidth] as? Int,
            let height = props[kCGImagePropertyPixelHeight] as? Int
        else { return nil }
        return CGSize(width: width, height: height)
    }

    /// Runs objectness-based saliency on the image at `url` and returns the first
    /// (highest-confidence) salient object's bounding box as a `NormalizedRect`.
    ///
    /// Returns `nil` if no salient objects are detected.
    private static func salientBoundingBox(at url: URL) async throws -> NormalizedRect? {
        let request = GenerateObjectnessBasedSaliencyImageRequest()
        let observation = try await ImageRequestHandler(url).perform(request)
        return observation.salientObjects.first?.boundingBox
    }

    #if os(iOS)
    /// Crops the image at `url` to the square salient region, downscales to `size`, and caches the result.
    ///
    /// - Parameters:
    ///   - url: The URL of the source image to analyze.
    ///   - size: The desired output size in points.
    ///   - cacheKey: If provided, the result is stored in and retrieved from `CroppedImageCache`.
    /// - Returns: A downscaled square `UIImage` centered on the salient region, or `nil` if the
    ///   image cannot be loaded.
    /// - Throws: Any error thrown by `ImageRequestHandler.perform(_:)`.
    static func generateThumbnail(at url: URL, size: CGSize, cacheKey: String? = nil) async throws -> UIImage? {
        let storageKey = cacheKey.map { "square:\($0)" }
        if let key = storageKey, let cached = CroppedImageCache.shared.image(for: key) {
            return cached
        }

        guard let uiImage = UIImage(contentsOfFile: url.path),
              let cgImage = uiImage.cgImage else { return nil }
        let imageSize = CGSize(width: cgImage.width, height: cgImage.height)

        let squareRect: CGRect
        if let box = try await salientBoundingBox(at: url) {
            squareRect = box.pad(amount: salientPadding)
                .squareCropRect()
                .toImageCoordinates(imageSize, origin: .upperLeft)
        } else {
            let side = min(imageSize.width, imageSize.height)
            squareRect = CGRect(
                x: (imageSize.width - side) / 2,
                y: (imageSize.height - side) / 2,
                width: side,
                height: side
            )
        }

        guard let croppedCGImage = cgImage.cropping(to: squareRect) else { return uiImage }
        let cropped = UIImage(cgImage: croppedCGImage, scale: uiImage.scale, orientation: uiImage.imageOrientation)
        let thumbnail = await cropped.byPreparingThumbnail(ofSize: size) ?? cropped
        if let key = storageKey {
            CroppedImageCache.shared.store(thumbnail, for: key)
        }
        return thumbnail
    }
    #endif

    /// Returns an `ImageCrop` for the most salient region of the named bundle image,
    /// or the full image rect if saliency analysis finds nothing. Returns `nil` if the
    /// image cannot be located.
    static func crop(imageName: String) async -> ImageCrop? {
        guard
            let url = Bundle.main.url(forResource: imageName, withExtension: "jpeg"),
            let imageSize = await imageSize(at: url)
        else { return nil }

        let cropRect: CGRect
        if let box = try? await salientBoundingBox(at: url) {
            cropRect = box.pad(amount: salientPadding)
                .toImageCoordinates(imageSize, origin: .upperLeft)
        } else {
            cropRect = CGRect(origin: .zero, size: imageSize)
        }

        return ImageCrop(rect: cropRect, imageSize: imageSize)
    }
}

// MARK: - NormalizedRect helpers

extension NormalizedRect {
    /// Returns a copy of this rect expanded by `amount` on each side, clamped to [0, 1].
    func pad(amount: CGFloat) -> NormalizedRect {
        let paddedMinX = max(0, origin.x - amount)
        let paddedMinY = max(0, origin.y - amount)
        let paddedMaxX = min(1, origin.x + width + amount)
        let paddedMaxY = min(1, origin.y + height + amount)
        return NormalizedRect(x: paddedMinX, y: paddedMinY, width: paddedMaxX - paddedMinX, height: paddedMaxY - paddedMinY)
    }

    /// Returns a square `NormalizedRect` centered on this rect and clamped to [0, 1].
    func squareCropRect() -> NormalizedRect {
        let side = min(max(width, height), 1.0)
        let centerX = origin.x + width / 2
        let centerY = origin.y + height / 2
        let originX = max(0, min(centerX - side / 2, 1 - side))
        let originY = max(0, min(centerY - side / 2, 1 - side))
        return NormalizedRect(x: originX, y: originY, width: side, height: side)
    }
}
