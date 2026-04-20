# QA Strategy

## Test Layers

- Unit tests for battle math, pathfinding, status effects, EXP, level-up, and migration
- Integration tests for scenario load, save/load, and deterministic replay
- CLI validation checks for content structure
- Manual platform checks for macOS and iPhone shell behavior

## Determinism Requirements

- Battle resolution must be deterministic for the same input state and command sequence.
- Save/load round trips must preserve exact battle state.
- Migration tests must prove old schema input can be upgraded safely.

## Platform Checklist Themes

- macOS launch and window flow
- iPhone layout readability
- Touch-target sanity
- Save during app lifecycle interruptions
- Resume after forced termination

## Release Evidence

- `qa/test_report.md`
- `qa/bug_log.md`
- `qa/release_checklist.md`

