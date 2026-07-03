import Foundation

// Un candidato a limpiar: carpeta/archivo huérfano, subcarpeta de caché, etc.
public struct ScanItem: Sendable {
    public let name: String
    public let path: URL
    public let sizeBytes: Int64

    public init(name: String, path: URL, sizeBytes: Int64) {
        self.name = name
        self.path = path
        self.sizeBytes = sizeBytes
    }
}
