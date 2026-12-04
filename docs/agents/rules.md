# Rules

Standing rules for every change in this repo. Stack and commands are documented by the ticket that
introduces them, in `CLAUDE.md`.

## Reference architecture

Foodie is built as a reference architecture, not a first project: Go best practices, clean code,
SOLID, in code and in reviews.

- Each responsibility lives in its own package; `cmd/foodie` only wires components together
  (ADR 0004).
- No "simpler for now" shortcuts. When one is unavoidable, say so in the PR and record when it
  gets fixed (an issue or an ADR consequence).
- If `docs/SCOPE.md` or an ADR conflicts with good practice, name the conflict and propose an
  amendment instead of following either silently.

## Where knowledge goes

- Domain terms go to `GLOSSARY.md`; decisions that are hard to reverse go to `docs/adr/`. Neither
  goes to `CLAUDE.md`.
- `CLAUDE.md` holds how to work in the repo: where things are, commands, conventions.

## Generated code

Generated code (sqlc, oapi-codegen, the TS client) is committed. CI checks that it is fresh, so
regenerate after changing its source.

## Public repo

No personal details in code, issues, PRs or commits. The second person using the app is
«второй Пользователь».
