#!/usr/bin/env bash
# Generate components from this template and check that each one passes the
# lint, format and test steps its own CI runs, with every scaffold added.
# Usage: ./scripts/check-template.sh [work-dir]
# Without a work-dir, use a temporary one and delete it if every check passes.

set -uo pipefail

TEMPLATE=$(cd "$(dirname "$0")/.." && pwd)
WORK=${1:-$(mktemp -d)}
FAILURES=0

fail() {
    echo "FAIL: $*"
    FAILURES=$((FAILURES + 1))
}

# Generate a component: name of the work folder, then copier --data options
generate() {
    local dir=$WORK/$1
    shift
    rm -rf "$dir"
    uvx copier copy --quiet --trust --defaults --vcs-ref HEAD \
        --data author_name="Test Author" --data author_email=test@example.com \
        "$@" "$TEMPLATE" "$dir" >/dev/null || fail "copier copy $dir"
}

# Run the checks a generated component's CI runs
check() {
    local dir=$WORK/$1
    echo "== $1"
    (cd "$dir" && ruff check .) || fail "ruff check $1"
    (cd "$dir" && ruff format --check .) || fail "ruff format $1"
    (cd "$dir" && uvx yamllint .) || fail "yamllint $1"
    if [ "${2:-}" = test ]; then
        (cd "$dir" && pytest -q -p no:cacheprovider) || fail "pytest $1"
    fi
}

# Check that every action a workflow uses has the tag or branch it names
echo "== actions"
grep -rhoE 'uses: [A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+@[A-Za-z0-9_.-]+' \
    "$TEMPLATE/.github/workflows" "$TEMPLATE/template/.github/workflows" |
    sed 's/^uses: //' | sort -u | {
    missing=0
    while read -r action; do
        repo=$(echo "${action%@*}" | cut -d/ -f1-2)
        ref=${action#*@}
        if git ls-remote --exit-code "https://github.com/$repo" "refs/tags/$ref" "refs/heads/$ref" >/dev/null; then
            echo "ok $action"
        else
            echo "$action has no tag or branch $ref"
            missing=1
        fi
    done
    exit $missing
} || fail "action versions"

generate polling --data component_name="Test Component" --data integration_type=local_polling
generate calculated --data component_name="Test Calculated" --data integration_type=none
generate no-flow --data component_name="Test No Flow" --data include_config_flow=false

# One virtual environment with the generated dev dependencies serves every variant
uv venv --quiet --python 3.14 "$WORK/.venv"
# shellcheck disable=SC1091
source "$WORK/.venv/bin/activate"
# A top-level folder beside custom_components, as a repo with images or docs has
mkdir -p "$WORK/polling/images"
(cd "$WORK/polling" && uv pip install --quiet -e ".[dev]") || fail "install dev dependencies"

for variant in polling calculated no-flow; do
    check "$variant" test
done

# Scaffold every component, without and then with the entity base class
for base in without with; do
    dir=$WORK/scaffolds-$base-entity
    rm -rf "$dir"
    cp -r "$WORK/polling" "$dir"
    if [ $base = with ]; then
        (cd "$dir" && python scripts/scaffold.py entity >/dev/null) || fail "scaffold entity"
    fi
    for component in api application_credentials services sensor binary_sensor \
        switch button light cover climate fan lock \
        device_trigger device_action device_condition; do
        (cd "$dir" && python scripts/scaffold.py "$component" >/dev/null) \
            || fail "scaffold $component ($base entity base)"
    done
    check "scaffolds-$base-entity"
    (cd "$dir" && python -m compileall -q custom_components >/dev/null) \
        || fail "compile scaffolds-$base-entity"
done

if [ "$FAILURES" -gt 0 ]; then
    echo "$FAILURES check(s) failed. Generated components are in $WORK"
    exit 1
fi
[ $# -gt 0 ] || rm -rf "$WORK"
echo "All checks passed."
