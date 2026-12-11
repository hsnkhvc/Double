import UIKit

/// Anı defteri fotoğraflarını cihazda `Documents/photos` klasöründe JPEG olarak saklar.
enum PhotoStore {
    private static let maxDimension: CGFloat = 1600
    private static let cache = NSCache<NSString, UIImage>()

    private static var directory: URL {
        URL.documentsDirectory.appending(path: "photos", directoryHint: .isDirectory)
    }

    private static func url(for fileName: String) -> URL {
        directory.appending(path: fileName)
    }

    /// Fotoğrafı küçültüp kaydeder ve dosya adını döndürür.
    static func save(_ image: UIImage) -> String? {
        let resized = image.resized(maxDimension: maxDimension)
        guard let data = resized.jpegData(compressionQuality: 0.8) else { return nil }
        let fileName = UUID().uuidString + ".jpg"
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: url(for: fileName), options: [.atomic, .completeFileProtection])
            cache.setObject(resized, forKey: fileName as NSString)
            return fileName
        } catch {
            print("Fotoğraf kaydedilemedi: \(error)")
            return nil
        }
    }

    static func image(named fileName: String) -> UIImage? {
        if let cached = cache.object(forKey: fileName as NSString) { return cached }
        guard let image = UIImage(contentsOfFile: url(for: fileName).path()) else { return nil }
        cache.setObject(image, forKey: fileName as NSString)
        return image
    }

    static func deleteAll() {
        cache.removeAllObjects()
        try? FileManager.default.removeItem(at: directory)
    }
}

extension UIImage {
    /// Uzun kenarı en fazla `maxDimension` piksel olacak şekilde küçültür.
    func resized(maxDimension: CGFloat) -> UIImage {
        let longest = max(size.width, size.height)
        guard longest > maxDimension else { return self }
        let ratio = maxDimension / longest
        let newSize = CGSize(width: (size.width * ratio).rounded(), height: (size.height * ratio).rounded())
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
