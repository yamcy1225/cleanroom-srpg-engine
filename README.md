# Cleanroom SRPG Engine / 클린룸 SRPG 엔진

`cleanroom-srpg-engine` is a public, clean-room tactics RPG project.
It studies the pacing, structure, and UX rhythm of classic tile-based SRPGs while shipping only new code, new tools, new placeholder data, and original campaign planning.

이 저장소는 특정 고전 SRPG의 전투 감각과 시스템 구조를 연구하되, 저작권 보호 표현물을 복제하지 않는 공개용 클린룸 전술 RPG 엔진 프로젝트입니다.
원작 자산을 복원하는 리메이크가 아니라, 신규 엔진과 신규 오리지널 캠페인을 만드는 것이 목표입니다.

## What This Repository Is

- A data-driven tactical RPG engine focused on tile maps, turn order, movement, attacks, skills, status effects, EXP, leveling, items, equipment, and save/load.
- A toolchain project with validators, content schemas, and a future editor workflow for maps, events, and dialogue.
- A product foundation for macOS first, iPhone second, with save sync abstractions designed from day one.
- A placeholder-only public repository that can be shared safely.

## What This Repository Is Not

- Not a remake, remaster, or direct port of any commercial SRPG.
- Not a place to store ripped assets, extracted maps, copied dialogue, copied event scripts, copied cutscenes, or renamed derivatives of protected characters.
- Not a legal gray-area archive of "temporary references" that later get deleted. Protected expression stays out of the repo.

## Quickstart

```bash
swift test
swift run ContentValidatorCLI validate content/test_scenarios/vertical_slice_battle.json
swift build
```

When Node.js and npm are installed later:

```bash
cd tools/web-editor
npm install
npm run dev
```

## Current Bootstrap Contents

- `core/`: pure Swift battle rules, content validation, save abstractions, schema migration, and tests.
- `game/`: Apple-platform shell scaffolding with a shared SwiftUI route model and a macOS app entry point.
- `tools/`: Swift CLI validation tools plus a TypeScript/React editor scaffold.
- `content/`: placeholder data, sample maps, sample units, schemas, and a vertical-slice sample battle.
- `research/`: legal-safe research notes and evidence templates.
- `qa/`: release checklist, bug log, and test report templates.
- `docs/`: product, architecture, design, legal, QA, and research policy documents.

## Initial Stack Decision

- Runtime: Swift 6 + SwiftUI shell + MetalKit-ready Apple rendering path.
- Core rules: platform-independent Swift package.
- Tools: browser-based TypeScript/React editor plus Swift CLI validators.
- Save sync: `SaveRepository` abstraction, `LocalSaveRepository`, `CloudSaveRepository`, and `SyncCoordinator`.

## Public Repository Rules

- Allowed: original code, docs, schemas, placeholder assets, synthetic sample data, QA artifacts, research notes about public sources.
- Forbidden: original commercial art, music, character names, dialogue, map data, cutscene data, event scripts, or anything extracted from copyrighted binaries.
- If research material could plausibly be treated as protected expression instead of system-level analysis, do not commit it.

## Documentation Index

- [PLAN.md](PLAN.md)
- [AGENTS.md](AGENTS.md)
- [docs/product_spec.md](docs/product_spec.md)
- [docs/architecture.md](docs/architecture.md)
- [docs/game_design.md](docs/game_design.md)
- [docs/content_strategy.md](docs/content_strategy.md)
- [docs/legal_and_asset_policy.md](docs/legal_and_asset_policy.md)
- [docs/qa_strategy.md](docs/qa_strategy.md)
- [docs/research_protocol.md](docs/research_protocol.md)

## Roadmap Snapshot

1. Docs-first clean-room bootstrap.
2. Core battle/save/content pipeline with deterministic tests.
3. macOS shell and iPhone build path scaffolding.
4. Editor-first workflow for authoring sample content.
5. Vertical slice with one sample battle and save/load round-trip.
6. Original interquel campaign design after the engine loop is stable.

