import ArgumentParser
import CleanMacCore

struct CleanMac: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "cleanmac",
        abstract: "Herramienta de limpieza para macOS (v\(CleanMacCore.version))",
        subcommands: [Scan.self, Clean.self]
    )
}

CleanMac.main()
