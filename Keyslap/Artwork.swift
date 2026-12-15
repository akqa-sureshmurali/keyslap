import SwiftUI

enum Artwork {
    private static let images = NSCache<NSString, NSImage>()
    static let wordmark = Bundle.main.url(forResource: "Wordmark", withExtension: "svg").flatMap(NSImage.init(contentsOf:))

    static func key(_ id: String, in pack: KeyPack) -> NSImage? {
        let path = "KeyPacks/" + pack.directory
        let cacheKey = (path + "/" + id) as NSString
        if let image = images.object(forKey: cacheKey) { return image }
        guard let url = Bundle.main.url(forResource: id, withExtension: "svg", subdirectory: path),
            let image = NSImage(contentsOf: url)
        else { return nil }
        images.setObject(image, forKey: cacheKey)
        return image
    }
}

struct KeyFace: View {
    let key: Key
    let preferences: Preferences
    var angle: Double = 0
    private var pack: KeyPack { preferences.selectedPack }

    private var artwork: NSImage? {
        guard let id = key.artworkID else { return nil }
        if pack == .classic {
            let p = preferences
            let classic = Preferences()
            guard p.style == .sculpted, p.caption == .english, key.finish(p) == key.finish(classic)
            else { return nil }
        }
        return Artwork.key(id, in: pack)
    }

    private func size(for image: NSImage) -> CGSize {
        let height: CGFloat = pack.isSticker ? 120 : 78
        return CGSize(width: height * image.size.width / max(image.size.height, 1), height: height)
    }

    var width: CGFloat {
        guard let artwork else { return key.width(preferences) }
        return size(for: artwork).width - (pack.isSticker ? 25 : 0)
    }

    var body: some View {
        if let artwork {
            let size = size(for: artwork)
            Image(nsImage: artwork)
                .resizable()
                .frame(width: size.width, height: size.height)
                .rotationEffect(.degrees(pack.isSticker ? angle : 0))
                .shadow(color: .black.opacity(pack.isSticker ? 0.56 : 0.24), radius: 2, x: 0, y: 2)
                .frame(width: width)
                .accessibilityLabel(key.title(.english) ?? key.symbol)
        } else {
            Cap(key: key, p: preferences)
        }
    }
}
