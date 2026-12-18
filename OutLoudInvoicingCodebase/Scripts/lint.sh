#!/bin/sh
# Checks the rules in CLAUDE.md that the compiler cannot. Run from anywhere: Scripts/lint.sh
set -u
cd "$(dirname "$0")/.."

# report runs at the end of a pipeline, which is a subshell, so failures are recorded in a file.
failed=$(mktemp)
trap 'rm -f "$failed"' EXIT
sources() {
    find OutLoud OutLoudUITests Packages Config \
        \( -name .build -o -name '*.xcassets' \) -prune -o \
        -type f \( -name '*.swift' -o -name '*.xcstrings' -o -name '*.plist' -o -name '*.xcconfig' \) -print
}
report() {
    # $1 = rule, stdin = offending lines
    lines=$(cat)
    if [ -n "$lines" ]; then
        printf 'error: %s\n%s\n\n' "$1" "$lines"
        echo x >> "$failed"
    fi
}

# The retired product names are assembled from pieces so this file does not contain them either.
old_names="blue ?collar|bench""seat"
sources | xargs grep -niE "$old_names" /dev/null | report "An earlier product name is used (PLAT-04)."
find . -path ./Packages/\*/.build -prune -o -iname '*bench''seat*' -print -o -iname '*blue''collar*' -print \
    | report "A file is named after an earlier product name (PLAT-04)."

sources | grep -vE '\.xcconfig$' | xargs grep -nE 'Out Loud' /dev/null | grep -vE 'Out Loud Invoicing' \
    | report "The name is always Out Loud Invoicing, never the short form (PLAT-04)."

# Messages state what happens; they never tell people what to do with their own business
# (Styling Guidelines 3). Checked in the String Catalog and in the app's string literals, so a
# string not yet added to the catalog by a build is caught too. Line notes such as Needs a price
# (VAL-04) describe a line and do not match.
instructions="need to|needs to|make sure|remember to|don.t forget"
{
    grep -niE "^ *\"[^\"]*($instructions)" OutLoud/Resources/Localizable.xcstrings /dev/null
    find OutLoud -name '*.swift' -print0 | xargs -0 grep -niE "\"[^\"]*($instructions)[^\"]*\"" /dev/null \
        | grep -vE '^[^:]+:[0-9]+:[[:space:]]*//'
} | report "A message tells the user what to do; state what happens instead (LIFE-05, Styling Guidelines 3)."

find OutLoud -name '*.swift' ! -path 'OutLoud/DesignSystem/Palette.swift' -print0 \
    | xargs -0 grep -nE '#colorLiteral|(UI)?Color\([[:space:]]*(\.sRGB|\.displayP3|red:|white:|hue:|hex:)' /dev/null \
    | report "Color literal in a view. Use Palette (VIS-01)."

grep -nE '\.package\([[:space:]]*(url|id):' Packages/*/Package.swift \
    | report "Third-party dependency declared (PLAT-03)."
grep -nE 'XCRemoteSwiftPackageReference' OutLoud.xcodeproj/project.pbxproj \
    | report "Third-party dependency in the Xcode project (PLAT-03)."

fonts=Packages/OutLoudServices/Sources/OutLoudServices/Resources
for face in Arimo-Regular.ttf Arimo-Bold.ttf Arimo-OFL.txt; do
    [ -f "$fonts/$face" ] || echo "$fonts/$face"
done | report "The document font or its licence is missing; pages would be drawn in a stand-in face (PDF-01)."

if ! xcrun swift-format lint --strict --recursive --configuration .swift-format \
        OutLoud OutLoudUITests Packages/*/Sources Packages/*/Tests Packages/*/Package.swift; then
    printf 'error: swift-format found style problems. Fix with: Scripts/format.sh\n\n'
    echo x >> "$failed"
fi

if [ -s "$failed" ]; then exit 1; fi
echo "Lint passed."
