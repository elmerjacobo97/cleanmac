import CleanMacCore
import Foundation

// Impresión compartida entre `scan` (solo reporte) y `clean` (reporte + confirmación).
func printReport(title: String, items: [ScanItem]) -> Int64 {
    print("== \(title) ==")
    guard !items.isEmpty else {
        print("  (nada encontrado)")
        return 0
    }
    for item in items.sorted(by: { $0.sizeBytes > $1.sizeBytes }) {
        print("  \(Format.size(item.sizeBytes))\t\(item.name)")
    }
    let total = items.reduce(Int64(0)) { $0 + $1.sizeBytes }
    print("  --")
    print("  Total: \(Format.size(total))")
    return total
}

func printDuplicatesReport(_ groups: [DuplicateGroup]) -> Int64 {
    print("== Duplicados ==")
    guard !groups.isEmpty else {
        print("  (nada encontrado)")
        return 0
    }
    for (index, group) in groups.enumerated() {
        print("  Grupo \(index + 1) — \(Format.size(group.sizeBytes)) c/u, \(group.files.count) copias:")
        for file in group.files {
            print("    \(file.path.path)")
        }
    }
    let wasted = groups.reduce(Int64(0)) { $0 + $1.wastedBytes }
    print("  --")
    print("  Espacio recuperable: \(Format.size(wasted))")
    return wasted
}

func printLargeOldReport(_ files: [OldLargeFile]) {
    print("== Archivos grandes o viejos (informativo, revisar y borrar a mano) ==")
    guard !files.isEmpty else {
        print("  (nada encontrado)")
        return
    }
    let formatter = DateFormatter()
    formatter.dateStyle = .medium

    for file in files.sorted(by: { $0.sizeBytes > $1.sizeBytes }) {
        print("  \(Format.size(file.sizeBytes))\t\(formatter.string(from: file.modified))\t\(file.path.path)")
    }
    let total = files.reduce(Int64(0)) { $0 + $1.sizeBytes }
    print("  --")
    print("  Total: \(Format.size(total))")
}

func confirm(_ prompt: String) -> Bool {
    print("\(prompt) [y/N] ", terminator: "")
    guard let answer = readLine()?.lowercased() else { return false }
    return answer == "y" || answer == "yes" || answer == "s" || answer == "si"
}

// Reporta, confirma (salvo --yes) y trashea. Compartido por todos los `clean <categoría>`.
func runCleanFlow(items: [ScanItem], yes: Bool) throws {
    guard !items.isEmpty else {
        print("Nada que limpiar.")
        return
    }

    _ = printReport(title: "Se va a mover a Papelera", items: items)

    if !yes && !confirm("¿Confirmas?") {
        print("Cancelado.")
        return
    }

    try trash(items.map { $0.path })
    print("Listo. \(items.count) elementos movidos a Papelera.")
}
