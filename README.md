# merge-run-check

Scratch repo. It tests a `pull_request` workflow that also runs when a PR merges (`closed` plus a
`paths` filter), checks out the merge commit, gives its steps their own timeouts, and posts a
failure note that a passing re-run deletes. `scripts/review.sh` stands in for a real review script.
Safe to delete.
