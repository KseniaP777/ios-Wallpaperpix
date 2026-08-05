import SwiftUI
import Photos

/// Rasterises a generated wallpaper to a real, phone-resolution `UIImage`,
/// then saves it to Photos or hands it to the share sheet.
@MainActor
enum WallpaperRenderer {
    enum RenderError: Error { case render, permission }

    /// Native portrait resolution so the saved image fills the Lock Screen.
    nonisolated static let exportSize = CGSize(width: 1179, height: 2556)

    static func image(for wallpaper: Wallpaper, size: CGSize = exportSize) -> UIImage? {
        let view = WallpaperCanvas(wallpaper: wallpaper)
            .frame(width: size.width, height: size.height)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        renderer.isOpaque = true
        return renderer.uiImage
    }

    static func save(_ wallpaper: Wallpaper) async throws {
        guard let image = image(for: wallpaper) else { throw RenderError.render }

        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { throw RenderError.permission }

        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }
    }
}
