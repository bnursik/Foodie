#!/usr/bin/env bash
# Puts an issue on the "Foodie: сборка" board (adding it if missing) and sets its Status.
# Usage: scripts/build-board-status.sh <issue-number> <Todo|In progress|In review|Done>
set -euo pipefail

OWNER=bnursik
REPO=bnursik/Foodie
PROJECT_NUMBER=4

if [[ $# -ne 2 ]]; then
  echo "usage: $0 <issue-number> <Todo|In progress|In review|Done>" >&2
  exit 2
fi
number=$1 status=$2

project_id=$(gh project view "$PROJECT_NUMBER" --owner "$OWNER" --format json --jq .id)
status_field=$(gh project field-list "$PROJECT_NUMBER" --owner "$OWNER" --format json \
  --jq '.fields[] | select(.name == "Status")')
field_id=$(jq -r .id <<<"$status_field")
option_id=$(jq -r --arg n "$status" '.options[] | select(.name == $n) | .id' <<<"$status_field")
if [[ -z $option_id ]]; then
  echo "unknown status: $status" >&2
  exit 2
fi

item_id=$(gh project item-add "$PROJECT_NUMBER" --owner "$OWNER" \
  --url "https://github.com/$REPO/issues/$number" --format json --jq .id)
gh project item-edit --project-id "$project_id" --id "$item_id" \
  --field-id "$field_id" --single-select-option-id "$option_id" >/dev/null
echo "#$number → $status"
