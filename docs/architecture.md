# Architecture

## Stack Choice

- Primary runtime: Swift 6
- App shell: SwiftUI
- Battle viewport path: MetalKit-ready Apple rendering layer
- Tools: TypeScript/React web editor plus Swift validator CLI
- Persistence: JSON save files with schema migration and sync abstraction

## System Boundaries

### `core/`

- Pure rules and data types
- No platform UI dependency
- Deterministic command resolution
- Content validation
- Save format versioning and migration

### `game/`

- Platform-facing app shell
- Title, campaign, battle, dialogue, intermission, save/load views
- Route model and battle viewport integration

### `tools/`

- Validator CLI
- Editor scaffold
- Import/export and lint workflows

### `content/`

- Placeholder and sample data only
- Diff-friendly JSON
- Explicit schema versions

## Save Architecture

- `SaveRepository`: public repository abstraction
- `LocalSaveRepository`: local JSON storage
- `CloudSaveRepository`: adapter-driven cloud stub
- `SyncCoordinator`: compare-and-choose conflict flow, no automatic merge

## Why Not Godot-Primary

- Strong editor story, but weaker fit for first-party Apple save/cloud integration and pure Swift domain sharing.

## Why Not Web-Wrapper-Primary

- Better for tools than for the shipped runtime, touch feel, and Apple deployment expectations.

