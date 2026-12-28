# AGENTS.md

## Panoramica del progetto
Reader di notizie iOS basato sulle API pubbliche di Hacker News.
La logica di dominio e networking vive nel Swift Package `Packages/NewsCore`.

## Stack e vincoli
- Swift 6 / SwiftUI (nessuna dipendenza di terze parti: solo Foundation, SwiftUI, XCTest/Swift Testing).
- Concorrenza moderna: `async/await`, `withTaskGroup`, `Sendable`, `@MainActor`.
- Ogni tipo di modello deve conformarsi a `Sendable`, `Codable`, `Equatable`, `Identifiable`.

## Comandi di verifica
Per compilare e testare il modulo core:
`cd Packages/NewsCore && swift test`

## Regole per le Pull Request
- Mantieni le PR piccole e focalizzate su un solo obiettivo.
- Non modificare file fuori dallo scope richiesto dalla Issue.
- Aggiungi o aggiorna sempre gli unit test per ogni nuova logica in `NewsCore`.
- Non usare API deprecate e non introdurre force-unwrap (`!`) nel codice di produzione.