# Product Spec

## KR Summary

- 1차 목표: 고전 JRPG/SRPG의 템포를 계승하는 신규 전술 RPG 엔진 제작
- 2차 목표: 그 엔진 위에 공개 배포 가능한 오리지널 인터퀄 감성 캠페인 제작
- 핵심 원칙: 시스템 연구는 허용, 표현물 복제는 금지

## Product Goals

- Ship a tile-based, turn-based SRPG engine with classic menu rhythm and modern display adaptability.
- Support battle flow, dialogue flow, intermission flow, and save/load flow as first-class systems.
- Keep the domain logic data-driven so stage, unit, and event authoring can scale through tools.
- Preserve a path to macOS native execution first and iPhone execution second.

## Vertical Slice Scope

- Title screen
- Campaign selection
- One sample battle
- Six player units and eight enemy units
- Movement, attack, skill, status effect, EXP, level up
- Pre-battle and post-battle dialogue
- Save/load round trip
- Validation tooling and test evidence

## Success Metrics

- Deterministic battle tests pass.
- Sample scenario loads from JSON and resumes cleanly after save/load.
- Public repo contains only original or placeholder materials.
- macOS build path is runnable and iPhone build path is documented.

## Out of Scope For Bootstrap

- Asset-heavy polish
- Full campaign production
- Live cloud sync implementation
- Commercial storefront packaging

