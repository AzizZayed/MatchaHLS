#!/usr/bin/env bash
# Removes every machine-generated .cpp file that this benchmark family's
# own generate.sh scripts produce, from both its intel/ and vitis/
# subdirectories. The set of files to remove is read directly off each
# family's own .gitignore (its single source of truth for "what's
# reproducible matchapp output, not source") rather than duplicated
# here, so this script never drifts out of sync with generate.sh.
#
# Leaves *_baseline.cpp (the real, hand-written reference files) and
# every *.mt source completely untouched -- neither is ever listed in
# a family's .gitignore.
#
# Usage: clean.sh [family ...]   (default: every family with a .gitignore)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $# -gt 0 ]]; then
    families=("$@")
else
    families=()
    for d in "$SCRIPT_DIR"/*/; do
        [[ -f "$d/.gitignore" ]] && families+=("$(basename "$d")")
    done
fi

for family in "${families[@]}"; do
    family_dir="$SCRIPT_DIR/$family"
    gitignore="$family_dir/.gitignore"

    if [[ ! -f "$gitignore" ]]; then
        echo "warning: no .gitignore for '$family', skipping" >&2
        continue
    fi

    while IFS= read -r pattern; do
        [[ -z "$pattern" || "$pattern" == \#* ]] && continue
        for toolchain_dir in "$family_dir/intel" "$family_dir/vitis"; do
            f="$toolchain_dir/$pattern"
            if [[ -f "$f" ]]; then
                echo "removing $f"
                rm -f "$f"
            fi
        done
    done < "$gitignore"
done

echo "done."
