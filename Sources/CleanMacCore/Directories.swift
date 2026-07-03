import Foundation

// Carpetas típicas donde se acumulan archivos de usuario (compartido entre
// DuplicateScanner y LargeOldScanner). No escanea todo el home: es lento y
// pisa carpetas protegidas (Photos Library, Mail, etc.) sin necesidad.
public enum CommonDirectories {
    public static var userContentDirectories: [URL] {
        let home = FileManager.default.homeDirectoryForCurrentUser
        return [
            home.appendingPathComponent("Downloads"),
            home.appendingPathComponent("Documents"),
            home.appendingPathComponent("Desktop")
        ]
    }
}
