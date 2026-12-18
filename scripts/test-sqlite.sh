#!/bin/sh
# Builds and runs sqlite's native checks (packages/sqlite/tests/native).
# C runs only natively, so `kavach test` can't run them yet.
#
#   sh scripts/test-sqlite.sh
#
# KAVACH names the kavach to use (default: kavach on PATH). The checks
# build and run in a temporary folder, removed afterwards. SQLite's
# library must be installed; when only libsqlite3.so.0 is (no -dev
# package), the folder gets a libsqlite3.so link to it for the linker.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
kavach=${KAVACH:-kavach}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
for lib in /usr/lib/x86_64-linux-gnu/libsqlite3.so.0 /usr/lib/aarch64-linux-gnu/libsqlite3.so.0 /usr/lib64/libsqlite3.so.0; do
  if [ -e "$lib" ] && [ ! -e "$(dirname "$lib")/libsqlite3.so" ]; then
    ln -s "$lib" libsqlite3.so
    LIBRARY_PATH="$work${LIBRARY_PATH:+:$LIBRARY_PATH}"
    export LIBRARY_PATH
    break
  fi
done
"$kavach" build "$root/packages/sqlite/tests/native/src/main.kav" -o "$work/native-tests"
"$work/native-tests"
