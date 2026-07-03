import CleanMacCore
import Foundation

// ponytail: self-check assert-based, sin framework de testing (ver Package.swift).
// Cada fase agrega sus asserts acá. `swift run CleanMacSelfCheck` para correrlos todos.

var checks = 0

func check(_ name: String, _ condition: @autoclosure () -> Bool) {
    checks += 1
    guard condition() else {
        print("FAIL: \(name)")
        exit(1)
    }
    print("ok: \(name)")
}

check("version no está vacía", !CleanMacCore.version.isEmpty)

// Trash: crea archivo temp, lo trashea, confirma que desaparece de su ruta original.
do {
    let tmpDir = FileManager.default.temporaryDirectory
    let tmpFile = tmpDir.appendingPathComponent("cleanmac-selfcheck-\(UUID().uuidString).txt")
    try "selfcheck".write(to: tmpFile, atomically: true, encoding: .utf8)
    check("archivo temp existe antes de trashear", FileManager.default.fileExists(atPath: tmpFile.path))

    try trash(tmpFile)
    check("archivo temp ya no existe tras trash()", !FileManager.default.fileExists(atPath: tmpFile.path))
} catch {
    print("FAIL: trash() lanzó error: \(error)")
    exit(1)
}

// DuplicateScanner: 2 archivos idénticos + 1 distinto en carpeta temp -> 1 solo grupo de 2.
do {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent("cleanmac-dupecheck-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: dir) }

    let contentA = "contenido idéntico"
    try contentA.write(to: dir.appendingPathComponent("a1.txt"), atomically: true, encoding: .utf8)
    try contentA.write(to: dir.appendingPathComponent("a2.txt"), atomically: true, encoding: .utf8)
    try "contenido distinto".write(to: dir.appendingPathComponent("b.txt"), atomically: true, encoding: .utf8)

    let groups = DuplicateScanner.scan(in: [dir])
    check("detecta exactamente 1 grupo de duplicados", groups.count == 1)
    check("el grupo tiene las 2 copias idénticas", groups.first?.files.count == 2)
} catch {
    print("FAIL: DuplicateScanner self-check lanzó error: \(error)")
    exit(1)
}

print("\(checks) checks pasaron")
