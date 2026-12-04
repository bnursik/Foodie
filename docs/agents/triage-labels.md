# Triage Labels

The skills speak in terms of five canonical triage roles. This repo records them **without GitHub
labels**: a role is either implied, a line at the top of the issue body, or a close reason. Never
create or apply a triage label.

| Role in mattpocock/skills | In our tracker                                        | Meaning                                  |
| ------------------------- | ----------------------------------------------------- | ---------------------------------------- |
| `ready-for-agent`         | nothing: the default, never written                   | Fully specified, ready for an AFK agent  |
| `ready-for-human`         | `Triage: ready-for-human` as the first body line      | Requires human implementation            |
| `needs-info`              | `Triage: needs-info` as the first body line           | Waiting on reporter for more information |
| `needs-triage`            | `Triage: needs-triage` as the first body line         | Maintainer needs to evaluate this issue  |
| `wontfix`                 | `gh issue close <n> --reason "not planned"`           | Will not be actioned                     |

When a skill says to apply a role, do what the right-hand column says. "Apply `ready-for-agent`"
means: write nothing. Changing a role means editing or removing the `Triage:` line.
