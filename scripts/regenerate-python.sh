#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cli=${PYTHON_KOTLIN_ANTLR:-"$root/../python-kotlin-antlr/build/local-python-proof/python-kotlin-antlr.kexe"}
source_root="$root/tmp/packaging-23.2/src"
output_root="$root/src/common/commonMain/kotlin"
module=
check=false
while (($#)); do
    case $1 in
        --check) check=true; shift ;;
        --module)
            case ${2:-} in
                packaging/__init__.py|packaging/_elffile.py|packaging/_structures.py) module=$2; shift 2 ;;
                *) echo 'Unknown packaging module' >&2; exit 2 ;;
            esac ;;
        *) echo 'Usage: regenerate-python.sh [--check] [--module <current Python module>]' >&2; exit 2 ;;
    esac
done
mkdir -p "$root/build"
scratch=$(mktemp -d "$root/build/regenerate-python.XXXXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
"$cli" plan-modules io.github.kotlinmania packaging/__init__.py packaging/_structures.py packaging/_elffile.py > "$scratch/layout"
outputs=()
while IFS=$'\t' read -r input package output kind; do
    if [[ -n $module && $module != "$input" ]]; then continue; fi
    [[ "$kind" == source ]] || { echo "Stub emission is not supported: $input" >&2; exit 2; }
    dest="$output_root/$output"
    provenance="// upstream-python: packaging 23.2 src/$input"
    if [[ -e $dest || -L $dest ]]; then
        if [[ ! -f $dest || -L $dest ]] || [[ $(head -n 1 -- "$dest") != "$provenance" ]]; then
            echo "Refusing to replace a file without matching provenance: $dest" >&2
            exit 2
        fi
    fi
    mkdir -p "$scratch/${output%/*}"
    {
        printf '%s\npackage %s\n\n' "$provenance" "$package"
        if [[ $input == packaging/_elffile.py ]]; then
            "$cli" translate-declarations "$source_root/$input" ELFInvalid EIClass EIData EMachine \
                --binary-method ELFFile _read
        else
            "$cli" translate "$source_root/$input"
        fi
    } > "$scratch/$output"
    outputs+=("$output")
done < "$scratch/layout"
(("${#outputs[@]}" > 0))
for output in "${outputs[@]}"; do
    if $check; then
        cmp "$scratch/$output" "$output_root/$output"
    else
        mkdir -p "$output_root/${output%/*}"
        mv -f -- "$scratch/$output" "$output_root/$output"
    fi
done
