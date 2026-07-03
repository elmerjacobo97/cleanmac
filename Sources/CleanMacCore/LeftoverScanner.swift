import Foundation

public enum LeftoverScanner {
    // ponytail: solo detecta apps de terceros (bundle id "reverse-DNS" de 3+ segmentos,
    // sin prefijo com.apple.*). Nunca toca nada de Apple — muchas apps de sistema (Finder,
    // Dock, etc.) no viven en /Applications y no hay forma segura de confirmar si "siguen
    // instaladas", así que se excluyen por completo en vez de adivinar. Tampoco escanea
    // ~/Library/Application Support: ahí las carpetas suelen usar el nombre visible de la
    // app ("Spotify") en vez del bundle id, matchear por nombre sería adivinar y arriesgar
    // borrar datos reales. Upgrade path si hace falta más cobertura: sumar un mapeo
    // nombre-visible -> bundle-id curado a mano, no heurística automática.

    private static var installedBundleIDs: Set<String> {
        let fm = FileManager.default
        let appDirs = [
            URL(fileURLWithPath: "/Applications"),
            fm.homeDirectoryForCurrentUser.appendingPathComponent("Applications")
        ]
        var ids = Set<String>()
        for dir in appDirs {
            guard let entries = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { continue }
            for entry in entries where entry.pathExtension == "app" {
                if let id = Bundle(url: entry)?.bundleIdentifier {
                    ids.insert(id)
                }
            }
        }
        return ids
    }

    public static func scan() -> [ScanItem] {
        let installed = installedBundleIDs
        let home = FileManager.default.homeDirectoryForCurrentUser

        return orphaned(
            in: home.appendingPathComponent("Library/Preferences"),
            installed: installed,
            suffix: ".plist",
            label: "Preferences"
        ) + orphaned(
            in: home.appendingPathComponent("Library/Saved Application State"),
            installed: installed,
            suffix: ".savedState",
            label: "Saved Application State"
        )
    }

    private static func orphaned(in dir: URL, installed: Set<String>, suffix: String, label: String) -> [ScanItem] {
        let fm = FileManager.default
        guard let entries = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { return [] }

        return entries.compactMap { entry in
            let name = entry.lastPathComponent
            guard name.hasSuffix(suffix) else { return nil }

            let bundleID = String(name.dropLast(suffix.count))
            guard looksLikeThirdPartyBundleID(bundleID), !installed.contains(bundleID) else { return nil }

            let size = directorySize(entry)
            guard size > 0 else { return nil }
            return ScanItem(name: "\(label)/\(name)", path: entry, sizeBytes: size)
        }
    }

    private static func looksLikeThirdPartyBundleID(_ s: String) -> Bool {
        let segments = s.split(separator: ".")
        guard segments.count >= 3, !s.contains(" ") else { return false }
        // "com.apple.foo" y también variantes de grupo compartido como
        // "group.com.apple.mail" o "systemgroup.com.apple.icloud...".
        return !s.hasPrefix("com.apple.") && !s.contains(".apple.")
    }
}
