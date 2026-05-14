import SwiftUI

/// Drop-in replacement for `AsyncImage` that caches results in `ImageCacheService`.
/// Pass any non-cached View as the fallback (placeholder while loading or on error).
struct AsyncCachedImage<Placeholder: View>: View {
    let urlString: String?
    let placeholder: () -> Placeholder

    @StateObject private var loader: ImageLoader

    init(urlString: String?, @ViewBuilder placeholder: @escaping () -> Placeholder) {
        self.urlString = urlString
        self.placeholder = placeholder
        _loader = StateObject(wrappedValue: ImageLoader(urlString: urlString ?? ""))
    }

    var body: some View {
        Group {
            if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder()
            }
        }
        .task {
            guard let urlString, !urlString.isEmpty else { return }
            await loader.load()
        }
    }
}
