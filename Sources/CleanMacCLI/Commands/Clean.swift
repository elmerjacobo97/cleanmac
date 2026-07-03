import ArgumentParser
import CleanMacCore

struct Clean: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "clean",
        abstract: "Limpia archivos. Siempre vía Papelera, nunca borrado directo.",
        subcommands: [CleanCache.self, CleanLeftovers.self, CleanDuplicates.self]
    )
}

struct CleanCache: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "cache",
        abstract: "Limpia Cache/Logs/DerivedData vía Papelera"
    )

    @Flag(name: .long, help: "No pedir confirmación")
    var yes = false

    func run() throws {
        try runCleanFlow(items: CacheScanner.scan(), yes: yes)
    }
}

struct CleanLeftovers: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "leftovers",
        abstract: "Limpia restos de apps desinstaladas vía Papelera"
    )

    @Flag(name: .long, help: "No pedir confirmación")
    var yes = false

    func run() throws {
        try runCleanFlow(items: LeftoverScanner.scan(), yes: yes)
    }
}

enum KeepStrategy: String, ExpressibleByArgument, CaseIterable {
    case oldest, newest
}

struct CleanDuplicates: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "duplicates",
        abstract: "Limpia archivos duplicados vía Papelera, conservando uno por grupo"
    )

    @Option(name: .long, help: "Cuál copia conservar por grupo: oldest o newest")
    var keep: KeepStrategy

    @Flag(name: .long, help: "No pedir confirmación")
    var yes = false

    func run() throws {
        let groups = DuplicateScanner.scan()
        guard !groups.isEmpty else {
            print("No se encontraron duplicados.")
            return
        }

        let toTrash: [DuplicateFile] = groups.flatMap { group -> [DuplicateFile] in
            let sorted = group.files.sorted { $0.modified < $1.modified }
            switch keep {
            case .oldest: return Array(sorted.dropFirst())
            case .newest: return Array(sorted.dropLast())
            }
        }

        let items = toTrash.map { ScanItem(name: $0.path.lastPathComponent, path: $0.path, sizeBytes: $0.sizeBytes) }
        try runCleanFlow(items: items, yes: yes)
    }
}
