<?php
/**
 * Gives moved files their new path in a PHPCS baseline created from the base branch.
 *
 * Usage: php rename-baseline.php <phpcs.baseline.xml> <NUL-delimited old path, new path, ...>
 */
[, $baselineFile, $movedFile] = $argv;

$replacements = [];
foreach (array_chunk(explode("\0", rtrim(file_get_contents($movedFile), "\0")), 2) as $pair) {
    if (count($pair) === 2) {
        [$old, $new] = array_map(fn ($path) => htmlspecialchars($path, ENT_XML1 | ENT_COMPAT), $pair);
        $replacements["/base/$old\""] = "/base/$new\"";
    }
}

// strtr() replaces in one pass, so swapped paths (a to b, b to a) do not overwrite each other.
file_put_contents($baselineFile, strtr(file_get_contents($baselineFile), $replacements));
