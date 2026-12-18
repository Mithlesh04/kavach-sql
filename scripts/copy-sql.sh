#!/bin/sh
# Copies packages/sql (its code, not its tests) into packages/sqlite/vendor/sql,
# and into any other folder given, as decision 0004 says.
# Twin: scripts/copy-sql.ps1 (keep both in sync).
#
#   sh scripts/copy-sql.sh                                    # sqlite's copy
#   sh scripts/copy-sql.sh ../kavach-postgres/vendor/sql      # and pg's
#   sh scripts/copy-sql.sh --check                            # fails if a copy differs
set -eu
cd "$(dirname "$0")/.."
check=0
[ "${1:-}" = --check ] && { check=1; shift; }
fresh=$(mktemp -d)
trap 'rm -rf "$fresh"' EXIT
mkdir "$fresh/src"
cp packages/sql/kavach.toml "$fresh/"
for f in packages/sql/src/*.kav; do
    case "$f" in *.test.kav) ;; *) cp "$f" "$fresh/src/" ;; esac
done
for to in packages/sqlite/vendor/sql "$@"; do
    if [ "$check" = 1 ]; then
        diff -r "$fresh" "$to" >/dev/null 2>&1 || { echo "OLD COPY  $to differs from packages/sql: run scripts/copy-sql" >&2; exit 1; }
    else
        rm -rf "$to"
        mkdir -p "$to"
        cp -r "$fresh/." "$to/"
        echo "copied packages/sql to $to"
    fi
done
