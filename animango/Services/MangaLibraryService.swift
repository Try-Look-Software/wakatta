import Foundation
import UIKit

/// Loads the original manga bundled with the app.
enum MangaLibraryService {
    static let resourceName = "manga_series"

    enum LoadError: Error {
        case missingResource
    }

    static func decode(_ data: Data) throws -> [MangaSeries] {
        try JSONDecoder().decode([MangaSeries].self, from: data)
    }

    static func loadSeries(bundle: Bundle = .main) throws -> [MangaSeries] {
        guard let url = bundle.url(forResource: resourceName, withExtension: "json") else {
            throw LoadError.missingResource
        }
        return try decode(Data(contentsOf: url))
    }

    static func image(named name: String, bundle: Bundle = .main) -> UIImage? {
        guard let url = bundle.url(forResource: name, withExtension: "jpg") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
}
