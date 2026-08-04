#!/usr/bin/env bash
# run_tests.sh - offline checks for the alias pack and the push guard.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILURES=0

pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'fail %s\n' "$1"; FAILURES=$((FAILURES + 1)); }

check_syntax() {
    local file
    for file in "${ROOT}/install.sh" "${ROOT}/bin/git-safe-push" "${ROOT}/tests/run_tests.sh"; do
        if bash -n "${file}"; then
            pass "syntax ${file#"${ROOT}/"}"
        else
            fail "syntax ${file#"${ROOT}/"}"
        fi
    done
}

check_aliases() {
    local file="${ROOT}/gitconfig.aliases" key
    if [ ! -f "${file}" ]; then
        fail "aliases file present"
        return
    fi
    pass "aliases file present"
    for key in st lg undo wip safe-push; do
        if grep -Eq "^[[:space:]]*${key}[[:space:]]*=" "${file}"; then
            pass "alias ${key}"
        else
            fail "alias ${key}"
        fi
    done
}

check_config_sections() {
    local file="${ROOT}/gitconfig.aliases" section
    for section in alias push fetch init; do
        if grep -Eq "^\\[${section}\\]" "${file}"; then
            pass "section ${section}"
        else
            fail "section ${section}"
        fi
    done
}

check_force_blocked() {
    local out status
    out="$(cd "${ROOT}" && "${ROOT}/bin/git-safe-push" --force origin main 2>&1)"
    status=$?
    if [ "${status}" -ne 0 ]; then
        pass "force push blocked"
    else
        fail "force push blocked"
    fi
    case "${out}" in
        *refusing*) pass "refusal message" ;;
        *) fail "refusal message" ;;
    esac
}

check_dry_run() {
    local out status
    out="$(cd "${ROOT}" && "${ROOT}/bin/git-safe-push" --dry-run origin feature-x 2>&1)"
    status=$?
    if [ "${status}" -eq 0 ]; then
        pass "dry run exit code"
    else
        fail "dry run exit code"
    fi
    case "${out}" in
        *"would run: git push origin feature-x"*) pass "dry run command" ;;
        *) fail "dry run command" ;;
    esac
}

check_unknown_flag() {
    local status
    (cd "${ROOT}" && "${ROOT}/bin/git-safe-push" --nope >/dev/null 2>&1)
    status=$?
    if [ "${status}" -eq 2 ]; then
        pass "unknown flag exits 2"
    else
        fail "unknown flag exits 2"
    fi
}

check_syntax
check_aliases
check_config_sections
check_force_blocked
check_dry_run
check_unknown_flag

printf '\n%d failure(s)\n' "${FAILURES}"
[ "${FAILURES}" -eq 0 ]
