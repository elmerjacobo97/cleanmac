import Foundation
import CryptoKit

public struct DuplicateFile: Sendable {
    public let path: URL
    public let sizeBytes: Int64
    public let modified: Date
}

public struct DuplicateGroup: Sendable {
    public let files: [DuplicateFile]

    public var sizeBytes: Int64 { files.first?.sizeBytes ?? 0 }
    // todas las copias menos una se pueden borrar sin perder el contenido
    public var wastedBytes: Int64 { sizeBytes * Int64(files.count - 1) }
}

public enum DuplicateScanner {
    // Agrupa por tamaño primero (barato) y solo hashea (caro) dentro de cada
    // grupo de igual tamaño — evita hashear todo el árbol de archivos.
    public static func scan(in directories: [URL] = CommonDirectories.userContentDirectories) -> [DuplicateGroup] {
        var bySize: [Int64: [URL]] = [:]
        for (url, size) in directories.flatMap(regularFiles) where size > 0 {
            bySize[size, default: []].append(url)
        }

        var groups: [DuplicateGroup] = []
        for (size, urls) in bySize where urls.count > 1 {
            var byHash: [String: [URL]] = [:]
            for url in urls {
                guard let hash = sha256(of: url) else { continue }
                byHash[hash, default: []].append(url)
            }
            for matchingURLs in byHash.values where matchingURLs.count > 1 {
                let files = matchingURLs.compactMap { url -> DuplicateFile? in
                    guard let modified = modificationDate(of: url) else { return nil }
                    return DuplicateFile(path: url, sizeBytes: size, modified: modified)
                }
                guard files.count > 1 else { continue }
                groups.append(DuplicateGroup(files: files))
            }
        }
        return groups
    }

    private static func regularFiles(in dir: URL) -> [(url: URL, size: Int64)] {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(
            at: dir,
            includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey],
            options: [.skipsHiddenFiles],
            errorHandler: nil
        ) else { return [] }

        var results: [(url: URL, size: Int64)] = []
        for case let url as URL in enumerator {
            guard let values = try? url.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey]),
                  values.isRegularFile == true else { continue }
            results.append((url, Int64(values.fileSize ?? 0)))
        }
        return results
    }

    private static func modificationDate(of url: URL) -> Date? {
        try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
    }

    private static func sha256(of url: URL) -> String? {
        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
