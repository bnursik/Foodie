# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues in `bnursik/Foodie`. Use the `gh` CLI for all
operations. Issue titles and bodies are written in Russian, in the language of `GLOSSARY.md`.

The repo is public: no personal details in issues, PRs or commits. The second person using the app
is «второй Пользователь».

## Conventions

- **Create an issue**: `gh issue create --title "..." --body "..."`. Use a heredoc for multi-line bodies.
  No triage labels (`docs/agents/triage-labels.md`).
- **Read an issue**: `gh issue view <number> --json number,title,body,labels,comments`.
- **List issues**: `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'` with appropriate `--label` and `--state` filters.
- **Make an issue a sub-issue of a parent**: `gh issue create --parent <parent> ...`, or
  `gh issue edit <parent> --add-sub-issue <child>` afterwards.
- **Blocking**: GitHub's native issue dependencies. Add an edge with
  `gh issue create --blocked-by <n>,<n> ...` or `gh issue edit <child> --add-blocked-by <blocker>`.
  A ticket is unblocked when every blocker is closed.
- **Count open blockers**: `gh api repos/bnursik/Foodie/issues/<n> --jq .issue_dependencies_summary.blocked_by` (open blockers only; 0 means startable).
- **Comment on an issue**: `gh issue comment <number> --body "..."`
- **Apply / remove labels**: `gh issue edit <number> --add-label "..."` / `--remove-label "..."`
- **Close**: post the explanation with `gh issue comment <number> --body "..."`, then
  `gh issue close <number>`. Won't-do work closes with `gh issue close <number> --reason "not planned"`.
  On an already-closed issue, `gh issue close --comment` drops the comment and still exits 0.

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: resolve with
`gh pr view 42` and fall back to `gh issue view 42`.

## From module to tickets

Work is cut one module of `docs/SCOPE.md` at a time, only when the module is next:

1. An issue «Mn · <module name>» is filed with a short note.
2. A grilling session on the module, then `/to-spec` turns that issue into the spec (see below).
3. `/to-tickets` cuts the spec into tickets: sub-issues of the spec's issue, with native blocking.
   The user approves the breakdown and names each ticket's risk.

Whether a ticket is built with `/implement` (one ticket, one PR) or a module with `/implement-spec`
(integration branch) is the user's call each time.

## Ticket format

The `/to-tickets` issue template, with **only `Risk:`**: no `Prediction:` and no `Cases:` lines,
and the user is not asked for them.

- **A**: database migrations and stored data; sign-in, sessions, the email allow-list, CORS/CSRF;
  computing Нутриенты, the snapshot in a Запись, Остаток, the Дневная цель formula; backups and
  restore.
- **B**: an ordinary feature (a screen, CRUD following the M4 pattern).
- **C**: texts, colours, labels.

## Board

Implementation issues (module specs and their tickets) sit on the GitHub Project
["Foodie: сборка"](https://github.com/users/bnursik/projects/4), Status Todo / In progress /
In review / Done. Wayfinder issues never go there. Set a status with
`scripts/build-board-status.sh <N> "<Status>"`; it adds the issue to the board if missing.

The board's workflows set most statuses; the script covers the rest:

- A module spec issue: add it with the script as `Todo`. Its sub-issues join the board by
  themselves as `Todo`.
- A ticket: set `In progress` with the script when work on it starts. A PR with `Closes #N` moves
  it to `In review`; on an integration branch, set `In review` with the script when the branch is
  pushed. Closing the issue moves it to `Done`; moving it to `Done` closes the issue.

## When a skill says "publish to the issue tracker"

- **A spec, when the work comes from an existing issue**: do not create a new issue. Replace that
  issue's body with the spec and move the original body to the end under `## Original note`
  (`gh issue edit <N> --body-file -`).
- **Tickets cut from a spec**: one issue per ticket, as sub-issues of the spec's issue.
- **Anything else**: create a new GitHub issue.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## How work closes

- Branch per issue: `<type>/<N>-<slug>` (`feat/3-http-server`); types and PR titles follow the Git
  conventions in `docs/SCOPE.md`.
- A PR closes its issue with `Closes #N` in the PR body. A PR that does only part of an issue says
  `Part of #N` instead, and only the last one says `Closes #N`.
- On an integration branch (`/implement-spec`, no PR per ticket), close each ticket as soon as it is
  done on the branch: comment with the commit SHA, then `gh issue close`. The spec's issue closes
  through `Closes #N` in the final PR.

## How work is accepted

- `main` has a ruleset: changes land only through a PR, every CI check must be green, squash-merge
  (the PR title becomes the commit on `main`). Each merge deploys to production.
- A PR of any risk is merged without waiting for the user once CI is green (`gh pr merge --auto
  --squash`). Who opens the PR and enables auto-merge is settled in practice; `/implement` and
  `/implement-spec` already run `code-review` before pushing.
- The user reviews after the merge, by risk: **A**, the whole diff; **B**, the names of new and
  changed tests; **C**, green CI is enough. A problem found there becomes a revert or a new issue.
- A deliberate breaking change to the API contract carries `!` in the PR title
  (`feat(entries)!: ...`); without it CI fails on `oasdiff breaking` (ADR 0003).

## Pull requests as a triage surface

**PRs as a request surface: no.**

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. `gh issue create --label wayfinder:map`.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue (see **Make an issue a sub-issue of a parent**). Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: see **Blocking** under Conventions.
- **Frontier query**: list the map's open sub-issues, drop any with an open blocker (see **Count open blockers**) or an assignee; first in map order wins.
- **Claim**: `gh issue edit <n> --add-assignee @me`, the session's first write.
- **Resolve**: `gh issue comment <n> --body "<answer>"`, then `gh issue close <n>`, then append a context pointer (gist + link) to the map's Decisions-so-far.
- **Board**: after every claim, resolve or rewire, run `scripts/wayfinder-sync-project.sh`. It sets
  the Status on the GitHub Project (Map / Frontier / Claimed / Blocked / Done), which GitHub does
  not compute by itself.
