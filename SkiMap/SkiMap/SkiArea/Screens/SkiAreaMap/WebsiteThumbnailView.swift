import LinkPresentation
import SwiftUI

struct WebsiteThumbnailView: View {
    let url: URL

    @State private var image: UIImage?
    @State private var isLoading = true

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 180)
                    .clipped()
            } else if isLoading {
                Rectangle()
                    .fill(.quaternary)
                    .frame(height: 180)
                    .overlay { ProgressView() }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .task(id: url) {
            await fetchThumbnail()
        }
    }

    private func fetchThumbnail() async {
        let provider = LPMetadataProvider()
        do {
            let metadata = try await provider.startFetchingMetadata(for: url)
            if let imageProvider = metadata.imageProvider {
                let loaded = try await imageProvider.loadImage()
                self.image = loaded
            }
        } catch {
            // Thumbnail not available
        }
        isLoading = false
    }
}

private extension NSItemProvider {
    func loadImage() async throws -> UIImage {
        try await withCheckedThrowingContinuation { continuation in
            loadObject(ofClass: UIImage.self) { object, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let image = object as? UIImage {
                    continuation.resume(returning: image)
                } else {
                    continuation.resume(throwing: URLError(.cannotDecodeContentData))
                }
            }
        }
    }
}
