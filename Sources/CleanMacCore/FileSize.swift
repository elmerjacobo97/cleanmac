import Foundation

// Compartido entre CacheScanner y LeftoverScanner (extraído acá cuando el segundo lo necesitó).
func directorySize(_ url: URL) -> Int64 {
    let fm = FileManager.default
    var isDir: ObjCBool = false
    guard fm.fileExists(atPath: url.path, isDirectory: &isDir) else { return 0 }

    if !isDir.boolValue {
        let attrs = try? fm.attributesOfItem(atPath: url.path)
        return (attrs?[.size] as? Int64) ?? 0
    }

    guard let enumerator = fm.enumerator(
        at: url,
        includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey],
        options: [],
        errorHandler: nil
    ) else { return 0 }

    var total: Int64 = 0
    for case let fileURL as URL in enumerator {
        guard let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey]),
              values.isRegularFile == true else { continue }
        total += Int64(values.fileSize ?? 0)
    }
    return total
}
