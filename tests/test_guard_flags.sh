#!/usr/bin/env bash
# test_guard_flags.sh - flag handling checks for bin/git-safe-push.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GUARD="${ROOT}/bin/git-safe-push"
FAILURES=0

expect_status() {
    local label="$1" want="$2"
    shift 2
    "$@" >/dev/null 2>&1
    local got=$?
    if [ "${got}" -eq "${want}" ]; then
        printf 'ok   %s\n' "${label}"
    else
        printf 'fail %s (wanted %s, got %s)\n' "${label}" "${want}" "${got}"
        FAILURES=$((FAILURES + 1))
    fi
}

expect_status "help exits 0" 0 "${GUARD}" --help
expect_status "unknown flag exits 2" 2 "${GUARD}" --nope
expect_status "force on main blocked" 1 "${GUARD}" --force origin main
expect_status "force on topic allowed in dry run" 0 "${GUARD}" --force --dry-run origin topic-x

export GIT_SAFE_PUSH_PROTECTED="main release"
expect_status "custom list blocks release" 1 "${GUARD}" --force origin release
unset GIT_SAFE_PUSH_PROTECTED

printf '\n%d failure(s)\n' "${FAILURES}"
[ "${FAILURES}" -eq 0 ]
