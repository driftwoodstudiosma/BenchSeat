#!/bin/sh
# Xcode Cloud runs this after cloning, before it builds. Lint first so a rule break fails fast.
set -eu
"$CI_PRIMARY_REPOSITORY_PATH/OutLoudInvoicingCodebase/Scripts/lint.sh"
