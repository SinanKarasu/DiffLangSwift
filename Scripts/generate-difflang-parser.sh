#!/bin/zsh
set -euo pipefail

script_dir=${0:A:h}
project_dir=${script_dir:h}
grammar_dir="$project_dir/Resources/Grammar"
output_dir="$project_dir/Sources/DiffLangSwiftCore/Generated/ANTLR"
antlr_jar=${ANTLR_JAR:-}

if [[ -z "$antlr_jar" ]] && command -v brew >/dev/null 2>&1; then
    antlr_prefix=$(brew --prefix antlr 2>/dev/null || true)
    if [[ -n "$antlr_prefix" ]]; then
        antlr_jar=$(find -L "$antlr_prefix" -name 'antlr-*-complete.jar' -print -quit)
    fi
fi

if [[ -z "$antlr_jar" || ! -f "$antlr_jar" ]]; then
    print -u2 "Set ANTLR_JAR to an ANTLR 4.13.2 complete jar, or install antlr with Homebrew."
    exit 1
fi

mkdir -p "$output_dir"
find "$output_dir" -type f -delete

cd "$grammar_dir"
java -jar "$antlr_jar" \
    -Dlanguage=Swift \
    -DaccessLevel=internal \
    -visitor \
    -listener \
    -lib "$grammar_dir" \
    -o "$output_dir" \
    DiffLangLexer.g4 \
    DiffLangParser.g4

for generated in "$output_dir"/*.swift; do
    sed -i '' 's/^import Antlr4$/@preconcurrency import Antlr4/' "$generated"
    sed -i '' 's/internal static var _decisionToDFA/internal static let _decisionToDFA/' "$generated"
    perl -pi -e 's/\t/    /g; s/[ \t]+$//' "$generated"
done

find "$output_dir" \( -name '*.interp' -o -name '*.tokens' \) -delete
print "Generated DiffLang ANTLR sources in $output_dir"
