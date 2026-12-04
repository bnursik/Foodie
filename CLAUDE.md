# CLAUDE.md

## Project overview

Foodie is a nutrition and meal-prep tracker for two people, meant to be used for years. Go API
(`api/`) + React web client (`web/`); all domain logic lives in Go (ADR 0002).

## Where the rules live

- **`docs/agents/rules.md`**: standing rules for every change. Read it before writing code.
- **`GLOSSARY.md`**: the domain language, in Russian. Use its terms in names, tests and issues.
- **`docs/SCOPE.md`**: what v1 is, module by module (M0–M9), and when each module is done.
- **`docs/adr/`**: why each decision was made; read the ones touching your area.

## Tasks and branches

Tasks are GitHub issues in `bnursik/Foodie`; how skills read, write and close them is
`docs/agents/issue-tracker.md`. How skills read the domain docs is `docs/agents/domain.md`.

- Branch per issue: `<type>/<N>-<slug>` (`feat/3-http-server`).
- A PR says `Closes #N`; a PR that does only part of the issue says `Part of #N`.
- A module is cut into tickets only when it is next; tickets carry `Risk:` only; implementation
  issues sit on the board "Foodie: сборка" (`scripts/build-board-status.sh`). Details:
  `docs/agents/issue-tracker.md`.
- No triage labels (`docs/agents/triage-labels.md`). Labels `wayfinder:*` belong to the planning
  map, not to implementation work.
