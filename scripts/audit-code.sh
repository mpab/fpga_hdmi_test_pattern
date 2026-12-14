#!/usr/bin/env bash
# Read-only audit of the current project's source tree.
# Unlike .githooks/pre-commit, this checks the whole source tree, not only
# staged or modified files. It does not format or modify files.
# Exit status is non-zero if any checked HDL source fails a rule.
set -u

MB_WORKSPACE_ROOT="$(dirname $(dirname $(realpath ${BASH_SOURCE[0]})))/"
cd "$MB_WORKSPACE_ROOT" || exit 1

# Files intentionally excluded from mechanical HDL checks.
# The exclusion list is shared with .githooks/pre-commit.
EXCLUDED_FILES=()
exclusions_file=".githooks/code-exclusions"
if [ -f "$exclusions_file" ]; then
    while IFS= read -r line; do
        case "$line" in
            ''|'#'*) continue ;;
        esac
        EXCLUDED_FILES+=("$line")
    done < "$exclusions_file"
fi

is_excluded() {
    path=$1
    for excluded in "${EXCLUDED_FILES[@]}"; do
        [ "$path" = "$excluded" ] && return 0
    done
    return 1
}

# Rules that intentionally do not match this project's conventions:
#   parameter-name-style: project constants are ALL_CAPS/uppercase identifiers
#   line-length: project already has long lines and no line-length convention
#   module-filename: file names may be hyphenated (reference-top.sv)
LINT_RULES="-parameter-name-style,-line-length,-module-filename"

# Vivado platform HDL keeps Verilog-compatible localparam forms such as
# `localparam [1:0] RES_DEFAULT` and `localparam BOFF`. Requiring an
# explicit storage type would add SystemVerilog `logic` and break Vivado
# synthesis, so that rule is disabled for Vivado HDL only.
LINT_RULES_VIVADO="$LINT_RULES,-explicit-parameter-storage-type"

fail=0
checked=0

while IFS= read -r -d '' path; do
    path=${path#./}
    if is_excluded "$path"; then
        printf 'SKIP %s (explicit exclusion)\n' "$path"
        continue
    fi

    checked=$((checked + 1))
    lint_rules="$LINT_RULES"
    case "$path" in
        vivado-Pynq-Z2/hdl/*)
            lint_rules="$LINT_RULES_VIVADO"
            ;;
    esac

    if verible-verilog-lint --parse_fatal --rules="$lint_rules" "$path"; then
        printf 'PASS %s\n' "$path"
    else
        printf 'FAIL %s\n' "$path"
        fail=1
    fi

    if grep -nE '[[:space:]]+$' "$path"; then
        printf 'FAIL %s: trailing whitespace\n' "$path"
        fail=1
    fi

    module_name="$(sed -nE 's/^[[:space:]]*module[[:space:]]+([A-Za-z0-9_]+).*/\1/p' "$path" | head -n1)"
    if [ -n "$module_name" ] && ! [[ "$module_name" =~ ^[a-z][a-z0-9_]*$ ]]; then
        printf 'FAIL %s: module name is not lowercase snake_case (%s)\n' "$path" "$module_name"
        fail=1
    fi

    case "$path" in
        tests/*/src/test.sv|tests/*/src/test.v)
            if ! grep -Eq '\(\.\*\)' "$path"; then
                printf 'FAIL %s: test wrapper must use implicit .* port matching\n' "$path"
                fail=1
            fi
            ;;
    esac
done < <(find . -type f \( -name '*.sv' -o -name '*.v' \) \
    -not -path './out/*' -not -path './obj_dir/*' -print0)

printf 'Repository HDL audit: checked=%d\n' "$checked"

if [ "$fail" -ne 0 ]; then
    printf 'FAILED\n'
    exit 1
fi

printf 'PASSED\n'
exit 0
