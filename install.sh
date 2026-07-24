#!/usr/bin/env bash
# install.sh - copy the alias pack into $HOME and wire up the git include.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="${ROOT}/gitconfig.aliases"
TARGET="${HOME}/.gitconfig.aliases"
GITCONFIG="${HOME}/.gitconfig"
INCLUDE_LINE="\tpath = ${TARGET}"
BIN_SOURCE="${ROOT}/bin/git-safe-push"
BIN_TARGET="${HOME}/.local/bin/git-safe-push"

die() {
    printf 'install: %s\n' "$1" >&2
    exit 1
}

[ -f "${SOURCE}" ] || die "missing ${SOURCE}"

if [ -f "${TARGET}" ]; then
    BACKUP="${TARGET}.bak.$(date +%Y%m%d%H%M%S)"
    cp "${TARGET}" "${BACKUP}"
    printf 'backed up existing aliases to %s\n' "${BACKUP}"
fi

cp "${SOURCE}" "${TARGET}"
printf 'wrote %s\n' "${TARGET}"

mkdir -p "$(dirname "${BIN_TARGET}")"
cp "${BIN_SOURCE}" "${BIN_TARGET}"
chmod +x "${BIN_TARGET}"
printf 'wrote %s\n' "${BIN_TARGET}"

if [ ! -f "${GITCONFIG}" ]; then
    : > "${GITCONFIG}"
fi

if grep -qF "${TARGET}" "${GITCONFIG}"; then
    printf 'include already present in %s\n' "${GITCONFIG}"
else
    {
        printf '\n[include]\n'
        printf '%s\n' "${INCLUDE_LINE}"
    } >> "${GITCONFIG}"
    printf 'added include to %s\n' "${GITCONFIG}"
fi

printf 'done. run: git st\n'
