#!/usr/bin/env bash
# Splits a pull request's changed files into the lists the coding standard check needs.
#
# Usage: list-files.sh <response of the "list pull request files" API> <output directory>
#
# Paths go to NUL-delimited files, not step outputs. A large pull request has more than 128 KiB
# of them, which Linux does not accept as one environment variable.
#   phpcs     files to check
#   baseline  files whose known issues are in the base under the same path
#   moved     old path, new path of each moved file
set -euo pipefail

RESPONSE="$1"
OUTPUT="$2"
EXTENSIONS='\\.(php|phtml|graphqls|less|css|html|xml|js)$'

mkdir -p "$OUTPUT"

list() {
  jq -j ".[] | select(.filename | test(\"$EXTENSIONS\")) | $1" "$RESPONSE"
}

list 'select(.status != "removed" and .status != "unchanged") | .filename + "\u0000"' > "$OUTPUT/phpcs"
list 'select(.status == "modified" or .status == "changed") | .filename + "\u0000"' > "$OUTPUT/baseline"
list "select(.status == \"renamed\" and (.previous_filename | test(\"$EXTENSIONS\")))
  | .previous_filename + \"\\u0000\" + .filename + \"\\u0000\"" > "$OUTPUT/moved"
