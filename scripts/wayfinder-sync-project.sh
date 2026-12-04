#!/usr/bin/env bash
# Sets the Status of every item on the wayfinder GitHub Project from the tracker's real state:
# map label → Map, closed → Done, assignee → Claimed, open blocker → Blocked, else → Frontier.
# Run after each ticket is claimed, resolved or rewired.
set -euo pipefail

OWNER=bnursik
REPO=bnursik/Foodie
PROJECT_NUMBER=3

project_id=$(gh project view "$PROJECT_NUMBER" --owner "$OWNER" --format json --jq .id)
status_field=$(gh project field-list "$PROJECT_NUMBER" --owner "$OWNER" --format json \
  --jq '.fields[] | select(.name == "Status")')
field_id=$(jq -r .id <<<"$status_field")
option_id() { jq -r --arg n "$1" '.options[] | select(.name == $n) | .id' <<<"$status_field"; }

status_of() {
  local n=$1 issue
  issue=$(gh api "repos/$REPO/issues/$n")
  if jq -e '.labels | any(.name == "wayfinder:map")' <<<"$issue" >/dev/null; then echo Map; return; fi
  if [[ $(jq -r .state <<<"$issue") == closed ]]; then echo Done; return; fi
  if [[ $(jq '.assignees | length' <<<"$issue") -gt 0 ]]; then echo Claimed; return; fi
  if [[ $(gh api "repos/$REPO/issues/$n/dependencies/blocked_by" --jq '[.[] | select(.state == "open")] | length') -gt 0 ]]; then
    echo Blocked; return
  fi
  echo Frontier
}

gh project item-list "$PROJECT_NUMBER" --owner "$OWNER" --limit 200 --format json \
  --jq '.items[] | select(.content.type == "Issue") | "\(.id) \(.content.number)"' |
while read -r item_id number; do
  status=$(status_of "$number")
  gh project item-edit --project-id "$project_id" --id "$item_id" \
    --field-id "$field_id" --single-select-option-id "$(option_id "$status")" >/dev/null
  echo "#$number → $status"
done
