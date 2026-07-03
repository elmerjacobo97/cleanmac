import Foundation

public enum CacheScanner {
    // Cada entrada: una carpeta a inspeccionar y la etiqueta que se le pone a lo que encuentre adentro.
    private static var targets: [(label: String, path: URL)] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        return [
            ("Caches", home.appendingPathComponent("Library/Caches")),
            ("Logs", home.appendingPathComponent("Library/Logs")),
            ("Xcode DerivedData", home.appendingPathComponent("Library/Developer/Xcode/DerivedData"))
        ]
    }

    // Un ScanItem por cada subcarpeta/archivo de primer nivel dentro de cada target,
    // así el usuario ve qué app/proyecto pesa más, en vez de un solo número gigante.
    public static func scan() -> [ScanItem] {
        targets.flatMap { target in
            topLevelEntries(of: target.path, label: target.label)
        }
    }

    private static func topLevelEntries(of dir: URL, label: String) -> [ScanItem] {
        let fm = FileManager.default
        guard let entries = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else {
            return []
        }
        return entries.compactMap { entry in
            let size = directorySize(entry)
            guard size > 0 else { return nil }
            return ScanItem(name: "\(label)/\(entry.lastPathComponent)", path: entry, sizeBytes: size)
        }
    }
}
