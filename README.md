# CleanMac

CLI gratis para limpiar basura de macOS — alternativa personal a
CleanMyMac, sin suscripción. Escrito en Swift, sin dependencias de
terceros aparte del paquete oficial de Apple `swift-argument-parser`.

## Qué limpia

- **Cache y logs**: `~/Library/Caches`, `~/Library/Logs`,
  `~/Library/Developer/Xcode/DerivedData` (reportado por app/carpeta,
  no como un solo número).
- **Restos de apps desinstaladas**: preferencias y estado guardado que
  quedan huérfanos cuando desinstalás una app de terceros. Nunca toca
  nada de Apple.
- **Duplicados**: en `~/Downloads`, `~/Documents`, `~/Desktop`. Agrupa
  primero por tamaño, después confirma con hash SHA256 — nunca asume
  que "mismo tamaño" es "mismo archivo".
- **Archivos grandes/viejos**: solo reporta, nunca borra automáticamente.
  Son tus datos, no basura de sistema — el resto de decisión es tuya.

## Instalar / correr

Necesitás Swift (viene con las Command Line Tools de Xcode, no hace
falta Xcode.app completo).

```bash
git clone https://github.com/elmerjacobo97/cleanmac.git
cd cleanmac
swift build
```

## Uso

```bash
swift run CleanMacCLI scan                    # reporte completo, no borra nada
swift run CleanMacCLI clean cache             # limpia cache/logs/DerivedData
swift run CleanMacCLI clean leftovers         # limpia restos de apps
swift run CleanMacCLI clean duplicates --keep oldest   # o --keep newest
```

Todos los `clean` piden confirmación antes de borrar, salvo que agregues
`--yes`. `scan` acepta `--min-size-mb` y `--min-age-days` para ajustar la
sección de archivos grandes/viejos (default: 100 MB, 180 días).

## Seguridad: siempre Papelera, nunca borrado directo

Una sola función en todo el proyecto puede borrar (`trash()` en
`Sources/CleanMacCore/Trash.swift`), y usa la API nativa de Apple
`NSWorkspace.recycle` — mueve a la Papelera real, como arrastrar con el
mouse. Nada se borra de forma permanente ni irreversible.

## Arquitectura

```
Sources/
  CleanMacCore/       lógica de escaneo y borrado, sin UI
  CleanMacCLI/        parseo de comandos (ArgumentParser) + impresión
  CleanMacSelfCheck/   checks tipo assert (sin XCTest, ver abajo)
```

`CleanMacCore` no sabe nada de terminal — la idea es poder ponerle una
GUI (SwiftUI) encima después sin reescribir la lógica.

## Tests

No usa XCTest (requiere Xcode.app completo). En su lugar,
`CleanMacSelfCheck` es un ejecutable con checks simples tipo `assert`
sobre datos de prueba descartables:

```bash
swift run CleanMacSelfCheck
```

## Roadmap

- [ ] GUI nativa (SwiftUI), reusando `CleanMacCore` tal cual
- [ ] Homebrew tap para instalar con `brew install`

## Licencia

MIT — ver [LICENSE](LICENSE).
