import AppKit

// Única función de borrado en todo el proyecto. Nunca FileManager.removeItem.
// NSWorkspace.recycle mueve a Papelera real (reversible), vía Finder por debajo.

public enum TrashError: Error, CustomStringConvertible {
    case failed(String)

    public var description: String {
        switch self {
        case .failed(let msg): return msg
        }
    }
}

public func trash(_ urls: [URL]) throws {
    guard !urls.isEmpty else { return }

    var caughtError: Error?
    var finished = false

    NSWorkspace.shared.recycle(urls) { _, error in
        caughtError = error
        finished = true
    }

    // recycle() entrega su resultado vía el run loop del hilo principal.
    // En un ejecutable de línea de comandos nadie lo está bombeando por
    // default, así que hay que hacerlo a mano hasta que el callback marque
    // "finished" (bloquear con un semáforo aquí produce deadlock).
    while !finished {
        RunLoop.current.run(mode: .default, before: .distantFuture)
    }

    if let caughtError {
        throw TrashError.failed(caughtError.localizedDescription)
    }
}

public func trash(_ url: URL) throws {
    try trash([url])
}
