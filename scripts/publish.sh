#!/bin/zsh
# The upstream publisher targets a different repository and update feed.
set -euo pipefail
print -u2 'Direct publishing is disabled for Editroom Relay.'
print -u2 'Merge through a passing PR, then create a new relay-v* tag on main.'
print -u2 'GitHub Actions publishes verified packages. See docs/release-operations.md.'
exit 1
