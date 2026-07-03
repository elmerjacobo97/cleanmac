import ArgumentParser
import CleanMacCore

struct Scan: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "scan",
        abstract: "Reporta qué se puede limpiar. Nunca borra nada."
    )

    @Option(name: .long, help: "Tamaño mínimo en MB para listar archivos grandes/viejos (default 100)")
    var minSizeMb: Int = 100

    @Option(name: .long, help: "Antigüedad mínima en días para listar archivos grandes/viejos (default 180)")
    var minAgeDays: Int = 180

    func run() throws {
        _ = printReport(title: "Cache, Logs y Xcode DerivedData", items: CacheScanner.scan())
        _ = printReport(title: "Restos de apps desinstaladas", items: LeftoverScanner.scan())
        _ = printDuplicatesReport(DuplicateScanner.scan())
        printLargeOldReport(LargeOldScanner.scan(
            minSizeBytes: Int64(minSizeMb) * 1_000_000,
            minAgeDays: minAgeDays
        ))
    }
}
