#!/bin/sh
# The same steps the Pull Request workflow runs (Technical Design 15.1), for use on a Mac
# before Xcode Cloud exists and to reproduce a CI failure afterwards.
#   Scripts/ci.sh            lint, Release build with warnings as errors, all tests
#   SIMULATOR="iPad (A16)" Scripts/ci.sh
set -eu
cd "$(dirname "$0")/.."

SIMULATOR="${SIMULATOR:-iPhone 17}"

Scripts/lint.sh

echo "== Domain and Persistence tests on the Mac"
swift test --package-path Packages/OutLoudDomain --quiet
swift test --package-path Packages/OutLoudPersistence --quiet

echo "== Release build, warnings as errors"
xcodebuild -project OutLoud.xcodeproj -scheme OutLoud -configuration Release \
    -destination 'generic/platform=iOS Simulator' -quiet build

# Each package is tested through its own scheme: an app scheme cannot hold a local package's
# test target from the command line, so nothing here depends on that.
echo "== Services tests on $SIMULATOR"
(cd Packages/OutLoudServices && xcodebuild -scheme OutLoudServices \
    -destination "platform=iOS Simulator,name=$SIMULATOR" -quiet test)

echo "== UI tests on $SIMULATOR"
xcodebuild -project OutLoud.xcodeproj -scheme OutLoud \
    -destination "platform=iOS Simulator,name=$SIMULATOR" -quiet test

echo "CI passed."
