#!/usr/bin/env bash
# Stands in for a review script. Like the real one, it reads the PR's change as HEAD^1..HEAD.
# Adding watched/hang makes a merged run's first attempt hang past the step timeout. Adding
# watched/ticket makes a merged run write a ticket comment, except on attempt 2, which fails.
set -euo pipefail
comment_file="$1"
merged=$(jq -r '.pull_request.merged' "$GITHUB_EVENT_PATH")
changed=$(git diff --name-only HEAD^1 HEAD)
echo "HEAD   $(git log -1 --format='%h %p %s' HEAD)"
echo "HEAD^1 $(git log -1 --format='%h %s' HEAD^1)"
printf 'Changed in HEAD^1..HEAD:\n%s\n' "$changed"
echo "merged=$merged attempt=$GITHUB_RUN_ATTEMPT"
if [ "$merged" != "true" ]; then
  echo "Open PR: report only."
  exit 0
fi
if grep -qx 'watched/hang' <<<"$changed" && [ "$GITHUB_RUN_ATTEMPT" = "1" ]; then
  echo "Hanging past the step timeout."
  sleep 600
fi
if grep -qx 'watched/ticket' <<<"$changed"; then
  if [ "$GITHUB_RUN_ATTEMPT" = "2" ]; then
    echo "Failing on purpose."
    exit 1
  fi
  printf '%s\n\n%s\n' '<!-- merge-review -->' "**Merge review:** filed TICKET-1 for this PR." > "$comment_file"
  echo "Filed TICKET-1."
  exit 0
fi
echo "Nothing to file."
