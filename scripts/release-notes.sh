#!/usr/bin/env bash
# Prints release notes: one line per commit since the latest tag.
# Commits whose subject starts with "Security patches" are summarized
# without details, so vulnerabilities are not published before a fix ships.
# Needs GH_TOKEN and GITHUB_REPOSITORY (set automatically in GitHub Actions).
set -euo pipefail

last=$(git describe --tags --abbrev=0 2>/dev/null || true)
range="${last:+$last..}HEAD"

security_listed=0
while IFS=$'\t' read -r sha subject; do
    # Skip the version bump commit made by the release workflow.
    if [[ "$subject" == "Bump version to "* ]]; then
        continue
    fi
    if [[ "${subject,,}" == "security patches"* ]]; then
        if (( security_listed == 0 )); then
            echo "- Security fixes (details withheld)"
            security_listed=1
        fi
        continue
    fi
    login=$(gh api "repos/${GITHUB_REPOSITORY}/commits/${sha}" --jq '.author.login // empty' 2>/dev/null || true)
    line="- ${subject} #${sha:0:7}"
    if [[ -n "$login" ]]; then
        line+=" by @${login}"
    fi
    echo "$line"
done < <(git log --no-merges --format='%H%x09%s' "$range")
