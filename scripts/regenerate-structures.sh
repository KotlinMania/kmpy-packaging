#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${PYTHON_KOTLIN_ANTLR:-"$root/../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe"}
source="$root/tmp/packaging-23.2/src/packaging/_structures.py"
output="$root/src/common/commonMain/kotlin/io/github/kotlinmania/packaging/Structures.kt"
case ${1:-} in
    ''|--check) ;;
    *) echo 'Usage: regenerate-structures.sh [--check]' >&2; exit 2 ;;
esac
mkdir -p "$root/build"
scratch=$(mktemp "$root/build/structures.XXXXXXXX")
trap 'rm -f -- "$scratch"' EXIT
{
    printf '// upstream-python: packaging 23.2 src/packaging/_structures.py\n'
    printf 'package io.github.kotlinmania.packaging\n\n'
    "$cli" translate "$source"
} > "$scratch"
if [[ ${1:-} == --check ]]; then
    cmp "$scratch" "$output"
else
    cat "$scratch" > "$output"
fi
