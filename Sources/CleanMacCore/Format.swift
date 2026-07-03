import Foundation

public enum Format {
    // ByteCountFormatter es de Foundation, ya sabe hacer "1.2 GB" / "340 KB" — no reinventar.
    public static func size(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }
}
