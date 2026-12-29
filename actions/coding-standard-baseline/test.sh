#!/usr/bin/env bash
# Tests for list-files.sh and rename-baseline.php. Run: actions/coding-standard-baseline/test.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

check() {
  if [ "$2" != "$3" ]; then
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$1" "$2" "$3"
    exit 1
  fi
  echo "ok   $1"
}
show() { tr '\0' '|' < "$1"; }

# Two documents, as `gh api --paginate` prints one per page.
cat > "$TMP/files.json" <<'JSON'
[{"status":"added","filename":"new.php"},
 {"status":"modified","filename":"with space $(id).xml"},
 {"status":"removed","filename":"gone.php"},
 {"status":"modified","filename":"README.md"}]
[{"status":"renamed","previous_filename":"a.php","filename":"b.php"},
 {"status":"renamed","previous_filename":"b.php","filename":"a.php"},
 {"status":"renamed","previous_filename":"x.txt","filename":"x.php"},
 {"status":"renamed","previous_filename":"y.php","filename":"y.php.disabled"}]
JSON
"$DIR/list-files.sh" "$TMP/files.json" "$TMP/lists"
check 'files to check' 'new.php|with space $(id).xml|b.php|a.php|x.php|' "$(show "$TMP/lists/phpcs")"
check 'files with a baseline' 'with space $(id).xml|' "$(show "$TMP/lists/baseline")"
check 'moved files' 'a.php|b.php|b.php|a.php|' "$(show "$TMP/lists/moved")"

echo '<f file="/w/base/a.php"/><f file="/w/base/b.php"/><f file="/w/base/c.php"/>' > "$TMP/baseline.xml"
php "$DIR/rename-baseline.php" "$TMP/baseline.xml" "$TMP/lists/moved"
check 'baseline of moved files' \
  '<f file="/w/base/b.php"/><f file="/w/base/a.php"/><f file="/w/base/c.php"/>' "$(cat "$TMP/baseline.xml")"

: > "$TMP/none"
php "$DIR/rename-baseline.php" "$TMP/baseline.xml" "$TMP/none"
check 'no moved files' \
  '<f file="/w/base/b.php"/><f file="/w/base/a.php"/><f file="/w/base/c.php"/>' "$(cat "$TMP/baseline.xml")"

# More than the 128 KiB Linux allows in one environment variable.
jq -n '[range(3000) | {status: "modified", filename: "app/code/Magento/Module\(.)/Model/Some/Long/Path/ClassName\(.).php"}]' > "$TMP/large.json"
"$DIR/list-files.sh" "$TMP/large.json" "$TMP/large"
[ "$(wc -c < "$TMP/large/phpcs")" -gt 131072 ] || { echo 'FAIL the large list is too small to test the limit'; exit 1; }
mapfile -d '' -t FILES < "$TMP/large/phpcs"
check 'large list' 3000 "$(/usr/bin/env bash -c 'echo $#' _ "${FILES[@]}")"
