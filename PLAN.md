# Bootstrap Plan / 부트스트랩 계획

## Mission

Build a public, clean-room tactical RPG engine that captures the tempo and structure of classic JRPG/SRPG battle flow without copying protected expression.

고전 전술 RPG의 전투 리듬과 시스템 구조를 계승하되, 표현물 복제 없이 공개 가능한 신규 엔진과 툴체인을 구축한다.

## Milestones

| Phase | Goal | Exit Criteria |
| --- | --- | --- |
| 0 | Repo bootstrap | Public-safe repo structure, license, docs, Git history, and basic quickstart |
| 1 | Core combat foundation | Deterministic battle state, commands, pathfinding, status effects, EXP, save schema |
| 2 | Tooling foundation | Validator CLI, content schemas, placeholder content, editor scaffold |
| 3 | Apple shell foundation | Shared UI route model, macOS shell, iPhone build path docs |
| 4 | Vertical slice | One sample battle, pre/post dialogue, save/load, deterministic tests |
| 5 | Campaign preproduction | Original world, factions, roster, and interquel campaign briefs |

## Current Decisions

- The previous `WristPet` folder remains untouched.
- New repository root is a sibling folder named `cleanroom-srpg-engine`.
- Runtime stack is Apple-native hybrid, not Godot-primary and not web-wrapper-primary.
- Public repo contents are limited to engine code, tools, tests, docs, schemas, research notes, and placeholders.
- Cloud save remains abstracted behind interfaces until Apple sync research is locked.

## Success Criteria

- `swift test` passes.
- Sample content validates with `ContentValidatorCLI`.
- The repo explains the clean-room legal boundary clearly enough that a contributor can follow it safely.
- The directory layout already matches long-term engine, game, tools, content, research, and QA needs.

## Key Risks

- Contributors accidentally importing protected names or data into the repo.
- Save sync design drifting into platform-coupled code too early.
- Tooling scope exploding before the battle/save/content loop is stable.
- UI implementation getting ahead of deterministic domain logic and tests.

## Immediate Next Steps

1. Keep the docs authoritative.
2. Grow the Swift core from placeholder battle flow into a full vertical slice.
3. Add editor import/export and lint rules before expanding content volume.
4. Start public research capture only from official or otherwise lawful public sources.

