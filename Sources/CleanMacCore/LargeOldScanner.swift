import Foundation

public struct OldLargeFile: Sendable {
    public let path: URL
    public let sizeBytes: Int64
    public let modified: Date
}

// Solo reporta, nunca borra — son datos del usuario, no basura del sistema.
public enum LargeOldScanner {
    public static func scan(
        in directories: [URL] = CommonDirectories.userContentDirectories,
        minSizeBytes: Int64,
        minAgeDays: Int
    ) -> [OldLargeFile] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -minAgeDays, to: Date()) ?? .distantPast

        return directories
            .flatMap(filesInfo)
            .filter { $0.sizeBytes >= minSizeBytes && $0.modified <= cutoff }
    }

    private static func filesInfo(in dir: URL) -> [OldLargeFile] {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(
            at: dir,
            includingPropertiesForKeys: [.fileSizeKey, .isRegularFileKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles],
            errorHandler: nil
        ) else { return [] }

        var results: [OldLargeFile] = []
        for case let url as URL in enumerator {
            guard let values = try? url.resourceValues(
                forKeys: [.fileSizeKey, .isRegularFileKey, .contentModificationDateKey]
            ), values.isRegularFile == true, let modified = values.contentModificationDate else { continue }

            results.append(OldLargeFile(path: url, sizeBytes: Int64(values.fileSize ?? 0), modified: modified))
        }
        return results
    }
}
